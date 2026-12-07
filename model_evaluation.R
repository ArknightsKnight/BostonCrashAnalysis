# DS 5110 | Held-out evaluation at the pre-specified threshold 0.5.

if (!exists('final_model')) 
  source('logistic_regression.R')


# Verify that final_model exists.
# Examine the structure and size of test_data.

stopifnot(
  exists('train_data'),
  exists('test_data'),
  inherits(final_model, 'glm')
)


# Check the distribution of Injury in the testing dataset.

print(table(test_data$Injury))


# Use predict() to calculate injury probabilities
# for observations in test_data.
# Store predicted probabilities in an appropriate object.

probabilities <- predict(
  final_model,
  newdata = test_data,
  type = 'response'
)

stopifnot(
  !anyNA(probabilities),
  all(probabilities >= 0 & probabilities <= 1)
)

threshold <- .5
predicted <- as.integer(probabilities >= threshold)
actual <- test_data$Injury

safe_div <- function(a, b) ifelse(b == 0, NA_real_, a / b)

metrics <- function(actual, predicted) {
  TP <- sum(actual == 1 & predicted == 1)
  TN <- sum(actual == 0 & predicted == 0)
  FP <- sum(actual == 0 & predicted == 1)
  FN <- sum(actual == 1 & predicted == 0)

  precision <- safe_div(TP, TP + FP)
  recall <- safe_div(TP, TP + FN)

  data.frame(
    TP = TP,
    TN = TN,
    FP = FP,
    FN = FN,
    accuracy = safe_div(TP + TN, length(actual)),
    precision = precision,
    recall = recall,
    specificity = safe_div(TN, TN + FP),
    F1 = safe_div(2 * TP, 2 * TP + FP + FN)
  )
}

majority <- as.integer(mean(train_data$Injury) > .5)

performance <- rbind(
  cbind(
    model = 'Logistic regression',
    metrics(actual, predicted)
  ),
  cbind(
    model = 'Training majority class',
    metrics(actual, rep(majority, length(actual)))
  )
)


# AUC by average ranks, equivalent to the probability a random positive has
# a higher score than a random negative (half credit for ties).

n1 <- sum(actual == 1)
n0 <- sum(actual == 0)

auc <- (
  sum(rank(probabilities)[actual == 1]) -
    n1 * (n1 + 1) / 2
) / (n1 * n0)

performance$AUC <- c(auc, .5)

confusion <- table(
  Actual = factor(actual, levels = 0:1),
  Predicted = factor(predicted, levels = 0:1)
)

write.csv(
  as.data.frame.matrix(confusion),
  'results/confusion_matrix.csv'
)

write.csv(
  performance,
  'results/performance.csv',
  row.names = FALSE
)


# ROC from all unique scores, including ties and endpoints.

ord <- order(probabilities, decreasing = TRUE)
s <- probabilities[ord]
a <- actual[ord]

ends <- c(which(diff(s) != 0), length(s))

roc <- data.frame(
  fpr = c(0, cumsum(a == 0)[ends] / n0),
  tpr = c(0, cumsum(a == 1)[ends] / n1)
)

write.csv(
  roc,
  'results/roc.csv',
  row.names = FALSE
)

write.csv(
  data.frame(
    Crash_Number = test_data$Crash_Number,
    actual = actual,
    probability = probabilities,
    predicted = predicted
  ),
  'data/test_predictions.csv',
  row.names = FALSE
)

library(ggplot2)

p <- ggplot(roc, aes(fpr, tpr)) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = 'dashed',
    color = 'grey55'
  ) +
  geom_line(color = '#286582', linewidth = 1) +
  coord_equal() +
  labs(
    title = sprintf('Held-out ROC | AUC = %.3f', auc),
    x = 'False positive rate',
    y = 'True positive rate'
  ) +
  theme_minimal(base_size = 12)

ggsave(
  'figures/roc.png',
  p,
  width = 5.5,
  height = 5,
  dpi = 160,
  bg = 'white'
)

cm <- as.data.frame(confusion)

p <- ggplot(cm, aes(Predicted, Actual, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = Freq), size = 6) +
  scale_fill_gradient(low = 'white', high = '#286582') +
  labs(title = 'Confusion matrix | threshold 0.50') +
  theme_minimal()

ggsave(
  'figures/confusion_matrix.png',
  p,
  width = 5.5,
  height = 4.5,
  dpi = 160,
  bg = 'white'
)

print(confusion)
print(performance)


# Accuracy alone is insufficient; compare recall, precision, specificity and
# F1. Discuss reporting bias, missing-case selection and external validity.