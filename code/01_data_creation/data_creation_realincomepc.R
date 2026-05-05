rm(list=ls())

library(dplyr)
library(tidyr)

data_income <- read.table("data/FRED/real_state_per_capita_income_Annual.txt", header = TRUE, sep = "\t")

# Step 1: Extract the year from the DATE column
data_income_long <- data_income %>%
  mutate(year = as.numeric(format(as.Date(DATE, format = "%Y-%m-%d"), "%Y"))) %>%
  dplyr::select(-DATE)  # Explicitly specify dplyr::select

# Step 2: Pivot the data into long format
data_income_long <- data_income_long %>%
  pivot_longer(cols = -year, 
               names_to = "state", 
               values_to = "pcpi") %>%
  mutate(state = substr(state, 1, 2))  # Keep only the state abbreviation

#Like Garand averaging through current and previous year
data_income_long <- data_income_long %>%
  group_by(state) %>%
  arrange(year) %>%
  mutate(
    pcpi = (pcpi + lag(pcpi)) / 2  # Average of current and previous year
  ) %>%
  ungroup()

data_income_long <- data_income_long %>%
  filter(!is.na(pcpi))  # Remove rows where pcpi is NA


# Step 3: Save the data
write.csv(data_income_long, "data/realincomepc", row.names = FALSE)

# #average by year and pliot time series
# data_income_long <- data_income_long %>%
#   group_by(year) %>%
#   summarise(pcpi = mean(pcpi))
# 
# # Step 4: Create a plot
# library(ggplot2)
# 
# ggplot(data_income_long, aes(x = year, y = pcpi)) +
#   geom_line() +
#   labs(title = "Real State Per Capita Income",
#        x = "Year",
#        y = "Income (USD)")

