# COVID-19 analysis in SQL

**[Open the SQL script](covid-19-analysis.sql)**

Explores COVID-19 cases, deaths and vaccinations by country and continent. The queries work out:

- deaths as a percentage of cases, with Kenya as the example country
- the share of each country's population that was infected
- which countries had the highest infection rates, and total deaths by region
- new cases and deaths worldwide, for each day and for the whole period
- a running total of vaccine doses for each country, and the share of people vaccinated

## What the data shows (January 2020 to April 2021)

- There were 150.6 million confirmed cases and 3.18 million deaths worldwide, so 2.1% of confirmed cases ended in death.
- In Kenya, 1.7% of confirmed cases ended in death: 2,724 deaths from 159,318 cases.
- Andorra had the highest infection rate, with 17.1% of its population confirmed as infected.

![Two charts: the ten countries with the highest infection rates, led by Andorra at 17.1%, and new global cases per day, which reached about 823,000 in late April 2021](results.png)

**SQL used:** joins, aggregate functions, window functions, CTEs, a temporary table and a view.

## Run it yourself

1. Create a SQL Server database named `portfolioProject`.
2. Import [CovidDeaths](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/CovidDeaths.xlsx) and [CovidVaccinations](https://github.com/AlexTheAnalyst/PortfolioProjects/blob/main/CovidVaccinations.xlsx) into tables with the same names. The data comes from Our World in Data.
3. Open [covid-19-analysis.sql](covid-19-analysis.sql) in SQL Server Management Studio and run it from top to bottom.

Tested on this data with [Babelfish](https://babelfishpg.org/), an open-source database that runs SQL Server code.

[Back to all SQL projects](../README.md)
