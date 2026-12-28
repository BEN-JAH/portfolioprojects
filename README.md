# SQL portfolio projects

Two data projects written in T-SQL for Microsoft SQL Server.

## COVID-19 analysis

[Open the SQL](covid%20portfolio%20project.sql)

Explores COVID-19 cases, deaths and vaccinations by country and continent. The queries work out:

- deaths as a percentage of cases, with Kenya as the example country
- the share of each country's population that was infected
- which countries had the highest infection rates, and total deaths by region
- new cases and deaths worldwide, for each day and for the whole period
- a running total of vaccine doses for each country, and the share of people vaccinated

**What the data shows** (January 2020 to April 2021)

- There were 150.6 million confirmed cases and 3.18 million deaths worldwide, so 2.1% of confirmed cases ended in death.
- In Kenya, 1.7% of confirmed cases ended in death: 2,724 deaths from 159,318 cases.
- Andorra had the highest infection rate, with 17.1% of its population confirmed as infected.

![Two charts: the ten countries with the highest infection rates, led by Andorra at 17.1%, and new global cases per day, which reached about 823,000 in late April 2021](images/covid-results.png)

**SQL used:** joins, aggregate functions, window functions, CTEs, a temporary table and a view.

**Tables needed:** `CovidDeaths` and `CovidVaccinations`

## Nashville housing data cleaning

[Open the SQL](nashvillehousing%20project.sql)

Cleans a table of property sales in Nashville. The script:

- fills in missing property addresses from other records with the same parcel ID
- splits the property address into street and city, and the owner's address into street, city and state
- changes `Y` and `N` to `Yes` and `No` in the "sold as vacant" column
- gives each type of vacant land one name instead of three spellings
- removes duplicate sales and columns that are no longer needed
- checks the cleaned data, then summarises sales and prices by year and city

**What the script does to the data**

- It fills in 29 missing addresses and removes 104 duplicates, leaving 56,373 sales.
- After cleaning, the median sale price rises from $180,000 in 2013 to $229,535 in 2016.

![Two charts: median sale price by year from 2013 to 2016, and number of sales by city, led by Nashville with 40,216](images/nashville-results.png)

**SQL used:** self joins, `SUBSTRING`, `PARSENAME`, `CASE`, CTEs with `ROW_NUMBER`, `UPDATE`, `DELETE` and `ALTER TABLE`.

**Table needed:** `nashvilleHousing`

## Running the scripts

1. Create a SQL Server database named `portfolioProject`.
2. Download the data: [CovidDeaths](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/CovidDeaths.xlsx), [CovidVaccinations](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/CovidVaccinations.xlsx) and [Nashville housing](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/Nashville%20Housing%20Data%20for%20Data%20Cleaning.xlsx). Import each file into a table with the name above.
3. Open a script in SQL Server Management Studio and run it from top to bottom.

Both scripts were tested on this data with [Babelfish](https://babelfishpg.org/), an open-source database that runs SQL Server code.

The housing script changes the table and drops columns, so keep a copy of the original data.

## Credit

Thank you to [Alex The Analyst](https://www.youtube.com/@AlexTheAnalyst). I followed his channel while I was learning data analysis, and his videos inspired these projects and encouraged me along the way.

## Author

Benjamin Musyoki: [GitHub](https://github.com/BEN-JAH) · [Portfolio](https://benjaminmusyoki-github-io.vercel.app/) · [LinkedIn](https://www.linkedin.com/in/benjamin-musyoki-a597a2222/)
