rm(list=ls())

library(tidyverse)
library(cdlTools)
library(fixest)
library(ggplot2)

nom_dat <- read_csv("https://voteview.com/static/data/out/members/HSall_members.csv")

#make a copy of the data:
df <- nom_dat

df$state_name <- state.name[match(df$state_abbrev, state.abb)]

#put state_names unique values in list:
state_names <- unique(df$state_name)

#create subset of rows with state_abbrev == "NA":
df_na <- df %>% 
  filter(is.na(state_name))

#remove rows with state_abbrev == "NA":
df <- df %>% 
  filter(!is.na(state_name))

df %>% 
  group_by(state_name) %>% 
  summarize(count = n()) %>% 
  print(n= 51)


#only keep obs for Alabama:
df_al <- df %>% 
  filter(state_name == "Alabama")

# Define a vector 'south' containing state codes for southern states
south <- c(40:49, 51, 53)

# Perform data manipulation and summarization tasks on the dataset 'nom_dat'
polar_dat <- df %>% 
  # Filter the dataset to include only rows where the 'congress' is greater than 45
  # and 'chamber' is not equal to "President"
  filter(congress > 89 & chamber != "President") %>%
  # Create a new variable 'year' based on the formula 2*(congress-1) + 1789
  mutate(year = 2 * (congress - 1) + 1789) %>%
  # Group the data by 'chamber', 'congress', and 'year'
  #group_by(chamber, congress, year, state_name) %>%
  group_by(congress, year, state_name) %>%
  # Summarize the data
  summarize(
    # Calculate the mean difference in 'nominate_dim1' between party code 200 (presumably Republicans)
    # and party code 100 (presumably Democrats)
    party.mean.diff.d1 = mean(nominate_dim1[party_code == 200], na.rm = TRUE) - 
      mean(nominate_dim1[party_code == 100], na.rm = TRUE),
    
    # Calculate the proportion of observations where the absolute value of 'nominate_dim1' is less than 0.25
    prop.moderate.d1 = mean(abs(nominate_dim1) < 0.25, na.rm = TRUE),
    
    # Calculate the proportion of observations for party code 100 (Democrats) 
    # where the absolute value of 'nominate_dim1' is less than 0.25
    prop.moderate.dem.d1 = mean(abs(nominate_dim1[party_code == 100]) < 0.25, na.rm = TRUE),
    
    # Calculate the proportion of observations for party code 200 (Republicans) 
    # where the absolute value of 'nominate_dim1' is less than 0.25
    prop.moderate.rep.d1 = mean(abs(nominate_dim1[party_code == 200]) < 0.25, na.rm = TRUE),
    
    # Calculate the overlap in 'nominate_dim1' values between the two parties
    overlap = (sum(nominate_dim1[party_code == 200] <
                     max(nominate_dim1[party_code == 100], na.rm = TRUE), na.rm = TRUE)  +
                 sum(nominate_dim1[party_code == 100] >
                       min(nominate_dim1[party_code == 200], na.rm = TRUE), na.rm = TRUE)) /
      (sum(!is.na(nominate_dim1[party_code == 100])) +
         sum(!is.na(nominate_dim1[party_code == 200]))),
    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for each chamber
    chamber.mean.d1 = mean(nominate_dim1, na.rm = TRUE),
    chamber.mean.d2 = mean(nominate_dim2, na.rm = TRUE),
    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Democrats
    dem.mean.d1 = mean(nominate_dim1[party_code == 100], na.rm = TRUE),
    dem.mean.d2 = mean(nominate_dim2[party_code == 100], na.rm = TRUE),
    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Republicans
    rep.mean.d1 = mean(nominate_dim1[party_code == 200], na.rm = TRUE),
    rep.mean.d2 = mean(nominate_dim2[party_code == 200], na.rm = TRUE),
    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Republican representatives in the North
    north.rep.mean.d1 = mean(nominate_dim1[party_code == 200 & 
                                             !(state_icpsr %in% south)], na.rm = TRUE),    
    north.rep.mean.d2 = mean(nominate_dim2[party_code == 200 & 
                                             !(state_icpsr %in% south)], na.rm = TRUE),    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Republican representatives in the South
    south.rep.mean.d1 = mean(nominate_dim1[party_code == 200 & 
                                             (state_icpsr %in% south)], na.rm = TRUE),    
    south.rep.mean.d2 = mean(nominate_dim2[party_code == 200 & 
                                             (state_icpsr %in% south)], na.rm = TRUE),    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Democratic representatives in the North
    north.dem.mean.d1 = mean(nominate_dim1[party_code == 100 & 
                                             !(state_icpsr %in% south)], na.rm = TRUE),    
    north.dem.mean.d2 = mean(nominate_dim2[party_code == 100 & 
                                             !(state_icpsr %in% south)], na.rm = TRUE),    
    # Calculate the mean of 'nominate_dim1' and 'nominate_dim2' for Democratic representatives in the South
    south.dem.mean.d1 = mean(nominate_dim1[party_code == 100 & 
                                             (state_icpsr %in% south)], na.rm = TRUE),    
    south.dem.mean.d2 = mean(nominate_dim2[party_code == 100 & 
                                             (state_icpsr %in% south)], na.rm = TRUE)
  ) 

summary(polar_dat)

# Calculate the average of party mean difference by year
polar_dat_avg <- polar_dat %>%
  group_by(year) %>%
  summarize(avg_party_mean_diff_d1 = mean(party.mean.diff.d1, na.rm = TRUE))

# Create the plot
ggplot(polar_dat_avg, aes(x = year, y = avg_party_mean_diff_d1)) +
  geom_line(color = "blue", size = 1) +
  labs(
    title = "Average Party Mean Difference in NOMINATE Dim1 Over Time",
    x = "Year",
    y = "Average Party Mean Difference (Republicans - Democrats)"
  ) +
  theme_minimal()


#count nas for party.mean.diff.d1:
sum(is.na(polar_dat$party.mean.diff.d1))

#remove nas for party.mean.diff.d1:
polar_dat <- polar_dat %>% 
  filter(!is.na(party.mean.diff.d1))

# #how many obs do i have for each state_name? sum count for each state_name and print the whole list:
# polar_dat %>% 
#   group_by(state_name) %>% 
#   summarize(count = n()) %>%
#   print(n= 51)
# 
# # Plotting for each state
# polar_dat %>%
#   ggplot(aes(x = year, y = party.mean.diff.d1)) +
#   geom_line() +
#   geom_smooth() +
#   labs(title = "Party Mean Difference in First Dimension of DW-NOMINATE by Year",
#        x = "Year",
#        y = "Party Mean Difference in First Dimension of DW-NOMINATE") +
#   theme_minimal() +
#   facet_wrap(~ state_name, scales = "free_y")  # Facet by state_name, allowing independent y-axis scales

# # save separate plots for each state
# for (state in unique(polar_dat$state_name)) {
#   # Subset data for the current state
#   state_data <- polar_dat[polar_dat$state_name == state, ]
#   
#   # Create a plot for the current state
#   p <- ggplot(state_data, aes(x = year, y = party.mean.diff.d1)) +
#     geom_line() +
#     geom_smooth() +
#     labs(title = paste("Party Mean Difference in First Dimension of DW-NOMINATE by Year -", state),
#          x = "Year",
#          y = "Party Mean Difference in First Dimension of DW-NOMINATE") +
#     theme_minimal()
#   
#   # Save the plot as a PNG file in the 'plots' folder
#   ggsave(paste0("plots_voteview_pol/", state, ".png"), plot = p)
# }


##################################
## Regression: income inequality on polarisation

data_anes <- read.csv("data/ANES/anes_timeseries_cdf_csv_20220916/anes_timeseries_cdf_csv_20220916.csv")
selected_data <- data_anes[, c("VCF0006a", "VCF0004", "VCF0901a", "VCF0901b", "VCF0112", "VCF0104", "VCF0105a", "VCF0803", "VCF0301", "VCF0140a", "VCF0114", "VCF0127")]
#rename variables:
colnames(selected_data) <- c("id", "year", "state_fips", "state_code", "region", "gender", "race", "ideology_scale", "partisan_scale", "education", "income", "union_member")

# Create a dataframe with the mapping between state_fips and region
state_region_mapping <- selected_data %>%
  distinct(state_fips, region)

gini_data <- read.csv("data/CPS/gini_68_23_df.csv")

# Function to perform min-max normalization
min_max_normalize <- function(x) {
  (x - min(x)) / (max(x) - min(x))
}
# Applying min-max normalization to gini
gini_data$GINI_ACID_BC_SCALED <- min_max_normalize(gini_data$GINI_ACID_BC)

#get list of unique values of STATEFIP:
unique_fips <- unique(gini_data$STATEFIP)

# Get a mapping of FIPS codes to state names
unique_names <- fips(unique_fips, to = "name")

# Create a mapping dataframe with two columns: FIPS and state names
mapping_fips <- data.frame(FIPS = unique_fips, STATE_NAME = unique_names, stringsAsFactors = FALSE)

# Merge 'data_clean' with 'mapping_fips' based on the 'STATEFIP' column
gini_data <- merge(gini_data, mapping_fips, by.x = "STATEFIP", by.y = "FIPS", all.x = TRUE)

gini_data <- merge(gini_data, state_region_mapping, by.x = "STATEFIP", by.y = "state_fips", all.x = TRUE)

#create separate dummies for each region:
gini_data$northeast <- ifelse(gini_data$region == 1, 1, 0)
gini_data$midwest <- ifelse(gini_data$region == 2, 1, 0)
gini_data$south <- ifelse(gini_data$region == 3, 1, 0)
gini_data$west <- ifelse(gini_data$region == 4, 1, 0)

#add column to gini_data with congress number congress = (year - 1789)/2 + 1. round values to lower integer:
gini_data$CONGRESS <- floor((gini_data$YEAR - 1789) / 2) + 1


#merge gini_data and polar_dat by state_name and year:
data <- merge(gini_data, polar_dat, by.x = c("STATE_NAME", "CONGRESS"), by.y = c("state_name", "congress"), all.x = TRUE)

#remove nas for party.mean.diff.d1:
data <- data %>% 
  filter(!is.na(party.mean.diff.d1))

#list of states in data:
unique(data$STATE_NAME)

#how many obs do i have for each state_name? sum count for each state_name and print the whole list:
data %>% 
  group_by(STATE_NAME) %>% 
  summarize(count = n()) %>% 
  print(n= 51)


### RE-DO REGRESSIONS ADDING VARIABLES AND CHANGING FRAMEWORK MAKING IT SIMILAR TO TABLE 3 OF GARAND (2010) (JUST SENATE DATA FROM VOTEVIEW?) 

#
est_feols_all = feols(party.mean.diff.d1 ~ GINI_ACID_BC_SCALED
                      + south + west + northeast
                      | STATEFIP + year, cluster = ~STATEFIP+year, data = data)
est_feols_all

summary(est_feols_all, se = 'hc1') ## robust SEs

#
est_feols_all = feols(dem.mean.d1 ~ GINI_ACID_BC_SCALED
                      + south + west + northeast
                      | STATEFIP + year, cluster = ~STATEFIP+year, data = data)
est_feols_all

summary(est_feols_all, se = 'hc1') ## robust SEs

#
est_feols_all = feols(rep.mean.d1 ~ GINI_ACID_BC_SCALED
                      + south + west + northeast
                      | STATEFIP + year, cluster = ~STATEFIP+year, data = data)
est_feols_all

summary(est_feols_all, se = 'hc1') ## robust SEs


#delete obs for states for which i have less then 20 obs:
cut_data <- data %>% 
  group_by(STATE_NAME) %>% 
  filter(n() >= 20)

#how many obs do i have for each state_name? sum count for each state_name and print the whole list:
cut_data %>% 
  group_by(STATE_NAME) %>% 
  summarize(count = n()) %>% 
  print(n= 51)

#
est_feols_all = feols(party.mean.diff.d1 ~ GINI_ACID_BC_SCALED
                      + south + west + northeast
                      | STATEFIP + year, cluster = ~STATEFIP+year, data = cut_data)
est_feols_all

summary(est_feols_all, se = 'hc1') ## robust SEs

################


#######################
#######################
# CODE COPIED FROM VOTEVIEW WEBSITE  

south <- c(40:49,51,53)
polar_dat <- nom_dat %>% 
  filter(congress>45 & 
           chamber != "President") %>%
  mutate( 
    year = 2*(congress-1) + 1789,
  ) %>%
  group_by(chamber,congress,year) %>% 
  summarize(
    party.mean.diff.d1 = mean(nominate_dim1[party_code==200],na.rm=T) - 
      mean(nominate_dim1[party_code==100],na.rm=T),
    prop.moderate.d1 = mean(abs(nominate_dim1)<0.25,na.rm=T),
    prop.moderate.dem.d1 = mean(abs(nominate_dim1[party_code==100])<0.25,na.rm=T),
    prop.moderate.rep.d1 = mean(abs(nominate_dim1[party_code==200])<0.25,na.rm=T),
    overlap = (sum(nominate_dim1[party_code==200] <
                     max(nominate_dim1[party_code==100],na.rm=T),na.rm=T)  +
                 sum(nominate_dim1[party_code==100] >
                       min(nominate_dim1[party_code==200],na.rm=T),na.rm=T))/
      (sum(!is.na(nominate_dim1[party_code==100]))+
         sum(!is.na(nominate_dim1[party_code==200]))),
    chamber.mean.d1 = mean(nominate_dim1,na.rm=T),
    chamber.mean.d2 = mean(nominate_dim2,na.rm=T),
    dem.mean.d1 = mean(nominate_dim1[party_code==100],na.rm=T),
    dem.mean.d2 = mean(nominate_dim2[party_code==100],na.rm=T),
    rep.mean.d1 = mean(nominate_dim1[party_code==200],na.rm=T),
    rep.mean.d2 = mean(nominate_dim2[party_code==200],na.rm=T),
    north.rep.mean.d1 = mean(nominate_dim1[party_code==200 & 
                                             !(state_icpsr %in% south)],na.rm=T),    
    north.rep.mean.d2 = mean(nominate_dim2[party_code==200 & 
                                             !(state_icpsr %in% south)],na.rm=T),    
    south.rep.mean.d1 = mean(nominate_dim1[party_code==200 & 
                                             (state_icpsr %in% south)],na.rm=T),    
    south.rep.mean.d2 = mean(nominate_dim2[party_code==200 & 
                                             (state_icpsr %in% south)],na.rm=T),    
    north.dem.mean.d1 = mean(nominate_dim1[party_code==100 & 
                                             !(state_icpsr %in% south)],na.rm=T),    
    north.dem.mean.d2 = mean(nominate_dim2[party_code==100 & 
                                             !(state_icpsr %in% south)],na.rm=T),    
    south.dem.mean.d1 = mean(nominate_dim1[party_code==100 & 
                                             (state_icpsr %in% south)],na.rm=T),    
    south.dem.mean.d2 = mean(nominate_dim2[party_code==100 & 
                                             (state_icpsr %in% south)],na.rm=T),    
  ) 

head(polar_dat)

#plot party.mean.diff.d1 by year, not faceted by chamber:
polar_dat %>% 
  ggplot(aes(x=year,y=party.mean.diff.d1)) +
  geom_line() +
  geom_smooth() +
  labs(title="Party Mean Difference in First Dimension of DW-NOMINATE by Year",
       x="Year",
       y="Party Mean Difference in First Dimension of DW-NOMINATE") +
  theme_minimal()
