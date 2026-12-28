# SQL portfolio projects

Two data projects written in T-SQL for Microsoft SQL Server.

## COVID-19 analysis

[Open the SQL](covid%20portfolio%20project.sql)

Explores COVID-19 cases, deaths and vaccinations by country and continent. The queries work out:

- deaths as a percentage of cases, with Kenya as the example country
- the share of each country's population that was infected
- which countries had the highest infection rates, and total deaths by region
- new deaths as a percentage of new cases worldwide, by date
- a running total of vaccinations for each country, compared with its population

**SQL used:** joins, aggregate functions, window functions, a CTE, a temporary table and a view.

**Tables needed:** `CovidDeaths` and `CovidVaccinations`

## Nashville housing data cleaning

[Open the SQL](nashvillehousing%20project.sql)

Cleans a table of property sales in Nashville. The script:

- fills in missing property addresses from other records with the same parcel ID
- splits the owner's address into street, city and state
- changes `Y` and `N` to `Yes` and `No` in the "sold as vacant" column
- finds duplicate sales
- removes columns that are no longer needed

**SQL used:** self joins, `ISNULL`, `PARSENAME`, `CASE`, a CTE with `ROW_NUMBER`, `UPDATE` and `ALTER TABLE`.

**Table needed:** `nashvilleHousing`

## Running the scripts

1. Create a SQL Server database named `portfolioProject`.
2. Import the data into tables with the names above. The data files aren't included in this repository.
3. Open a script in SQL Server Management Studio and run it one section at a time.

The housing script changes the table and drops columns, so keep a copy of the original data.

## Credit

Thank you to [Alex The Analyst](https://www.youtube.com/@AlexTheAnalyst). I followed his channel while I was learning data analysis, and his videos inspired these projects and encouraged me along the way.

## Author

Benjamin Musyoki: [GitHub](https://github.com/BEN-JAH) · [Portfolio](https://benjaminmusyoki-github-io.vercel.app/) · [LinkedIn](https://www.linkedin.com/in/benjamin-musyoki-a597a2222/)
