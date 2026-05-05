library(dplyr)

matched_data <- read.csv("data/matched_speech_vv_clean.csv") # cleaned on python

# Step 1: Identify state-year combinations with both Dems and Reps
valid_combinations <- matched_data %>%
  group_by(state, year) %>%
  summarise(
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  filter(num_republicans > 0 & num_democrats > 0) %>%
  select(state, year)

# Step 2: Filter matched_data to only keep rows with valid state-year combinations
filtered_data <- matched_data %>%
  inner_join(valid_combinations, by = c("state", "year"))

write.csv(filtered_data, "data/matched_speech_vv_clean_filtered.csv", row.names = FALSE)
