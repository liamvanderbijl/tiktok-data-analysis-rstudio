library(tidyverse)
library(janitor)
library(skimr)
library(fastDummies)

#----------------------------------------------------------------------------
# This script is used to create the joined data set
#----------------------------------------------------------------------------

tiktok_time_data = read.csv("Overview.csv")
clean_data = read.csv("tiktok_clean_dataset.csv")

clean_data = clean_data %>%
  mutate(month_day = format(ymd(date_posted), "%B %d %Y"))

joined_data = left_join(tiktok_time_data, clean_data, by = c("Date" = "month_day"))
