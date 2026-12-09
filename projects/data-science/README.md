# Diabetes Prediction: Cleaning, Visualisation and Classification

Cleaning a patient dataset, visualising it, and comparing classification methods for predicting
diabetes status. Submitted for **DSA1101 Introduction to Data Science**.

**[Read the report (PDF)](report/data-cleaning-visualisation.pdf)**

![Exploratory plots](figures/graph1.jpeg)

## The problem

A dataset of patient records with a mix of quantitative and categorical input variables, and a
binary diabetes outcome. The work is the ordinary applied sequence: inspect the data, clean what
is wrong with it, look at it properly before modelling, then fit and compare classifiers on
like-for-like terms.

## Method

1. **Cleaning.** Missing and implausible values identified and handled, with the choice recorded
   rather than applied silently.
2. **Exploration.** Distributions and relationships plotted before any model is fitted, so the
   modelling choices follow from the data rather than from habit.
3. **Classification.** Several methods fitted to the same cleaned data.
4. **Comparison.** Models compared on a consistent basis, with the trade-offs stated rather than
   reduced to a single accuracy figure.

Written in R, with the report typeset in Typst.

## Contents

```
code/analysis.R                           cleaning, plotting and model fitting
code/report.typ                           Typst source of the report
data/diabetes-dataset.csv                 the input dataset
figures/                                  generated plots
report/data-cleaning-visualisation.pdf    compiled report
```

## Running it

```r
install.packages(c("ggplot2", "dplyr", "class", "rpart"))
source("code/analysis.R")
```

The script expects `data/diabetes-dataset.csv` relative to the repository root.

---
Code: MIT. Report and figures: CC BY-NC-ND 4.0. See [DISCLAIMER.md](../../DISCLAIMER.md).
