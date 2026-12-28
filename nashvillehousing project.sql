/*
Nashville housing data cleaning
Database: SQL Server (T-SQL)
Table:    nashvilleHousing

This script changes the table and drops columns, so keep a copy of the original data.
Run it once, from top to bottom, on a fresh import.
*/

USE portfolioProject;
GO

SELECT *
FROM dbo.nashvilleHousing;


-- 1. Standard date format
-- Changing the column type removes the time, which is always midnight

ALTER TABLE dbo.nashvilleHousing
ALTER COLUMN SaleDate date;
GO


-- 2. Fill in missing property addresses
-- Sales with the same parcel ID are for the same property

SELECT a.ParcelID, a.PropertyAddress, b.PropertyAddress AS matchingaddress
FROM dbo.nashvilleHousing AS a
JOIN dbo.nashvilleHousing AS b
  ON a.ParcelID = b.ParcelID
 AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL
  AND b.PropertyAddress IS NOT NULL;

UPDATE a
SET PropertyAddress = b.PropertyAddress
FROM dbo.nashvilleHousing AS a
JOIN dbo.nashvilleHousing AS b
  ON a.ParcelID = b.ParcelID
 AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL
  AND b.PropertyAddress IS NOT NULL;
GO


-- 3. Split the property address into street and city
-- REPLACE also removes the double spaces after house numbers

ALTER TABLE dbo.nashvilleHousing
ADD propertysplitaddress nvarchar(255);

ALTER TABLE dbo.nashvilleHousing
ADD propertysplitcity nvarchar(255);
GO

UPDATE dbo.nashvilleHousing
SET propertysplitaddress = REPLACE(TRIM(SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1)), '  ', ' '),
    propertysplitcity    = TRIM(SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)))
WHERE CHARINDEX(',', PropertyAddress) > 0;
GO


-- 4. Split the owner address into street, city and state
-- PARSENAME splits on full stops and counts from the right

ALTER TABLE dbo.nashvilleHousing
ADD ownersplitaddress nvarchar(255);

ALTER TABLE dbo.nashvilleHousing
ADD ownersplitcity nvarchar(255);

ALTER TABLE dbo.nashvilleHousing
ADD ownersplitstate nvarchar(255);
GO

UPDATE dbo.nashvilleHousing
SET ownersplitaddress = REPLACE(TRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)), '  ', ' '),
    ownersplitcity    = TRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)),
    ownersplitstate   = TRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1));
GO


-- 5. Change Y and N to Yes and No in "sold as vacant"

SELECT SoldAsVacant, COUNT(*) AS sales
FROM dbo.nashvilleHousing
GROUP BY SoldAsVacant
ORDER BY sales;

UPDATE dbo.nashvilleHousing
SET SoldAsVacant = CASE SoldAsVacant
                       WHEN 'Y' THEN 'Yes'
                       WHEN 'N' THEN 'No'
                       ELSE SoldAsVacant
                   END;


-- 6. Use one name for each type of land
-- The data has three spellings of the same vacant land type

UPDATE dbo.nashvilleHousing
SET LandUse = 'VACANT RESIDENTIAL LAND'
WHERE LandUse IN ('VACANT RES LAND', 'VACANT RESIENTIAL LAND');


-- 7. Remove duplicate sales
-- Keeps the first record of each sale

WITH rownumCTE AS (
    SELECT [UniqueID ],
           ROW_NUMBER() OVER (
               PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
               ORDER BY [UniqueID ]
           ) AS row_num
    FROM dbo.nashvilleHousing
)
DELETE FROM dbo.nashvilleHousing
WHERE [UniqueID ] IN (SELECT [UniqueID ] FROM rownumCTE WHERE row_num > 1);
GO


-- 8. Delete columns that are no longer needed
-- The addresses are now in the split columns

ALTER TABLE dbo.nashvilleHousing
DROP COLUMN OwnerAddress;

ALTER TABLE dbo.nashvilleHousing
DROP COLUMN PropertyAddress;

ALTER TABLE dbo.nashvilleHousing
DROP COLUMN TaxDistrict;
GO


-- 9. Check the cleaned data
-- The last three columns should all be 0

SELECT COUNT(*) AS totalsales,
       SUM(CASE WHEN propertysplitaddress IS NULL THEN 1 ELSE 0 END) AS missingaddresses,
       SUM(CASE WHEN SoldAsVacant NOT IN ('Yes', 'No') THEN 1 ELSE 0 END) AS unclearlabels,
       COUNT(*) - COUNT(DISTINCT [UniqueID ]) AS repeatedids
FROM dbo.nashvilleHousing;


-- 10. Use the cleaned data: sales and median price by year
-- The median is the middle price, or the average of the middle two

WITH rankedsales AS (
    SELECT YEAR(SaleDate) AS saleyear, SalePrice,
           ROW_NUMBER() OVER (PARTITION BY YEAR(SaleDate) ORDER BY SalePrice) AS pricerank,
           COUNT(*) OVER (PARTITION BY YEAR(SaleDate)) AS sales
    FROM dbo.nashvilleHousing
)
SELECT saleyear,
       MAX(sales) AS sales,
       AVG(CAST(SalePrice AS float)) AS medianprice
FROM rankedsales
WHERE pricerank IN ((sales + 1) / 2, (sales + 2) / 2)
GROUP BY saleyear
ORDER BY saleyear;


-- 11. Sales and average price by city

SELECT propertysplitcity AS city,
       COUNT(*) AS sales,
       AVG(CAST(SalePrice AS float)) AS averageprice
FROM dbo.nashvilleHousing
GROUP BY propertysplitcity
HAVING COUNT(*) >= 100
ORDER BY sales DESC;
