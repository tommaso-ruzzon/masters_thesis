## Robustness checks for models of Party Polarization in Congressional discourse 
## Regressions of Rhetorical polarization in economic and social macro-topics

rm(list = ls())

library(dplyr)
library(fixest)

data <- read.csv("data/gini_iv_nom_sentimentpol_house.csv")

# Alternative assumptions for standard errors (clustering at state^year and region levels)

model_1 = feols(sentiment_polarization_economic ~ gini_weighted_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~state^congress,
                data = data)
summary(model_1)

model_1 = feols(sentiment_polarization_economic ~ gini_weighted_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~region,
                data = data)
summary(model_1)

model_2 = feols(sentiment_polarization_social ~ gini_weighted_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~state^congress,
                data = data)
summary(model_2)

model_2 = feols(sentiment_polarization_social ~ gini_weighted_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~region,
                data = data)
summary(model_2)

model_3 = feols(sentiment_polarization_economic ~ inv_pareto_lorenz_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~state^congress,
                data = data)
summary(model_3)

model_3 = feols(sentiment_polarization_economic ~ inv_pareto_lorenz_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~region,
                data = data)
summary(model_3)

model_4 = feols(sentiment_polarization_social ~ inv_pareto_lorenz_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~state^congress,
                data = data)
summary(model_4)

model_4 = feols(sentiment_polarization_social ~ inv_pareto_lorenz_scaled + pcpi + urban_prop 
                + ideopolarization + mean_ideo + mean_np_dem + mean_np_rep
                | state + congress,
                cluster = ~region,
                data = data)
summary(model_4)
