-- PHASE 2: WORLD DATABASE ANALYSIS
-- MySQL 8.0+
-- Import the three Phase 1 CSVs into the matching tables after running the DDL.
-- In MySQL Workbench Table Data Import Wizard, map columns by name and enable
-- empty fields -> NULL. Do NOT interpret the Code2 value 'NA' as NULL.
CREATE DATABASE IF NOT EXISTS world_analysis;
USE world_analysis;

-- TABLES
-- 1. Country Table
CREATE TABLE country (
    Code CHAR(3) NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Continent VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    SurfaceArea DECIMAL(12,2) NULL,
    IndepYear SMALLINT NULL,
    Population BIGINT NULL,
    LifeExpectancy DECIMAL(4,1) NULL,
    GNP DECIMAL(12,2) NULL,
    GNPOld DECIMAL(12,2) NULL,
    LocalName VARCHAR(100) NULL,
    GovernmentForm VARCHAR(100) NULL,
    HeadOfState VARCHAR(100) NULL,
    Capital INT NULL,
    Code2 CHAR(2) NULL,
    GNPPerCapita DECIMAL(12,2) NULL,
    PopulationDensity DECIMAL(12,2) NULL,
    GNPGrowthPct DECIMAL(10,6) NULL,
    Status VARCHAR(20) NULL,
    CapitalCityName VARCHAR(100) NULL,
    FlagColumn VARCHAR(100) NULL,
    PRIMARY KEY (Code)
);

-- 2. City Table
CREATE TABLE city (
    ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    CountryCode CHAR(3) NOT NULL,
    District VARCHAR(100) NULL,
    Population BIGINT NOT NULL,
    PRIMARY KEY (ID),
    CONSTRAINT fk_city_country
        FOREIGN KEY (CountryCode) REFERENCES country(Code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 3. CountryLanguage Table 
CREATE TABLE countrylanguage (
    CountryCode CHAR(3) NOT NULL,
    Language VARCHAR(50) NOT NULL,
    IsOfficial ENUM('T', 'F') NOT NULL,
    Percentage DECIMAL(5,2) NULL,
    PRIMARY KEY (CountryCode, Language),
    CONSTRAINT fk_lang_country
        FOREIGN KEY (CountryCode) REFERENCES country(Code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/SELF PROJECT/Country.csv'
INTO TABLE country
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Code, Name, Continent, Region, @SurfaceArea, @IndepYear, @Population, @LifeExpectancy, 
 @GNP, @GNPOld, @LocalName, @GovernmentForm, @HeadOfState, @Capital, @Code2, 
 @GNPPerCapita, @PopulationDensity, @GNPGrowthPct, @Status, @CapitalCityName, @FlagColumn)
SET
    SurfaceArea       = NULLIF(@SurfaceArea, ''),
    IndepYear         = NULLIF(@IndepYear, ''),
    Population        = NULLIF(@Population, ''),
    LifeExpectancy    = NULLIF(@LifeExpectancy, ''),
    GNP               = NULLIF(@GNP, ''),
    GNPOld            = NULLIF(@GNPOld, ''),
    LocalName         = NULLIF(@LocalName, ''),
    GovernmentForm    = NULLIF(@GovernmentForm, ''),
    HeadOfState       = NULLIF(@HeadOfState, ''),
    Capital           = NULLIF(@Capital, ''),
    Code2             = NULLIF(@Code2, ''),
    GNPPerCapita      = NULLIF(@GNPPerCapita, ''),
    PopulationDensity = NULLIF(@PopulationDensity, ''),
    GNPGrowthPct      = NULLIF(@GNPGrowthPct, ''),
    Status            = NULLIF(@Status, ''),
    CapitalCityName   = NULLIF(@CapitalCityName, ''),
    FlagColumn        = NULLIF(@FlagColumn, '');

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/SELF PROJECT/City.csv'
INTO TABLE city
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(ID, Name, CountryCode, @District, Population)
SET District = NULLIF(NULLIF(@District, ''), '–');

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/SELF PROJECT/CountryLanguage.csv'
INTO TABLE countrylanguage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(CountryCode, Language, IsOfficial, @Percentage)
SET Percentage = NULLIF(@Percentage, '');

-- IMPORT NOTES:
-- Import Country_Clean.csv into country, City_Clean.csv into city, and
-- CountryLanguage_Clean.csv into countrylanguage using MySQL Workbench's
-- Table Data Import Wizard. The CSVs are UTF-8. Keep the column order shown
-- in the CSVs. Configure empty fields as NULL. Import country first, then
-- city and countrylanguage (foreign-key dependencies).
-- If using LOAD DATA, use NULLIF(@variable,'') for nullable numeric/text
-- columns in a SET clause so empty CSV fields become SQL NULL.


SELECT Code, Name, GNPPerCapita, PopulationDensity, GNPGrowthPct 
FROM country 
LIMIT 15;
SELECT * FROM country;
select * from City;
select * from CountryLanguage;
SET SQL_SAFE_UPDATES = 0;
UPDATE country
SET 
    GNPPerCapita      = ROUND((GNP * 1000000) / NULLIF(Population, " ' "), 2),
    PopulationDensity = ROUND(Population / NULLIF(SurfaceArea, " ' "), 2),
    GNPGrowthPct      = ROUND(((GNP - GNPOld) / NULLIF(GNPOld, " ' ")) * 100, 2);

SET SQL_SAFE_UPDATES = 1;
select * from country limit 20;

-- Write these queries:
-- 1.  For each continent: number of countries, total population, and average life expectancy (NULLs excluded).
SELECT Continent,
       COUNT(*) AS country_count,
       SUM(Population) AS total_population,
       AVG(LifeExpectancy) AS avg_life_expectancy
FROM country
GROUP BY Continent
ORDER BY Continent;
-- 2. The 10 most populous cities, with country name and continent.
SELECT ci.Name AS city,
       co.Name AS country,
       co.Continent,
       ci.Population
FROM city ci
JOIN country co ON co.Code = ci.CountryCode
ORDER BY ci.Population DESC
LIMIT 10;
-- 3. Each country's capital and what percentage of the country's population lives in it.
SELECT co.Name AS country,
       cap.Name AS capital_city,
       cap.Population AS capital_population,
       co.Population AS country_population,
       ROUND(100.0 * cap.Population / NULLIF(co.Population, 0), 2)
         AS capital_population_pct
FROM country co
LEFT JOIN city cap
  ON cap.ID = co.Capital AND cap.CountryCode = co.Code
ORDER BY co.Name;
-- 4. Countries where the capital is not the largest city. Use a subquery or a window function.
SELECT 
    co.Code,
    co.Name AS CountryName,
    cap.Name AS CapitalCity,
    cap.Population AS CapitalPop,
    big.Name AS LargestCity,
    big.Population AS LargestCityPop
FROM country co
JOIN city cap ON co.Capital = cap.ID
JOIN city big ON co.Code = big.CountryCode
WHERE big.Population = (
    SELECT MAX(Population) 
    FROM city 
    WHERE CountryCode = co.Code
)
AND cap.ID <> big.ID
ORDER BY (big.Population - cap.Population) DESC;
-- 5. Countries with 3 or more official languages.
SELECT co.Name AS country,
       COUNT(*) AS official_language_count,
       GROUP_CONCAT(cl.Language ORDER BY cl.Language SEPARATOR ', ')
         AS official_languages
FROM country co
JOIN countrylanguage cl ON cl.CountryCode = co.Code
WHERE cl.IsOfficial = 'T'
GROUP BY co.Code, co.Name
HAVING COUNT(*) >= 3
ORDER BY official_language_count DESC, co.Name;
-- 6. The top 10 languages worldwide by estimated speakers. Estimate speakers for each row as Population × Percentage / 100, then add them up per language.
-- This is an estimate: each country's population multiplied by the
-- percentage reported for that language. Estimates are summed by language.
SELECT cl.Language,
       ROUND(SUM(co.Population * cl.Percentage / 100)) AS estimated_speakers
FROM countrylanguage cl
JOIN country co ON co.Code = cl.CountryCode
WHERE co.Population IS NOT NULL AND cl.Percentage IS NOT NULL
GROUP BY cl.Language
ORDER BY estimated_speakers DESC
LIMIT 10;
-- 7. Countries where English is official or spoken by at least 10% of the population.
SELECT DISTINCT co.Name AS country,
       cl.IsOfficial,
       cl.Percentage
FROM country co
JOIN countrylanguage cl ON cl.CountryCode = co.Code
WHERE cl.Language = 'English'
  AND (cl.IsOfficial = 'T' OR cl.Percentage >= 10)
ORDER BY co.Name;
-- 8. Countries ranked by GNP per capita within each continent, using RANK() OVER (PARTITION BY …).
SELECT Name AS country,
       Continent,
       GNP,
       Population,
       ROUND(GNP * 1000000 / NULLIF(Population, 0), 2)
         AS gnp_per_capita,
       RANK() OVER (
         PARTITION BY Continent
         ORDER BY GNP * 1000000 / NULLIF(Population, 0) DESC
       ) AS continent_gnp_per_capita_rank
FROM country
WHERE GNP IS NOT NULL AND Population > 0
ORDER BY Continent, continent_gnp_per_capita_rank, Name;
-- 9. Urbanisation: the share of each country's population living in the listed cities. Show the top 10, limited to countries with over 1 million people.
SELECT co.Name AS country,
       co.Continent,
       co.Population AS country_population,
       SUM(ci.Population) AS listed_city_population,
       ROUND(100.0 * SUM(ci.Population) / NULLIF(co.Population, 0), 2)
         AS listed_city_population_pct
FROM country co
JOIN city ci ON ci.CountryCode = co.Code
WHERE co.Population > 1000000
GROUP BY co.Code, co.Name, co.Continent, co.Population
ORDER BY listed_city_population_pct DESC
LIMIT 10;
-- 10. Data-quality checks: countries with no cities, countries with no language rows, and countries whose language percentages add up to more than 100.
-- A. countries with no cities
SELECT co.Code, co.Name
FROM country co
LEFT JOIN city ci ON ci.CountryCode = co.Code
WHERE ci.ID IS NULL
ORDER BY co.Name;
-- B. countries with no language rows
SELECT co.Code, co.Name
FROM country co
LEFT JOIN countrylanguage cl ON cl.CountryCode = co.Code
WHERE cl.CountryCode IS NULL
ORDER BY co.Name;
-- C. countries whose language percentages total > 100
SELECT co.Code, co.Name,
       ROUND(SUM(cl.Percentage), 2) AS total_language_percentage
FROM country co
JOIN countrylanguage cl ON cl.CountryCode = co.Code
GROUP BY co.Code, co.Name
HAVING SUM(cl.Percentage) > 100
ORDER BY total_language_percentage DESC;
-- POWER BI SUMMARY VIEW: one row per country
-- GNP is stored in millions of USD in the source World database.
-- Per-capita GNP converts it to USD before dividing by population.
CREATE OR REPLACE VIEW vw_country_summary AS
SELECT
    co.Code,
    co.Code2,
    co.Name AS Country,
    co.Continent,
    co.Region,
    co.SurfaceArea,
    co.IndepYear,
    co.Population,
    co.LifeExpectancy,
    co.GNP,
    co.GNPOld,
    ROUND(co.GNP * 1000000 / NULLIF(co.Population, 0), 2)
      AS GNP_per_capita_USD,
    ROUND(co.Population / NULLIF(co.SurfaceArea, 0), 2)
      AS Population_Density_per_km2,
    ROUND(100.0 * (co.GNP - co.GNPOld) / NULLIF(co.GNPOld, 0), 2)
      AS GNP_Growth_pct,
    CASE
      WHEN co.IndepYear IS NULL THEN 'Territory'
      ELSE 'Independent'
    END AS Status,
    cap.Name AS CapitalCity,
    cap.Population AS CapitalPopulation,
    ROUND(100.0 * cap.Population / NULLIF(co.Population, 0), 2)
      AS CapitalPopulationPct,
    COALESCE(city_stats.ListedCityCount, 0) AS ListedCityCount,
    COALESCE(city_stats.ListedCityPopulation, 0) AS ListedCityPopulation,
    ROUND(
      100.0 * COALESCE(city_stats.ListedCityPopulation, 0) /
      NULLIF(co.Population, 0), 2
    ) AS ListedCityPopulationPct,
    COALESCE(lang_stats.OfficialLanguageCount, 0) AS OfficialLanguageCount,
    COALESCE(lang_stats.LanguageCount, 0) AS LanguageCount
FROM country co
LEFT JOIN city cap
  ON cap.ID = co.Capital AND cap.CountryCode = co.Code
LEFT JOIN (
    SELECT CountryCode,
           COUNT(*) AS ListedCityCount,
           SUM(Population) AS ListedCityPopulation
    FROM city
    GROUP BY CountryCode
) city_stats ON city_stats.CountryCode = co.Code
LEFT JOIN (
    SELECT CountryCode,
           COUNT(DISTINCT CASE WHEN IsOfficial = 'T' THEN Language END)
             AS OfficialLanguageCount,
           COUNT(DISTINCT Language) AS LanguageCount
    FROM countrylanguage
    GROUP BY CountryCode
) lang_stats ON lang_stats.CountryCode = co.Code;
-- Verify the view has exactly one row per country:
SELECT COUNT(*) AS view_rows,
       COUNT(DISTINCT Code) AS distinct_countries
FROM vw_country_summary;

-- Power BI can connect to world_analysis and use:
-- SELECT * FROM vw_country_summary;
