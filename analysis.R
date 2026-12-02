# Purpose:
#   Conduct exploratory data analysis to investigate
#   relationships between crash characteristics and
#   injury outcomes.
# Expected outputs:
#   1. Descriptive statistics and summary tables.
#   2. Bar charts and line charts.
#   3. Injury rate comparisons across crash characteristics.
#   4. Separate analysis of unknown injury outcomes.
#   5. Interpretation of major findings for the final report.
#
# notes:
#   - Use crash_eda for known-outcome analyses.
#   - Use crash_data for analyses involving all crashes.
#   - Use unknown_outcomes for missing-outcome analysis.
#   - Exclude missing predictor values only when necessary
#     for the specific analysis.
#   - Report sample sizes and denominators.
#   - Association does not imply causation.
#
# ============================================================

library(tidyverse)

source("data_cleaning.R")

# TODO:
# Calculate the number and percentage of:
#   - No injury crashes
#   - Injury crashes
#   - Unknown injury outcomes
#
# Create a bar chart showing the severity distribution.
# Use crash_data.


# TODO:
# Calculate total crashes and injury crashes by year.
# Calculate annual injury rates among known outcomes.
# Create line charts showing trends from 2017 to 2023.
# Discuss major changes over time.


# TODO:
# Examine crash frequency and injury rates by month.
# Create appropriate visualizations.
# Discuss possible seasonal patterns.


# TODO:
# Analyze crash frequency by Hour and Time_Period.
# Compare injury rates across time periods.
# Create an hourly line chart and a time-period bar chart.


# TODO:
# Calculate crash counts and injury rates by Collision_Type.
# Create bar charts comparing collision types.
# Identify collision types with high observed injury rates.
# Consider the sample size of each collision type.


# TODO:
# Calculate crash counts and injury rates by Weather.
# Create bar charts comparing weather conditions.
# Discuss observed differences.


# TODO:
# Calculate crash counts and injury rates by Road_Condition.
# Create appropriate bar charts.
# Consider small sample sizes in uncommon categories.


# TODO:
# Analyze the following vehicle indicators:
#   Has_Passenger_Car
#   Has_Light_Truck
#   Has_Heavy_Truck
#   Has_Bus
#   Has_Motorcycle
#   Has_Other_Vehicle
#
# Compare injury rates with and without each vehicle type.
# Create summary tables and visualizations.
#
# Note:
# Vehicle categories can overlap because one crash may
# involve multiple types of vehicles.


# TODO:
# Compare injury rates across Vehicle_Count categories:
#   Single vehicle
#   Two vehicles
#   Three vehicles
#   Four or more vehicles
#
# Create a bar chart and interpret the results.

# TODO:
# Examine the 3,703 crashes with unknown injury outcomes.
# Calculate the proportion of unknown outcomes by year.
# Compare available crash characteristics between known
# and unknown outcome records.
#
# Discuss potential reporting bias.
# Do not classify unknown outcomes as no injury.


# TODO:
# Summarize the most important EDA findings.
# Identify patterns relevant to logistic regression.
# Select the most informative figures for the final report.
# Discuss missing values and other limitations.
