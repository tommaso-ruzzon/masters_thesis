#pip install -U nltk scikit-learn

import pandas as pd
import re
from nltk.corpus import stopwords
from nltk.tokenize import word_tokenize
# from nltk.stem import WordNetLemmatizer
from nltk.stem import PorterStemmer
from tqdm import tqdm
import nltk

# nltk.download('punkt_tab')
# nltk.download('wordnet')
# nltk.download('stopwords')

# Step 1: Import the matched_data
matched_data = pd.read_csv("data/matched_speech_vv.csv")

# Step 2: Identify duplicated speeches
duplicated_speeches = matched_data[matched_data.duplicated('speech', keep=False)]

# Step 3: Filter those with word_count < 50
short_speeches = duplicated_speeches[duplicated_speeches['word_count'] < 50]

# Step 4: Create the droppers list
droppers = short_speeches['speech_id'].tolist()  # Convert to a list of speech_ids

# Step 5: Remove rows from matched_data
filtered_matched_data = matched_data[~matched_data['speech_id'].isin(droppers)]

filtered_matched_data['speech'] = filtered_matched_data['speech'].fillna('').astype(str)

# Step 6: Define words or expressions to remove and clean text
words_to_remove = ["speaker", "president", "mr.", "senator", "gentleman", "lady", "yield", "bill", "chairman", "madam"]
regex_pattern = '|'.join(re.escape(word) for word in words_to_remove)

# # Initialize lemmatizer
# lemmatizer = WordNetLemmatizer()

stemmer = PorterStemmer()

# Define stopwords (combining NLTK and sklearn stopwords)
stop_words = set(stopwords.words('english'))

# Function to clean and process text
def clean_text(text):
    # Remove specified words/expressions
    text = re.sub(regex_pattern, '', text, flags=re.IGNORECASE)
    # Convert to lowercase
    text = text.lower()
    # Remove everything that's not a letter or whitespace
    text = re.sub(r'[^a-z\s]', '', text)
    # Tokenize
    words = word_tokenize(text)
    # # Lemmatize and remove stopwords
    # words = [lemmatizer.lemmatize(word) for word in words if word not in stop_words]
     # Stem and remove stopwords
    words = [stemmer.stem(word) for word in words if word not in stop_words]
    # Reassemble text
    text = ' '.join(words)
    return text

# Apply cleaning function
tqdm.pandas(desc="Cleaning Text")
filtered_matched_data.loc[:, 'clean_speech'] = filtered_matched_data['speech'].progress_apply(clean_text)

filtered_matched_data = filtered_matched_data.drop(columns=['speech', 'char_count', 'word_count'])

print(len(filtered_matched_data)) #1866930

# Drop rows where clean_speech is NaN or only contains spaces
cleaned_data = filtered_matched_data[filtered_matched_data['clean_speech'].notna() & filtered_matched_data['clean_speech'].str.strip().ne('')]
# Reset index
cleaned_data = cleaned_data.reset_index(drop=True)

print(len(cleaned_data)) #1862301 for lemmatized text #1864085 for stemmed text
# print(filtered_matched_data['speech'][67][:1000])
# print(filtered_matched_data['clean_speech'][67][:1000])

#SAVE
cleaned_data.to_csv('data/matched_speech_vv_clean.csv', index=False)

