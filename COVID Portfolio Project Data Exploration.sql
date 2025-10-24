/* 

COVID-19 Data Exploration 

Skills used: Joins, CTE's, Temp Tables, Windows Functions, Aggregate Functions, Creating Views, Converting Data Types
*/

-- Preview of data
Select * 
From CovidVaccinations

Select *
From CovidDeaths

Select *
From CovidDeaths
Where continent is not NULL
order by 3, 4

-- Selecting data that we will be starting with 
Select Location, date, total_cases, new_cases, total_deaths, population
From CovidDeaths
Where continent is not NULL
Order by 1,2 


-- Total Cases vs Total Deaths
-- Shows the likelihood of passing away if you contract COVID in your country 
Select location, date, total_cases, new_cases, total_deaths, population
From CovidDeaths
Where location = 'Canada' and continent is not NULL 
Order by 1,2 


-- Total Cases vs Population
-- Shows what percentage of population is infected with Covid
Select location, date, population, total_cases, (total_cases / population) * 100 as PercentPopulationInfected
From CovidDeaths
--Where location = 'Canada'
Order by 1,2 


-- Countries with Highest Infection Rate compared to Population
Select location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population)) * 100 as PercentPopulationInfected
From CovidDeaths
--Where location = 'Canada'
Group by location, Population
order by PercentPopulationInfected desc


--Continents with Highest Death Count per Population
Select continent, MAX(cast(total_deaths as int)) as TotalDeathCount
From CovidDeaths
Where continent is not NULL 
Group by continent 
Order by TotalDeathCount DESC


--Global Numbers
Select SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int)) / SUM(New_cases) * 100 as DeathPercentage
From CovidDeaths
Where continent is not NULL
Group by date
Order by 1,2 


-- Total Population vs Vaccinations
-- Shows Percentage of Population

Select dea.continent, dea.location, Dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingCountOfPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations Vac
	ON Dea.location = Vac.location
	and Dea.date = Vac.date
Where dea.continent is not NULL
order by 2,3 


-- Using CTE to perform Calculation on Partition By in previous query 
With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingCountOfPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingCountOfPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not NULL
--order by 2,3
)
Select *, (RollingCountOfPeopleVaccinated/Population)*100 as PercentPopulationVaccinated 
From PopvsVac



-- Using Temp Table to perform Calculation on Parition By in Previous Query 
DROP TABLE If exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255), 
Location nvarchar(255),
Date datetime, 
Population numeric, 
New_vaccinations numeric, 
RollingCountOfPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingCountOfPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
--Where dea.continent is not NULL
--order by 2,3

Select *, (RollingCountOfPeopleVaccinated/Population)*100 as PercentPopulationVaccinated 
From #PercentPopulationVaccinated 



-- Creating View to store data for later visualizations

Create View PercentPopulationVaccinated as 
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingCountOfPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not NULL

Select *
From PercentPopulationVaccinated


-- Second View 
Create View TotalDeathCount as
Select continent, MAX(cast(total_deaths as int)) as TotalDeathCount
From CovidDeaths
Where continent is not NULL 
Group by continent 
