## Models of Constituency Polarization
## Regressions of ideology on party identification, income inequality, and their interaction

rm(list=ls())

library(dplyr)
library(fixest)
library(lfe)
library(MASS)
library(modelsummary)

# 1. 
# Replication of Garand (2010)

garand_data <- read.csv("data/constituency_garand.csv")

garand_model = feols(ideology_scale ~ partisan_scale + gini_faminc_scaled + partisan_scale:gini_faminc_scaled + female
                     + black + asian + hispanic + education + income + union_member
                     + south + west + northeast
                     | year, 
                     cluster = ~state_code^year, 
                     data = garand_data
)
summary(garand_model)

############################
############################

# 2. 
# OLS and 2SLS models

data <- read.csv("data/constituency.csv")

model_no_iv <- feols(ideology_scale ~ partisan_scale + gini_weighted_scaled + partisan_scale:gini_weighted_scaled + female 
                     + black + asian + hispanic + education + income + union_member 
                     | state_code + year, 
                     cluster = ~state_code, weights=~weight, data = data)
summary(model_no_iv)

model_iv <- feols(ideology_scale ~ partisan_scale + female 
                  + black + asian + hispanic + education + income + union_member 
                  | state_code + year | gini_weighted_scaled + gini_weighted_scaled:partisan_scale
                  ~ pred_gini_weighted_scaled + pred_gini_weighted_scaled:partisan_scale, 
                  cluster = ~state_code, weights=~weight, data = data)
summary(model_iv)
summary(model_iv, stage=1)

