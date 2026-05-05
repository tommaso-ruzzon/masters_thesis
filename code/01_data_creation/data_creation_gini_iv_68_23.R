rm(list = ls())
  
## IV

library(acid)
library(ggplot2)
library(dineq)
library(ineq)
library(dplyr)

data_cps_original <- read.csv("data/CPS/cps_ipums_clean.csv")

# # Step 1: Select only observations from 1981 to 2016
# data_cps <- data_cps %>% filter(YEAR >= 1981 & YEAR <= 2016)

# Step 2: Initialize the dataset and calculate initial income percentiles

data_start <- data_cps_original %>% filter(YEAR == 1968)
data_start <- data_start %>%
  mutate(
    income_percentile = ntiles.wtd(HHINCOME_INFL, 100, weights = ASECWTH),
    percentile_year = 1968 # Store the year of calculation
  )

# Step 3: Join the percentiles back to the original dataset
data_cps <- data_cps_original %>%
  left_join(select(data_start, SERIAL, income_percentile, percentile_year), by = "SERIAL")

# Step 4: Initialize a while loop to fill NA income_percentile
has_na <- TRUE

while (has_na) {
  # Check if there are any NA values in income_percentile
  has_na <- any(is.na(data_cps$income_percentile))
  
  # Step 5: Loop through each year from 1981 to 2016 in order
  for (year in 1969:2023) {
    # Check if the current year has data
    if (year %in% unique(data_cps$YEAR)) {
      # Filter the dataset for the current year
      data_current_year <- data_cps %>%
        filter(YEAR == year)
      
      # Calculate income percentiles for the current year
      data_current_year <- data_current_year %>%
        mutate(
          income_percentile_temp = ntiles.wtd(HHINCOME_INFL, 100, weights = ASECWTH),
          percentile_year_temp = year  # Store the year of calculation
        )
      
      # Update the main dataset with the newly calculated percentiles
      data_cps <- data_cps %>%
        left_join(
          select(data_current_year, SERIAL, income_percentile_temp, percentile_year_temp),
          by = "SERIAL"
        ) %>%
        mutate(
          income_percentile = coalesce(income_percentile, income_percentile_temp),
          percentile_year = coalesce(percentile_year, percentile_year_temp)
        ) %>%
        select(-income_percentile_temp, -percentile_year_temp)  # Optional: drop the temporary columns
    }
  }
}

# Step 6: Count NAs in income_percentile again
print(sum(is.na(data_cps$income_percentile)))  # Should be 0 if all NAs are filled


# Step 1: Calculate average income by year and income percentile, replacing negatives with NA or zero
avg_income_by_percentile <- data_cps %>%
  group_by(YEAR, income_percentile) %>%
  summarise(avg_income = weighted.mean(pmax(HHINCOME_INFL, 0), w = ASECWTH, na.rm = TRUE), .groups = 'drop')

# Filter for specific income percentiles and create time series plot
avg_income_by_percentile %>%
  filter(income_percentile %in% c(1, 25, 50, 75, 100)) %>%
  ggplot(aes(x = YEAR, y = avg_income, color = factor(income_percentile))) +
  geom_line() +  # Add lines for each percentile
  labs(title = "Average Income by Income Percentile",
       x = "Year",
       y = "Average Income",
       color = "Income Percentile") +
  theme_minimal()  # Use a minimal theme

# Step 2: Calculate income growth by year for each percentile
avg_income_growth <- avg_income_by_percentile %>%
  arrange(income_percentile, YEAR) %>%
  group_by(income_percentile) %>%
  mutate(
    income_growth = (avg_income - lag(avg_income)) / lag(avg_income)  # Calculate growth rate in percentage
  ) %>%
  ungroup()

# Step 1: For each household (SERIAL), find the first available income
data_cps_pred <- data_cps %>%
  group_by(SERIAL) %>%
  mutate(first_income = HHINCOME_INFL[YEAR == percentile_year]) %>%
  ungroup()

# Step 2: Merge with the average income growth data to get the growth for the respective percentile and year
data_cps_pred <- data_cps_pred %>%
  left_join(avg_income_growth %>% select(YEAR, income_percentile, income_growth), 
            by = c("YEAR", "income_percentile"))

# Step 3: Set income growth to NA for each household's first year of reported income
data_cps_pred <- data_cps_pred %>%
  mutate(income_growth = if_else(YEAR == percentile_year, NA_real_, income_growth))

# Step 3: Create the predicted income column
data_cps_pred <- data_cps_pred %>%
  arrange(SERIAL, YEAR) %>%
  group_by(SERIAL) %>%
  mutate(predicted_income = first_income * cumprod(1 + ifelse(is.na(income_growth), 0, income_growth / 100))) %>%
  ungroup()

pred_gini_data <- data_cps_pred %>%
  group_by(YEAR, STATEFIP) %>%
  summarise(
    pred_gini_weighted = ineq(predicted_income, type = "Gini"),
    alpha = epareto(predicted_income[predicted_income >= quantile(predicted_income, 0.90)], method = "mle")$parameters["shape"],
            
    # Calculate inverted Pareto-Lorenz coefficient β = α / (α - 1)
    pred_inv_pareto_lorenz = alpha / (alpha - 1)
  ) %>%
  ungroup() %>%
  select(-alpha)  # Drop the alpha column


gini_data <- read.csv("data/gini_68_23.csv")

# Step 2: Merge the two datasets based on YEAR and STATEFIP
gini_iv_data <- gini_data %>%
  left_join(pred_gini_data, by = c("year" = "YEAR", "state_fips" = "STATEFIP"))

gini_iv_data <- gini_iv_data %>%
  select(year, state, state_fips, gini, gini_weighted, pred_gini_weighted, inv_pareto_lorenz, pred_inv_pareto_lorenz)

write.csv(gini_iv_data, "data/gini_iv_68_23.csv", row.names = FALSE)
