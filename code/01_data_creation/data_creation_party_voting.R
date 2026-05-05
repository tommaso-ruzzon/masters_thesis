rm(list=ls())

library(dplyr)
library(cdlTools)
library(scales)

nom_data <- read.csv("data/speaker_year_nom_notext.csv")
gini_data <- read.csv("data/gini_iv_68_23.csv")
ideopolar_data <- read.csv("data/ideopolarization.csv")
urban_data <- read.csv("data/urbanization.csv")
income_data <- read.csv("data/realincomepc.csv")
data_anes <- read.csv("data/anes_ideo_partisan.csv")
data_anes <- data_anes[, c("state_code", "year", "south")]
data_anes <- data_anes %>% distinct(state_code, .keep_all = TRUE)
data <- merge(nom_data, gini_data, by = c("state", "year"))
data <- merge(data, urban_data, by = c("state", "year"), all.x = TRUE)
data <- merge(data, ideopolar_data, by = c("state", "year"), all.x = TRUE)
data <- merge(data, income_data, by = c("state", "year"), all.x = TRUE)

# Merge only the 'south' column from data_anes, merging by 'state' and ignoring 'year'
data <- merge(data, data_anes[, c("state_code", "south")], 
              by.x = "state", by.y = "state_code", all.x = TRUE)
data <- data %>% filter(chamber == "H")

# Add the 'rep' and 'dem_south' columns
data <- data %>%
  mutate(
    rep = ifelse(party == 'R', 1, 0),             # 1 if party is 'R', 0 otherwise
    dem_south = ifelse(rep == 0 & south == 1, 1, 0)  # 1 if republican == 0 and south == 1, 0 otherwise
  )

data_mine <- data %>%
  dplyr::select(-c(year)) %>%  # Remove 'id' and 'year' columns
  group_by(speakerid, congress) %>%
  summarise(across(where(is.numeric), ~ mean(.x, na.rm = TRUE)),  # Average numeric columns
            across(where(is.character), ~ first(.x)),             # Keep first value of character columns
            .groups = "drop")  # Drop grouping after summarizing

data_mine <- data_mine %>%
  mutate(ideopolarization = ifelse(is.nan(ideopolarization), NA, ideopolarization)) %>%
  mutate(mean_ideo = ifelse(is.nan(mean_ideo), NA, mean_ideo))

data_mine <- data_mine %>%
  mutate(
    gini_weighted_scaled = rescale(gini_weighted, to = c(0, 1), na.rm = TRUE),
    inv_pareto_lorenz_scaled = rescale(inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE),
    pred_gini_weighted_scaled = rescale(pred_gini_weighted, to = c(0, 1), na.rm = TRUE),
    pred_inv_pareto_lorenz_scaled = rescale(pred_inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE)
  )
# Convert congress variable to integer
data_mine$congress <- as.integer(as.character(data_mine$congress))
# Reset the row names in the data frame
rownames(data_mine) <- NULL

summary(data_mine)

write.csv(garand_data, "data/party_voting.csv", row.names = FALSE)