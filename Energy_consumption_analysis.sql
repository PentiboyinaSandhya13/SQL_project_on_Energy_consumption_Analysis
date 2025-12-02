CREATE DATABASE ENERGYDB2;
USE ENERGYDB2;
-- 1. country table
CREATE TABLE country (
    CID VARCHAR(10) PRIMARY KEY,
    Country VARCHAR(100) UNIQUE
);

SELECT * FROM COUNTRY;

-- 2. emission_3 table
CREATE TABLE emission_3 (
    country VARCHAR(100),
    energy_type VARCHAR(50),
    year INT,
    emission INT,
    per_capita_emission DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM EMISSION_3;


-- 3. population table
CREATE TABLE population (
    countries VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (countries) REFERENCES country(Country)
);

SELECT * FROM POPULATION;

-- 4. production table
CREATE TABLE production (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    production INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);


SELECT * FROM PRODUCTION;

-- 5. gdp_3 table
CREATE TABLE gdp_3 (
    Country VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES country(Country)
);

SELECT * FROM GDP_3;

-- 6. consumption table
CREATE TABLE consumption (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    consumption INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM CONSUMPTION;

--  General & Comparative Analysis
-- q1 What is the total emission per country for the most recent year available?
select country,sum(emission) as total_emission ,year from emission_3 where year=(select max(year) from emission_3)
group by country,year order by total_emission desc;
-- q2 What are the top 5 countries by GDP in the most recent year?
select country,value as gdp_value, year from gdp_3 where year=(select max(year) from gdp_3) order by value desc limit 5;
-- q3 Compare energy production and consumption by country and year. 
select  
p.country,
p.year,
p.energy as engery_production,
p.production as total_production,
c.energy as consumption_energy_type,
c.consumption as total_consumption 
from production p left join consumption c on p.country=c.country and p.year=c.year order by p.country ,p.year;
-- q4 Which energy types contribute most to emissions across all countries?
select energy_type,sum(emission) as total_emission from emission_3  group by energy_type order by total_emission desc;
--  Trend Analysis Over Time
-- q5 How have global emissions changed year over year?
select year,sum(emission) as global_emission  from emission_3  group by year order by year ;
-- q6 What is the trend in GDP for each country over the given years?
select country,value as gdp_value ,year from gdp_3 order by country ,year;
-- q7 How has population growth affected total emissions in each country?
select
p.countries as country,
p.year,
p.value as population,
e_total.total_emission from population p  
join (select  country,year, sum(emission) as total_emission from emission_3 group by country,year)e_total
on p.countries = e_total.country 
and p.year = e_total.year
order by country, year;

-- q8 Has energy consumption increased or decreased over the years for major economies?

select country ,year,sum(consumption) as total_consumption  from consumption group by country, year order by country ,year;
-- q9 What is the average yearly change in emissions per capita for each country?
select
    country,
    avg(per_capita_emission) as avg_yearly_change_in_per_capita_emission
from emission_3
group by country
order by avg_yearly_change_in_per_capita_emission desc;
-- q10 Ratio & Per Capita Analysis
-- What is the emission-to-GDP ratio for each country by year?
select
    e.country,
    e.year,
    e.emission as total_emission,
    g.value as gdp_value,
    round(e.emission / g.value, 6) as emission_to_gdp_ratio
from emission_3 e
join gdp_3 g
    on e.country = g.country
   and e.year = g.year
order by e.country, e.year;
-- q11 What is the energy consumption per capita for each country over the last decade?
select
    c.country,
    c.year,
    c.consumption,
    p.value as population,
    round(c.consumption / p.value, 6) as consumption_per_capita
from consumption c
join population p
    on c.country = p.countries
   and c.year = p.year
where c.year >= (
    select max(year) - 9 from consumption
)
order by c.country, c.year;
-- 12 How does energy production per capita vary across countries?
select
    p.country,
    p.year,
    p.production,
    pop.value as population,
    round(p.production / pop.value, 6) as production_per_capita
from production p
join population pop
    on p.country = pop.countries
   and p.year = pop.year
order by p.country, p.year;
-- 13 Which countries have the highest energy consumption relative to GDP?
select
    cons.country,
    cons.year,
    sum(cons.consumption) as total_consumption,
    g.value as gdp_ppp,
    (sum(cons.consumption) / g.value) as consumption_to_gdp_ratio
from consumption cons
join gdp_3 g
    on cons.country = g.country
    and cons.year = g.year
group by cons.country, cons.year, g.value
order by consumption_to_gdp_ratio desc;

-- 14 What is the correlation between GDP growth and energy production growth?
select
    p.country,
    p.year,
    sum(p.production) as total_production,
    g.value as gdp_ppp
from production p
join gdp_3 g
    on p.country = g.country
    and p.year = g.year
group by p.country, p.year, g.value
order by p.country, p.year;

-- Global Comparisons
-- 15 What are the top 10 countries by population and how do their emissions compare?
select
    p.countries as country,
    p.year,
    p.value as population,
    sum(e.emission) as total_emissions
from population p
join emission_3 e
    on p.countries = e.country
    and p.year = e.year
group by p.countries, p.year, p.value
order by p.value desc
limit 10;

-- 16 Which countries have improved (reduced) their per capita emissions the most over the last decade?

select
    country,
    avg(per_capita_emission) as avg_recent_emission
from emission_3
where year >= (
    select max(year) - 9 from emission_3
)
group by country
order by avg_recent_emission asc;

-- 17 What is the global share (%) of emissions by country?
select
    e.country,
    sum(e.emission) as total_emission,
    (sum(e.emission) * 100.0 /
        (select sum(emission) from emission_3)
    ) as emission_percentage
from emission_3 e
group by e.country
order by emission_percentage desc;

-- 18 What is the global average GDP, emission, and population by year?
select
    e.year,
    avg(g.Value) as avg_gdp,
    avg(e.emission) as avg_emission,
    avg(p.Value) as avg_population
from emission_3 e
join gdp_3 g
    on e.country = g.Country
    and e.year = g.year
join  population p
    on e.country = p.countries
    and e.year = p.year
group by e.year
order by e.year;




