rm(list=ls())

library(readxl)
library(dplyr)
library(tidyr)
library(cdlTools)


data_urban <- read_excel("data/USCENSUS/pop-urban-pct-historical.xls", sheet = "States", skip = 5)

data_urban <- data_urban %>%
  rename(state_name = `Area Name`)  # Change the name of the column, ensure the name is in backticks

data_urban <- data_urban %>%
  select(-`...8`, -`...14`) %>%  # Remove columns "...8" and "...14"
  filter(!is.na(state_name) & state_name != "" & state_name != "United States")  # Remove rows with NAs in 'state_name', empty 'state_name', and 'United States'

# Create a dataframe for decades (this is an example, you might have your own)
urbanization_data <- data_urban %>%
  select(state_name, `1960`, `1970`, `1980`, `1990`, `2000`, `2010`) %>%  # Select relevant columns
  pivot_longer(cols = `1960`:`2010`, names_to = "year", values_to = "urban_prop") %>%  # Convert to long format
  mutate(year = as.integer(year))  # Convert year to integer

# Create a new dataframe with years from 1960 to 2019
years_df <- data.frame(year = 1960:2019)

# Merge the new years dataframe with the urbanization data
merged_data <- years_df %>%
  crossing(data_urban) %>%  # Create combinations of years and states
  left_join(urbanization_data, by = c("state_name", "year"))  # Merge on state_name and year

# Fill in the urbanization values for the intervening years
merged_data <- merged_data %>%
  group_by(state_name) %>%
  fill(urban_prop, .direction = "downup") %>%  # Fill values down and then up
  ungroup() %>%
  filter(!is.na(urban_prop))  # Remove rows where urban_prop is still NA

# Keep only relevant columns (FIPS, state_name, year, urban_prop)
final_data <- merged_data %>%
  select(FIPS, state_name, year, urban_prop)  # Select only the specified columns

final_data$FIPS <- as.numeric(final_data$FIPS)

# Step 2: Convert FIPS to state abbreviation
final_data$state <- fips(final_data$FIPS, to="Abbreviation")

write.csv(final_data, "data/urbanization.csv", row.names = FALSE)  # Write the final data to a CSV file
