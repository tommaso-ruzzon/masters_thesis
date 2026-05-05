# Code Documentation

**Income Inequality and Polarization in the U.S. Congress:
A Study of Voting Behaviour and Congressional Rhetoric**

Tommaso Ruzzon — Ludwig-Maximilians-Universität München
Instructor: Prof. Daniel Wilhelm, PhD
January 28, 2025

---

## Overview

This document explains the structure and purpose of the main R and Python
scripts used for data preparation, analysis, and visualization in the thesis.
Scripts for the initial extensive analysis of raw data, as well as those for
estimating alternative polarization measures (e.g., scaling methods like
Wordfish and Wordscores), are excluded to maintain focus on the primary
methodologies. The datasets are not included in this repository due to their
size, but **are available upon request** at `t.ruzzon@campus.lmu.de`.

In the listings below, only the variable part of each filename is shown. For
example, in `code/01_data_creation/`, files follow the pattern
`data_creation_*.R`, where `*` is the variable part.

---

## File structure

### Data preparation

#### R scripts — [`code/01_data_creation/`](../code/01_data_creation/)

- **`cps_ipums_clean`** — Cleans and processes CPS IPUMS income data.
- **`anes_ideo_partisan`** — Processes ANES data to extract individual ideology
  and partisanship variables.
- **`ideopolarization`** — Computes constituency polarization for U.S. states
  across decades using individual ideology data.
- **`urbanization`** — Processes urbanization data from the U.S. Census,
  creating a dataset for urban percentage across states and years.
- **`realincomepc`** — Processes state-level real per-capita income data,
  averages values across consecutive years, and formats the data for further
  analysis.
- **`gini_68_23`** — Calculates Gini coefficients and inverted Pareto-Lorenz
  coefficients from 1968 to 2023.
- **`gini_iv_68_23`** — Calculates predicted income-inequality coefficients used
  as instrumental variables.
- **`speech_data_GST`** — Processes speech data compiled by Gentzkow, Shapiro,
  and Taddy (2018), merging descriptions and speaker maps.
- **`matched_speech_vv`** — Merges speech data with DW-NOMINATE scores,
  accurately matching speaker names.
- **`matched_speech_vv_clean_filtered`** — Filters speech data to include only
  state–year combinations with both Democratic and Republican members.
- **`speaker_congress_nom`** — Aggregates speech data by speaker and Congress
  and prepares a cleaned dataset for analysis.
- **`speech_topics_vv_lemma`** — Filters speeches for economic and social
  topics, then prepares them for sentiment analysis.
- **`constituency_garand`** — Selects variables and time period (1972–2004)
  used to replicate Garand (2010) in models of constituency polarization.
- **`constituency`** — Selects variables and time period (1972–2020) used in
  models of constituency polarization.
- **`party_voting`** — Selects variables used in models of roll-call voting
  polarization.
- **`gini_iv_nom_sentimentpol_house`** — Selects variables used in models of
  rhetorical polarization.

#### Python scripts — [`code/02_preprocessing/`](../code/02_preprocessing/)

- **`clean_matched_speech_vv`** — Preprocesses and stems speeches as input for
  the Structural Topic Model (STM).
- **`lemmatize_matched_speech_vv`** — Preprocesses and lemmatizes speeches as
  input for sentiment analysis.

#### Google Colab / Jupyter notebooks — [`code/03_notebooks/`](../code/03_notebooks/)

- **`stm_thesis`** — Implements Structural Topic Modeling (STM) on speech data,
  analyzing topics and metadata.
- **`sentiment_prediction_thesis`** — Applies sentiment analysis on speeches
  using a fine-tuned DistilRoBERTa model.

---

### Analysis — [`code/04_analysis/`](../code/04_analysis/)

- **`voteview`** — Analyzes political polarization and average party-mean
  difference using DW-NOMINATE scores.
- **`matched_speech_vv`** — Calculates counts of congressional speeches and
  variances in DW-NOMINATE scores; generates word clouds.
- **`speech_sentiment_topics_vv`** — Analyzes the prevalence of economic vs.
  social speeches over time.

---

### Visualization — [`code/07_figures/`](../code/07_figures/)

- **`figure1`** — Produces Figure 1: time series of roll-call ideology in the
  House of Representatives.
- **`figure3`** — Produces Figure 3: time series of national averages of income
  inequality and polarization.
- **`figure4`** — Produces Figure 4: topical perspectives.

---

### Regressions — [`code/05_regressions/`](../code/05_regressions/)

- **`constituency`** — Regressions of ideology on party identification, income
  inequality, and their interaction (**Table 1**).
- **`party_voting`** — Regressions of roll-call ideology on party, income
  inequality, constituency polarization, and their interactions (**Table 2**).
- **`party_rhetoric`** — Regressions of rhetorical polarization in economic and
  social macro-topics (**Table 3**).

---

### Robustness — [`code/06_robustness/`](../code/06_robustness/)

- **`constituency`** — Robustness checks for models of constituency
  polarization.
- **`party_voting`** — Robustness checks for models of party polarization in
  congressional voting patterns.
- **`party_rhetoric`** — Robustness checks for models of party polarization in
  congressional discourse.

---

## References

- Gentzkow, M., Shapiro, J. M., and Taddy, M. (2018). *Congressional Record for
  the 43rd–114th Congresses: Parsed Speeches and Phrase Counts.*
- Garand, J. C. (2010). Income Inequality, Party Polarization, and Roll-Call
  Voting in the U.S. Senate. *The Journal of Politics*, 72(4), 1109–1128.
