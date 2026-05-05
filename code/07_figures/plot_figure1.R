rm(list=ls())

library(dplyr)
library(ggplot2)
library(tidyr)
library(scales)


data <- read.csv("data/gini_iv_nom_sentimentpol_house.csv")

# Step 1: Calculate the mean difference for each congress
congress_party_difference <- data %>%
  group_by(congress) %>%
  reframe(
    mean_np_dem = mean(mean_np_dem, na.rm = TRUE),
    mean_np_rep = mean(mean_np_rep, na.rm = TRUE),
    year = 1789 + 2 * (congress - 1)  # Calculate starting year of each Congress
  )

# Step 2: Plot mean_nominate_rep and mean_nominate_dem by congress
ggplot(congress_party_difference, aes(x = year)) +
  geom_line(aes(y = mean_np_dem, color = "Democrats"), size = 0.5) +
  geom_line(aes(y = mean_np_rep, color = "Republicans"), size = 0.5) +
  labs(
    #title = "Mean NP-NOMINATE Scores by Congress",
    x = "Year",
    y = "Average NP-NOMINATE Score",
    color = "Party"
  ) +
  scale_color_manual(
    values = c("Democrats" = "blue", "Republicans" = "red")
  ) +
  theme_minimal()