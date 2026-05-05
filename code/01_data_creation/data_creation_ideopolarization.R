rm(list=ls())

library(haven)
library(labelled)
library(dplyr)
library(tidyr)

data <- read_dta("data/Erikson_Wright_McIver/cbs5-17-24.dta")

value_labels <- lapply(data, function(x) {
  if (is.labelled(x)) {
    val_labels(x)
  } else {
    NULL
  }
})
value_labels <- value_labels[!sapply(value_labels, is.null)]
print(value_labels)

# Step 1: Create a named vector from the value labels
state_labels <- value_labels$stateid  # This assumes your value_labels list has a 'stateid' element

# Step 2: Map the labels to create the new 'state' column
data$state <- names(state_labels)[match(data$stateid, state_labels)]


summary(data)


#count for each value in ideo and pid:
table(data$ideo)
table(data$pid)


# Calculate mean of 'ideo' for each 'pid'
data$ideo <- as.numeric(data$ideo)
data$pid <- as.numeric(data$pid)
data$stateid <- as.numeric(data$stateid)
data$year <- as.numeric(data$year)

table(data$ideo)
table(data$pid)


mean_ideo <- data %>%
  group_by(pid) %>%
  summarise(mean_ideo = mean(ideo, na.rm = TRUE))

# Reverse the coding of pid and ideo
data <- data %>%
  mutate(
    pid = ifelse(pid == -1, 1, ifelse(pid == 1, -1, pid)),
    ideo = ifelse(ideo == -1, 1, ifelse(ideo == 1, -1, ideo))
  )


mean_ideo_new <- data %>%
  group_by(pid) %>%
  summarise(mean_ideo_new = mean(ideo, na.rm = TRUE))


# Filter relevant columns and clean missing values
data_clean <- data %>%
  select(state, year, pid, ideo) %>%
  filter(!is.na(pid) & pid != 0 & !is.na(ideo) & ideo != 9 & !is.na(year) & !is.na(state))


# unique(data_clean$decade_window)
# unique(data_clean$ideo)
# unique(data_clean$pid)
# unique(data_clean$year)
# unique(data_clean$stateid)


calculate_ideological_polarization <- function(data, start_year, end_year) {
  # Create a list to store results
  results <- list()
  
  # Iterate through the years for rolling decades starting from 
  for (start_decade in start_year:(end_year - 9)) {
    # Filter data for the current decade
    decade_data <- data %>%
      filter(year >= start_decade & year <= (start_decade + 9))
    
    # Calculate mean ideology for each party within each state
    party_mean_ideo <- decade_data %>%
      group_by(state, pid) %>%
      summarise(mean_ideo_party = mean(ideo, na.rm = TRUE), .groups = 'drop') %>%
      pivot_wider(names_from = pid, values_from = mean_ideo_party) %>%
      mutate(ideopolarization = `1` - `-1`) %>%
      select(state, ideopolarization)  # Keep state and polarization only
    
    # Calculate overall mean ideology for each state and decade
    overall_mean_ideo <- decade_data %>%
      group_by(state) %>%
      summarise(mean_ideo = mean(ideo, na.rm = TRUE), .groups = 'drop')
    
    # Join overall mean ideology to the polarization results
    results_decade <- party_mean_ideo %>%
      left_join(overall_mean_ideo, by = "state") %>%
      rename(mean_ideo = mean_ideo)  # Rename for clarity
    
    # Store the results in the list with the corresponding decade year
    results[[as.character(start_decade + 9)]] <- results_decade
  }
  
  # Bind all results into a single data frame
  results_df <- bind_rows(results, .id = "year")
  return(results_df)
}

# Usage of the function with your data
polarization_results <- calculate_ideological_polarization(data_clean, 1977, 2017)
polarization_results$year <- as.numeric(polarization_results$year)


# #to check results are correct: example for a single state and decade
# specific_state_data <- data_clean %>%
#   filter(state == "CA" & year >= 1995 & year <= 2004)
# 
# # Step 2: Calculate mean ideology for each party (pid)
# mean_ideo_ex <- specific_state_data %>%
#   group_by(pid) %>%
#   summarise(mean_ideo = mean(ideo, na.rm = TRUE), .groups = 'drop')
# 
# # Step 3: Pivot the data to wide format for easier calculation of polarization
# mean_ideo_ex_wide <- mean_ideo_ex %>%
#   pivot_wider(names_from = pid, values_from = mean_ideo)
# 
# # Step 4: Calculate polarization as the difference between mean ideologies
# mean_ideo_ex_polarization <- mean_ideo_ex_wide %>%
#   mutate(polarization = `1` - `-1`) %>%
#   select(mean_ideo_pid1 = `1`, mean_ideo_pid_minus1 = `-1`, polarization)
# 
# # Display the results
# print(mean_ideo_ex_polarization)

write.csv(polarization_results, "data/ideopolarization.csv", row.names = FALSE)
