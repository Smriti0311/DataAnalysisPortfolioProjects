

-- multiply by 1.0 to get acccurate integer division instead of 0
-- likelihood of dying if you contract covid in your country 
select location, total_cases, total_deaths, (total_deaths * 1.0/total_cases) * 100 as death_percentage
from [dbo].[CovidDeaths]
where location like '%states%' and continent is not null
order by 1, 2;

-- total cases v/s population, i.e what percentage of the population got COVID
select location, date, population, total_cases, (total_cases * 1.0/population) * 100 as covid_population_percentage
from [dbo].[CovidDeaths]
-- where location like '%states%'
order by 1, 2;

-- looking at countries with highest infection rate compared to the population
-- so new_cases/population for each country?
select location, population, MAX(total_cases) as HighestInfectionCount, 
MAX((total_cases * 1.0/population)) * 100 as percentPopulationInfected
from [dbo].[CovidDeaths]
-- where location like '%states%'
group by location, population
order by percentPopulationInfected desc;


-- looking at countries with highest death rate compared to the population
-- so total_deaths/population for each country?
select location, MAX(total_deaths) as TotalDeathCount
from [dbo].[CovidDeaths]
where continent is not NULL
group by location
order by TotalDeathCount desc

-- getting a continent wise breakdown, showing the continent with the highest death count
-- not very accurate, North America only includes US and not Canada
select continent, MAX(total_deaths) as TotalDeathCount
from [dbo].[CovidDeaths]
where continent is not NULL
group by continent
order by TotalDeathCount desc


select location, MAX(total_deaths) as TotalDeathCount
from [dbo].[CovidDeaths]
where continent is NULL
group by location
order by TotalDeathCount desc

-- GLOBAL NUMBERS
-- if looking at global numbers, don't include location or continent

select date, sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, 
((sum(new_deaths)*1.0)/sum(new_cases)) * 100 as deathPercentage --total_cases, total_deaths, (total_deaths * 1.0/total_cases) * 100 as death_percentage
from [dbo].[CovidDeaths]
-- where location like '%states%' 
where continent is not null
group by date
order by 1, 2;

-- if you remove the date
select sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, 
((sum(new_deaths)*1.0)/sum(new_cases)) * 100 as deathPercentage --total_cases, total_deaths, (total_deaths * 1.0/total_cases) * 100 as death_percentage
from [dbo].[CovidDeaths]
-- where location like '%states%' 
where continent is not null
order by 1, 2;


-- joining the two tables on location and date, continent is not as specific as location
select * 
from [dbo].[CovidDeaths] dea join [dbo].[CovidVaccinations] vac
on dea.location = vac.[location] and dea.date = vac.[date]

-- Looking at total population vs vaccinations
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
from [dbo].[CovidDeaths] dea 
join [dbo].[CovidVaccinations] vac
on dea.location = vac.[location] 
and dea.date = vac.[date]
where dea.continent is not null
order by 2, 3

-- Looking at total population vs vaccinations, partition over location to 
-- get rolling sum of new vaccinations for each location per day
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as INT))  
over (PARTITION BY dea.LOCATION order by dea.location, dea.date)
as rollingSumPeopleVaccinated -- OR sum(convert(int, vac.new_vaccinations))
from [dbo].[CovidDeaths] dea 
join [dbo].[CovidVaccinations] vac
on dea.location = vac.[location] 
and dea.date = vac.[date]
where dea.continent is not null
order by 2, 3

-- To get the total population vs vaccinations, 
-- you have to divide rollingSumPeopleVaccinated by population
-- i.e rollingSumPeopleVaccinated/population
-- but cannot use newly created column to analyse further data
-- so, you can do either of the two things
-- create a temp table or create a CTE

-- USE CTE

with PopVsVac (Continent, Location, Date, Population, New_Vaccinations, RollingSumPeopleVaccinated)
as
(
    select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(cast(vac.new_vaccinations as INT))  
    over (PARTITION BY dea.LOCATION order by dea.location, dea.date)
    as rollingSumPeopleVaccinated -- OR sum(convert(int, vac.new_vaccinations))
    from [dbo].[CovidDeaths] dea 
    join [dbo].[CovidVaccinations] vac
    on dea.location = vac.[location] 
    and dea.date = vac.[date]
    where dea.continent is not null 
    -- order by 2, 3
)
select *, ((rollingSumPeopleVaccinated * 1.0)/population) * 100 as percentOfVaccinatedPopulation
from PopVsVac


-- TEMP Table

drop table if exists #tempPercentPopulationVax -- good to add this statement with temp tables in case you make any edits
create table #tempPercentPopulationVax
(
    Continent nvarchar(255),
    Location nvarchar(255),
    Date varchar(50),
    Population numeric,
    New_vaccinations numeric, 
    RollingSumPeopleVaccinated numeric
)

insert into #tempPercentPopulationVax
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(cast(vac.new_vaccinations as INT))  
    over (PARTITION BY dea.LOCATION order by dea.location, dea.date)
    as rollingSumPeopleVaccinated -- OR sum(convert(int, vac.new_vaccinations))
    from [dbo].[CovidDeaths] dea 
    join [dbo].[CovidVaccinations] vac
    on dea.location = vac.[location] 
    and dea.date = vac.[date]
    -- where dea.continent is not null 
    -- order by 2, 3

select *, ((rollingSumPeopleVaccinated * 1.0)/population) * 100 as percentOfVaccinatedPopulation
from #tempPercentPopulationVax

-- Creating VIEW to store data for later visualisations

USE master -- to solve error create view must be the only statement in the batch, use these two statements
GO

create view PercentPopulationVax as 
    select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(cast(vac.new_vaccinations as INT))  
    over (PARTITION BY dea.LOCATION order by dea.location, dea.date)
    as rollingSumPeopleVaccinated -- OR sum(convert(int, vac.new_vaccinations))
    from [dbo].[CovidDeaths] dea 
    join [dbo].[CovidVaccinations] vac
    on dea.location = vac.[location] 
    and dea.date = vac.[date]
    where dea.continent is not null ;
    -- order by 2, 3;


-- USE master -- to solve error create view must be the only statement in the batch, use these two statements
-- GO
-- commented to remove error notation in create view statement
-- select * from PercentPopulationVax;


-- EXEC sp_help 'CovidDeaths';


-- select top 2 * from covidDeaths;
-- GO

-- to describe table schema - column, its type
-- EXEC sp_help 'CovidDeaths';

-- SELECT count(*)
-- FROM CovidDeaths;
-- GO

-- select * FROM CovidDeaths
-- order by 3, 4
-- USE master

-- select top 2 * FROM CovidVaccinations
-- order by 3, 4  ;

-- SELECT TABLE_SCHEMA, TABLE_NAME 
-- FROM INFORMATION_SCHEMA.TABLES 
-- WHERE TABLE_TYPE = 'BASE TABLE';

-- SELECT name 
-- FROM sys.tables 
-- WHERE name LIKE '%Covid%';


