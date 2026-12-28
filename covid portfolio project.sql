/*
COVID-19 data exploration
Database: SQL Server (T-SQL)
Data:     Our World in Data, 1 January 2020 to 30 April 2021
Tables:   CovidDeaths, CovidVaccinations

Rows with no continent are totals for regions, such as "World" and "Europe".
They are left out of the country queries so that nothing is counted twice.
*/

USE portfolioProject;
GO


-- 1. The data used in this project

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- 2. Total cases vs total deaths in Kenya
-- Deaths as a percentage of confirmed cases

SELECT location, date, total_cases, total_deaths,
       CAST(total_deaths AS float) / NULLIF(CAST(total_cases AS float), 0) * 100 AS deathpercentage
FROM dbo.CovidDeaths
WHERE location = 'Kenya'
ORDER BY date;


-- 3. Total cases vs population
-- Percentage of each country's population with a confirmed case

SELECT location, date, population, total_cases,
       CAST(total_cases AS float) / NULLIF(CAST(population AS float), 0) * 100 AS percentpopulationinfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- 4. Countries with the highest infection rate

SELECT location, population,
       MAX(CAST(total_cases AS bigint)) AS highestinfectioncount,
       MAX(CAST(total_cases AS float) / NULLIF(CAST(population AS float), 0)) * 100 AS percentpopulationinfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY percentpopulationinfected DESC;


-- 5. Countries with the most deaths, and deaths per 100,000 people

SELECT location, population,
       MAX(CAST(total_deaths AS bigint)) AS totaldeathcount,
       MAX(CAST(total_deaths AS float) / NULLIF(CAST(population AS float), 0)) * 100000 AS deathsper100k
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY totaldeathcount DESC;


-- 6. Deaths by continent
-- Adds up each country's latest total

WITH countrytotals AS (
    SELECT continent, location,
           MAX(CAST(total_deaths AS bigint)) AS totaldeathcount
    FROM dbo.CovidDeaths
    WHERE continent IS NOT NULL
    GROUP BY continent, location
)
SELECT continent, SUM(totaldeathcount) AS totaldeathcount
FROM countrytotals
GROUP BY continent
ORDER BY totaldeathcount DESC;


-- 7. Global numbers for each day

SELECT date,
       SUM(CAST(new_cases AS bigint))  AS newcases,
       SUM(CAST(new_deaths AS bigint)) AS newdeaths,
       SUM(CAST(new_deaths AS float)) / NULLIF(SUM(CAST(new_cases AS float)), 0) * 100 AS deathpercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date;


-- 8. Global numbers for the whole period

SELECT SUM(CAST(new_cases AS bigint))  AS totalcases,
       SUM(CAST(new_deaths AS bigint)) AS totaldeaths,
       SUM(CAST(new_deaths AS float)) / NULLIF(SUM(CAST(new_cases AS float)), 0) * 100 AS deathpercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL;


-- 9. Running total of vaccine doses in each country
-- new_vaccinations counts doses, and one person can have more than one dose

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
       SUM(CAST(vac.new_vaccinations AS bigint))
           OVER (PARTITION BY dea.location ORDER BY dea.date) AS rollingdosesgiven
FROM dbo.CovidDeaths AS dea
JOIN dbo.CovidVaccinations AS vac
  ON dea.location = vac.location
 AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY dea.location, dea.date;


-- 10. Doses per 100 people, using a CTE

WITH popvsvac AS (
    SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
           SUM(CAST(vac.new_vaccinations AS bigint))
               OVER (PARTITION BY dea.location ORDER BY dea.date) AS rollingdosesgiven
    FROM dbo.CovidDeaths AS dea
    JOIN dbo.CovidVaccinations AS vac
      ON dea.location = vac.location
     AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT continent, location, date, population, new_vaccinations, rollingdosesgiven,
       CAST(rollingdosesgiven AS float) / NULLIF(CAST(population AS float), 0) * 100 AS dosesper100people
FROM popvsvac
ORDER BY location, date;


-- 11. Percentage of people vaccinated, using a temporary table
-- people_vaccinated counts each person once, from their first dose.
-- Small places can pass 100% because they also vaccinate people from outside, such as workers.
-- Countries don't report every day, so the running maximum carries the last figure forward.

DROP TABLE IF EXISTS #percentpopulationvaccinated;

CREATE TABLE #percentpopulationvaccinated (
    continent         nvarchar(255),
    location          nvarchar(255),
    date              date,
    population        bigint,
    peoplevaccinated  bigint
);

INSERT INTO #percentpopulationvaccinated (continent, location, date, population, peoplevaccinated)
SELECT dea.continent, dea.location, dea.date, dea.population,
       MAX(CAST(vac.people_vaccinated AS bigint))
           OVER (PARTITION BY dea.location ORDER BY dea.date)
FROM dbo.CovidDeaths AS dea
JOIN dbo.CovidVaccinations AS vac
  ON dea.location = vac.location
 AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT location, population,
       MAX(peoplevaccinated) AS peoplevaccinated,
       MAX(CAST(peoplevaccinated AS float) / NULLIF(CAST(population AS float), 0)) * 100 AS percentpopulationvaccinated
FROM #percentpopulationvaccinated
GROUP BY location, population
HAVING MAX(peoplevaccinated) IS NOT NULL
ORDER BY percentpopulationvaccinated DESC;
GO


-- 12. View to store the vaccination data for charts

DROP VIEW IF EXISTS dbo.percentpopulationvaccinated;
GO

CREATE VIEW dbo.percentpopulationvaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population,
       SUM(CAST(vac.new_vaccinations AS bigint))
           OVER (PARTITION BY dea.location ORDER BY dea.date) AS rollingdosesgiven,
       MAX(CAST(vac.people_vaccinated AS bigint))
           OVER (PARTITION BY dea.location ORDER BY dea.date) AS peoplevaccinated,
       MAX(CAST(vac.people_vaccinated AS float))
           OVER (PARTITION BY dea.location ORDER BY dea.date)
           / NULLIF(CAST(dea.population AS float), 0) * 100 AS percentpopulationvaccinated
FROM dbo.CovidDeaths AS dea
JOIN dbo.CovidVaccinations AS vac
  ON dea.location = vac.location
 AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO

SELECT continent, location, date, population, rollingdosesgiven, peoplevaccinated, percentpopulationvaccinated
FROM dbo.percentpopulationvaccinated
ORDER BY location, date;
