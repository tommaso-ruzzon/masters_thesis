rm(list=ls())

library(dplyr)
library(ggplot2)
library(tm)
library(wordcloud)

# Load datasets
data_allspeeches <- read.csv("data/matched_speech_vv_clean_filtered.csv")
data_sentiment_topics <- read.csv("data/speech_sentiment_topics_vv_notext.csv")

# Filter speeches for the House chamber
data_sentiment_topics <- data_sentiment_topics %>% filter(chamber == "H")

# WORDCLOUDS: COLAB


###########################

# Plots inspired by Epp (2018): but this plots probably can't capture how many 
# actual economic and social policies are discussed throughout time.


# Count economic and social topics by congress
counts_by_congress <- data_sentiment_topics %>%
  group_by(congress) %>%
  summarise(
    economic_count = sum(economic == 1, na.rm = TRUE),
    social_count = sum(social == 1, na.rm = TRUE),
    .groups = "drop"
  )

# Total number of speeches for each congress
total_speeches <- data_allspeeches %>%
  group_by(congress) %>%
  summarise(total_speeches = n(), .groups = "drop")

# Merge total speeches into counts_by_congress
counts_by_congress <- counts_by_congress %>%
  left_join(total_speeches, by = "congress")

# Calculate ratios
counts_by_congress <- counts_by_congress %>%
  mutate(
    economic_ratio = economic_count / total_speeches,
    social_ratio = social_count / total_speeches
  )

# Plot time series of economic and social speech ratios
ggplot(counts_by_congress, aes(x = congress)) +
  geom_line(aes(y = economic_ratio, color = "Economic Ratio")) +
  geom_line(aes(y = social_ratio, color = "Social Ratio")) +
  labs(
    title = "Economic and Social Speech Ratios Over Congresses",
    x = "Congress",
    y = "Ratio",
    color = "Speech Type"
  ) +
  theme_minimal()

############################

# Filter data for economic and social speeches
economic_speeches <- data_sentiment_topics[data_sentiment_topics$economic == 1, ]
social_speeches <- data_sentiment_topics[data_sentiment_topics$social == 1, ]

# Calculate average sentiment for economic speeches by year
average_economic_sentiment <- economic_speeches %>%
  group_by(year) %>%
  summarise(avg_economic_sentiment = mean(sentiment_distilroberta, na.rm = TRUE))

# Calculate average sentiment for social speeches by year
average_social_sentiment <- social_speeches %>%
  group_by(year) %>%
  summarise(avg_social_sentiment = mean(sentiment_distilroberta, na.rm = TRUE))

# Merge both data frames on 'year'
average_sentiment <- left_join(average_economic_sentiment, average_social_sentiment, by = "year")

# Plot both time series in one plot
ggplot(average_sentiment, aes(x = year)) +
  geom_line(aes(y = avg_economic_sentiment, color = "Economic Issues"), linewidth = 1) +
  geom_line(aes(y = avg_social_sentiment, color = "Social Issues"), linewidth = 1) +
  labs(
    title = "Time Series of Average Sentiment in Economic and Social Issues from Speeches",
    x = "Year",
    y = "Average Sentiment",
    color = "Issue"
  ) +
  theme_minimal()
