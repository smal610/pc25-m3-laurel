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
