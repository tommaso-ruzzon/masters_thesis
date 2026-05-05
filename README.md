# Income Inequality and Polarization in the U.S. Congress

**A Study of Voting Behaviour and Congressional Rhetoric**

Master's thesis by **Tommaso Ruzzon**
(Ludwig-Maximilians-Universität München, January 2025).

- Full thesis: [`thesis/Master_Thesis.pdf`](thesis/Master_Thesis.pdf)
- Code documentation: [`thesis/documentation.md`](thesis/documentation.md)

---

## Overview

This project investigates how rising income inequality at the U.S. state level
relates to political polarization in Congress, looking at two complementary
dimensions:

1. **Roll-call voting behaviour** — measured with DW-NOMINATE ideal points
   from the [Voteview](https://voteview.com) database.
2. **Congressional rhetoric** — measured with sentiment and topic structure
   extracted from the Hein-Daily congressional speech corpus, parsed by
   Gentzkow, Shapiro, and Taddy (2018).

Inequality is instrumented to address endogeneity, and the analysis is run at
both the **constituency** (state–year) and **legislator** (speaker–congress)
levels. Robustness checks include alternative inequality measures (Garand-style
family-income Gini, inverted Pareto-Lorenz index), alternative time windows,
and specification variations.

## Methods

- **Inequality measures.** State-level Gini coefficients are constructed from
  IPUMS CPS micro-data (1968–2023). An instrumental-variable variant
  (following the simulated-instrument literature) holds the 1968 income
  distribution fixed and projects it forward using national group-specific
  growth rates.
- **Voting behaviour.** Polarization is measured with first-dimension
  DW-NOMINATE scores; the analysis covers both chambers and is mapped down to
  the constituency level.
- **Text analysis.**
  - Speeches are cleaned and stemmed/lemmatized in Python (NLTK).
  - **Topics** are estimated with a Structural Topic Model
    ([`code/03_notebooks/stm_thesis.ipynb`](code/03_notebooks/stm_thesis.ipynb)),
    with party and inequality as document-level covariates.
  - **Sentiment** is predicted with a **fine-tuned DistilRoBERTa** classifier
    ([`code/03_notebooks/sentiment_prediction_thesis.ipynb`](code/03_notebooks/sentiment_prediction_thesis.ipynb)).
- **Identification.** Two-stage least squares with the simulated-inequality
  instrument; fixed effects for state and congress; clustered standard errors.

## Repository structure

```
├── thesis/
│   ├── Master_Thesis.pdf       # Full thesis
│   └── documentation.md        # Code & data documentation
└── code/
    ├── 01_data_creation/       # Build analysis datasets (R)
    ├── 02_preprocessing/       # Clean & lemmatize speech text (Python)
    ├── 03_notebooks/           # STM + sentiment training (Colab/Jupyter)
    ├── 04_analysis/            # Descriptive analysis (R)
    ├── 05_regressions/         # Main regressions — Tables 1–3 (R)
    ├── 06_robustness/          # Robustness checks (R)
    └── 07_figures/             # Plots used in the thesis (R)
```

The numeric prefixes reflect the order in which the scripts are intended to run.

## Script reference

The following mirrors [`thesis/documentation.md`](thesis/documentation.md), with one-line descriptions of
each script. Some intermediate exploratory scripts and alternative
polarization estimators (Wordfish, Wordscores) are intentionally omitted from
the public release to keep the pipeline focused on the methods reported in the
thesis.

### `code/01_data_creation/` — R

| Script                                               | Purpose                                                                                                   |
| ---------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `data_creation_cps_ipums_clean.R`                  | Cleans and processes CPS IPUMS income micro-data.                                                         |
| `data_creation_anes_ideo_partisan.R`               | Extracts individual ideology and partisanship variables from ANES.                                        |
| `data_creation_ideopolarization.R`                 | Computes constituency polarization for U.S. states across decades from individual ideology data.          |
| `data_creation_urbanization.R`                     | Builds an urban-percentage panel by state and year from U.S. Census data.                                 |
| `data_creation_realincomepc.R`                     | Processes state-level real per-capita income, averaging consecutive years for analysis.                   |
| `data_creation_gini_68_23.R`                       | Computes Gini coefficients and inverted Pareto-Lorenz coefficients, 1968–2023.                           |
| `data_creation_gini_iv_68_23.R`                    | Builds the predicted-inequality series used as instrumental variables.                                    |
| `data_creation_speech_data_GST.R`                  | Processes the Gentzkow, Shapiro & Taddy (2018) parsed speech data and merges descriptions / speaker maps. |
| `data_creation_matched_speech_vv.R`                | Merges speech data with DW-NOMINATE, matching speakers by name.                                           |
| `data_creation_matched_speech_vv_clean_filtered.R` | Filters speeches to state–year cells containing both Democratic and Republican members.                  |
| `data_creation_speaker_congress_nom.R`             | Aggregates speech data by speaker × Congress for legislator-level analysis.                              |
| `data_creation_speech_topics_vv_lemma.R`           | Filters speeches to economic and social topics and prepares them for sentiment analysis.                  |
| `data_creation_constituency_garand.R`              | Variables and 1972–2004 window used to replicate Garand (2010).                                          |
| `data_creation_constituency.R`                     | Variables and 1972–2020 window used in constituency-polarization models.                                 |
| `data_creation_party_voting.R`                     | Variables used in roll-call voting polarization models.                                                   |
| `data_creation_gini_iv_nom_sentimentpol_house.R`   | Variables used in rhetorical polarization models.                                                         |

### `code/02_preprocessing/` — Python

| Script                             | Purpose                                                                 |
| ---------------------------------- | ----------------------------------------------------------------------- |
| `clean_matched_speech_vv.py`     | Preprocesses and stems speeches as input to the Structural Topic Model. |
| `lemmatize_matched_speech_vv.py` | Preprocesses and lemmatizes speeches as input to sentiment analysis.    |

### `code/03_notebooks/` — Colab / Jupyter

| Notebook                              | Purpose                                                                              |
| ------------------------------------- | ------------------------------------------------------------------------------------ |
| `stm_thesis.ipynb`                  | Fits the Structural Topic Model on speech data with party and inequality covariates. |
| `sentiment_prediction_thesis.ipynb` | Applies sentiment analysis to speeches using a fine-tuned DistilRoBERTa model.       |

### `code/04_analysis/` — R

| Script                                    | Purpose                                                                 |
| ----------------------------------------- | ----------------------------------------------------------------------- |
| `analysis_voteview.R`                   | Analyzes polarization and party-mean differences in DW-NOMINATE.        |
| `analysis_matched_speech_vv.R`          | Counts of speeches and variances in DW-NOMINATE; word-cloud generation. |
| `analysis_speech_sentiment_topics_vv.R` | Prevalence of economic vs. social speeches over time.                   |

### `code/05_regressions/` — R

| Script                           | Purpose                                                                                                  |
| -------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `regressions_constituency.R`   | **Table 1.** Ideology on party ID, inequality, and their interaction.                              |
| `regressions_party_voting.R`   | **Table 2.** Roll-call ideology on party, inequality, constituency polarization, and interactions. |
| `regressions_party_rhetoric.R` | **Table 3.** Rhetorical polarization across economic and social macro-topics.                      |

### `code/06_robustness/` — R

| Script                          | Purpose                                                     |
| ------------------------------- | ----------------------------------------------------------- |
| `robustness_constituency.R`   | Robustness checks for constituency-polarization models.     |
| `robustness_party_voting.R`   | Robustness checks for roll-call voting polarization models. |
| `robustness_party_rhetoric.R` | Robustness checks for rhetorical polarization models.       |

### `code/07_figures/` — R

| Script             | Purpose                                                                           |
| ------------------ | --------------------------------------------------------------------------------- |
| `plot_figure1.R` | Figure 1: time series of roll-call ideology in the House of Representatives.      |
| `plot_figure3.R` | Figure 3: time series of national averages of income inequality and polarization. |
| `plot_figure4.R` | Figure 4: topical perspectives from the STM.                                      |

## Data

The raw datasets are **not** redistributed in this repository — several have
size or licensing constraints. **They are available upon request** (contact
below). The scripts expect inputs from the following public sources:

| Source                                                       | Used for                                           |
| ------------------------------------------------------------ | -------------------------------------------------- |
| Voteview (`voteview.com`)                                  | DW-NOMINATE ideal points, member metadata          |
| Gentzkow, Shapiro & Taddy (2018) — Hein-Daily parsed corpus | Speech text, speaker–speech link                  |
| IPUMS CPS                                                    | Income micro-data for state Gini construction      |
| ANES Time Series Cumulative File                             | Voter ideology / partisanship                      |
| Erikson, Wright & McIver state polls                         | State-level mass ideological polarization          |
| FRED                                                         | Real per-capita state income                       |
| U.S. Census / ACS                                            | State urbanization                                 |
| Guetzkow, Western & Rosenfeld                                | Comparison family-income Gini (Garand replication) |

To request the prepared analysis datasets, contact
**t.ruzzon@campus.lmu.de**.

## Reproducing the analysis

End-to-end run order matches the directory numbering:

1. **Build datasets** — run scripts in [`code/01_data_creation/`](code/01_data_creation/)
   to produce inequality series, speaker panels, ANES merges, and the
   speech ↔ Voteview match.
2. **Clean speech text** — run the two Python scripts in
   [`code/02_preprocessing/`](code/02_preprocessing/).
3. **Train text models** — open the notebooks in
   [`code/03_notebooks/`](code/03_notebooks/) (designed for Google Colab GPUs)
   and export the resulting STM model and sentiment scores.
4. **Analysis & regressions** — run scripts in
   [`code/04_analysis/`](code/04_analysis/),
   [`code/05_regressions/`](code/05_regressions/), and
   [`code/06_robustness/`](code/06_robustness/).
5. **Figures** — run scripts in [`code/07_figures/`](code/07_figures/).

### Requirements

**R (>= 4.2):**
`tidyverse`, `dplyr`, `tidyr`, `ggplot2`, `fixest`, `cdlTools`, `haven`,
`foreign`, `labelled`, `scales`, `stringr`, `ineq`, `acid`, `dineq`, `purrr`,
`tm`, `wordcloud`, `stm`, `jsonlite`.

**Python (>= 3.10):**
`pandas`, `numpy`, `nltk`, `scikit-learn`, `tqdm`, `transformers`, `torch`.

## Citation

If you use this code or thesis, please cite:

> Ruzzon, T. (2025). *Income Inequality and Polarization in the U.S. Congress:
> A Study of Voting Behaviour and Congressional Rhetoric.* Master's thesis,
> Ludwig-Maximilians-Universität München.

## Key references

- Gentzkow, M., Shapiro, J. M., & Taddy, M. (2018). *Congressional Record for
  the 43rd–114th Congresses: Parsed Speeches and Phrase Counts.*
- Garand, J. C. (2010). Income Inequality, Party Polarization, and Roll-Call
  Voting in the U.S. Senate. *The Journal of Politics*, 72(4), 1109–1128.

## Contact

**Tommaso Ruzzon** — t.ruzzon@campus.lmu.de

## License

Code is released under the MIT License — see [`LICENSE`](LICENSE).
The thesis PDF is © Tommaso Ruzzon, 2025; redistribution requires permission.
