# Income Inequality and Polarization in the U.S. Congress

**A Study of Voting Behaviour and Congressional Rhetoric**

Master's thesis by **Tommaso Ruzzon** (January 2025).

The full thesis is available at [`thesis/Master_Thesis.pdf`](thesis/Master_Thesis.pdf).
A companion document describing the data sources and code pipeline is at
[`thesis/documentation.pdf`](thesis/documentation.pdf).

---

## Overview

This project investigates how rising income inequality at the state level relates
to political polarization in the U.S. Congress, looking at two complementary
dimensions:

1. **Roll-call voting behaviour** — measured with DW-NOMINATE ideal points from
   the Voteview database.
2. **Congressional rhetoric** — measured with sentiment and topic structure
   extracted from the Stanford Hein-Daily corpus of congressional speeches
   (1968–2016).

Inequality is instrumented to address endogeneity, and the analysis is run at
both the **constituency** (state–year) and **legislator** (speaker–congress)
levels. Robustness checks include alternative inequality measures (Garand-style
family-income Gini, Pareto-Lorenz inverted index), alternative samples, and
specification variations.

## Methods

- **Inequality measures.** State-level Gini coefficients are constructed from
  IPUMS CPS micro-data (1968–2023), with an instrumental-variable variant
  following Boustan et al. (2013) that holds the income distribution fixed at
  1968 and projects it forward using national group-specific growth rates.
- **Voting behaviour.** Polarization is measured with DW-NOMINATE first-dimension
  scores; analysis covers both Houses and the constituency-level mapping.
- **Text analysis.**
  - Speeches are cleaned and lemmatized in Python (NLTK).
  - **Sentiment** is predicted with a transformer-based classifier
    (`code/03_notebooks/sentiment_prediction_thesis.ipynb`).
  - **Topics** are estimated with a Structural Topic Model
    (`code/03_notebooks/stm_thesis.ipynb`), with party and inequality as
    document-level covariates.
- **Identification.** Two-stage least squares with the simulated-inequality
  instrument; fixed effects for state and congress; clustered standard errors.

## Repository structure

```
├── thesis/
│   ├── Master_Thesis.pdf       # Full thesis
│   └── documentation.pdf       # Code & data documentation
└── code/
    ├── 01_data_creation/       # Build analysis datasets (R)
    ├── 02_preprocessing/       # Clean & lemmatize speech text (Python)
    ├── 03_notebooks/           # Sentiment + STM training (Colab/Jupyter)
    ├── 04_analysis/            # Descriptive analysis (R)
    ├── 05_regressions/         # Main regressions (R)
    ├── 06_robustness/          # Robustness checks (R)
    └── 07_figures/             # Plots used in the thesis (R)
```

The numeric prefixes reflect the order in which the scripts are intended to run.

## Data sources

The `data/` directory is **not** included in this repository (the raw inputs
exceed redistribution limits and several have access restrictions). The scripts
expect inputs from the following public sources:

| Source                              | Used for                                      |
| ----------------------------------- | --------------------------------------------- |
| Voteview (`voteview.com`)           | DW-NOMINATE ideal points, member metadata     |
| Stanford Hein-Daily congressional speech corpus | Speech text, speaker–speech link    |
| IPUMS CPS                           | Income micro-data for state Gini construction |
| ANES Time Series Cumulative File    | Voter ideology / partisanship                 |
| Erikson, Wright & McIver state polls| State-level mass ideological polarization     |
| FRED                                | Real per-capita state income                  |
| Census / ACS                        | State urbanization                            |
| Guetzkow, Western & Rosenfeld       | Comparison family-income Gini (Garand)        |

Recreate `data/` by following [`thesis/documentation.pdf`](thesis/documentation.pdf).

## Reproducing the analysis

A typical end-to-end run follows the directory order:

1. **Build datasets** — run scripts in [`code/01_data_creation/`](code/01_data_creation/) to
   produce inequality series, speaker panels, ANES merges, and the
   speech↔Voteview match.
2. **Clean speech text** — run the two Python scripts in
   [`code/02_preprocessing/`](code/02_preprocessing/).
3. **Train text models** — open the notebooks in
   [`code/03_notebooks/`](code/03_notebooks/) (designed for Google Colab GPUs)
   and export the resulting sentiment scores and STM model.
4. **Analysis & regressions** — run scripts in
   [`code/04_analysis/`](code/04_analysis/), [`code/05_regressions/`](code/05_regressions/),
   and [`code/06_robustness/`](code/06_robustness/).
5. **Figures** — run scripts in [`code/07_figures/`](code/07_figures/) to
   regenerate plots used in the thesis.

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
> A Study of Voting Behaviour and Congressional Rhetoric.* Master's thesis.

## License

Code is released under the MIT License — see [`LICENSE`](LICENSE).
The thesis PDF is © Tommaso Ruzzon, 2025; redistribution requires permission.
