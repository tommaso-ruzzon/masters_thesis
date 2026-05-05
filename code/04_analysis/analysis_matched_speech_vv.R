rm(list=ls())

library(dplyr)

matched_data <- read.csv("data/matched_speech_vv_clean_filtered.csv")

#count obs by chamber
obs_by_chamber <- matched_data %>%
  group_by(chamber) %>%
  summarise(num_obs = n_distinct(speech_id))
obs_by_chamber


# Function to print type of variable and count of NAs for each column in a data frame
print_variable_info <- function(df) {
  # Loop through each column in the data frame
  for (col_name in colnames(df)) {
    col_data <- df[[col_name]]
    col_type <- class(col_data)  # Get the type of the variable (e.g., numeric, character)
    na_count <- sum(is.na(col_data))  # Count the number of NAs
    cat(col_name, ":", col_type, "| NAs:", na_count, "\n")
  }
}

print_variable_info(matched_data)

matched_data_test <- matched_data

# Function to rescale a column to a new range
rescale_to_range <- function(x, new_min, new_max) {
  old_min <- min(x, na.rm = TRUE)
  old_max <- max(x, na.rm = TRUE)

  # Min-Max scaling to [0, 1]
  scaled_x <- (x - old_min) / (old_max - old_min)

  # Rescale to [new_min, new_max]
  rescaled_x <- new_min + (scaled_x * (new_max - new_min))

  return(rescaled_x)
}

# Apply the function to rescale nominate_dim1 to [-100, 100]
matched_data_test$rescaled_nominate_dim1 <- rescale_to_range(matched_data$nominate_dim1, -100, 100)
matched_data_test$rescaled_nokken_poole_dim1 <- rescale_to_range(matched_data$nokken_poole_dim1, -100, 100)

# Calculate the variance of nominate_dim1 for each combination of state and year
variance_by_state_year <- matched_data_test %>%
  group_by(state, year) %>%
  summarise(variance_nominate_dim1 = var(rescaled_nominate_dim1, na.rm = TRUE))

# Calculate the variance of nominate_dim1 for each combination of state and year
variance_by_state_year_np <- matched_data_test %>%
  group_by(state, year) %>%
  summarise(variance_nokken_poole_dim1 = var(rescaled_nokken_poole_dim1, na.rm = TRUE))

# All data
all_counts <- matched_data %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(both_parties = num_republicans > 0 & num_democrats > 0)

# Calculate the percentage of state-year combinations with speeches from both parties
percentage_both_parties <- mean(all_counts$both_parties) * 100
percentage_both_parties

# Senate data
senate_counts <- matched_data %>%
  filter(chamber == "S") %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(both_parties = num_republicans > 0 & num_democrats > 0)

percentage_both_parties_senate <- mean(senate_counts$both_parties) * 100
percentage_both_parties_senate


# House data
house_counts <- matched_data %>%
  filter(chamber == "H") %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(both_parties = num_republicans > 0 & num_democrats > 0)

percentage_both_parties_house <- mean(house_counts$both_parties) * 100
percentage_both_parties_house

#############################################

# #RUN IN COLAB!! (analysis_matched_data)
# # WORD FREQUENCY
# library(tm)
#
# # Create a text corpus from the clean_speech column
# corpus <- VCorpus(VectorSource(matched_data$clean_speech))
#
# # Create a document-term matrix
# dtm <- DocumentTermMatrix(corpus)
#
# # Convert the DTM to a matrix and get word counts
# word_freq <- colSums(as.matrix(dtm))
#
# # Sort the word frequencies in descending and ascending order
# word_freq_sorted <- sort(word_freq, decreasing = TRUE)
#
# # Get the 100 most common words
# most_common_words <- head(word_freq_sorted, 100)
#
# # Get the 100 least common words
# least_common_words <- tail(word_freq_sorted, 100)
#
# # Print the results
# cat("100 Most Common Words:\n")
# print(most_common_words)
#
# cat("\n100 Least Common Words:\n")
# print(least_common_words)

#############################################

rm(list=ls())

# WORDCLOUDS
# Load necessary libraries
library(dplyr)
library(tidytext)
library(wordcloud2)

matched_data <- read.csv("data/matched_speech_vv_clean_filtered.csv")

# Split data for Dem vs. Rep
data_dem <- matched_data %>% filter(party == 'D')
data_rep <- matched_data %>% filter(party == 'R')

# Split data for Moderate vs. Non-Moderate Speakers
data_moderate <- matched_data %>% filter(moderate_speaker == 1)
data_non_moderate <- matched_data %>% filter(moderate_speaker == 0)

# Define a function to create word clouds
create_wordcloud <- function(data, title) {
  # Tokenize the text and count word frequencies
  word_freq <- data %>%
    unnest_tokens(word, clean_speech) %>%
    count(word, sort = TRUE)
  
  # Create the word cloud using wordcloud2
  wordcloud2(word_freq, size = 1, color = "random-light", backgroundColor = "white")
  
}

# Word clouds for Democrats and Republicans
create_wordcloud(data_dem, "Democrats")
create_wordcloud(data_rep, "Republicans")

# Word clouds for Moderate and Non-Moderate Speakers
create_wordcloud(data_moderate, "Moderate Speakers")
create_wordcloud(data_non_moderate, "Non-Moderate Speakers")


##############################################

# DISTRIBUTIONS

#!!! plot distributions of nominate dim and nokken poole to see how many moderates etc

grouped_data <- read.csv("data/grouped_speech_vv.csv")

#plot distributions of nominate_dim1 and nokken_poole_dim1

ggplot(grouped_data, aes(x = nominate_dim1)) +
  geom_histogram(binwidth = 0.1, fill = "blue", color = "black") +
  labs(title = "Distribution of DW-NOMINATE Scores",
       x = "DW-NOMINATE Score",
       y = "Frequency")

ggplot(grouped_data, aes(x = nokken_poole_dim1)) +
  geom_histogram(binwidth = 0.1, fill = "red", color = "black") +
  labs(title = "Distribution of Nokken-Poole Scores",
       x = "Nokken-Poole Score",
       y = "Frequency")

##############################################

#PARTY MEAN DIFFERENCE

rm(list=ls())

library(dplyr)
library(ggplot2)

grouped_data <- read.csv("data/grouped_speech_vv.csv")

# Step 1: Group by year and calculate the mean difference between Republicans and Democrats
party_difference_by_year <- grouped_data %>%
  group_by(year) %>%
  summarise(
    mean_nominate_dem = mean(nominate_dim1[party == "D"], na.rm = TRUE),
    mean_nominate_rep = mean(nominate_dim1[party == "R"], na.rm = TRUE),
    nominate_diff = mean_nominate_rep - mean_nominate_dem  # Difference: Republicans - Democrats
  )

# Step 2: Plot the party difference over time
ggplot(party_difference_by_year, aes(x = year, y = nominate_diff)) +
  geom_line() +
  geom_point() +
  labs(
    title = "Party Mean Difference in NOMINATE Scores Over Time",
    x = "Year",
    y = "Republicans - Democrats (Mean NOMINATE Difference)"
  ) +
  theme_minimal()

# Step 1: Group by year and calculate the mean difference between Republicans and Democrats for nokken_poole_dim1
party_difference_nokken_by_year <- grouped_data %>%
  group_by(year) %>%
  summarise(
    mean_nokken_dem = mean(nokken_poole_dim1[party == "D"], na.rm = TRUE),
    mean_nokken_rep = mean(nokken_poole_dim1[party == "R"], na.rm = TRUE),
    nokken_diff = mean_nokken_rep - mean_nokken_dem  # Difference: Republicans - Democrats
  )

# Step 2: Plot the party difference for nokken_poole_dim1 over time
ggplot(party_difference_nokken_by_year, aes(x = year, y = nokken_diff)) +
  geom_line() +
  geom_point() +
  labs(
    title = "Party Mean Difference in Nokken-Poole Scores Over Time",
    x = "Year",
    y = "Republicans - Democrats (Mean Nokken-Poole Difference)"
  ) +
  theme_minimal()
