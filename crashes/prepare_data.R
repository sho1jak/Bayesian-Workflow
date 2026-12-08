# Aggregate the raw NYC crash file to one row per day.
# Only CRASH DATE is read; every other column is skipped.
library(tidyverse)
library(lubridate)

raw_file <- "data-raw/Motor_Vehicle_Collisions_-_Crashes.csv"  # not committed to git

crashes_raw <- read_csv(raw_file,
                        col_select = `CRASH DATE`,
                        col_types = cols(`CRASH DATE` = col_character()))

daily <- crashes_raw |>
  mutate(date = mdy(`CRASH DATE`)) |>
  count(date, name = "crashes") |>
  complete(date = seq(min(date), max(date), by = "day"),
           fill = list(crashes = 0)) |>
  mutate(id = row_number(),
         year = year(date),
         month = month(date),
         day = mday(date),
         day_of_week = wday(date, week_start = 1),  # Monday = 1 ... Sunday = 7
         doy = yday(date),
         # leap-day-aware: 29 Feb is always 60, 1 Mar is always 61
         day_of_year2 = if_else(leap_year(date) | doy < 60, doy, doy + 1L)) |>
  select(id, date, year, month, day, day_of_week, day_of_year2, crashes)

write_csv(daily, "data/crashes_nyc_daily.csv")
glimpse(daily)
