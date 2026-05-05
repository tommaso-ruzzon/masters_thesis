library(dplyr)
library(stringr)
library(tidyverse)
library(cdlTools)
library(fixest)

# Load data
speech_data <- read.csv("data/speech_data_GST_notext.csv")
nominate_data <- read_csv("https://voteview.com/static/data/out/members/HSall_members.csv")
#save and load from local


# put values of state_abbrev (in nominate_data) in a list in alphabetic order.
state_abbrevs <- nominate_data %>% 
  select(state_abbrev) %>% 
  distinct() %>% 
  pull() %>% 
  sort()

# do the same with values of state in speech_data. 
states <- speech_data %>% 
  select(state) %>% 
  distinct() %>% 
  pull() %>% 
  sort()

# keep obs for congresses 97 to 114 and remove obs with state_abbrev "USA":
nominate_data <- nominate_data %>% 
  filter(congress >= 97 & congress <= 114 & state_abbrev != "USA")

# Extract last name and first name from `bioname`
nominate_data <- nominate_data %>%
  mutate(
    lastname = str_extract(bioname, "^[^,]+"),
    firstname_nominate = str_trim(str_extract(bioname, "(?<=,).+"))
  )

# # Convert names to lowercase in `nominate_data`
# nominate_data <- nominate_data %>%
#   mutate(lastname = tolower(lastname),
#          firstname = tolower(firstname))

# # Convert names to lowercase in `nominate_data`
# speech_data_speakers <- speech_data_speakers %>%
#   mutate(lastname = tolower(lastname),
#          firstname = tolower(firstname))


# # Convert the search string to lowercase
# search_string <- 'DICKINSON'
# search_string <- tolower(search_string)
# 
# # Filter speeches_data for rows where `lastname` contains the search string
# filtered_speeches_data <- speech_data_speakers %>%
#   rename(congress = congress_number) %>%
#   mutate(lastname = tolower(lastname)) %>%
#   filter(str_detect(lastname, search_string))

# Function to print type of variable and count of NAs for each column in a data frame
print_variable_info <- function(df) {
  # Loop through each column in the data frame
  for (col_name in colnames(df)) {
    col_data <- df[[col_name]]
    col_type <- class(col_data)  # Get the type of the variable (e.g., numeric, character)
    na_count <- sum(is.na(col_data))  # Count the number of NAs
    cat(col_name, ":", col_type, "| NAs:", na_count, "\n")
  }
}
# 
# # Apply the function to both nominate_data and speech_data
# cat("Nominate Data:\n")
# print_variable_info(nominate_data)
# 
# cat("\nSpeech Data:\n")
# print_variable_info(speech_data)

#remove column district from speech_data:
speech_data <- speech_data %>% 
  select(-district)


# Rename columns in speech_data
speech_data <- speech_data %>%
  rename(congress = congress_number,
         firstname_speech = firstname,)

# Rename columns in nominate_data
nominate_data <- nominate_data %>%
  rename(state = state_abbrev,
         party = party_code)

# Standardize chamber values
nominate_data <- nominate_data %>%
  mutate(chamber = case_when(
    chamber == "House" ~ "H",
    chamber == "Senate" ~ "S",
    TRUE ~ chamber
  ))

# Standardize chamber values
nominate_data <- nominate_data %>%
  mutate(party = case_when(
    party == 100 ~ "D",
    party == 200 ~ "R",
    party == 328 ~ "I",
    TRUE ~ as.character(party)  # Convert the fallback value to a character
  ))

party_counts_nominate <- nominate_data %>%
  group_by(party) %>%
  count()
party_counts_speech <- speech_data %>%
  group_by(party) %>%
  count()
print(party_counts_nominate)
print(party_counts_speech)

# Filter speech_data for only Democratic (D) and Republican (R) parties
speech_data <- speech_data %>%
  filter(party %in% c("D", "R"))

# Filter nominate_data for only Democratic (D) and Republican (R) parties
nominate_data <- nominate_data %>%
  filter(party %in% c("D", "R"))

# matched_data_lastname <- merge(nominate_data, speech_data_speakers, 
#                                by = c('lastname', 'congress', 'chamber', 'state'), 
#                                all = TRUE)

# # Filter rows where firstname.x and firstname.y do not match exactly
# different_firstnames <- subset(matched_data_lastname, firstname.x != firstname.y)
# 
# # Use mapply to check for substring matches between firstname.x and firstname.y
# unmatched_firstnames <- subset(different_firstnames, 
#                                !(mapply(grepl, firstname.x, firstname.y) | 
#                                    mapply(grepl, firstname.y, firstname.x)))
# 
# # Keep only unique combinations of lastname, firstname.x, and firstname.y
# unique_unmatched_firstnames <- unmatched_firstnames %>%
#   distinct(lastname, firstname.x, firstname.y)

name_variations <- tribble(
  ~lastname, ~name1, ~name2,
  "archer", "william reynolds, jr.", "bill",
  "barrett", "william e.", "bill",
  "bishop", "michael dean", "mike",
  "bliley", "thomas jerome, jr.", "tom",
  "brownback", "sam dale", "samuel",
  "bunning", "james paul david", "jim",
  "camp", "david lee", "dave",
  "campbell", "thomas j.", "tom",
  "carson", "andré", "andre",
  "clay", "william lacy, jr.", "wm.",
  "coelho", "tony", "anthony",
  "cohen", "stephen", "steve",
  "cooper", "james hayes shofner", "jim",
  "crawford", "rick", "eric",
  "davis", "jim", "james",
  "delahunt", "bill", "william",
  "demint", "james w.", "jim",
  "dold", "robert", "bob",
  "emmer", "thomas earl ii", "tom",
  "enyart", "bill", "william",
  "espy", "alphonso michael (mike)", "albert",
  "fleischmann", "chuck", "charles",
  "franks", "robert douglas", "bob",
  "goodlatte", "robert william", "bob",
  "grijalva", "raúl m.", "raul",
  "heck", "joe", "joseph",
  "hinojosa", "rubén", "ruben",
  "honda", "mike", "michael",
  "inglis", "robert durden", "bob",
  "johnson", "hank", "henry",
  "labrador", "raúl r.", "raul",
  "lantos", "thomas peter", "tom",
  "latham", "thomas", "tom",
  "loebsack", "dave", "david",
  "macarthur", "thomas charles", "tom",
  "marino", "thomas a.", "tom",
  "marshall", "jim", "james",
  "mcdermott", "james a.", "jim",
  "otter", "c. l. (butch)", "c.l.",
  "pascrell", "william j., jr.", "bill",
  "perriello", "tom", "thomas",
  "reed", "thomas w. ii", "tom",
  "rehberg", "denny", "dennis",
  "renacci", "jim", "james",
  "richardson", "bill", "william",
  "rigell", "e. scott", "edward",
  "riley", "robert", "bob",
  "ross", "michael avery", "mike",
  "roukema", "margaret scafati", "marge",
  "sali", "william", "bill",
  "sanford", "mark", "marshall",
  "scarborough", "charles joseph", "joe",
  "schaffer", "robert w.", "bob",
  "schilling", "bobby", "robert",
  "serrano", "josé e.", "jose",
  "shows", "clifford ronald", "ronnie",
  "shuster", "e. g. (bud)", "elmer",
  "space", "zack", "zachary",
  "stabenow", "deborah ann", "debbie",
  "tauzin", "wilbert joseph (billy)", "william",
  "thompson", "michael", "mike",
  "trott", "david a.", "dave",
  "turner", "jim", "james",
  "watts", "julius caesar, jr. (j. c.)", "j.c.",
  "wilson", "charlie", "charles"
)
# Function to check if two names match based on the lookup table
check_name_match <- function(lastname, name1, name2, name_variations) {
  # Convert names to lower case for case-insensitive comparison
  lastname <- tolower(lastname)
  name1 <- tolower(name1)
  name2 <- tolower(name2)
  
  # Filter variations by lastname
  variations <- name_variations %>%
    filter(tolower(lastname) == tolower(lastname))
  
  # If no variations exist for this lastname, return FALSE
  if (nrow(variations) == 0) {
    return(FALSE)
  }
  
  # Convert names to lower case for case-insensitive comparison
  variations$name1 <- tolower(variations$name1)
  variations$name2 <- tolower(variations$name2)
  
  # Check if name1 matches name1 or name2 in variations
  name1_match <- name1 %in% c(variations$name1, variations$name2)
  # Check if name2 matches name1 or name2 in variations
  name2_match <- name2 %in% c(variations$name1, variations$name2)
  
  # Return TRUE if both names match
  return(name1_match && name2_match)
}



# Function to safely check if one string is contained in another
# safe_grepl <- function(pattern, x) {
#   if (is.na(pattern) || is.na(x)) return(FALSE)
#   grepl(pattern, x, ignore.case = TRUE)
# }

# Merge data and apply filtering directly: takes too long
matched_data_final <- merge(speech_data, nominate_data, 
                            by = c('lastname', 'congress', 'chamber', 'state', 'party'), 
                            all = TRUE) %>%
  filter(mapply(check_name_match, lastname, firstname_nominate, firstname_speech, MoreArgs = list(name_variations = name_variations)) |
           (tolower(firstname_speech) == tolower(firstname_nominate)) | 
           mapply(grepl, firstname_speech, firstname_nominate, ignore.case = TRUE) | 
           mapply(grepl, firstname_nominate, firstname_speech, ignore.case = TRUE)) %>%
  # Select desired columns
  select(speech_id, speakerid, congress, chamber, state, year, date, lastname, firstname_speech, firstname_nominate, gender, party, icpsr, state_icpsr, district_code, nominate_dim1, nominate_dim2, nominate_log_likelihood, nominate_geo_mean_probability, nominate_number_of_votes, nominate_number_of_errors, conditional, nokken_poole_dim1, nokken_poole_dim2, char_count, word_count)

matched_data_temp <- merge(speech_data, nominate_data, 
                           by = c('lastname', 'congress', 'chamber', 'state', 'party'), 
                           all = TRUE)

#find rows that were in speech_data but not in matched_data_final by looking at speech_id
not_matched <- matched_data_temp %>%
  filter(!(speech_id %in% matched_data_final$speech_id)) %>% # add removing duplicates by bioname:
  distinct(bioname, .keep_all = TRUE)

cat("matched_data_final:\n")
print_variable_info(matched_data_final)

#show rows for any duplicate speech_id:
duplicates <- matched_data_final %>%
  group_by(speech_id) %>%
  filter(n() > 1)

matched_data_final <- matched_data_final %>%
  filter(!is.na(nominate_dim1)) %>%
  mutate(moderate_speaker = ifelse(abs(nominate_dim1) < 0.25, 1, 0))

#save df
write.csv(matched_data_final, "data/matched_speech_vv_notext.csv", row.names = FALSE)

speech_data_textonly <- read.csv("data/speech_data_GST_textonly.csv")

#merge matched_data_final with speech_data_textonly by speech_id
matched_data_text <- merge(matched_data_final, speech_data_textonly, by = "speech_id", all.x = TRUE)

write.csv(matched_data_text, "data/matched_speech_vv.csv", row.names = FALSE)
