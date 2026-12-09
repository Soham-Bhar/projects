library(class)
library(rpart)
library(rpart.plot)
library(ggplot2)
library(pROC)

data=read.csv("diabetes-dataset.csv") # directory set using session -> set working directory 
attach(data) # it helps to have a record of the dataframe before modifications 
head(data)

#converting to factor 
data$diabetes=as.factor(data$diabetes)
data$hypertension=as.factor(data$hypertension)
data$heart_disease=as.factor(data$heart_disease)
data$smoking_history= ifelse(data$smoking_history %in% c("current", "ever", "former"), "Yes",ifelse(data$smoking_history == "never", "No", "No info"))
# smoking_history clubbed into 3 distinct categories down from 6
data$smoking_history=as.factor(data$smoking_history)
data$gender=as.factor(data$gender)

#visualising the distributions of quantitaitve variables 
hist_bmi=hist(data$blood_glucose_level, col="salmon",main = "Distribution of Blood Glucose level", breaks=10)
hist_age=hist(data$age, breaks=15, col="lightblue", main="Distribution of Age", xlab="Age")
hist_bmi=hist(data$bmi, breaks=20, col="lightgreen", main="Distribution of BMI", xlab="BMI")
hist_hba1c=hist(data$HbA1c_level, breaks=10, col="lightpink", main="Distribution of HbA1c Level", xlab="HbA1c")
# the number of bins have chosen according to the profile of the variable itself 
# for example, hbA1c has values from 4 to 9 only therefore a low bin number makes sense whereas age and bmi 
# have a wide range of values and thus a higher bin number if more appropriate for them. 

#visualising the distributions of categorical variables and also noting the proportions 
tab_gender=prop.table(table(data$gender))
barplot(table(data$gender), col="lavender", main="Frequency of Gender")

tab_hypertension=prop.table(table(data$hypertension))
barplot(table(data$hypertension), col="bisque", main="Frequency of Hypertension")

tab_heart_disease=prop.table(table(data$heart_disease))
barplot(table(data$heart_disease), col="wheat", main="Frequency of Heart Disease")

tab_smoking_history=prop.table(table(data$smoking_history))
barplot(table(data$smoking_history), col="lightgrey", main="Frequency of Smoking History")

tab_diabetes=prop.table(table(data$diabetes))
barplot(table(data$diabetes), col="salmon", main="Frequency of Diabetes Status")

# visualising associations between quantitative variables and diabetes 

box_age=boxplot(data$age ~ data$diabetes, 
                col   = c("lightblue", "salmon"),
                names = c("No Diabetes", "Diabetes"),
                main  = "Age by Diabetes Status", ylab = "Age")

box_bmi = boxplot(data$bmi ~ data$diabetes,
                  col   = c("lightblue", "salmon"),
                  names = c("No Diabetes", "Diabetes"),
                  main  = "BMI by Diabetes Status", ylab = "BMI")

box_hba1c = boxplot(data$HbA1c_level ~ data$diabetes,
                    col   = c("lightblue", "salmon"),
                    names = c("No Diabetes", "Diabetes"),
                    main  = "HbA1c Level by Diabetes Status", ylab = "HbA1c Level")

box_glucose = boxplot(data$blood_glucose_level ~ data$diabetes,
                      col   = c("lightblue", "salmon"),
                      names = c("No Diabetes", "Diabetes"),
                      main  = "Blood Glucose Level by Diabetes Status",
                      ylab  = "Blood Glucose Level")

# visualising associations between categorical variables and diabetes 

prop_table_hyper=prop.table(table(hypertension=data$hypertension,diabetes=data$diabetes))
ggplot(data, aes(x = hypertension, fill = diabetes)) +
  geom_bar(position = "fill") +
  labs(y = "Proportion", title = "Association: Hypertension vs Diabetes") +
  theme_minimal()


prop_table_heart = prop.table(table(heart_disease = data$heart_disease, diabetes = data$diabetes))
ggplot(data, aes(x = heart_disease, fill = diabetes)) +
  geom_bar(position = "fill") +
  labs(y = "Proportion", title = "Association: Heart Disease vs Diabetes") +
  theme_minimal()


prop_table_smoking = prop.table(table(smoking_history = data$smoking_history, diabetes = data$diabetes))
ggplot(data, aes(x = smoking_history, fill = diabetes)) +
  geom_bar(position = "fill") +
  labs(y = "Proportion", title = "Association: Smoking History vs Diabetes") +
  theme_minimal()


prop_table_gender = prop.table(table(gender = data$gender, diabetes = data$diabetes))
ggplot(data, aes(x = gender, fill = diabetes)) +
  geom_bar(position = "fill") +
  labs(y = "Proportion", title = "Association: Gender vs Diabetes") +
  theme_minimal()



# median summaries by diabetes group
# a large difference in medians suggest possible association 
cat("=== Medians by Diabetes Status (0 = No, 1 = Yes) ===\n")
cat("Age    :", tapply(data$age,                data$diabetes, median), "\n")
cat("BMI    :", tapply(data$bmi,                data$diabetes, median), "\n")
cat("HbA1c  :", tapply(data$HbA1c_level,        data$diabetes, median), "\n")
cat("Glucose:", tapply(data$blood_glucose_level, data$diabetes, median), "\n")

# conditional diabetes rates from contingency tables
cat("=== Conditional Diabetes Rates by Categorical Variable (row %) ===\n")
cat("\nHypertension:\n")
print(round(prop.table(table(data$hypertension,    data$diabetes), margin=1)*100, 1))
cat("\nHeart Disease:\n")
print(round(prop.table(table(data$heart_disease,   data$diabetes), margin=1)*100, 1))
cat("\nSmoking History:\n")
print(round(prop.table(table(data$smoking_history, data$diabetes), margin=1)*100, 1))
cat("\nGender:\n")
print(round(prop.table(table(data$gender,          data$diabetes), margin=1)*100, 1))

# =====================================================================
# PART II: METHODS
# =====================================================================


# helper: Precision from predicted classes
get_precision = function(pred_class, actual) {
  cm = table(factor(pred_class, levels = c("0","1")),
              factor(actual,     levels = c("0","1")))
  if (sum(cm["1",]) == 0) return(0)
  cm["1","1"] / sum(cm["1",])
}

# sub-sample of 20,000 observations 
# Preserves the ~8.5 % diabetic proportion from the full dataset.
idx_pos = which(data$diabetes == 1)
idx_neg = which(data$diabetes == 0)
n_sub   =20000

set.seed(304)
sub_pos = sample(idx_pos, (0.085*20000))
set.seed(304)
sub_neg = sample(idx_neg, (0.915*20000))
sub_data = data[c(sub_pos, sub_neg), ]



# ---- 70 / 30 train-test split on sub-sample ----
set.seed(304)
train_idx = sample(nrow(sub_data), floor(0.7 * nrow(sub_data)))
sub_train = sub_data[ train_idx, ]
sub_test  = sub_data[-train_idx, ]

## TPR WAS INITALLY USED AS THE KEY EVALUATION METRIC HOWEVER, BEST DT WAS EXTREMELY COMPLEX 
## AND NOT FIT FOR PRACTICAL USE. IN THEORY TPR IS THE BEST SINCE IN MEDICAL CONTEXTS
## WE WANT TO MINIMISE FALSE NEGATIVE RATE AS MUCH AS POSSIBLE. MISDIAGNOSING 
## AN AFFECTED PERSON AS HEALTHY CAN BE DEADLY

# MODEL 1: K-Nearest Neighbours (KNN)


#  KNN is distance-based and cannot natively incorporate categorical features.

numeric_vars = c("age", "bmi", "HbA1c_level", "blood_glucose_level")

tr_mat  = as.matrix(sub_train[, numeric_vars])
te_mat  = as.matrix(sub_test[,  numeric_vars])
tr_mean = colMeans(tr_mat)
tr_sd   = apply(tr_mat, 2, sd)

# Standardise using training-set parameters 
tr_scaled = scale(tr_mat, center = tr_mean, scale = tr_sd)
te_scaled = scale(te_mat, center = tr_mean, scale = tr_sd)

# Tune k (odd values 1–51); criterion: Precision
k_seq   = seq(1, 51, by = 2)
knn_prec = numeric(length(k_seq))

for (i in seq_along(k_seq)) {
  knn_pred  = knn(tr_scaled, te_scaled, cl = sub_train$diabetes, k = k_seq[i])
  knn_prec[i] = get_precision(as.character(knn_pred),
                         as.character(sub_test$diabetes))
}

plot(k_seq, knn_prec, type = "b", pch = 16, col = "#1A5276",
     xlab = "k", ylab = "Precision",
     main = "KNN Tuning: Precision vs k")
abline(v = k_seq[which.max(knn_prec)], col = "red", lty = 2)

best_k = k_seq[which.max(knn_prec)]
cat("Best k:", best_k, "| Precision:", round(max(knn_prec), 4), "\n")


# MODEL 2: Decision Tree (DT)


cp_seq  = exp(seq(log(1e-6), log(0.01), length.out = 60))
dt_prec  = numeric(length(cp_seq))

for (i in seq_along(cp_seq)) {
  fit_dt  = rpart(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                     hypertension + heart_disease + gender + smoking_history,
                   data    = sub_train,
                   method  = "class",
                   control = rpart.control(cp = cp_seq[i], minsplit = 10))
  pred_dt = predict(fit_dt, newdata = sub_test, type = "class")
  dt_prec[i] = get_precision(as.character(pred_dt),
                        as.character(sub_test$diabetes))
}

plot(cp_seq, dt_prec, type = "l", col = "#1A5276", log = "x",
     xlab = "cp (log scale)", ylab = "Precision",
     main = "Decision Tree Tuning: Precision vs cp")
abline(v = cp_seq[which.max(dt_prec)], col = "red", lty = 2)

best_cp = cp_seq[which.max(dt_prec)]
cat("Best cp:", round(best_cp, 8), "| Precision:", round(max(dt_prec), 4), "\n")

# Visualise the best Decision Tree
best_dt = rpart(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                   hypertension + heart_disease + gender + smoking_history,
                 data    = sub_train,
                 method  = "class",
                 control = rpart.control(cp = best_cp, minsplit = 10))
rpart.plot(best_dt, type = 4, extra = 104,
           main = paste0("Best Decision Tree (cp = ", round(best_cp, 6), ")"))


# MODEL 3: Logistic Regression (LR)


lr_full_sub = glm(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                     hypertension + heart_disease + gender + smoking_history,
                   data   = sub_train,
                   family = binomial)
cat("\n=== Full LR Model (sub-sample) ===\n")
print(summary(lr_full_sub))

# Reduced model: exclude smoking_history 
lr_reduced_sub = glm(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                        hypertension + heart_disease + gender,
                      data   = sub_train,
                      family = binomial)
cat("\n=== Reduced LR Model (sub-sample) ===\n")
print(summary(lr_reduced_sub))

cat("\nAIC — Full model:", round(AIC(lr_full_sub), 2),
    " | Reduced model:", round(AIC(lr_reduced_sub), 2), "\n")

lr_pred_sub = ifelse(
  predict(lr_reduced_sub, newdata = sub_test, type = "response") >= 0.5, "1", "0")
cat("LR Precision (sub-sample test):",
    round(get_precision(lr_pred_sub, as.character(sub_test$diabetes)), 4), "\n")


# STEP 5: FULL DATA COMPARISON (100,000 observations)


set.seed(304)
full_idx   = sample(nrow(data), floor(0.7 * nrow(data)))
full_train = data[ full_idx, ]
full_test  = data[-full_idx, ]


# --- KNN on full data (best_k from tuning) ---
full_tr_mat    = as.matrix(full_train[, numeric_vars])
full_te_mat    = as.matrix(full_test[,  numeric_vars])
full_tr_mean   = colMeans(full_tr_mat)
full_tr_sd     = apply(full_tr_mat, 2, sd)
full_tr_scaled = scale(full_tr_mat, center = full_tr_mean, scale = full_tr_sd)
full_te_scaled = scale(full_te_mat, center = full_tr_mean, scale = full_tr_sd)

knn_full       = knn(full_tr_scaled, full_te_scaled,
                      cl = full_train$diabetes, k = best_k, prob = TRUE)
knn_votes      = attr(knn_full, "prob")
knn_prob1      = ifelse(knn_full == "1", knn_votes, 1 - knn_votes)

knn_cm   = table(Predicted = factor(knn_full,          levels = c("0","1")),
                  Actual    = factor(full_test$diabetes, levels = c("0","1")))
knn_acc  = sum(diag(knn_cm)) / sum(knn_cm)
knn_tpr_f = knn_cm["1","1"] / sum(knn_cm[,"1"])
knn_fpr_f = knn_cm["1","0"] / sum(knn_cm[,"0"])
knn_prec  = knn_cm["1","1"] / sum(knn_cm["1",])
roc_knn   = roc(as.numeric(as.character(full_test$diabetes)), knn_prob1, quiet = TRUE)
knn_auc   = as.numeric(auc(roc_knn))

cat("\n=== KNN (Full Data, k =", best_k, ") ===\n")
cat("Accuracy:", round(knn_acc,4),  "| TPR:", round(knn_tpr_f,4),
    "| FPR:", round(knn_fpr_f,4),   "| Precision:", round(knn_prec,4),
    "| AUC:", round(knn_auc,4), "\n")

# --- Decision Tree on full data (best_cp from tuning) ---
dt_full_fit  = rpart(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                        hypertension + heart_disease + gender + smoking_history,
                      data    = full_train,
                      method  = "class",
                      control = rpart.control(cp = best_cp, minsplit = 10))
dt_full_prob = predict(dt_full_fit, newdata = full_test, type = "prob")[,"1"]
dt_full_pred = factor(ifelse(dt_full_prob >= 0.5, "1", "0"), levels = c("0","1"))

dt_cm   = table(Predicted = dt_full_pred,
                 Actual    = factor(full_test$diabetes, levels = c("0","1")))
dt_acc  = sum(diag(dt_cm)) / sum(dt_cm)
dt_tpr_f = dt_cm["1","1"] / sum(dt_cm[,"1"])
dt_fpr_f = dt_cm["1","0"] / sum(dt_cm[,"0"])
dt_prec  = dt_cm["1","1"] / sum(dt_cm["1",])
roc_dt   = roc(as.numeric(as.character(full_test$diabetes)), dt_full_prob, quiet = TRUE)
dt_auc   = as.numeric(auc(roc_dt))

cat("\n=== Decision Tree (Full Data, cp =", round(best_cp,8), ") ===\n")
cat("Accuracy:", round(dt_acc,4),  "| TPR:", round(dt_tpr_f,4),
    "| FPR:", round(dt_fpr_f,4),   "| Precision:", round(dt_prec,4),
    "| AUC:", round(dt_auc,4), "\n")

# --- Logistic Regression on full data ---
lr_full_fit  = glm(diabetes ~ age + bmi + HbA1c_level + blood_glucose_level +
                      hypertension + heart_disease + gender,
                    data   = full_train,
                    family = binomial)
lr_full_prob = predict(lr_full_fit, newdata = full_test, type = "response")
lr_full_pred = factor(ifelse(lr_full_prob >= 0.5, "1", "0"), levels = c("0","1"))

lr_cm   = table(Predicted = lr_full_pred,
                 Actual    = factor(full_test$diabetes, levels = c("0","1")))
lr_acc  = sum(diag(lr_cm)) / sum(lr_cm)
lr_tpr_f = lr_cm["1","1"] / sum(lr_cm[,"1"])
lr_fpr_f = lr_cm["1","0"] / sum(lr_cm[,"0"])
lr_prec  = lr_cm["1","1"] / sum(lr_cm["1",])
roc_lr   = roc(as.numeric(as.character(full_test$diabetes)), lr_full_prob, quiet = TRUE)
lr_auc   = as.numeric(auc(roc_lr))

cat("\n=== Logistic Regression (Full Data) ===\n")
cat("Accuracy:", round(lr_acc,4),  "| TPR:", round(lr_tpr_f,4),
    "| FPR:", round(lr_fpr_f,4),   "| Precision:", round(lr_prec,4),
    "| AUC:", round(lr_auc,4), "\n")

cat("\n=== LR Fitted Coefficients (full training data) ===\n")
print(round(coef(lr_full_fit), 4))

# ROC curve comparison (all three models)  
plot(roc_knn, col = "#1A5276", lwd = 2,
     main = "ROC Curves: KNN vs Decision Tree vs Logistic Regression",
     xlab = "False Positive Rate", ylab = "True Positive Rate")
lines(roc_dt, col = "#C0392B", lwd = 2)
lines(roc_lr, col = "#1E8449", lwd = 2)
abline(a = 0, b = 1, lty = 2, col = "grey60")
legend("bottomright", bty = "n",
       legend = c(paste0("KNN (AUC = ", round(knn_auc, 3), ")"),
                  paste0("DT  (AUC = ", round(dt_auc,  3), ")"),
                  paste0("LR  (AUC = ", round(lr_auc,  3), ")")),
       col = c("#1A5276", "#C0392B", "#1E8449"), lwd = 2)

