
# Factors Associated with Injury Severity in Motor Vehicle Crashes in Boston, Massachusetts

## Project Overview

This project investigates factors associated with injury
severity in motor vehicle crashes in Boston, Massachusetts,
using crash records from 2017 to 2023.

We examine the relationships between injury outcomes and
crash characteristics, including time of day, collision type,
weather conditions, road surface conditions, vehicle
configurations, and number of vehicles involved.

The project combines exploratory data analysis, binary
logistic regression, and predictive model evaluation.


## Research Questions

1. How do crash frequencies and injury rates vary over time?

2. Which collision types are associated with higher
   injury rates?

3. How are weather and road surface conditions associated
   with injury outcomes?

4. How are vehicle configurations and the number of
   vehicles involved associated with injury outcomes?

5. Which factors remain associated with injury outcomes
   after controlling for other crash characteristics?

6. How effectively can logistic regression predict
   injury outcomes?

## Dataset

Study location: Boston, Massachusetts

Study period: 2017-2023

Original dataset: 54,631 crash records

Records within the study period: 33,462

Records with known injury outcomes: 29,759

Records with unknown injury outcomes: 3,703

Complete-case modeling dataset: 26,374

## Outcome Variable

The dependent variable is Injury:

- 0: Property damage only, no injury
- 1: Non-fatal or fatal injury
- NA: Unknown or unreported injury outcome

Unknown injury outcomes are analyzed separately.

## Project Workflow

### Step 1: Data Cleaning

File: data_cleaning.R

- Import and clean the original dataset.
- Restrict the analysis to 2017-2023.
- Standardize missing values.
- Construct the binary injury outcome.
- Process categorical predictors.
- Create vehicle configuration indicators.
- Construct EDA and modeling datasets.

### Step 2: Exploratory Data Analysis

File: analysis.R

- Examine overall injury severity distribution.
- Analyze annual and monthly crash trends.
- Compare injury rates across crash characteristics.
- Create summary tables and visualizations.
- Analyze unknown injury outcomes separately.

### Step 3: Logistic Regression

File: logistic_regression.R

- Create reproducible training and testing datasets.
- Examine predictor relationships.
- Fit a binary logistic regression model.
- Calculate odds ratios and 95% confidence intervals.
- Interpret important predictors.

Required output objects:

- train_data
- test_data
- final_model

### Step 4: Model Evaluation

File: model_evaluation.R

- Generate predictions using the final model.
- Construct a confusion matrix.
- Calculate accuracy, precision, recall and F1-score.
- Construct the ROC curve and calculate AUC.
- Compare performance with a baseline classifier.
- Discuss model limitations.


## Modeling Variables

| Variable | Description |
|----------|-------------|
| Injury | Binary injury outcome |
| Time_Period | Morning, afternoon, evening or night |
| Collision_Type | Type of collision |
| Weather | Grouped weather conditions |
| Road_Condition | Grouped road surface conditions |
| Vehicle_Count | Grouped number of vehicles |
| Has_Passenger_Car | Passenger car involvement |
| Has_Light_Truck | Light truck involvement |
| Has_Heavy_Truck | Heavy truck involvement |
| Has_Bus | Bus involvement |
| Has_Motorcycle | Motorcycle or moped involvement |
| Has_Other_Vehicle | Other vehicle involvement |

## Required R Packages

Install packages if necessary:

```r
install.packages(c("tidyverse", "lubridate", "pROC"))
```

## How to Run the Project

1. Clone the GitHub repository.

2. Open BostonCrashAnalysis.Rproj in RStudio.

3. Obtain the original crash dataset and place it in data/.

4. Ensure the dataset filename matches the path specified
   in data_cleaning.R.

5. Run the scripts as they are completed:

```r
source("data_cleaning.R")
source("analysis.R")
source("logistic_regression.R")
source("model_evaluation.R")
```



## Methodological Limitations

- The study is restricted to Boston and 2017-2023.
- Unknown injury outcomes are excluded from regression.
- Complete-case analysis may introduce selection bias.
- Some vehicle descriptions are incomplete or unknown.
- Certain uncommon crash categories have small sample sizes.
- Observational associations do not establish causation.
- The study estimates injury outcomes conditional on a
  recorded crash, not the overall risk of experiencing a crash.

## References

- Massachusetts Department of Transportation (MassDOT)
  crash data.
