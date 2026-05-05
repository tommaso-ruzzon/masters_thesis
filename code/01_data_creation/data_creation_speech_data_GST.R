library(dplyr)
library(progress)

# Define the function to read speeches from a single speech file and add congress number
read_speeches <- function(speech_file) {
  # Extract the congress number from the file name
  congress_number <- as.integer(sub(".*speeches_(\\d+)\\.txt", "\\1", speech_file))
  
  # Define the output file path for the converted file
  converted_file <- paste0(tempfile(), ".txt")

  # onvert the file encoding from UTF-8 to UTF-8 with the "-c" option to skip problematic characters
  system(paste("iconv", speech_file, "-f UTF-8 -t UTF-8 -c >", converted_file))

  # Read the speeches file
  speeches <- read.delim(converted_file, header = TRUE, sep = "|", quote = "", comment= "", encoding="UTF-8", stringsAsFactors = FALSE)

  # Extract the speech IDs and texts
  speeches$speech_id <- as.integer(speeches$speech_id)
  speeches$congress_number <- congress_number
  
  # Return the speeches data frame
  return(speeches)
}

# Define the directory containing the files
directory <- "data/hein-daily/"

# List all speech files
speech_files <- list.files(directory, pattern = "speeches_.*\\.txt", full.names = TRUE)

# Create a progress bar
pb <- progress_bar$new(
  format = "  Reading speeches [:bar] :percent eta: :eta",
  total = length(speech_files), clear = FALSE, width = 60
)

# Initialize an empty data frame to hold all the speeches
all_speeches <- data.frame()

# Loop through each speech file and read the speeches
for (speech_file in speech_files) {
  # Update the progress bar
  pb$tick()
  
  # Read the speeches in the current file
  speeches <- read_speeches(speech_file)
  
  # Append the speeches to the all_speeches data frame
  all_speeches <- bind_rows(all_speeches, speeches)
}

# Calculate the total number of speeches
total_speeches <- nrow(all_speeches)

# Summarize the number of speeches for each congress
congress_speech_counts <- all_speeches %>%
  group_by(congress_number) %>%
  summarize(total_speeches = n())

# Print the total number of speeches
print(paste("Total number of speeches:", total_speeches))

# Print the number of speeches for each congress
print(congress_speech_counts)


# # Check for NAs in the dataframe
# na_indices <- which(is.na(all_speeches), arr.ind = TRUE)
# 
# # If there are NAs, subset the dataframe to view them
# if (length(na_indices) > 0) {
#   na_subset <- all_speeches[na_indices[,1], ]
# } else {
#   print("No NAs found in the dataframe.")
# }

#remove nas from all_speeches:
all_speeches <- all_speeches[complete.cases(all_speeches), ]

summary(all_speeches)

#save in csv:
write.csv(all_speeches, file = "data/all_speeches.csv", row.names = FALSE)

#################

library(dplyr)

directory <- "data/hein-daily/"


# List of congress numbers
congress_numbers <- 97:114  # Assuming you have congresses 97 to 99

# Initialize an empty list to store merged data
merged_data <- list()

# Loop through each congress number
for (congress_num in congress_numbers) {
  # Format congress number with leading zero if necessary
  congress_num_formatted <- sprintf("%03d", congress_num)
  
  # Read description file
  descr_file <- paste0(directory, "descr_", congress_num_formatted, ".txt")
  descr_data <- read.table(descr_file, sep = "|", header = TRUE, quote = "", comment = "", encoding = "UTF-8", stringsAsFactors = FALSE)
  
  # Read SpeakerMap file
  map_file <- paste0(directory, congress_num_formatted, "_SpeakerMap.txt")
  map_data <- read.table(map_file, sep = "|", header = TRUE, quote = "", comment = "", encoding = "UTF-8", stringsAsFactors = FALSE)

  merged <- merge(map_data,
                  descr_data[, c("speech_id", "date", "char_count", "word_count")],
                  by = "speech_id", all.x = TRUE)
    
  # Store merged data in the list
  merged_data[[congress_num]] <- merged
}

# Convert merged_data to a single dataframe
merged_df <- bind_rows(merged_data)

#remove from memory
rm(list=setdiff(ls(), "merged_df"))

# Merge merged_df with all_speeches
all_speeches <- read.csv("data/all_speeches.csv")
speech_data <- merge(merged_df, all_speeches, by = "speech_id", all.x = TRUE)
# 2585807 obs

rm(list=setdiff(ls(), "speech_data"))

speech_data$year <- substr(speech_data$date, 1, 4)

# Reorder the columns
speech_data <- speech_data %>%
  select(speech_id, speech, congress_number, year, date, speakerid, lastname, firstname, chamber, state, gender, party, district, nonvoting, char_count, word_count)

# Calculate the total number of speeches
total_speeches <- nrow(speech_data)

# Summarize the number of speeches for each congress
congress_speech_counts <- speech_data %>%
  group_by(congress_number) %>%
  summarize(total_speeches = n())

# Print the total number of speeches
print(paste("Total number of speeches:", total_speeches))

# Print the number of speeches for each congress
print(congress_speech_counts)
#          congress_number total_speeches
# 1              97         202054
# 2              98         201199
# 3              99         201888
# 4             100         192047
# 5             101         166895
# 6             102         162471
# 7             103         159939
# 8             104         193358
# 9             105         141235
# 10             106         141357
# 11             107         116866
# 12             108         127981
# 13             109         117131
# 14             110         130093
# 15             111          94641
# 16             112          91060
# 17             113          77621
# 18             114          67971

write.csv(speech_data, file = "data/speech_data_GST.csv", row.names = FALSE)

#drop column "speech":
speech_data_notext = subset(speech_data, select = -speech)

write.csv(speech_data_notext, file = "data/speech_data_GST_notext.csv", row.names = FALSE)

speech_data <- read.csv("data/speech_data_GST.csv")

# only keep cols speech_id and speech
speech_data_textonly <- speech_data[, c("speech_id", "speech")]

write.csv(speech_data_textonly, file = "data/speech_data_GST_textonly.csv", row.names = FALSE)

########################
## ANALYSIS

library(dplyr)

# speech_data <- read.csv("data/speech_data_GST.csv")

speech_data_notext <- read.csv("data/speech_data_GST_notext.csv")

summary(speech_data_notext)

# All data
all_counts <- speech_data_notext %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup()

# Senate data
senate_counts <- speech_data_notext %>%
  filter(chamber == "S") %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup()

# House data
house_counts <- speech_data_notext %>%
  filter(chamber == "H") %>%
  group_by(state, year) %>%
  summarise(
    num_speeches = n_distinct(speech_id),
    num_speakers = n_distinct(speakerid),
    num_republicans = sum(party == "R", na.rm = TRUE),
    num_democrats = sum(party == "D", na.rm = TRUE)
  ) %>%
  ungroup()

# Store results in a dictionary
result_dict <- list(
  all = all_counts,
  senate = senate_counts,
  house = house_counts
)

summary(all_counts)
summary(senate_counts)
summary(house_counts)
