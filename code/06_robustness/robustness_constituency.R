## Robustness checks for models of Constituency Polarization
## Regressions of ideology on party identification, income inequality, and their interaction

rm(list=ls())

library(dplyr)
library(fixest)
library(lfe)
library(MASS)
library(modelsummary)

# 1.
# Ordered logit model to compare with OLS

data <- read.csv("data/constituency.csv")

data$ideology_scale <- factor(data$ideology_scale, ordered = TRUE)
data$partisan_scale <- factor(data$partisan_scale, ordered = TRUE)

est_polr_all <- polr(ideology_scale ~ partisan_scale + gini_weighted_scaled + partisan_scale:gini_weighted_scaled + female 
                     + black + asian + hispanic + education + income + union_member,
                     data = data, weights = weight, Hess = TRUE)
summary(est_polr_all)


# 2.
# Alternative assumptions for standard errors (clustering at state^year and region levels)

model_no_iv <- feols(ideology_scale ~ partisan_scale + gini_weighted_scaled + partisan_scale:gini_weighted_scaled + female 
                     + black + asian + hispanic + education + income + union_member 
                     | state_code + year, 
                     cluster = ~state_code^year, weights=~weight, data = data)
summary(model_no_iv)

model_iv <- feols(ideology_scale ~ partisan_scale + female 
                  + black + asian + hispanic + education + income + union_member 
                  | state_code + year | gini_weighted_scaled + gini_weighted_scaled:partisan_scale
                  ~ pred_gini_weighted_scaled + pred_gini_weighted_scaled:partisan_scale, 
                  cluster = ~state_code^year, weights=~weight, data = data)
summary(model_iv)
summary(model_iv, stage=1)

##

model_no_iv <- feols(ideology_scale ~ partisan_scale + gini_weighted_scaled + partisan_scale:gini_weighted_scaled + female 
                     + black + asian + hispanic + education + income + union_member 
                     | state_code + year, 
                     cluster = ~region, weights=~weight, data = data)
summary(model_no_iv)

model_iv <- feols(ideology_scale ~ partisan_scale + female 
                  + black + asian + hispanic + education + income + union_member 
                  | state_code + year | gini_weighted_scaled + gini_weighted_scaled:partisan_scale
                  ~ pred_gini_weighted_scaled + pred_gini_weighted_scaled:partisan_scale, 
                  cluster = ~region, weights=~weight, data = data)
summary(model_iv)
summary(model_iv, stage=1)

