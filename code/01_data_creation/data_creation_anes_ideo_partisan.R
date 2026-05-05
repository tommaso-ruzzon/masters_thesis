rm(list = ls())

data_anes <- read.csv("data/ANES/anes_timeseries_cdf_csv_20220916/anes_timeseries_cdf_csv_20220916.csv")

# I want to keep only some variables:
selected_data <- data_anes[, c("VCF0006a", "VCF0004", "VCF0901a", "VCF0901b", "VCF0112", "VCF0104", "VCF0105a", "VCF0803", "VCF0301", "VCF0140a", "VCF0114", "VCF0127", "VCF0009z")]
#rename variables:
colnames(selected_data) <- c("id", "year", "state_fips", "state_code", "region", "gender", "race", "ideology_scale", "partisan_scale", "education", "income", "union_member", "weight")
#ideology goes from strongly liberal to strongly conservative, party goes from strong democrat to strong republican.

#VCF0803 LIBERAL-CONSERVATIVE SCALE
# Question:
# ALL YEARS EXC. 2000 TELEPHONE,2002:
#   We hear a lot of talk these days about liberals and conservatives. Here
# is (1972,1974: I’m going to show you) a 7-point scale on which the
# political views that people might hold are arranged from extremely
# liberal to extremely conservative.
# Where would you place yourself on this scale, or haven’t you thought
# much about this? (7-POINT SCALE SHOWN TO R)
# 2000 TELEPHONE:
#   When it comes to politics, do you usually think of yourself as extremely
# liberal, liberal, slightly liberal, moderate or middle of the road,
# slightly conservative, extremely conservative, or haven’t you thought
# much about this?
#   2002:
#   We hear a lot of talk these days about liberals and conservatives. When
# it comes to politics, do you usually think of yourself as extremely
# liberal, liberal, slightly liberal, moderate or middle of the road,
# slightly conservative, extremely conservative, or haven’t you thought
# much about this?
# Answer:
# 1. Extremely liberal
# 2. Liberal
# 3. Slightly liberal
# 4. Moderate, middle of the road
# 5. Slightly conservative
# 6. Conservative
# 7. Extremely conservative
# 9. DK; haven’t thought much about it

# VCF0301 PARTY IDENTIFICATION OF RESPONDENT- 7-POINT
# SCALE
# Question: 
# Generally speaking, do you usually think of yourself as a Republican,
# a Democrat, an Independent, or what? (IF REPUBLICAN OR DEMOCRAT)
# Would you call yourself a strong (REP/DEM) or a not very strong
# (REP/DEM)? (IF INDEPENDENT, OTHER [1966 AND LATER:] OR NO PREFERENCE;
#             2008: OR DK)
# Do you think of yourself as closer to the Republican or Democratic party?
#Answer:
# 1. Strong Democrat
# 2. Weak Democrat
# 3. Independent - Democrat
# 4. Independent - Independent
# 5. Independent - Republican
# 6. Weak Republican
# 7. Strong Republican

subset_data <- selected_data[!is.na(selected_data$ideology_scale),]
subset_data <- subset_data[subset_data$ideology_scale != 0,]
subset_data <- subset_data[subset_data$ideology_scale != 9,]
subset_data <- subset_data[subset_data$partisan_scale != 0,]
subset_data <- subset_data[subset_data$state_fips != 0,]
subset_data <- subset_data[subset_data$state_code != 99,]
subset_data <- subset_data[subset_data$region != 0,]
subset_data <- subset_data[subset_data$education != 9,]
subset_data <- subset_data[subset_data$education != 8,]
subset_data <- subset_data[subset_data$gender != 3,]
subset_data <- subset_data[subset_data$gender != 0,]
subset_data <- subset_data[subset_data$income != 0,]
subset_data <- subset_data[subset_data$race != 9,]
subset_data <- subset_data[subset_data$union_member != 0,]

subset_data$ideology_scale <- subset_data$ideology_scale - 1
subset_data$education <- subset_data$education - 1
subset_data$partisan_scale <- subset_data$partisan_scale - 1
subset_data$income <- subset_data$income - 1
subset_data$union_member <- ifelse(subset_data$union_member == 2, 0, subset_data$union_member)


#create gender_dummy variable (1 for female):
subset_data$female <- ifelse(subset_data$gender == 2, 1, 0)

#create separate variables for each region, taking value 1 if the respondent is from that region:
subset_data$northeast <- ifelse(subset_data$region == 1, 1, 0)
subset_data$midwest <- ifelse(subset_data$region == 2, 1, 0)
subset_data$south <- ifelse(subset_data$region == 3, 1, 0)
subset_data$west <- ifelse(subset_data$region == 4, 1, 0)

#create separate variables for each race, taking value 1 if the respondent is of that race:
subset_data$white <- ifelse(subset_data$race == 1, 1, 0)
subset_data$black <- ifelse(subset_data$race == 2, 1, 0)
subset_data$asian <- ifelse(subset_data$race == 3, 1, 0)
subset_data$hispanic <- ifelse(subset_data$race == 5, 1, 0)

write.csv(subset_data, "data/anes_ideo_partisan.csv", row.names = FALSE)