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

get_dupes(doctors, iso3, year)


d1 <- u5mr |>
  left_join(life_exp, by = c("iso3", "year")) |>
  left_join(dtp3,     by = c("iso3", "year")) |>
  left_join(doctors,  by = c("iso3", "year")) |>
  filter(year >= 2010, year <= 2019)

nrow(d1)
colSums(is.na(d1))

