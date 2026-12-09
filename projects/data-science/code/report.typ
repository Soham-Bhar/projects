// ============================================================
//  DSA1101 — Individual Assignment 2
//  Diabetes Classification Report — Typst Template
//  AY 2025/2026 Semester 2
// ============================================================

// ── Page Setup ──────────────────────────────────────────────
#set page(
  paper: "a4",
  margin: (x: 0.75in, y: 0.75in),   // ≥ 0.75 in required; 1 in is standard
  numbering: "1",
  number-align: center,
)

// ── Typography ──────────────────────────────────────────────
#set text(
  font: "New Computer Modern",
  size: 12pt,
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.65em,
  spacing: 1.1em,
)

// ── Colour Palette ──────────────────────────────────────────
#let col-primary  = rgb("#1A5276")   // deep navy   — filled headers
#let col-light    = rgb("#D6EAF8")   // pale blue   — title block fill
#let col-mid      = rgb("#2980B9")   // medium blue — subsection accents
#let col-muted    = rgb("#5D6D7E")   // slate grey  — metadata text
#let col-row-alt  = rgb("#EBF5FB")   // very light  — alternating table rows

// ── Heading Rules ───────────────────────────────────────────
// Level 1  →  Part headings: solid-filled bar, white text
#show heading.where(level: 1): it => {
  v(10pt)
  block(
    width: 100%,
    fill: col-primary,
    inset: (x: 10pt, y: 7pt),
    radius: 3pt,
  )[
    #text(fill: white, weight: "bold", size: 13pt)[
      #upper(it.body)
    ]
  ]
  v(4pt)
}

// Level 2  →  Section headings: left colour rule + tinted text
#show heading.where(level: 2): it => {
  v(7pt)
  block(
    stroke: (left: 4pt + col-mid),
    inset: (left: 8pt, y: 4pt),
  )[
    #text(fill: col-primary, weight: "bold", size: 12pt)[#it.body]
  ]
  v(2pt)
}

// Level 3  →  Sub-headings: plain bold, no decoration
#show heading.where(level: 3): it => {
  v(5pt)
  text(weight: "bold", size: 12pt)[#it.body]
  v(1pt)
}

#set heading(numbering: none)

// ── Figure Captions ─────────────────────────────────────────
#set figure(gap: 6pt)
#show figure.caption: it => text(
  fill: col-mid,
  style: "italic",
  size: 11pt,
)[#it]

// ── Table Styling ───────────────────────────────────────────
#set table(
  inset: (x: 8pt, y: 5pt),
  stroke: 0.5pt + luma(190),
  fill: (_, y) => if y == 0 { col-primary }
                  else if calc.odd(y) { col-row-alt }
                  else { white },
)
#show table.cell.where(y: 0): set text(fill: white, weight: "bold", size: 11pt)

// ── Placeholder helper ───────────────────────────────────────
// Use #ph() wherever you need to drop in a figure or text block.
#let ph(h: 80pt, msg: "[ Insert content here ]") = rect(
  width: 100%,
  height: h,
  fill: luma(235),
  stroke: 0.6pt + luma(170),
  radius: 3pt,
)[
  #align(center + horizon)[
    #text(fill: luma(110), size: 10pt, style: "italic")[#msg]
  ]
]

// ============================================================
//  TITLE BLOCK
// ============================================================

#v(4pt)

#block(
  width: 100%,
  fill: col-light,
  inset: (x: 14pt, y: 12pt),
  radius: 4pt,
  stroke: 0.8pt + col-mid,
)[
  #align(center)[
    #text(size: 17pt, weight: "bold", fill: col-primary)[
      DSA1101: Introduction to Data Science
    ] \
    #v(3pt)
    #text(size: 13pt, fill: col-muted)[
      Individual Assignment 2 — Diabetes Prediction Report
    ] \
    #v(2pt)
    #text(size: 11pt, fill: col-muted)[Semester 2 · AY 2025/2026]
  ]
]

#v(10pt)

// Student details row
#grid(
  columns: (1fr, 1fr, 1fr),
  align(left)[*Name:* Bhar Soham],
  align(center)[*Student ID:*],
  align(right)[*Email:* e1471301\@u.nus.edu],
)

#v(6pt)
#line(length: 100%, stroke: 0.8pt + col-primary)
#v(6pt)

// AI/LLM Declaration
#block(
  width: 100%,
  fill: luma(245),
  stroke: 0.5pt + luma(190),
  inset: (x: 10pt, y: 7pt),
  radius: 3pt,
)[
  #text(size: 11pt)[
    *AI/LLM Usage Declaration:*
    // Edit the sentence below as appropriate before submission.
    The pdf was created using 'Typst', a typesetting language similar to LaTeX. The typst code template was generated using Claude. AI was also used to fix errors in code and for plotting some of the graphs. __
  ]
]

#v(1pt)

// ============================================================
//  ABSTRACT
// ============================================================

= Abstract

This report investigates classification methods for predicting diabetes status using a dataset of 100,000 patient records comprising four quantitative and four categorical input variables. Exploratory Data Analysis identified HbA1c level and blood glucose level as the strongest individual predictors, with hypertension and heart disease also showing strong positive associations. Three classifiers — K-Nearest Neighbours (KNN), Decision Tree (DT), and Logistic Regression (LR) — were tuned on a stratified sub-sample of 20,000 observations using Precision as the selection criterion. Each model was subsequently evaluated on the full dataset; results are compared in Table 1. Logistic Regression was chosen as the best classifier.

// ============================================================
//  PART 0: INTRODUCTION
// ============================================================

= Introduction

// Cover three things:
//   1. The problem and main goal of the report.
//   2. An overview of the dataset (100,000 observations, 8 variables).
//   3. The structure/plan of the rest of the report (EDA → Methods → Conclusion).
Diabetes is a chronic illness that is one of the leading causes of death around the world. Diabetes can be a product of several factors and lifestyle choices. Identifying key associations between different factors and the incidence of diabetes can help us create models that can predict if someone has diabetes based on data.
#linebreak()
This report aims to *investigate associations between different variables and diabetes and create classification models based on them (using various methods) to predict diabetes, determine the best algorithm/method, and document the drawbacks/advantages of each model*. The dataset used for this purpose contains the medical/general data of 100000 patients in 9 columns. 8 of these columns contain variables such as age, BMI etc. and the last column indicates the diabetes status. 






// ============================================================
//  PART I: EXPLORATORY DATA ANALYSIS
// ============================================================

= Part I: Exploratory Data Analysis

== Section 1: Variable Descriptions

// Summarise the response variable (diabetes: 0/1, ~8.5% positive).
// For each input variable give a brief description, data type, and distribution.
// Include a panel of plots: bar charts for categorical vars, histograms for numeric vars.
It is important to first identify the distribution of particular variables in the dataset. For instance, if the dataset has a 95% proportion of diabetics, a model can get a 95% True Positive Rate (TPR) simply by always predicting diabetes regardless of input. Figure 1 shows the distributions of all 9 variables using histograms. For quantitative variables, the median has also been indicated. For *diabetes*, *hypertension* and *heart_disease*, 0 indicates not present whereas 1 indicates present. 


#figure(
  image("graph1.jpeg", width:80%),
  caption: [Distributions of Variables in the Dataset],
)
- As we can see from the distributions, the vast majority of the patients are healthy and do not have diabetes (91.5%) or other diseases such as heart disease (96.058%) and hypertension (92.515%). Thus it will be easy for classification models to have a high True Negative Rate (TNR). This will be factored in while choosing evaluation metrics. 
== Section 2: Association Between Response and Input Variables

=== Categorical Variables

First the association between categorical variables such as *heart_disease*, *smoking_history*, *hyptertension* and *gender* and diabetes is explored. We use stacked bar charts which are essentially visualisations of contingency tables of the two variables.

#figure(
  image("graph2.jpeg", width:100%),
  caption: [Proportion of Diabetes Status across Categorical Variables],
)
- *heart_disease*: Strong positive association. 32.1% of patients with heart disease are diabetic, compared to 7.5% without. This makes heart disease one of the strongest categorical predictors.
- *smoking_history*: Moderate association. The "Yes" group (current/ever/former smokers) has a diabetes rate of 13.3%, compared to 9.5% for the "No" group. 
- *hypertension*: Strong positive association. 27.9% of hypertensive patients are diabetic versus roughly 6.9% without hypertension. This makes it a highly informative categorical predictor.
- *gender*: Weakest categorical association. Males have a diabetes rate of approximately 9.75% versus 7.62% for females, a modest difference that contributes limited predictive power relative to the other categorical variables.
=== Quantitative Variables

Now, the association between quantitative variables such as *age*, *BMI*, *hbA1c_level*, and *blood_glucose_level* and diabetes is explored. 

#figure(
  image("graph3.jpeg", width:120%),
  caption: [Boxplots of Quantitative Variables by Diabetes Status],
)

- *age*: Strong positive association. Diabetic patients have a substantially higher median age (62 vs 40) than non-diabetic patients; the boxplots show clear distributional separation.
- *BMI*: Weak to moderate association. Diabetic patients show only a marginally higher median BMI (29.97 vs 27.32) with considerable distributional overlap.
- *HbA1c_level*: Strongest association of all variables. The median HbA1c (6.6 vs 5.8) is substantially higher for diabetic patients with minimal overlap between groups.
- *blood_glucose_level*: Strong association. Diabetic patients exhibit both higher median blood glucose (160 vs 140) and greater variability, making this the second strongest predictor after HbA1c level.

// ============================================================
//  PART II: METHODS — CLASSIFICATION MODELS
// ============================================================

= Part II: Methods — KNN, Decision Tree & Logistic Regression

// ── Step 4: Hyperparameter Tuning (sub-sample of 20,000 obs) ──────────────────
== Section 3: Finding the Best Version of Each Model

A dataset of 20000 patients data was chosen using random sampling with the seed 304 to determine the best version of each model. The same training and test datasets were used for all three models. 20000 datapoints were chosen because it allowed the model to be more robust while still being drastically more computationally efficient than using all 100000 data points.  
#v(1em)
*Precision* was used as the evaluation metric during hyperparameter tuning. Given the severe class imbalance (91.5% non-diabetic), a model could trivially achieve high accuracy or even high TPR simply by predicting the majority class. Precision guards against this by directly penalising false positives. 
*Note*: TPR was also tried as the evaluation parameter however the optimal DT model was too complex for practical use.  

=== Model 1: K-Nearest Neighbours (KNN)

KNN was trained using the four quantitative variables *age*, *bmi*, *HbA1c_level*, and *blood_glucose_level*. All four variables showed moderate-to-strong associations with diabetes in the EDA, justifying their selection. Features were standardised using the training set's mean and standard deviation to prevent scale bias. Odd values of k from 1 to 51 were evaluated on the sub-sample test set. k=27 yielded the highest Precision(99.66%) (Figure 4).

#figure(
  image("graph4.jpeg",width:80%),
  caption: [KNN — Selection Metric across k Values],
)

=== Model 2: Decision Tree (DT)

The Decision Tree was trained using all eight input variables (*age*, *bmi*, *HbA1c_level*, *blood_glucose_level*, *hypertension*, *heart_disease*, *gender*, *smoking_history*), as DTs natively handle both categorical and quantitative inputs. All variables showed some association with diabetes in the EDA. Sixty values of cp were tested on a log scale from 0.000001 to 0.01 (minsplit = 10). cp=0.001536 maximised Precision and was chosen (Figure 5). The final tree (Figure 6) confirms *HbA1c_level* as the primary splitting variable, consistent with the EDA findings.

#figure(
  image("graph5.jpeg",width:100%),
  caption: [Decision Tree — Metric across cp Values and Final Tree Structure],
)

=== Model 3: Logistic Regression (LR)

An initial model was fitted with all eight input variables. Inspection of `summary()` showed *smoking_history* was not statistically significant (p > 0.05), consistent with its weak EDA association. A reduced model excluding *smoking_history* was adopted. 

The fitted logistic regression model takes the form below:


 $ log(hat(p) / (1 - hat(p))) = &-27.3361 + 0.0460("age") + 0.0927("bmi") 
  + 2.3206("HbA1c") 
  + 0.0334("glucose") 
  + 0.8698("hypert.") $
  $ + 0.7455("heart") 
  + 0.2564(I_M) 
  - 9.9545(I_O) $


where  $hat(p)$ is the estimated probability of diabetes, and $I_M$, $I_O$ are indicator variables for gender = Male and gender = Other respectively.

// ── Step 5: Full-Data Comparison (100,000 obs) ────────────────────────────────
== Section 4: Comparing the Three Models on the Full Dataset

Each tuned model was re-fitted on the full 100,000-observation dataset using a 70/30 train-test split. Performance at a classification threshold of 0.5 is summarised in Table 1. ROC curves comparing discriminative ability across all thresholds are shown in Figure 6. 

#figure(
  table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr),
    [Model], [Accuracy], [TPR], [FPR], [Precision], [AUC],
    [KNN],              [0.9671], [0.6261], [0.0012], [0.9798], [0.9584],
    [Decision Tree],    [0.9727], [0.6793], [0], [1], [0.8397],
    [Logistic Reg.],    [0.9612], [0.6347], [0.0085], [0.8748], [0.9614],
  ),
  caption: [Goodness-of-Fit Metrics on Full Dataset (100,000 Observations)],
)

#figure(
  image("graph_last.jpeg", width:63%),
  caption: [ROC Curves — KNN, Decision Tree, and Logistic Regression],
)

// ============================================================
//  PART III: CONCLUSION
// ============================================================

= Part III: Conclusion — The Best Classifier

== Section 5: Recommending the Optimal Classifier

*LR* has the highest AUC on the full test dataset (Table 1) and is recommended as the best overall model. AUC provides a threshold-independent measure of discriminative ability and is robust to the class imbalance present in this dataset (91.5% non-diabetic).
While Table 1 shows that all three models achieve high overall accuracy (95%$+$), this is largely a consequence of the dominant non-diabetic class. AUC and Precision therefore provide more meaningful bases for comparison. The AUC values and ROC curves in Figure 6 offer a complementary, threshold-independent view of each model's discriminative ability. *LR's* ROC curve lies furthest towards the top-left corner and this serves as a secondary confirmation of the recommendation. 


== Section 6: Pros and Cons of Each Method

- *K-Nearest Neighbours* *Advantages:* Makes no distributional assumptions about the data; can capture complex non-linear decision boundaries; conceptually simple and easy to implement. *Disadvantages:* Restricted to numeric inputs in this implementation, discarding informative categorical features such as hypertension and heart disease; computationally expensive at prediction time on the full 100,000-observation dataset.

- *Decision Tree* *Advantages:* Handles both categorical and quantitative inputs natively, utilising all eight variables; produces visually interpretable decision rules; robust to outliers; no need for feature scaling. *Disadvantages:* Prone to overfitting at small cp values and can be sensitive to the chosen hyperparameter; single trees exhibit high variance and can change substantially with small data perturbations.

- *Logistic Regression* *Advantages:* Produces calibrated probability estimates that directly quantify each patient's diabetes risk; coefficients are interpretable as log-odds contributions; computationally efficient even on 100,000 observations; handles both quantitative and categorical inputs. *Disadvantages:* Assumes a linear relationship between log-odds and predictors, which may fail to capture non-linear interactions.

// ============================================================
//  REFERENCES
// ============================================================



// Add any additional references (R packages, textbooks, etc.) here.
