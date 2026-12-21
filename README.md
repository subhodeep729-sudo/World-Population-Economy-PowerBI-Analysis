# World Population, Economy & Linguistic Data Analysis (Excel, SQL & Interactive Power BI Dashboard)

## Project Objective
To perform an end-to-end analysis of global demographics, economic performance (GNP per capita), urbanization patterns, and linguistic diversity across **239 countries and territories** and **4,079 cities**. The objective is to identify regional population concentrations, evaluate urbanization trends, and shortlist high-potential English-speaking target markets for global business expansion.

## Dataset Used
* [Dataset (WORLD ANALYTICS.xlsx)](WORLD%20ANALYTICS.xlsx)

## Questions (KPIs)
* What is the total global population, country count, average life expectancy, average GNP per capita, urban population share, and total estimated language speakers?
* How is the world population distributed across continents and regions, and which countries lead in economic output per capita?
* Which are the top 10 most populous cities globally, and in which countries does the largest commercial city outnumber the administrative capital?
* What are the top 10 most spoken languages worldwide by estimated speakers, and what is the split between official (`T`) and unofficial (`F`) language speakers?
* Which English-speaking countries (`≥ 10%` speakers) offer the strongest combination of high GNP per capita and high life expectancy for market expansion?

## Dashboard Interface & SQL Script
* [Interactive Power BI File (.pbix)](World%20Analysis.pbix)
* [MySQL Database & Analytical Queries (.sql)](World_Analysis.sql)

## Process
Firstly, cleaned and standardized all three tables (`country`, `city`, and `countrylanguage`) inside **Microsoft Excel** (`WORLD ANALYTICS.xlsx`), preserving Namibia's `'NA'` ISO-2 country code, handling missing values, documenting the schema in the Data Dictionary, and calculating derived metrics (`GNPPerCapita`, `PopulationDensity`, and `GNPGrowthPct`). Next, designed a relational database in **MySQL** with primary and foreign key constraints, executed 10 analytical SQL queries (using joins, subqueries, and `RANK()` window functions), and created the consolidated `vw_country_summary` view. Finally, built a star-schema data model in **Power BI** with custom DAX measures, synced Continent, Country, and Language slicers, and designed a **5-page interactive dashboard** including a single-country **Country Details** profile page powered by a single-select dropdown slicer.

## Dashboard Images

### 1. Global Overview
![Global Overview](Global_Overview.png)

### 2. Cities Analysis
![Cities Analysis](Cities.png)

### 3. Languages Distribution
![Languages Distribution](Languages.png)

### 4. Expansion Shortlist
![Expansion Shortlist](Expansion_Shortlist.png)

### 5. Country Details
![Country Details](Country_Details.png)


## Project Insight
The global population totals **6.08 billion** across **239** countries and territories, with **Asia** accounting for **61.0% (3.71 billion)** of the world's inhabitants, followed by **Africa (0.78 billion)** and **Europe (0.73 billion)**[cite: 18]. Worldwide average life expectancy stands at **66.95 years**, while global GNP per capita averages **$4.83K** and urban dwellers represent **23.52%** of the total population[cite: 18]. Among major urban centers, **Mumbai (10.5M)** ranks as the world's most populous city, closely followed by **Seoul (10.0M)** and **São Paulo (10.0M)**, with several major economies having commercial hubs larger than their administrative capitals[cite: 18]. Linguistically, out of **5.81 billion** estimated speakers, **Chinese (1.19 billion)**, **Hindi (0.41 billion)**, **Spanish (0.36 billion)**, and **English (0.35 billion)** lead global communication, and **69.67% (4.05 billion)** of total speakers converse in an official national language[cite: 18].

## Final Conclusion
To maximize international market expansion success, businesses should prioritize **United States, United Kingdom, Canada, Australia, and Ireland**, as these markets combine high purchasing power (`GNP per Capita`), high life expectancy, and strong English language adoption (`≥ 10%`)[cite: 18]. Additionally, regional distribution and marketing hubs in large economies should be anchored in top commercial megacities rather than administrative capitals alone, while product localization should incorporate **Chinese, Hindi, and Spanish** to capture high-growth multilingual audiences[cite: 18].
