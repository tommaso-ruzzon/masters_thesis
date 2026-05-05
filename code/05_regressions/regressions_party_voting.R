## Models of Party Polarization in Congressional Voting Behaviour 
## Regressions of roll-call ideology on party, income inequality, constituency polarization, and their interaction

rm(list=ls())

library(dplyr)
library(fixest)

data_mine <- read.csv("data/party_voting.csv")

############################
############################

# 1. 
# OLS and 2SLS models without controls for constituency characteristics

model_1 = feols(nokken_poole_dim1 ~ inv_pareto_lorenz_scaled + rep + dem_south + 
                  inv_pareto_lorenz_scaled:rep + inv_pareto_lorenz_scaled:dem_south +
                  pcpi + urban_prop 
                | state + congress,
                cluster = ~state,
                data = data_mine)
summary(model_1)


model_1_iv = feols(nokken_poole_dim1 ~ rep + dem_south + 
                     pcpi + urban_prop 
                   | state + congress| inv_pareto_lorenz_scaled + inv_pareto_lorenz_scaled:rep + inv_pareto_lorenz_scaled:dem_south 
                   ~ pred_inv_pareto_lorenz_scaled + pred_inv_pareto_lorenz_scaled:rep + pred_inv_pareto_lorenz_scaled:dem_south,
                   cluster = ~state,
                   data = data_mine)
summary(model_1_iv)
summary(model_1_iv, stage=1)

############################
############################

# 2. 
# OLS and 2SLS models with controls for constituency characteristics

model_2 = feols(nokken_poole_dim1 ~ inv_pareto_lorenz_scaled + rep + dem_south + mean_ideo + 
                  inv_pareto_lorenz_scaled:rep + inv_pareto_lorenz_scaled:dem_south +
                  ideopolarization + ideopolarization:rep + ideopolarization:dem_south +
                  pcpi + urban_prop
                | state + congress,
                cluster = ~state,
                data = data_mine)
summary(model_2)


model_2_iv = feols(nokken_poole_dim1 ~ rep + dem_south + mean_ideo +
                     ideopolarization + ideopolarization:rep + ideopolarization:dem_south +
                     pcpi + urban_prop
                   | state + congress| inv_pareto_lorenz_scaled + inv_pareto_lorenz_scaled:rep + inv_pareto_lorenz_scaled:dem_south 
                   ~ pred_inv_pareto_lorenz_scaled + pred_inv_pareto_lorenz_scaled:rep + pred_inv_pareto_lorenz_scaled:dem_south,
                   cluster = ~state,
                   data = data_mine)
summary(model_2_iv)
summary(model_2_iv, stage = 1)
