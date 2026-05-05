rm(list=ls())

library(haven)
library(dplyr)
library(foreign)
library(labelled)

subset_data <- read.csv("data/anes_ideo_partisan.csv")

#data_GWR <- read_dta('data/Guetzkow_Western_Rosenfeld/faminc_smooth.dta')
data_GWR <- read_dta('data/Guetzkow_Western_Rosenfeld/faminc_raw.dta') # use this to get same results as Garand


#add only the column data_GWR$gini_faminc to subset_data based on year and stcode:
garand_data <- merge(subset_data, data_GWR[, c("year", "stcode", "gini_faminc")],
                     by.x = c("year", "state_code"), by.y = c("year", "stcode"), all.x = TRUE)

#delete rows with missing values (basically keeping only 1972-2004 period:
garand_data <- garand_data[!is.na(garand_data$gini_faminc),]

garand_data$gini_faminc_scaled <- rescale(garand_data$gini_faminc, to = c(0, 1), na.rm = TRUE)


summary(garand_data)

write.csv(garand_data, "data/constituency_garand.csv", row.names = FALSE)