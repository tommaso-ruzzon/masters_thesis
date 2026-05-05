#https://api.census.gov/data_clean/1996/cps/basic/dec?get=GTCO,HRHHID,HUFAMINC,HWHHWGT&for=state:*&key=2078be51bffb252e67bdf784a2f857c939227d0c

library(cdlTools)
library(jsonlite)

################### Translate FAMINC codes ###################

# the following is copied from https://cps.ipums.org/cps-action/variables/FAMINC#codes_section > inspect element > sources
mapping_data <- '[{
            "id": 8862481,
            "label": "Under $5,000",
            "indent": 0,
            "code": "100",
            "general": false
        }, {
            "id": 8862482,
            "label": "Under $1,000",
            "indent": 1,
            "code": "110",
            "general": false
        }, {
            "id": 8862483,
            "label": "Under $500",
            "indent": 2,
            "code": "111",
            "general": false
        }, {
            "id": 8862484,
            "label": "$500 - 999",
            "indent": 2,
            "code": "112",
            "general": false
        }, {
            "id": 8862485,
            "label": "$1,000 - 1,999",
            "indent": 1,
            "code": "120",
            "general": false
        }, {
            "id": 8862486,
            "label": "$1,000 - 1,499",
            "indent": 2,
            "code": "121",
            "general": false
        }, {
            "id": 8862487,
            "label": "$1,500-1,999",
            "indent": 2,
            "code": "122",
            "general": false
        }, {
            "id": 8862488,
            "label": "$2,000 - 2,999",
            "indent": 1,
            "code": "130",
            "general": false
        }, {
            "id": 8862489,
            "label": "$2,000 - 2,499",
            "indent": 2,
            "code": "131",
            "general": false
        }, {
            "id": 8862490,
            "label": "$2,500 - 2,999",
            "indent": 2,
            "code": "132",
            "general": false
        }, {
            "id": 8862491,
            "label": "$3,000 - 3,999",
            "indent": 1,
            "code": "140",
            "general": false
        }, {
            "id": 8862492,
            "label": "$3,000 - 3,499",
            "indent": 2,
            "code": "141",
            "general": false
        }, {
            "id": 8862493,
            "label": "$3,500 - 3,999",
            "indent": 2,
            "code": "142",
            "general": false
        }, {
            "id": 8862494,
            "label": "$4,000 - 4,999",
            "indent": 1,
            "code": "150",
            "general": false
        }, {
            "id": 8862495,
            "label": "$5,000 - 7,999",
            "indent": 0,
            "code": "200",
            "general": false
        }, {
            "id": 8862496,
            "label": "$5,000 - 7,499",
            "indent": 1,
            "code": "210",
            "general": false
        }, {
            "id": 8862497,
            "label": "$5,000 - 5,999",
            "indent": 1,
            "code": "220",
            "general": false
        }, {
            "id": 8862498,
            "label": "$6,000 - 7,999",
            "indent": 1,
            "code": "230",
            "general": false
        }, {
            "id": 8862499,
            "label": "$6,000 - 7,499",
            "indent": 2,
            "code": "231",
            "general": false
        }, {
            "id": 8862500,
            "label": "$6,000 - 6,999",
            "indent": 2,
            "code": "232",
            "general": false
        }, {
            "id": 8862501,
            "label": "$7,000 - 7,499",
            "indent": 2,
            "code": "233",
            "general": false
        }, {
            "id": 8862502,
            "label": "$7,000 - 7,999",
            "indent": 2,
            "code": "234",
            "general": false
        }, {
            "id": 8862503,
            "label": "$7,500 - 9,999",
            "indent": 0,
            "code": "300",
            "general": false
        }, {
            "id": 8862504,
            "label": "$7,500 - 7,999",
            "indent": 1,
            "code": "310",
            "general": false
        }, {
            "id": 8862505,
            "label": "$8,000 - 8,499",
            "indent": 1,
            "code": "320",
            "general": false
        }, {
            "id": 8862506,
            "label": "$8,500 - 8,999",
            "indent": 1,
            "code": "330",
            "general": false
        }, {
            "id": 8862507,
            "label": "$8,000 - 8,999",
            "indent": 1,
            "code": "340",
            "general": false
        }, {
            "id": 8862508,
            "label": "$9,000 - 9,999",
            "indent": 1,
            "code": "350",
            "general": false
        }, {
            "id": 8862509,
            "label": "$10,000 - 14,999",
            "indent": 0,
            "code": "400",
            "general": false
        }, {
            "id": 8862510,
            "label": "$10,000 - 10,999",
            "indent": 1,
            "code": "410",
            "general": false
        }, {
            "id": 8862511,
            "label": "$11,000 - 11,999",
            "indent": 1,
            "code": "420",
            "general": false
        }, {
            "id": 8862512,
            "label": "$10,000 - 12,499",
            "indent": 1,
            "code": "430",
            "general": false
        }, {
            "id": 8862513,
            "label": "$10,000 - 11,999",
            "indent": 1,
            "code": "440",
            "general": false
        }, {
            "id": 8862514,
            "label": "$12,000 - 12,999",
            "indent": 1,
            "code": "450",
            "general": false
        }, {
            "id": 8862515,
            "label": "$12,000 - 14,999",
            "indent": 1,
            "code": "460",
            "general": false
        }, {
            "id": 8862516,
            "label": "$12,500 - 14,999",
            "indent": 1,
            "code": "470",
            "general": false
        }, {
            "id": 8862517,
            "label": "$13,000 - 13,999",
            "indent": 1,
            "code": "480",
            "general": false
        }, {
            "id": 8863045,
            "label": "$14,000 - 14,999",
            "indent": 1,
            "code": "490",
            "general": false
        }, {
            "id": 8862518,
            "label": "$15,000 - 19,999",
            "indent": 0,
            "code": "500",
            "general": false
        }, {
            "id": 8862519,
            "label": "$15,000 - 15,999",
            "indent": 1,
            "code": "510",
            "general": false
        }, {
            "id": 8862520,
            "label": "$16,000 - 16,999",
            "indent": 1,
            "code": "520",
            "general": false
        }, {
            "id": 8862521,
            "label": "$17,000 - 17,999",
            "indent": 1,
            "code": "530",
            "general": false
        }, {
            "id": 8862522,
            "label": "$15,000 - 17,499",
            "indent": 1,
            "code": "540",
            "general": false
        }, {
            "id": 8862523,
            "label": "$17,500 - 19,999",
            "indent": 1,
            "code": "550",
            "general": false
        }, {
            "id": 8862524,
            "label": "$18,000 - 19,999",
            "indent": 1,
            "code": "560",
            "general": false
        }, {
            "id": 8862525,
            "label": "$20,000 - 24,999",
            "indent": 0,
            "code": "600",
            "general": false
        }, {
            "id": 8862526,
            "label": "$25,000 - 49,999",
            "indent": 0,
            "code": "700",
            "general": false
        }, {
            "id": 8862527,
            "label": "$25,000 - 29,999",
            "indent": 1,
            "code": "710",
            "general": false
        }, {
            "id": 8862528,
            "label": "$30,000 - 34,999",
            "indent": 1,
            "code": "720",
            "general": false
        }, {
            "id": 8862529,
            "label": "$35,000 - 39,999",
            "indent": 1,
            "code": "730",
            "general": false
        }, {
            "id": 8862530,
            "label": "$40,000 - 49,999",
            "indent": 1,
            "code": "740",
            "general": false
        }, {
            "id": 8862531,
            "label": "$50,000 and over",
            "indent": 0,
            "code": "800",
            "general": false
        }, {
            "id": 8862532,
            "label": "$50,000 - 74,999",
            "indent": 1,
            "code": "810",
            "general": false
        }, {
            "id": 8862533,
            "label": "$50,000 - 59,999",
            "indent": 1,
            "code": "820",
            "general": false
        }, {
            "id": 8862534,
            "label": "$60,000 - 74,999",
            "indent": 1,
            "code": "830",
            "general": false
        }, {
            "id": 8862535,
            "label": "$75,000 and over",
            "indent": 1,
            "code": "840",
            "general": false
        }, {
            "id": 8862536,
            "label": "$75,000 - 99,999",
            "indent": 2,
            "code": "841",
            "general": false
        }, {
            "id": 8862537,
            "label": "$100,000 - 149,999",
            "indent": 2,
            "code": "842",
            "general": false
        }, {
            "id": 8862538,
            "label": "$150,000 and over",
            "indent": 2,
            "code": "843",
            "general": false
        }, {
            "id": 8862539,
            "label": "Missing",
            "indent": 0,
            "code": "995",
            "general": false
        }, {
            "id": 8862540,
            "label": "Refused",
            "indent": 0,
            "code": "996",
            "general": false
        }, {
            "id": 8862541,
            "label": "Don\'t know",
            "indent": 0,
            "code": "997",
            "general": false
        }, {
            "id": 8862542,
            "label": "Blank",
            "indent": 0,
            "code": "999",
            "general": false
        }]'

# Convert JSON data to a data frame
mapping_faminc <- fromJSON(mapping_data)

# Select only "label" and "code" columns
mapping_faminc <- data.frame(mapping_faminc[, c("label", "code")])

#rename columns:
colnames(mapping_faminc) <- c("FAMINC_LABEL", "FAMINC_CODE")

# add a column to mapping_faminc with the midpoints of each interval in faminc_label:
mapping_faminc$FAMINC_MIDPOINT <- c(2500, 500, 250, 750, 1500, 1250, 1750, 2500, 2250, 2750, 3500, 3250, 3750, 4500, 6500, 6250, 5500, 7000, 6750, 6500, 7250, 7500, 8500, 8000, 8500, 9000, 8500, 9500, 10000, 11000, 12000, 12500, 13500, 14500, 15500, 16500, 17500, 18500, 19500, 20000, 25000, 37500, 55000, 75000, 87500, 125000, 150000, 200000, NA, NA, NA, NA)





#################### CLEANING DATA ####################

data <- read.csv("data/CPS/cps_ipums.csv")

#get only observations that are not NA for HHINCOME:
data_clean <- data[!is.na(data$HHINCOME) & data$HHINCOME != 99999999 & data$HHINCOME != -9999997,]
nrow(data_clean)

# #get only observations that are not NA for FAMINC:
# data_clean <- data[!is.na(data$FAMINC) & data$FAMINC != 995 & data$FAMINC != 996 & data$FAMINC != 997 & data$FAMINC != 999,]
# nrow(data_clean)

#remove obs with STATE FIPS >= 61:
data_clean <- data_clean[data_clean$STATEFIP < 61,]


#create new column called SERIAL_YEAR by putting together the SERIAL and the YEAR separated by _:
data_clean$SERIAL_YEAR <- paste(data_clean$SERIAL, data_clean$YEAR, sep = "_")

data_clean <- data_clean[!duplicated(data_clean$SERIAL_YEAR),]


#get list of unique values of STATEFIP:
unique_fips <- unique(data_clean$STATEFIP)

# Get a mapping of FIPS codes to state names
unique_names <- fips(unique_fips, to = "name")

# Create a mapping dataframe with two columns: FIPS and state names
mapping_fips <- data.frame(FIPS = unique_fips, STATE_NAME = unique_names, stringsAsFactors = FALSE)

# Merge 'data_clean' with 'mapping_fips' based on the 'STATEFIP' column
data_clean <- merge(data_clean, mapping_fips, by.x = "STATEFIP", by.y = "FIPS", all.x = TRUE)

# Merge 'data_clean' with 'mapping_faminc' based on the 'FAMINC' column
#data_clean <- merge(data_clean, mapping_faminc, by.x = "FAMINC", by.y = "FAMINC_CODE", all.x = TRUE)



#remove row with ASECWTH=0:
data_clean <- data_clean[data_clean$ASECWTH != 0,]

#multiply HHINCOME by CPI99:
data_clean$HHINCOME_INFL <- data_clean$HHINCOME * data_clean$CPI99

summary(data_clean)

#save data_clean as csv without adding variable for index:
write.csv(data_clean, "data/CPS/cps_ipums_clean.csv", row.names = FALSE)