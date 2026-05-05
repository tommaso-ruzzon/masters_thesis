rm(list=ls())

library(dplyr)
library(ggplot2)
library(tidyr)
library(scales)


data <- read.csv("data/gini_iv_nom_sentimentpol_house.csv")

# Calculate average polarization without normalization first
average_polarization <- data %>%
  group_by(congress) %>%
  reframe(
    discourse_polarization_economic = mean(sentiment_polarization_economic, na.rm = TRUE),
    discourse_polarization_social = mean(sentiment_polarization_social, na.rm = TRUE),
    rollcall_polarization = mean(np_diff, na.rm = TRUE),
    Gini = mean(gini_weighted, na.rm = TRUE),
    Inverted_Pareto = mean(inv_pareto_lorenz, na.rm = TRUE),
    year = 1789 + 2 * (congress - 1)  # Calculate starting year of each Congress
  )

# Normalize the variables
average_polarization_normalized <- average_polarization %>%
  mutate(across(c(discourse_polarization_economic, discourse_polarization_social, rollcall_polarization, Gini, Inverted_Pareto), ~ rescale(.)))

# Reshape the normalized data for plotting
average_polarization_long <- average_polarization_normalized %>%
  pivot_longer(
    cols = c(discourse_polarization_economic, discourse_polarization_social, rollcall_polarization, Gini, Inverted_Pareto),
    names_to = "polarization_type",
    values_to = "value"
  )

# Update the 'polarization_type' column with descriptive names
average_polarization_long <- average_polarization_long %>%
  mutate(
    polarization_type = case_when(
      polarization_type == "discourse_polarization_economic" ~ "Rhetorical polarization: economic",
      polarization_type == "discourse_polarization_social" ~ "Rhetorical polarization: social",
      polarization_type == "Gini" ~ "Gini coefficient",
      polarization_type == "Inverted_Pareto" ~ "Inverted Pareto coefficient",
      polarization_type == "rollcall_polarization" ~ "Roll-call polarization",
      TRUE ~ polarization_type
    )
  )

# colour blind friendly
ggplot(average_polarization_long, aes(x = year, y = value, linetype = polarization_type, color = polarization_type)) +
  geom_line() + 
  geom_point() + 
  labs(
    # title = "Average Polarization by Congress",
    x = "Year",
    y = "",
    color = "Variable",
    linetype = "Variable",
    shape = "Variable"
  ) +
  scale_color_manual(
    values = c("Rhetorical polarization: economic" = "#E69F00",  # Gold
               "Rhetorical polarization: social" = "#56B4E9",    # Sky blue
               "Gini coefficient" = "#009E73",                  # Green
               "Inverted Pareto coefficient" = "#F0E442",       # Yellow
               "Roll-call polarization" = "#0072B2")            # Dark blue
  ) +
  scale_linetype_manual(
    values = c("Rhetorical polarization: economic" = "dotdash", 
               "Rhetorical polarization: social" = "solid", 
               "Gini coefficient" = "solid", 
               "Inverted Pareto coefficient" = "solid", 
               "Roll-call polarization" = "longdash")
  ) +
  theme_minimal()