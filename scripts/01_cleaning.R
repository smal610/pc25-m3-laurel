library(tidyverse)
library(janitor)
library(here)

who_u5mr <- read_csv(here("data", "raw", "who_u5mr.csv")) |> clean_names()
glimpse(who_u5mr)

who_life_exp <- read_csv(here("data", "raw", "who_life_exp.csv")) |> clean_names()
glimpse(who_life_exp)

who_dtp3 <- read_csv(here("data", "raw", "who_dtp3.csv")) |> clean_names()
glimpse(who_dtp3)

who_doctors <- read_csv(here("data", "raw", "who_doctors.csv")) |> clean_names()
glimpse(who_doctors)

wb_gdp <- read_csv(here("data", "raw", "wb_gdp.csv"), skip = 4) |> clean_names()
glimpse(wb_gdp)

wb_health_exp <- read_csv(here("data", "raw", "wb_health_exp.csv"), skip = 4) |> clean_names()
glimpse(wb_health_exp)

wb_sanitation <- read_csv(here("data", "raw", "wb_sanitation.csv"), skip = 4) |> clean_names()
glimpse(wb_sanitation)

wb_country_meta <- read_csv(here("data", "raw", "wb_country_meta.csv")) |> clean_names()
glimpse(wb_country_meta)

dengue <- read_csv(here("data", "raw", "dengue_imputed.csv")) |> clean_names()
glimpse(dengue)

names(who_u5mr)

u5mr <- who_u5mr |>
  filter(dim1 == "Both sexes") |>
  select(iso3 = spatial_dim_value_code, country = location,
         who_region = parent_location, year = period,
         u5mr = fact_value_numeric)

life_exp <- who_life_exp |>
  filter(indicator_code == "WHOSIS_000001", dim1 == "Both sexes") |>
  select(iso3 = spatial_dim_value_code, year = period,
         life_exp = fact_value_numeric)

dtp3 <- who_dtp3 |>
  select(iso3 = spatial_dim_value_code, year = period,
         dtp3 = fact_value_numeric)

doctors <- who_doctors |>
  select(iso3 = spatial_dim_value_code, year = period,
         doctors = fact_value_numeric)

get_dupes(u5mr, iso3, year)
get_dupes(life_exp, iso3, year)
get_dupes(dtp3, iso3, year)
get_dupes(doctors, iso3, year)


d1 <- u5mr |>
  left_join(life_exp, by = c("iso3", "year")) |>
  left_join(dtp3,     by = c("iso3", "year")) |>
  left_join(doctors,  by = c("iso3", "year")) |>
  filter(year >= 2010, year <= 2019)

nrow(d1)
colSums(is.na(d1))

gdp <- wb_gdp |>
  select(iso3 = country_code, x2010:x2024) |>
  pivot_longer(-iso3, names_to = "year", values_to = "gdp_pc") |>
  mutate(year = as.integer(str_remove(year, "x")))

health_exp <- wb_health_exp |>
  select(iso3 = country_code, x2010:x2024) |>
  pivot_longer(-iso3, names_to = "year", values_to = "health_exp") |>
  mutate(year = as.integer(str_remove(year, "x")))

sanitation <- wb_sanitation |>
  select(iso3 = country_code, x2010:x2024) |>
  pivot_longer(-iso3, names_to = "year", values_to = "sanitation") |>
  mutate(year = as.integer(str_remove(year, "x")))

meta <- wb_country_meta |>
  select(iso3 = country_code, wb_region = region, income_group)

analysis <- d1 |>
  left_join(gdp,        by = c("iso3", "year")) |>
  left_join(health_exp, by = c("iso3", "year")) |>
  left_join(sanitation, by = c("iso3", "year")) |>
  left_join(meta,       by = "iso3")

nrow(analysis)
colSums(is.na(analysis))

analysis |>
  drop_na(u5mr, life_exp, dtp3, doctors, gdp_pc, health_exp, sanitation) |>
  nrow()

analysis |> filter(is.na(income_group)) |> distinct(iso3, country)
analysis |> filter(who_region == "Global") |> distinct(iso3, country)

analysis <- analysis |>
  mutate(who_region = if_else(who_region == "Global", "Unassigned", who_region))

analysis |>
  mutate(complete = if_all(c(u5mr, life_exp, dtp3, doctors, gdp_pc,
                             health_exp, sanitation), ~ !is.na(.x))) |>
  group_by(who_region) |>
  summarise(rows = n(), complete = sum(complete),
            pct_complete = round(100 * complete / rows, 1))

analysis <- analysis |>
  mutate(
    high_mortality = factor(if_else(u5mr > 25, "Yes", "No"), levels = c("No", "Yes")),
    log_gdp = log(gdp_pc),
    who_region = factor(who_region),
    income_group = factor(income_group,
                          levels = c("Low income", "Lower middle income",
                                     "Upper middle income", "High income"))
  )

model_data <- analysis |>
  drop_na(u5mr, life_exp, dtp3, doctors, gdp_pc, health_exp, sanitation, income_group)

nrow(model_data)
table(model_data$high_mortality)

flag_outliers <- function(x) {
  q <- quantile(x, c(0.25, 0.75), na.rm = TRUE)
  iqr <- q[2] - q[1]
  x < q[1] - 1.5 * iqr | x > q[2] + 1.5 * iqr
}

model_data |>
  summarise(across(c(u5mr, life_exp, dtp3, doctors, gdp_pc, health_exp, sanitation),
                   ~ sum(flag_outliers(.x)), .names = "outliers_{.col}"))

nrow(gdp)

cleaning_log <- tibble(
  step = c("Keep 'Both sexes' rows of under-five mortality",
           "Reshape World Bank GDP file from wide to long (2010-2024)",
           "Join WHO indicators and keep 2010-2019",
           "Join World Bank indicators and income group",
           "Drop rows missing any modelling variable (complete cases)"),
  rows_before = c(nrow(who_u5mr), nrow(wb_gdp), nrow(u5mr), nrow(d1), nrow(analysis)),
  rows_after  = c(nrow(u5mr), nrow(gdp), nrow(d1), nrow(analysis), nrow(model_data)),
  reason = c("Each country-year appears for Female, Male and Both sexes; only Both sexes is needed",
             "One row per country and year is needed to join with WHO data",
             "Four WHO files merged by ISO3 code and year; period 2010-2019 is the training window",
             "Left join keeps all WHO rows; 4 territories have no income group",
             "Doctors is missing in 34% of rows, mostly outside Europe; imputing would invent data")
)
cleaning_log

validation_data <- u5mr |>
  left_join(life_exp,   by = c("iso3", "year")) |>
  left_join(dtp3,       by = c("iso3", "year")) |>
  left_join(doctors,    by = c("iso3", "year")) |>
  filter(year >= 2020, year <= 2023) |>
  left_join(gdp,        by = c("iso3", "year")) |>
  left_join(health_exp, by = c("iso3", "year")) |>
  left_join(sanitation, by = c("iso3", "year")) |>
  left_join(meta,       by = "iso3") |>
  mutate(
    high_mortality = factor(if_else(u5mr > 25, "Yes", "No"), levels = c("No", "Yes")),
    log_gdp = log(gdp_pc),
    who_region = factor(if_else(who_region == "Global", "Unassigned", who_region)),
    income_group = factor(income_group,
                          levels = c("Low income", "Lower middle income",
                                     "Upper middle income", "High income"))
  ) |>
  drop_na(u5mr, life_exp, dtp3, doctors, gdp_pc, health_exp, sanitation, income_group)

nrow(validation_data)

dengue_monthly <- dengue |>
  rename(week = x1) |>
  mutate(date = as.Date("2017-01-01") + (week - 1) * 7,
         month = floor_date(date, "month")) |>
  group_by(month) |>
  summarise(avg_weekly_cases = mean(cases), weeks = n()) |>
  ungroup()

nrow(dengue_monthly)

cleaning_log <- cleaning_log |>
  bind_rows(tibble(
    step = c("Recode Kosovo WHO region from 'Global' to 'Unassigned'",
             "Aggregate weekly dengue counts to monthly average weekly cases",
             "Build D4 validation set (2020-2023, complete cases)",
             "Flag outliers with the IQR rule and keep them"),
    rows_before = c(nrow(analysis), nrow(dengue), NA_integer_, nrow(model_data)),
    rows_after  = c(nrow(analysis), nrow(dengue_monthly), nrow(validation_data), nrow(model_data)),
    reason = c("WHO assigns Kosovo no region; 'Global' would mislead",
               "Months have 4 or 5 weeks, so averaging avoids artificial jumps; dates rebuilt from week number",
               "Same steps as D1 on the later period, to test whether models still hold after 2020",
               "Extreme values are real (very high mortality, low coverage), not errors")
  ))

saveRDS(analysis, here("data", "processed", "analysis_full.rds"))

write_csv(model_data,      here("data", "processed", "analysis_data.csv"))
write_csv(validation_data, here("data", "processed", "validation_data.csv"))
write_csv(dengue_monthly,  here("data", "processed", "dengue_monthly.csv"))
write_csv(cleaning_log,    here("data", "processed", "cleaning_log.csv"))
saveRDS(model_data,      here("data", "processed", "analysis_data.rds"))
saveRDS(validation_data, here("data", "processed", "validation_data.rds"))

