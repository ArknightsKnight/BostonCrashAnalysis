# DS 5110 | Training-only binary logistic regression.

#
# Purpose:
#   Develop a binary logistic regression model to examine
#   factors associated with injury outcomes in crashes.
#
# Dependent variable:
#   Injury
#     0 = No injury
#     1 = Non-fatal or fatal injury
#
# Candidate independent variables:
#   Time_Period
#   Collision_Type
#   Weather
#   Road_Condition
#   Vehicle_Count
#   Has_Passenger_Car
#   Has_Light_Truck
#   Has_Heavy_Truck
#   Has_Bus
#   Has_Motorcycle
#   Has_Other_Vehicle
#
# Expected outputs:
#   1. Training and testing datasets.
#   2. Fitted logistic regression model.
#   3. Regression coefficient summary.
#   4. Odds ratios.
#   5. 95% confidence intervals.
#   6. Statistical significance results.
#   7. Interpretation of important predictors.
#
# Required output objects for model_evaluation.R:
#   train_data
#   test_data
#   final_model
#
# Important notes:
#   - Do not use Crash_Number as a predictor.
#   - Do not use injury counts or original Crash_Severity.
#   - Fit the predictive model using training data only.
#   - Do not use testing data for model selection.
#   - Interpret associations rather than causal effects.


if (!exists('crash_model')) 
  source('data_cleaning.R')



# Examine the structure of crash_model.
# Verify the binary outcome and predictor distributions.
# Confirm that there are no missing values.
# Examine the reference categories.

stopifnot(
  !anyNA(crash_model),
  all(crash_model$Injury %in% 0:1)
)

str(crash_model)

print(lapply(crash_model[predictors], table))

print(lapply(crash_model[predictors], levels))



# Set a random seed for reproducibility.
# Split crash_model into training and testing datasets.
#
# Recommended:
#   Training data: 80%
#   Testing data:  20%
#   Random seed:   5110
#
# Prefer a stratified split based on Injury.
#
# Required object names:
#   train_data
#   test_data
#
# Verify the injury distribution in both datasets.


# Portable seeded pseudo-random sequence (Park-Miller), so the independent
# verification can reproduce precisely the same stratified split.
# Sort numeric crash IDs first; seed 5110; take floor(80%) within each class.

crash_model <- crash_model[
  order(as.numeric(crash_model$Crash_Number)), 
]

seed <- 5110

keys <- numeric(nrow(crash_model))

for (i in seq_along(keys)) {
  seed <- (16807 * seed) %% 2147483647
  keys[i] <- seed
}

train_index <- unlist(lapply(0:1, function(y) {
  idx <- which(crash_model$Injury == y)
  head(idx[order(keys[idx])], floor(.8 * length(idx)))
}))

train_index <- sort(train_index)

train_data <- crash_model[train_index, ]

test_data <- crash_model[-train_index, ]

stopifnot(
  !any(train_data$Crash_Number %in% test_data$Crash_Number)
)

split_summary <- data.frame(
  set = c('Train', 'Test'),
  n = c(nrow(train_data), nrow(test_data)),
  injury = c(sum(train_data$Injury), sum(test_data$Injury))
)

split_summary$rate <- split_summary$injury / split_summary$n

write.csv(
  split_summary,
  'results/split_summary.csv',
  row.names = FALSE
)


# Examine potential multicollinearity and redundancy.
# Pay particular attention to:
#   - Collision_Type and Vehicle_Count
#   - Weather and Road_Condition
#   - Vehicle_Count and vehicle configuration indicators
#
# Check sparse categories and potential separation.
# Document any predictor exclusions or modifications.


# Check sparse cells and redundancy on training data only.

sparse <- do.call(rbind, lapply(predictors, function(v) {
  t <- table(
    train_data[[v]],
    factor(train_data$Injury, levels = 0:1)
  )
  
  data.frame(
    predictor = v,
    level = rownames(t),
    no_injury = as.integer(t[, 1]),
    injury = as.integer(t[, 2])
  )
}))

write.csv(
  sparse,
  'results/training_cells.csv',
  row.names = FALSE
)

cramer_v <- function(a, b) {
  t <- table(a, b)
  
  if (min(dim(t)) < 2) 
    return(NA_real_)
  
  sqrt(
    as.numeric(
      suppressWarnings(chisq.test(t, correct = FALSE)$statistic)
    ) / (sum(t) * (min(dim(t)) - 1))
  )
}

association <- expand.grid(
  first = predictors,
  second = predictors,
  stringsAsFactors = FALSE
)

association$cramers_v <- mapply(
  function(a, b) cramer_v(train_data[[a]], train_data[[b]]),
  association$first,
  association$second
)

write.csv(
  association,
  'results/predictor_association.csv',
  row.names = FALSE
)



# Fit a binary logistic regression model using glm().
#
# Use:
#   family = binomial(link = "logit")
#
# Include the selected predictors.
# Use train_data for model fitting.
#
# Example structure:
#
# model <- glm(
#   Injury ~ predictor1 + predictor2 + ...,
#   data = train_data,
#   family = binomial(link = "logit")
# )


# Retain planned predictors if identifiable and stable. No test-data tuning.

form <- reformulate(predictors, response = 'Injury')

full_model <- glm(
  form,
  data = train_data,
  family = binomial(link = 'logit')
)



# Examine model coefficients, standard errors,
# p-values, convergence, and model fit.
#
# Check for unusually large coefficients or standard errors.
# Investigate potential separation or unstable estimates.

X <- model.matrix(full_model)

stopifnot(
  full_model$converged,
  full_model$rank == ncol(X),
  all(is.finite(coef(full_model)))
)

co <- summary(full_model)$coefficients

if (any(abs(co[, 1]) > 10 | co[, 2] > 5)) 
  stop('Unstable training estimate: review sparse cells before evaluating.')



# Determine whether model adjustments are necessary.
# Base decisions on training data and statistical reasoning.
# Document all changes to the original model.
#
# Required final object name:
#   final_model

final_model <- full_model


# VIF for individual dummy columns, rather than factor-level GVIF.

Z <- X[, -1, drop = FALSE]

vif <- sapply(seq_len(ncol(Z)), function(j) {
  fit <- lm(Z[, j] ~ Z[, -j, drop = FALSE])
  1 / (1 - summary(fit)$r.squared)
})

write.csv(
  data.frame(
    term = colnames(Z),
    vif = vif
  ),
  'results/dummy_vif.csv',
  row.names = FALSE
)



# Convert logistic regression coefficients into odds ratios.
# Calculate 95% confidence intervals.
# Create a summary table containing:
#   - Predictor
#   - Coefficient
#   - Odds ratio
#   - Lower confidence limit
#   - Upper confidence limit
#   - P-value
#
# Create a forest plot of odds ratios if appropriate.

regression <- data.frame(
  term = rownames(co),
  coefficient = co[, 1],
  se = co[, 2],
  odds_ratio = exp(co[, 1]),
  lower = exp(co[, 1] - qnorm(.975) * co[, 2]),
  upper = exp(co[, 1] + qnorm(.975) * co[, 2]),
  p_value = co[, 4],
  row.names = NULL
)

write.csv(
  regression,
  'results/regression.csv',
  row.names = FALSE
)

fit_stats <- data.frame(
  converged = final_model$converged,
  rank = final_model$rank,
  columns = ncol(X),
  aic = AIC(final_model),
  null_deviance = final_model$null.deviance,
  residual_deviance = deviance(final_model),
  max_dummy_vif = max(vif),
  min_cell = min(sparse$no_injury, sparse$injury)
)

write.csv(
  fit_stats,
  'results/model_fit.csv',
  row.names = FALSE
)

library(ggplot2)

f <- subset(regression, term != '(Intercept)')

p <- ggplot(f, aes(reorder(term, odds_ratio), odds_ratio)) +
  geom_hline(
    yintercept = 1,
    linetype = 'dashed'
  ) +
  geom_pointrange(
    aes(ymin = lower, ymax = upper),
    color = '#286582'
  ) +
  coord_flip() +
  scale_y_log10() +
  labs(
    title = 'Adjusted odds ratios (training model)',
    x = NULL,
    y = 'Odds ratio (95% Wald CI, log scale)'
  ) +
  theme_minimal(base_size = 10)

ggsave(
  'figures/odds_ratios.png',
  p,
  width = 9,
  height = 8,
  dpi = 160,
  bg = 'white'
)


# Identify predictors associated with higher injury odds.
# Identify predictors associated with lower injury odds.
# Interpret odds ratios relative to reference categories.
# Discuss statistical uncertainty and practical significance.
#
# Do not interpret odds ratios as probability ratios.



# Summarize the final model and major findings.
# Explain model selection decisions.
# Discuss model assumptions and limitations.
# Prepare regression tables for the final report.
#
# Ensure the following objects are available:
#   train_data
#   test_data
#   final_model

print(summary(final_model))

print(fit_stats)

print(regression)


# Associations are conditional odds, not probability ratios or causal effects.