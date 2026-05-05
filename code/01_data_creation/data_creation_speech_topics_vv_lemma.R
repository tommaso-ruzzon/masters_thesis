rm(list=ls())

# TOPIC - SENTIMENT (DATA PREPARATION)

# Plot effects of covariates on topics
plot(effectEstimate, covariate = "party", topics = c(1, 2, 3),
     model = model, method = "difference",
     cov.value1 = "Democrat", cov.value2 = "Republican",
     xlab = "More Republican ... More Democrat")


matched_data <- read.csv("data/matched_speech_vv_clean_filtered.csv")

processed <- readRDS("data/stm_processed.rds")

out <- readRDS("data/stm_out_lt5.rds")

docs_removed_1 <- processed$docs.removed
docs_removed_2 <- out$docs.removed

docs_removed_all <- union(docs_removed_1, docs_removed_2)

common_docs <- intersect(docs_removed_1, docs_removed_2)
# View(matched_data[common_docs, ])
# 
# View(matched_data[docs_removed_1, ])
# 
# View(matched_data[docs_removed_2, ])

# # Filter rows where `clean_speech` contains 2 or fewer non-space characters
# short_phrases <- matched_data[grepl("^\\s*\\S\\s*\\S?\\s*$", matched_data$clean_speech), ]
# 
# # View the filtered rows
# View(short_phrases)

matched_data_stm <- matched_data[-docs_removed_all, ]

# short_speeches <- matched_data_stm[nchar(matched_data_stm$clean_speech) < 4, ]

matched_data_stm <- matched_data_stm[-277, ] #doing this because i need matched_data to be one rows shorter and i don't know which row to remove. this should work anyway

# # Output most representative documents for a particular topic and metadata.
# topic_speeches <- findThoughts(model, texts = matched_data_stm$clean_speech, 
#                                n = 1000, 
#                                topics = 2,
#                                thresh = 0.7)
# 
# # Extract the index for Topic 2
# topic_index <- topic_speeches$index$`Topic 2`
# 
# # View the corresponding rows in matched_data_stm
# View(matched_data_stm[topic_index, ])
# 
# topic_speeches <- findThoughts(model, texts = matched_data_stm$clean_speech,
#                                n = 1000,
#                                topics = 2,
#                                where = state=="ID" & congress == 100 & party == "D" & Topic2>.05,
#                                meta = matched_data_stm)
# 
# topic_index <- topic_speeches$index$`Topic 2`
# topic_index <- na.omit(topic_index)
# View(matched_data_stm[topic_index, ])
# 
# topic_speeches <- findThoughts(model, texts = matched_data_stm$clean_speech, 
#                                n = 1000, 
#                                topics = 8,
#                                where = state=="CA" & year == 2008 & party == "D" & Topic8>.05,
#                                meta = matched_data_stm)
# 
# topic_index <- topic_speeches$index$`Topic 8`
# topic_index <- na.omit(topic_index)
# View(matched_data_stm[topic_index, ])
# 
# topic_speeches <- findThoughts(model, texts = matched_data_stm$clean_speech, 
#                                n = 1000, 
#                                topics = 9,
#                                where = state=="CA" & year == 2008 & party == "D" & Topic9>.05,
#                                meta = matched_data_stm)
# 
# topic_index <- topic_speeches$index$`Topic 9`
# topic_index <- na.omit(topic_index)
# View(matched_data_stm[topic_index, ])


# # All data
# all_counts <- matched_data_stm %>%
#   group_by(state, year) %>%
#   summarise(
#     num_speeches = n_distinct(speech_id),
#     num_speakers = n_distinct(speakerid),
#     num_republicans = sum(party == "R", na.rm = TRUE),
#     num_democrats = sum(party == "D", na.rm = TRUE)
#   ) %>%
#   ungroup() %>%
#   mutate(both_parties = num_republicans > 0 & num_democrats > 0)

# all state-year combinations have speeches from both parties


rm(list=setdiff(ls(), c("matched_data_stm", "model")))

# in a loop, for each combination of state and congress, find thoughts above a certain threshold
# of topic prevalence. Then I save the speechid for the relevant speeches.
# could group topics in two macrogroups "economic" and "social" so I have more documents that are relevant

# Get unique combinations of state, year, and party from matched_data_stm
unique_combinations <- matched_data_stm %>%
  select(state, congress, party) %>%
  distinct()


## ECONOMIC MACROTOPIC
# Initialize an empty list to store topic indexes
all_topic_indexes <- list()

# Loop through each unique combination
for (i in 1:nrow(unique_combinations)) {
  state_value <- unique_combinations$state[i]
  congress_value <- unique_combinations$congress[i]
  party_value <- unique_combinations$party[i]
  
  print(congress_value)
  
  # Find thoughts for Topic 2
  topic_speeches_2 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                   n = 1000, 
                                   topics = 2,
                                   where = state == state_value & congress == congress_value & 
                                     party == party_value & Topic2 > .05,
                                   meta = matched_data_stm)
  
  # Get and clean topic index for Topic 2
  topic_index_2 <- na.omit(topic_speeches_2$index$`Topic 2`)
  
  # Find thoughts for Topic 8
  topic_speeches_8 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                   n = 1000, 
                                   topics = 8,
                                   where = state == state_value & congress == congress_value & 
                                     party == party_value & Topic8 > .05,
                                   meta = matched_data_stm)
  
  # Get and clean topic index for Topic 8
  topic_index_8 <- na.omit(topic_speeches_8$index$`Topic 8`)
  
  # Find thoughts for Topic 9
  topic_speeches_9 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                   n = 1000, 
                                   topics = 9,
                                   where = state == state_value & congress == congress_value & 
                                     party == party_value & Topic9 > .05,
                                   meta = matched_data_stm)
  
  # Get and clean topic index for Topic 9
  topic_index_9 <- na.omit(topic_speeches_9$index$`Topic 9`)
  
  # Create a union of all topic indexes for the current combination
  combined_indexes <- union(union(topic_index_2, topic_index_8), topic_index_9)
  
  # Append combined indexes to the list
  all_topic_indexes[[i]] <- combined_indexes
}

# Combine all topic indexes into a single vector
all_topic_indexes_economic <- unlist(all_topic_indexes)

speeches_economic <- matched_data_stm[all_topic_indexes_economic, ]

write.csv(speeches_economic, "data/speeches_topic_economic.csv", row.names = FALSE)



# plot(model, type = "perspectives", topics = 16)


## SOCIAL MACROTOPIC
# Initialize an empty list to store topic indexes
all_topic_indexes <- list()

# Loop through each unique combination
# Loop through each unique combination
for (i in 1:nrow(unique_combinations)) {
  state_value <- unique_combinations$state[i]
  congress_value <- unique_combinations$congress[i]
  party_value <- unique_combinations$party[i]
  
  print(congress_value)
  
  # Find thoughts for Topic 11
  topic_speeches_11 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                    n = 1000, 
                                    topics = 11,
                                    where = state == state_value & congress == congress_value & 
                                      party == party_value & Topic11 > .05,
                                    meta = matched_data_stm)
  
  # Get and clean topic index for Topic 11
  topic_index_11 <- na.omit(topic_speeches_11$index$`Topic 11`)
  
  # Find thoughts for Topic 13
  topic_speeches_13 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                    n = 1000, 
                                    topics = 13,
                                    where = state == state_value & congress == congress_value & 
                                      party == party_value & Topic13 > .05,
                                    meta = matched_data_stm)
  
  # Get and clean topic index for Topic 13
  topic_index_13 <- na.omit(topic_speeches_13$index$`Topic 13`)
  
  # Find thoughts for Topic 16
  topic_speeches_16 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                    n = 1000, 
                                    topics = 16,
                                    where = state == state_value & congress == congress_value & 
                                      party == party_value & Topic16 > .05,
                                    meta = matched_data_stm)
  
  # Get and clean topic index for Topic 16
  topic_index_16 <- na.omit(topic_speeches_16$index$`Topic 16`)
  
  # Find thoughts for Topic 19
  topic_speeches_19 <- findThoughts(model, texts = matched_data_stm$clean_speech, 
                                    n = 1000, 
                                    topics = 19,
                                    where = state == state_value & congress == congress_value & 
                                      party == party_value & Topic19 > .05,
                                    meta = matched_data_stm)
  
  # Get and clean topic index for Topic 19
  topic_index_19 <- na.omit(topic_speeches_19$index$`Topic 19`)
  
  # Create a union of all topic indexes for the current combination
  combined_indexes <- union(union(union(topic_index_11, topic_index_13), topic_index_16), topic_index_19)
  
  # Append combined indexes to the list
  all_topic_indexes[[i]] <- combined_indexes
}

# Combine all topic indexes into a single vector
all_topic_indexes_social <- unlist(all_topic_indexes)

speeches_social <- matched_data_stm[all_topic_indexes_social, ]

write.csv(speeches_social, "data/speeches_topic_social.csv", row.names = FALSE)

############################################

#################################
#################################

rm(list=ls())

library(dplyr)

speeches_economic <- read.csv("data/speeches_topic_economic.csv")

# here I could remove short speeches (less than 3 words for example)
# but I think it doesn't make much sense as sentiment is randomized anyway

all_counts_economic <- speeches_economic %>%
  group_by(state, congress) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(valid_combinations = num_republicans > 9 & num_democrats > 9)

# Step 2: Identify the state-congress combinations where valid_combinations is TRUE
valid_combinations_economic <- all_counts_economic %>%
  filter(valid_combinations) %>%
  select(state, congress)

filtered_speeches_economic <- speeches_economic %>%
  semi_join(valid_combinations_economic, by = c("state", "congress"))



speeches_social <- read.csv("data/speeches_topic_social.csv")


all_counts_social <- speeches_social %>%
  group_by(state, congress) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(valid_combinations = num_republicans > 9 & num_democrats > 9)

# Step 2: Identify the state-congress combinations where valid_combinations is TRUE
valid_combinations_social <- all_counts_social %>%
  filter(valid_combinations) %>%
  select(state, congress)

filtered_speeches_social <- speeches_social %>%
  semi_join(valid_combinations_social, by = c("state", "congress"))


# Step 1: Get the union of speech_ids
economic_ids <- unique(filtered_speeches_economic$speech_id)
social_ids <- unique(filtered_speeches_social$speech_id)
union_ids <- unique(c(economic_ids, social_ids))


# I will use lemmatized speeches for sentiment analysis, not the stemmed version I used for stm
lemma_speeches <- read.csv("data/matched_speech_vv_lemma.csv") # !!! this is actually not filtered 
# (I don't filter out congress-state combinations for which I only have either Dem or Rep speeches: 
# this should probably be done for safety, but here it's not an issue because the final ids I keep 
# are a subset of the speeches that went into the topic model, which were filtered)


# Step 2: Filter lemma_speeches to keep only rows with those speech_ids
filtered_lemma_speeches <- lemma_speeches[lemma_speeches$speech_id %in% union_ids, ] %>%
  mutate(
    economic = ifelse(speech_id %in% economic_ids, 1, 0),
    social = ifelse(speech_id %in% social_ids, 1, 0)
  )

write.csv(filtered_lemma_speeches, "data/speech_topics_vv_lemma.csv", row.names = FALSE)
