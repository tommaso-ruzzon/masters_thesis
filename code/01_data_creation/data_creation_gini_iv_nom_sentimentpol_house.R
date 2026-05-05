rm(list=ls())

library(dplyr)
library(tidyr)
library(scales)

data_sentiment_topics <- read.csv("data/speech_sentiment_topics_vv_notext.csv") #from colab

data_sentiment_topics <- data_sentiment_topics %>% filter(chamber == "H")

# # Count observations for each congress
# count_congress <- data_sentiment_topics %>%
#   group_by(congress) %>%
#   summarize(obs_count = n(), .groups = "drop")
# 
# # Count observations for each state
# count_state <- data_sentiment_topics %>%
#   group_by(state) %>%
#   summarize(obs_count = n(), .groups = "drop")


# Calculate sentiment polarization for texts with economic = 1
sentiment_polarization_economic <- data_sentiment_topics %>%
  filter(economic == 1) %>%
  group_by(state, congress, party) %>%
  summarize(mean_sentiment = mean(sentiment_distilroberta, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = party, values_from = mean_sentiment, names_prefix = "mean_sentiment_") %>%
  mutate(sentiment_polarization_economic = abs(mean_sentiment_R - mean_sentiment_D)) %>%
  select(state, congress, sentiment_polarization_economic)

# Calculate sentiment polarization for texts with social = 1
sentiment_polarization_social <- data_sentiment_topics %>%
  filter(social == 1) %>%
  group_by(state, congress, party) %>%
  summarize(mean_sentiment = mean(sentiment_distilroberta, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = party, values_from = mean_sentiment, names_prefix = "mean_sentiment_") %>%
  mutate(sentiment_polarization_social = abs(mean_sentiment_R - mean_sentiment_D)) %>%
  select(state, congress, sentiment_polarization_social)

# Combine both economic and social sentiment polarization measures into one dataset
sentiment_polarization_combined <- sentiment_polarization_economic %>%
  full_join(sentiment_polarization_social, by = c("state", "congress"))


speaker_data <- read.csv("data/speaker_congress_nom_notext.csv")

# Step 2: Calculate the mean difference for each year and state for both nominate scores and wordfish
party_difference <- speaker_data %>%
  group_by(congress, state) %>%
  summarise(
    mean_nominate_dem = mean(nominate_dim1[party == "D"], na.rm = TRUE),
    mean_nominate_rep = mean(nominate_dim1[party == "R"], na.rm = TRUE),
    nominate_diff = mean_nominate_rep - mean_nominate_dem,  # DW-NOMINATE difference (Republicans - Democrats)
    
    mean_np_dem = mean(nokken_poole_dim1[party == "D"], na.rm = TRUE),
    mean_np_rep = mean(nokken_poole_dim1[party == "R"], na.rm = TRUE),
    np_diff = abs(mean_np_rep - mean_np_dem),  # nokken_poole difference (Republicans - Democrats)
  )


#merge with sentiment polarization
polarization_data <- merge(party_difference, sentiment_polarization_combined, by = c("state", "congress"), all.x = TRUE)

# Load ANES data and select relevant columns
data_anes <- read.csv("data/ANES/anes_timeseries_cdf_csv_20220916/anes_timeseries_cdf_csv_20220916.csv")
selected_data <- data_anes[, c("VCF0006a", "VCF0004", "VCF0901a", "VCF0901b", "VCF0112", "VCF0104", "VCF0105a", "VCF0803", "VCF0301", "VCF0140a", "VCF0114", "VCF0127")]

# Rename variables
colnames(selected_data) <- c("id", "year", "state_fips", "state_code", "region", "gender", "race", "ideology_scale", "partisan_scale", "education", "income", "union_member")

# Create a dataframe with the mapping between state_fips and region
state_region_mapping <- selected_data %>%
  distinct(state_fips, region)

# Load Gini data
gini_iv_data <- read.csv("data/gini_iv_68_23.csv")
income_data <- read.csv("data/realincomepc.csv")
urban_data <- read.csv("data/urbanization.csv")
urban_data <- urban_data %>%
  select(-FIPS)
ideopolar_data <- read.csv("data/ideopolarization.csv")

gini_iv_data <- merge(gini_iv_data, state_region_mapping, by = "state_fips", all.x = TRUE)
gini_iv_data <- merge(gini_iv_data, income_data, by = c("state", "year"), all.x = TRUE)
gini_iv_data <- merge(gini_iv_data, urban_data, by = c("state", "year"), all.x = TRUE)
gini_iv_data <- merge(gini_iv_data, ideopolar_data, by = c("state", "year"), all.x = TRUE)

# Step 1: Filter data from 1981 to 2016
gini_iv_data <- gini_iv_data %>%
  filter(year >= 1981 & year <= 2016)

# Step 2: Create the congress column based on the year
gini_iv_data <- gini_iv_data %>%
  mutate(congress = 97 + (year - 1981) %/% 2)  # 97 for years 1981-1982, 98 for 1983-1984, etc.

# Step 3: Remove the year column
gini_iv_data <- gini_iv_data %>%
  select(-year)


#AVERAGING GINI ACROSS YEARS IS THE SAME AS CALCULATING IT DIRECTLY FOR A CONGRESS PERIOD (I CHECKED)

# Step 4: Group by congress and average gini columns while keeping the first value of other specified columns
gini_iv_data_congress <- gini_iv_data %>%
  group_by(congress, state) %>%
  summarise(
    across(where(is.numeric), ~ mean(., na.rm = TRUE)),  # Calculate mean for numeric columns
    across(where(~ !is.numeric(.)), ~ first(.))         # Keep the first value for non-numeric columns
  )

gini_iv_data_congress <- gini_iv_data_congress %>%
  mutate(
    ideopolarization = na_if(as.character(ideopolarization), "NaN"),  # Convert to character and replace "NaN"
    mean_ideo = na_if(as.character(mean_ideo), "NaN")                  # Convert to character and replace "NaN"
  ) %>%
  mutate(
    ideopolarization = as.numeric(ideopolarization),  # Convert back to numeric
    mean_ideo = as.numeric(mean_ideo)                 # Convert back to numeric
  )

# Step 3: Merge gini_data with party_difference by state abbreviation
data_gini_polar <- merge(gini_iv_data_congress, polarization_data, by = c("state", "congress"), all.x = TRUE)

data_gini_polar <- data_gini_polar %>%
  filter(!is.na(nominate_diff))

# Create regional dummies (if not already done)
data_gini_polar$northeast <- ifelse(data_gini_polar$region == 1, 1, 0)
data_gini_polar$midwest <- ifelse(data_gini_polar$region == 2, 1, 0)
data_gini_polar$south <- ifelse(data_gini_polar$region == 3, 1, 0)
data_gini_polar$west <- ifelse(data_gini_polar$region == 4, 1, 0)

data_gini_polar <- data_gini_polar %>%
  mutate(
    gini_weighted_scaled = rescale(gini_weighted, to = c(0, 1), na.rm = TRUE),
    inv_pareto_lorenz_scaled = rescale(inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE),
    pred_gini_weighted_scaled = rescale(pred_gini_weighted, to = c(0, 1), na.rm = TRUE),
    pred_inv_pareto_lorenz_scaled = rescale(pred_inv_pareto_lorenz, to = c(0, 1), na.rm = TRUE)
  ) 

gini_iv_polar_data <- data_gini_polar %>%
  select(congress, state, state_fips, state_name, region, northeast, midwest, south, west,
         pcpi, urban_prop, ideopolarization, mean_ideo,
         gini_weighted, gini_weighted_scaled,
         pred_gini_weighted, pred_gini_weighted_scaled,
         inv_pareto_lorenz, inv_pareto_lorenz_scaled,
         pred_inv_pareto_lorenz, pred_inv_pareto_lorenz_scaled,
         mean_nominate_dem, mean_nominate_rep, nominate_diff,
         mean_np_dem, mean_np_rep, np_diff,
         sentiment_polarization_economic, sentiment_polarization_social)

write.csv(gini_iv_polar_data, "data/gini_iv_nom_sentimentpol_house.csv", row.names = FALSE)
