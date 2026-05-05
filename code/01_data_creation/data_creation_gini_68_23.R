rm(list=ls())

library(ineq)
library(acid)
library(dplyr)
library(tidyr)
library(purrr)
library(ggplot2)
library(foreign)
library(haven)
library(cdlTools)


data_clean <- read.csv("data/CPS/cps_ipums_clean.csv")
# data_GWR_raw <- read_dta('data/Guetzkow_Western_Rosenfeld/faminc_raw.dta')
# 
# # #get only obs that are not na or 0 for COUNTY:
# # data_clean_countylevel <- data_clean[!is.na(data_clean$COUNTY) & data_clean$COUNTY != 0,]
# # 
# # summary(data_clean_countylevel)
# # 
# # #in data_clean, for state 01 calculate gini of HHINCOME for year 1996:
# # data_clean_1996 <- data_clean[data_clean$YEAR == 1996,]
# # data_clean_1996_state01 <- data_clean_1996[data_clean_1996$STATEFIP == 1,]
# # #for obs with the same value of serial, keep one random obs for each serial:
# # data_clean_1996_state01 <- data_clean_1996_state01[!duplicated(data_clean_1996_state01$SERIAL),]
# # 
# # #GINI
# # 
# # gini_1996_01 <- ineq(data_clean_1996_state01$HHINCOME_CPI99, type = "Gini")
# # gini_1996_01
# 
# # # use the ineq pacakge to calculate gini directly from the df "data_clean", for a specific year and state:
# # ineq(data_clean[data_clean$YEAR == 1977 & data_clean$STATE_NAME == 'Alabama',]$HHINCOME_WEIGHTED, type = "Gini")
# # 
# # View(data_clean[data_clean$YEAR == 1973 & data_clean$STATEFIP == 70,])
# 
# # Define a function to calculate deciles
# calc_deciles <- function(x) {
#   deciles <- quantile(x, probs = seq(0.1, 1, by = 0.1))
#   return(deciles)
# }
# 
# # Group by YEAR and STATE_NAME and calculate Gini coefficient and deciles. do this by producing separate lists for gini and each decile and putting them together in a dataframe:
# HHINCOME_df <- data_clean %>%
#   group_by(YEAR, STATE_NAME) %>%
#   summarise(GINI_HHINCOME = ineq(HHINCOME, type = "Gini"),
#             DECILES = list(calc_deciles(HHINCOME))) %>%
#   ungroup()
# 
# 
# # Expand the DECILES column into separate columns
# HHINCOME_df <- HHINCOME_df %>%
#   mutate(DECILES = map(DECILES, ~as.data.frame(t(.x)))) %>%
#   unnest(cols = c(DECILES))
# 
# 
# 
# 
# #rename decile columns to decile_10, decile_20, etc:
# colnames(HHINCOME_df)[4:13] <- c("DECILE_10", "DECILE_20", "DECILE_30", "DECILE_40", "DECILE_50", "DECILE_60", "DECILE_70", "DECILE_80", "DECILE_90", "DECILE_100")
# 
# # Merge the two DataFrames on the specified columns
# merged_df <- merge(HHINCOME_df, data_GWR_raw[, c("year", "statename", "gini_faminc")], 
#                    by.x = c("YEAR", "STATE_NAME"), by.y = c("year", "statename"))
# 
# 
# #reorder so i have the two ginis next to each other:
# merged_df <- merged_df[, c(1:3, 14, 4:13)]
# 
# correlations <- merged_df %>%
#   group_by(STATE_NAME) %>%
#   summarise(Correlation = cor(GINI_HHINCOME, gini_faminc))
# 
# # View(subset(merged_df, STATE_NAME == "Colorado"))
# 
# # Subset merged_df for STATE_NAME == "Colorado"
# state_df <- subset(merged_df, STATE_NAME == "California")
# 
# # Plot the time series
# ggplot(state_df, aes(x = YEAR)) +
#   geom_line(aes(y = GINI_HHINCOME, color = "GINI")) +
#   geom_line(aes(y = gini_faminc, color = "gini_faminc")) +
#   labs(x = "Year", y = "Value", color = "Variable") +
#   scale_color_manual(values = c("GINI" = "blue", "gini_faminc" = "red")) +
#   theme_minimal() +
#   ggtitle("Time Series of GINI and gini_faminc for California")
# 
# 
# #DF WITH ALL GINIS:
# gini_df <- data_clean %>%
#   group_by(YEAR, STATE_NAME) %>%
#   summarise(GINI_INEQ = ineq(HHINCOME, type = "Gini"),
#             GINI_INEQ_INFL = ineq(HHINCOME_INFL, type = "Gini"),
#             GINI_ACID = weighted.gini(HHINCOME_INFL, w = ASECWTH)[1],
#             GINI_ACID_BC = weighted.gini(HHINCOME_INFL, w = ASECWTH)[2],
#             GINI_ACID_BCW = weighted.gini(HHINCOME_INFL, w = ASECWTH)[3]) %>%
#   ungroup()
# 
# # Convert variables to numeric
# gini_df$GINI_ACID <- as.numeric(unlist(gini_df$GINI_ACID))
# gini_df$GINI_ACID_BC <- as.numeric(unlist(gini_df$GINI_ACID_BC))
# gini_df$GINI_ACID_BCW <- as.numeric(unlist(gini_df$GINI_ACID_BCW))
# 
# 
# gini_df <- merge(gini_df, data_GWR_raw[, c("year", "statename", "gini_faminc")], 
#                  by.x = c("YEAR", "STATE_NAME"), by.y = c("year", "statename"))
# 
# 
# #get correlations for gini_faminc with all ginis from gini_df:
# correlations <- gini_df %>%
#   group_by(STATE_NAME) %>%
#   summarise(Correlation_GINI_INEQ = cor(GINI_INEQ, gini_faminc),
#             Correlation_GINI_INEQ_INFL = cor(GINI_INEQ_INFL, gini_faminc),
#             Correlation_GINI_ACID = cor(GINI_ACID, gini_faminc),
#             Correlation_GINI_ACID_BC = cor(GINI_ACID_BC, gini_faminc),
#             Correlation_GINI_ACID_BCW = cor(GINI_ACID_BCW, gini_faminc))
# 
# #average correlation for each column:
# colMeans(correlations[,2:6], na.rm = TRUE)
# 
# summary(correlations)
# 
# 
# state_df <- subset(gini_df, STATE_NAME == "New York")
# 
# # Plot the time series
# ggplot(state_df, aes(x = YEAR)) +
#   geom_line(aes(y = GINI_ACID_BC, color = "GINI_ACID_BC")) +
#   geom_line(aes(y = gini_faminc, color = "gini_faminc")) +
#   labs(x = "Year", y = "Value", color = "Variable") +
#   scale_color_manual(values = c("GINI_ACID_BC" = "blue", "gini_faminc" = "red")) +
#   theme_minimal() +
#   ggtitle("Time Series of GINI_ACID_BC and gini_faminc for the selected state")
# 
# #count nas in data_clean$faminc:
# sum(is.na(data_clean$FAMINC))


# HIGHEST CORR is with GINI_ACID_BC. Create df 1968-2023 for regression of ideology on income inequality (anes_analysis).

# gini_68_23_df <- data_clean %>%
#   group_by(YEAR, STATEFIP) %>%
#   summarise(
#     gini_weighted = weighted.gini(HHINCOME_INFL, w = ASECWTH)[2],
#     gini = ineq(HHINCOME_INFL, type = "Gini") 
#     ) %>%
#   ungroup()

library(EnvStats)

# Modify the code to use epareto and extract the shape parameter
gini_68_23_df <- data_clean %>%
  group_by(YEAR, STATEFIP) %>%
  summarise(
    gini_weighted = weighted.gini(HHINCOME_INFL, w = ASECWTH)[2],
    gini = ineq(HHINCOME_INFL, type = "Gini"),
    
    alpha = epareto(HHINCOME_INFL[HHINCOME_INFL >= quantile(HHINCOME_INFL, 0.90)], method = "mle")$parameters["shape"],
    
    # Calculate inverted Pareto-Lorenz coefficient β = α / (α - 1)
    inv_pareto_lorenz = alpha / (alpha - 1)
  ) %>%
  ungroup() %>%
  select(-alpha)  # Drop the alpha column

gini_68_23_df$gini_weighted <- unlist(gini_68_23_df$gini_weighted)


library(scales)

gini_68_23_df <- gini_68_23_df %>%
  mutate(
    gini_weighted_scaled = rescale(gini_weighted, to = c(0, 1), na.rm = TRUE),
    inv_pareto_lorenz_scaled = rescale(inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE)
  )

# Calculate yearly averages of the scaled Gini and IP coefficients
gini_ip_yearly_df <- gini_68_23_df %>%
  group_by(YEAR) %>%
  summarise(
    avg_gini_weighted = mean(gini_weighted_scaled, na.rm = TRUE),
    avg_ip_lorenz_coeff = mean(inv_pareto_lorenz_scaled, na.rm = TRUE)
  ) %>%
  ungroup()

# Plot the time series for both scaled Gini and IP coefficients
ggplot(gini_ip_yearly_df, aes(x = YEAR)) +
  geom_line(aes(y = avg_gini_weighted, color = "Scaled Gini Coefficient"), size = 1) +
  geom_line(aes(y = avg_ip_lorenz_coeff, color = "Scaled Inverted Pareto-Lorenz Coefficient"), size = 1) +
  labs(
    title = "Time Series of Scaled Gini and Inverted Pareto-Lorenz Coefficients",
    x = "Year",
    y = "Coefficient Value (Scaled 0-1)",
    color = "Coefficient Type"
  ) +
  theme_minimal() +
  scale_color_manual(values = c("Scaled Gini Coefficient" = "blue", "Scaled Inverted Pareto-Lorenz Coefficient" = "red"))


gini_68_23_df$state <- fips(gini_68_23_df$STATEFIP, to = "Abbreviation")

names(gini_68_23_df) <- tolower(names(gini_68_23_df))

names(gini_68_23_df)[names(gini_68_23_df) == "statefip"] <- "state_fips"

# #avg gini and gini_weight by year and plot both in same plot:
# gini_68_23_df_avg <- gini_68_23_df %>%
#   group_by(year) %>%
#   summarise(
#     gini_weighted = mean(gini_weighted, na.rm = TRUE),
#     gini = mean(gini, na.rm = TRUE)
#   ) %>%
#   ungroup()
# 
# ggplot(gini_68_23_df_avg, aes(x = year)) +
#   geom_line(aes(y = gini_weighted, color = "GINI_WEIGHTED")) +
#   geom_line(aes(y = gini, color = "GINI")) +
#   labs(x = "Year", y = "Value", color = "Variable") +
#   scale_color_manual(values = c("GINI_WEIGHTED" = "blue", "GINI" = "red")) +
#   theme_minimal() +
#   ggtitle("Time Series of GINI_WEIGHTED and GINI")



# save csv:
write.csv(gini_68_23_df, "data/gini_68_23.csv", row.names = FALSE)
