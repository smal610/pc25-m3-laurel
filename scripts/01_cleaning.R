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