# Child Survival, Health Systems and Dengue

**PC25 Milestone 3: Industry Analytics & Predictive Dashboard**

- **Student:** Sarina Mae A. Laurel (solo project)
- **Sector:** Health
- **Decision-maker:** a child health planner at a national health agency (for example, the Department of Health)

## What this project does

The project studies which health-system and living-condition factors are linked to child survival across countries (UN SDG 3.2: at most 25 under-five deaths per 1,000 live births), whether those patterns held after 2020, and what the Philippines' monthly dengue burden may look like over the following 12 months. It includes data cleaning, exploratory analysis, hypothesis tests, linear and logistic regression, ANCOVA, time-series forecasting, an executive dashboard and a technical report.

## Datasets

| Role | Dataset | Source |
| --- | --- | --- |
| D1 Primary | Under-five mortality, life expectancy, DTP3 immunization coverage and doctors per 10,000, 2010 to 2019 | WHO Global Health Observatory: https://www.who.int/data/gho |
| D2 Supplementary | GDP per capita, current health expenditure (% of GDP), basic sanitation services, country income group and region | World Bank Open Data: https://data.worldbank.org |
| D3 Time series | Philippine weekly dengue cases (imputed series), aggregated to monthly, January 2017 to September 2022 | Philippine Department of Health data on Mendeley Data (CC BY 4.0): https://data.mendeley.com/datasets/rbr7mjgpy5/3 |
| D4 Validation | The same WHO and World Bank indicators for 2020 to 2023 | WHO Global Health Observatory and World Bank Open Data |

The full inventory is in `data/data_inventory.csv` and the variable definitions are in `data/data_dictionary.csv`.

## Repository structure

```
README.md
report.Rmd              technical report (source)
report.html             knitted report
dashboard.Rmd           executive dashboard (flexdashboard source)
dashboard.html          knitted dashboard
data/
  raw/                  original downloads, never edited
  processed/            cleaned data and saved results
  data_inventory.csv
  data_dictionary.csv
scripts/
  01_cleaning.R         cleaning and joining script
figures/
slides/
  final_presentation.pdf
```

## How to run

1. Open `pc25-m3-laurel.Rproj` in RStudio.
2. Install the packages once: tidyverse, janitor, knitr, rmarkdown, car, lmtest, effectsize, emmeans, caret, pROC, forecast, flexdashboard, plotly, DT, here.
3. Run `scripts/01_cleaning.R`. It reads `data/raw/` and writes the processed files to `data/processed/`.
4. Knit `report.Rmd` **twice**. The first knit saves `data/processed/key_results.rds` and `dashboard_results.rds`, and the second lets the Executive Summary read them.
5. Knit `dashboard.Rmd`.

## Notes

- All paths are relative and use the `here` package, so the project runs from any folder once the `.Rproj` is opened.
- Random seed: `set.seed(2027)`; significance level 0.05.
- An AI use statement is included in the appendix of `report.Rmd`.
- Data licences and citations are listed in `data/data_inventory.csv` and the References section of the report.
