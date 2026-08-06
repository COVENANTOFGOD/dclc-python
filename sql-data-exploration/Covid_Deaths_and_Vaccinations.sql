SELECT *
  FROM 
  dbo.[Covid-Deaths]
  where continent is not null;


SELECT *
  FROM 
  dbo.[Covid-Vaccinations]
  where continent is not null;

--Selecting Data to be Used

SELECT location
,date
,total_cases
,new_cases
,total_deaths
,population
  FROM 
  dbo.[Covid-Vaccinations]
  where continent is not null
  order by 1,2;


-- Looking at Total Cases vs Total Deaths

SELECT  TOP (100)
location
,date
,total_cases
,total_deaths
,(CAST(total_cases AS decimal(18,2))
/ NULLIF(total_deaths, 0)) * 100 AS DeathPercentage
FROM 
dbo.[Covid-Vaccinations]
where location like '%state%'
and continent is not null
order by 1,2;

-- Looking at Total Cases vs Population
-- Shows what percenage of Porpulation got Covid

SELECT 
location
,date
,population
,total_cases
,(CAST(total_cases AS decimal(18,2))
/ NULLIF(population, 0)) * 100 AS  PercentPopulationInfected
FROM 
dbo.[Covid-Vaccinations]
WHERE location = 'Nigeria'
and continent is not null
order by 1,2;


-- Countries that infection rate compared to Population

SELECT
    location,
    population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(CAST(total_cases AS decimal(18,2)))
        / NULLIF(population, 0) * 100 AS PercentPopulationInfected
FROM dbo.[Covid-Vaccinations]
WHERE location = 'Nigeria'
and continent is not null
GROUP BY
    location,
    population
ORDER BY
PercentPopulationInfected desc;

-- Let's Break things down by Contient

SELECT 
    continent,
    MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM dbo.[Covid-Vaccinations]
--WHERE location = 'Nigeria'
where continent is not null
GROUP BY
    continent
ORDER BY
TotalDeathCount desc;

-- Showing the Country with Highest Death Count Per Population

SELECT 
    location,
    population,
    MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM dbo.[Covid-Vaccinations]
--WHERE location = 'Nigeria'
where continent is not null
GROUP BY
    location, Population
ORDER BY
TotalDeathCount desc;

-- Showing the Continent With the highest Death Count

SELECT 
    continent,
    MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM dbo.[Covid-Vaccinations]
--WHERE location = 'Nigeria'
where continent is not null
GROUP BY
    continent
ORDER BY
TotalDeathCount desc;

-- Global Numbers

SELECT
SUM(new_cases) as Total_cases
,SUM(new_deaths) as Total_deaths
,(SUM(CAST(new_cases as float ))
/ SUM(NULLIF(new_deaths, 0))) * 100 AS DeathPercentage
FROM 
dbo.[Covid-Vaccinations]
--where location like '%state%'
Where continent is not null
--Group by date
order by 1,2;

-- Looking at Total Population Vs Vaccination

SELECT 
cv.continent
,cv.location
,cv.date
,cv.population
,cd.new_vaccinations
,SUM(CAST(cd.new_vaccinations AS BIGINT)) 
OVER (PARTITION BY cv.location 
ORDER by  cv.location, cv.date) as RollingPoepleVaccinated
--,(RollingPoepleVaccinated/popullation)*100
FROM
dbo.[Covid-Vaccinations] cv
JOIN
dbo.[Covid-Deaths] cd
ON cv.location = cd.location
and cv.date = cd.date
Where cv.continent is not null
order by 2,3;

-- Use Cte

WITH Pop_vs_Vacci AS
(
    SELECT
        cv.continent,
        cv.location,
        cv.date,
        cv.population,
        cd.new_vaccinations,
        SUM(CAST(cd.new_vaccinations AS BIGINT))
            OVER (
                PARTITION BY cv.location
                ORDER BY cv.location, cv.date
            ) AS RollingPeopleVaccinated
    FROM dbo.[Covid-Vaccinations] cv
    JOIN dbo.[Covid-Deaths] cd
        ON cv.location = cd.location
       AND cv.date = cd.date
    WHERE cv.continent IS NOT NULL
)
SELECT *,
       (RollingPeopleVaccinated * 100.0 / NULLIF(population, 0)) AS PercentVaccinated
FROM Pop_vs_Vacci;

--Tep Table

DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE Table #PercentPopulationVaccinated
(
Continent nvarchar(255)
,Location nvarchar(255)
,Date datetime
,Population numeric
,New_Vaccinations numeric
,RollingPeopleVaccinated numeric
)
INSERT into #PercentPopulationVaccinated
SELECT
   cv.continent,
   cv.location,
   cv.date,
   cv.population,
   cd.new_vaccinations,
   SUM(CAST(cd.new_vaccinations AS BIGINT))
       OVER (
           PARTITION BY cv.location
            ORDER BY cv.location, cv.date
         ) AS RollingPeopleVaccinated
FROM dbo.[Covid-Vaccinations] cv
    JOIN dbo.[Covid-Deaths] cd
        ON cv.location = cd.location
     AND cv.date = cd.date
WHERE cv.continent IS NOT NULL

SELECT *,
       (RollingPeopleVaccinated * 100.0 / NULLIF(population, 0)) AS PercentVaccinated
FROM #PercentPopulationVaccinated;


-- Creating View to store Data for later Visualisations

Create View PercentPopulationVaccinated as 
SELECT
   cv.continent,
   cv.location,
   cv.date,
   cv.population,
   cd.new_vaccinations,
   SUM(CAST(cd.new_vaccinations AS BIGINT))
       OVER (
           PARTITION BY cv.location
            ORDER BY cv.location, cv.date
         ) AS RollingPeopleVaccinated
FROM dbo.[Covid-Vaccinations] cv
    JOIN dbo.[Covid-Deaths] cd
        ON cv.location = cd.location
     AND cv.date = cd.date
WHERE cv.continent IS NOT NULL
;
