rm(list=ls())

library(haven)
library(dplyr)
library(foreign)
library(labelled)

gini_data <- read.csv("data/gini_iv_68_23.csv")
subset_data <- read.csv("data/anes_ideo_partisan.csv")

data <- merge(subset_data, gini_data, by = c("year", "state_fips"), all.x = TRUE)

#remove na rows for gini:
data <- data[!is.na(data$gini),]

data <- data %>%
  mutate(
    gini_weighted_scaled = rescale(gini_weighted, to = c(0, 1), na.rm = TRUE),
    pred_gini_weighted_scaled = rescale(pred_gini_weighted, to = c(0, 1), na.rm = TRUE),
    inv_pareto_lorenz_scaled = rescale(inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE),
    pred_inv_pareto_lorenz_scaled = rescale(pred_inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE)
  )

summary(data)

write.csv(data, "data/constituency.csv", row.names = FALSE)