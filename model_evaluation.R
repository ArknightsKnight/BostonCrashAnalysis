
# Purpose:
#   Evaluate the predictive performance of the final
#   logistic regression model using unseen testing data.
#
# Required input objects:
#   final_model : Fitted logistic regression model
#   train_data  : Training dataset
#   test_data   : Testing dataset

# Expected outputs:
#   1. Predicted injury probabilities.
#   2. Predicted injury classifications.
#   3. Confusion matrix.
#   4. Accuracy, precision, recall, specificity and F1-score.
#   5. ROC curve and AUC.
#   6. Comparison with a baseline classifier.
#   7. Interpretation of model performance.
#
# Important notes:
#   - Use the final model created in logistic_regression.R.
#   - Use the same testing dataset created by Member 3.
#   - Do not fit or tune the model using testing data.
#   - Treat Injury = 1 as the positive class.
#   - Document the classification threshold.
#   - Do not rely on accuracy alone.


library(tidyverse)

source("logistic_regression.R")


# TODO:
# Verify that final_model exists.
# Examine the structure and size of test_data.
# Check the distribution of Injury in the testing dataset.


# TODO:
# Use predict() to calculate injury probabilities
# for observations in test_data.
#
# Use:
#   type = "response"
#
# Store predicted probabilities in an appropriate object.


# TODO:
# Convert predicted probabilities into binary predictions.
#
# Recommended initial threshold:
#   Probability >= 0.5: Injury
#   Probability <  0.5: No injury
#
# If another threshold is selected, use training or
# validation data rather than optimizing on test_data.


# TODO:
# Compare actual outcomes with predicted outcomes.
# Calculate:
#   True Positive  (TP)
#   True Negative  (TN)
#   False Positive (FP)
#   False Negative (FN)
#
# Clearly label actual and predicted classes.


# TODO:
# Calculate the following metrics:
#
# Accuracy:
#   (TP + TN) / (TP + TN + FP + FN)
#
# Precision:
#   TP / (TP + FP)
#
# Recall (Sensitivity):
#   TP / (TP + FN)
#
# Specificity:
#   TN / (TN + FP)
#
# F1-score:
#   2 * Precision * Recall / (Precision + Recall)
#
# Handle zero denominators appropriately.
# Present results in a summary table.



# TODO:
# Construct the Receiver Operating Characteristic curve.
# Calculate the Area Under the Curve (AUC).
# Use predicted probabilities rather than binary predictions.
# Interpret the model's ability to distinguish injury
# crashes from non-injury crashes.
#
# Suggested package:
#   pROC


# TODO:
# Determine the majority outcome class from train_data.
# Predict that class for every testing observation.
# Calculate baseline accuracy on test_data.
# Compare baseline performance with the logistic model.
#
# Discuss why accuracy alone may be misleading.
 ------------------------------------------------------------

# TODO:
# Discuss:
#   - Class imbalance
#   - False-positive and false-negative predictions
#   - Missing-data exclusions
#   - Potential reporting bias
#   - Generalizability beyond Boston and 2017-2023

# TODO:
# Present the final performance metrics.
# Interpret the ROC curve and AUC.
# Discuss whether the model provides useful predictions.
# Prepare evaluation figures and tables for the final report.
