rm(list=ls())

library(dplyr)

#
matched_data <- read.csv("data/matched_speech_vv_clean_filtered.csv")

# matched_data_1 <- matched_data %>% select(-clean_speech)

#select only necessary columns:
matched_data <- matched_data %>%
  select(speakerid, congress, chamber, state, party, moderate_speaker, nominate_dim1, nokken_poole_dim1, clean_speech)

# # Step 1: Group by speakerid, year, and state and check for unique values of chamber and party
# check_consistency <- matched_data %>%
#   group_by(speakerid, congress, state) %>%
#   summarise(
#     chamber_unique = n_distinct(chamber),
#     party_unique = n_distinct(party)
#   ) %>%
#   filter(chamber_unique > 1 | party_unique > 1)  # Keep only inconsistent groups
# 


# Step 1: Group, summarise, and then add 'id' as the first column
grouped_data <- matched_data %>%
  group_by(speakerid, congress, state) %>%
  summarise(
    chamber = first(chamber),
    party = first(party),
    moderate_nominate = first(moderate_speaker),
    nominate_dim1 = first(nominate_dim1),
    nokken_poole_dim1 = first(nokken_poole_dim1),
    concat_speech = paste(clean_speech, collapse = " ")
  ) %>%
  ungroup()

# print first 500 character of first row for long_speech
print(substr(grouped_data$concat_speech[789], 1, 500))

# duplicates <- grouped_data %>%
#   group_by(speakerid) %>%
#   filter(n() > 1) %>%
#   ungroup()

#grouped_data_1 <- grouped_data %>% select(-concat_speech)

write.csv(grouped_data, "data/speaker_congress_nom.csv", row.names = FALSE)

# remove concat_speech:
grouped_data <- grouped_data %>% select(-concat_speech)

write.csv(grouped_data, "data/speaker_congress_nom_notext.csv", row.names = FALSE)

