# Nashville housing data cleaning in SQL

**[Open the SQL script](nashville-housing-cleaning.sql)**

Cleans a table of property sales in Nashville. The script:

- fills in missing property addresses from other records with the same parcel ID
- splits the property address into street and city, and the owner's address into street, city and state
- changes `Y` and `N` to `Yes` and `No` in the "sold as vacant" column
- gives each type of vacant land one name instead of three spellings
- removes duplicate sales and columns that are no longer needed
- checks the cleaned data, then summarises sales and prices by year and city

## What the script does to the data

- It fills in 29 missing addresses and removes 104 duplicates, leaving 56,373 sales.
- After cleaning, the median sale price rises from $180,000 in 2013 to $229,535 in 2016.

![Two charts: median sale price by year from 2013 to 2016, and number of sales by city, led by Nashville with 40,216](results.png)

**SQL used:** self joins, `SUBSTRING`, `PARSENAME`, `CASE`, CTEs with `ROW_NUMBER`, `UPDATE`, `DELETE` and `ALTER TABLE`.

## Run it yourself

1. Create a SQL Server database named `portfolioProject`.
2. Import the [Nashville housing data](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/Nashville%20Housing%20Data%20for%20Data%20Cleaning.xlsx) into a table named `nashvilleHousing`.
3. Open [nashville-housing-cleaning.sql](nashville-housing-cleaning.sql) in SQL Server Management Studio and run it from top to bottom.

The script changes the table and drops columns, so keep a copy of the original data.

Tested on this data with [Babelfish](https://babelfishpg.org/), an open-source database that runs SQL Server code.

[Back to all SQL projects](../README.md)
