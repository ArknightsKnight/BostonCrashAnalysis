#   Import, clean, and preprocess the original crash dataset.
#   Construct datasets for exploratory data analysis and
#   logistic regression.
#
# Dates:
#   2017-2023
#
# tasks:
#   1. Import the original dataset.
#   2. Select relevant variables and process dates.
#   3. Standardize missing values.
#   4. Create a binary injury outcome.
#   5. Process time of day.
#   6. Process collision types.
#   7. Process weather conditions.
#   8. Process road surface conditions.
#   9. Process vehicle configurations.
#  10. Process number of vehicles.
#  11. Verify data quality.
#  12. Construct final analysis datasets.
#
# Outcome definition:
#   Injury = 0: Property damage only (no injury)
#   Injury = 1: Non-fatal or fatal injury
#   Injury = NA: Unknown or unreported injury outcome





library(tidyverse)
library(lubridate)

# --------------------------------------------------
# 1. Import data
# --------------------------------------------------

file_path <- "data/CrashDetails_3502go4l2hwczltwv4fti1x4.csv"

file_lines <- readLines(file_path, warn = FALSE)

header_line <- which(
  str_detect(file_lines, "^Crash_Number,")
)[1]

crash_raw <- read_csv(
  I(paste(
    file_lines[header_line:length(file_lines)],
    collapse = "\n"
  )),
  show_col_types = FALSE
)


# --------------------------------------------------
# 2. Select variables and process dates
# --------------------------------------------------

crash_data <- crash_raw %>%
  select(
    Crash_Number,
    Crash_Date,
    Crash_Time,
    Crash_Severity,
    Number_of_Vehicles,
    Total_Nonfatal_Injuries,
    Total_Fatal_Injuries,
    Manner_of_Collision,
    Vehicle_Configuration,
    Road_Surface_Condition,
    Weather_Condition
  ) %>%
  mutate(
    Crash_Date = dmy(Crash_Date),
    Year = year(Crash_Date),
    Month = month(Crash_Date)
  ) %>%
  filter(between(Year, 2017, 2023))


# --------------------------------------------------
# 3. Standardize missing values
# --------------------------------------------------

clean_category <- function(x) {
  x <- str_squish(x)
  
  x[str_to_lower(x) %in%
      c("unknown", "not reported", "")] <- NA_character_
  
  return(x)
}

crash_data <- crash_data %>%
  mutate(across(where(is.character), clean_category))


# --------------------------------------------------
# 4. Create binary injury outcome
# --------------------------------------------------

crash_data <- crash_data %>%
  mutate(
    Injury = case_when(
      Crash_Severity %in%
        c("Fatal injury", "Non-fatal injury") ~ 1L,
      
      Crash_Severity ==
        "Property damage only (none injured)" ~ 0L,
      
      TRUE ~ NA_integer_
    )
  )

unknown_outcomes <- crash_data %>%
  filter(is.na(Injury))

crash_clean <- crash_data %>%
  filter(!is.na(Injury))


# --------------------------------------------------
# 5. Process time of day
# --------------------------------------------------

crash_clean <- crash_clean %>%
  mutate(
    Hour = hour(Crash_Time),
    
    Time_Period = case_when(
      between(Hour, 0, 5)   ~ "Night",
      between(Hour, 6, 11)  ~ "Morning",
      between(Hour, 12, 17) ~ "Afternoon",
      between(Hour, 18, 23) ~ "Evening"
    ),
    
    Time_Period = factor(
      Time_Period,
      levels = c(
        "Morning", "Afternoon", "Evening", "Night"
      )
    )
  )


# --------------------------------------------------
# 6. Process collision types
# --------------------------------------------------

crash_clean <- crash_clean %>%
  mutate(
    Collision_Type = factor(Manner_of_Collision),
    Collision_Type = relevel(
      Collision_Type,
      ref = "Rear-end"
    )
  )

# --------------------------------------------------
# 7. Process weather conditions
# --------------------------------------------------

crash_clean <- crash_clean %>%
  mutate(
    Weather = case_when(
      str_detect(Weather_Condition, "Unknown") ~ NA_character_,
      
      str_detect(Weather_Condition, "Snow|Sleet") ~
        "Winter precipitation",
      
      str_detect(Weather_Condition,
                 "Fog|crosswinds|Blowing sand|Other") ~
        "Other adverse weather",
      
      str_detect(Weather_Condition, "Rain") ~ "Rain",
      
      str_detect(Weather_Condition, "Cloudy") ~ "Cloudy",
      
      str_detect(Weather_Condition, "Clear") ~ "Clear",
      
      TRUE ~ NA_character_
    ),
    
    Weather = relevel(factor(Weather), ref = "Clear")
  )

# --------------------------------------------------
# 8. Process road surface conditions
# --------------------------------------------------

crash_clean <- crash_clean %>%
  mutate(
    Road_Condition = case_when(
      Road_Surface_Condition == "Dry" ~ "Dry",
      
      Road_Surface_Condition %in%
        c("Wet", "Water (standing, moving)") ~ "Wet",
      
      Road_Surface_Condition %in%
        c("Snow", "Ice", "Slush") ~ "Snow/Ice",
      
      Road_Surface_Condition %in%
        c("Sand, mud, dirt, oil, gravel", "Other") ~ "Other",
      
      TRUE ~ NA_character_
    ),
    
    Road_Condition = relevel(
      factor(Road_Condition), ref = "Dry"
    )
  )

# --------------------------------------------------
# 9. Process vehicle configurations
# --------------------------------------------------

vehicle_indicator <- function(x, n, pattern) {
  case_when(
    str_detect(x, pattern) ~ 1L,
    
    is.na(x) |
      str_detect(x, "Unknown vehicle configuration|Reported but invalid") |
      str_detect(x, "\\(Passen$") |
      str_count(x, "V[0-9]+:") != n ~ NA_integer_,
    
    TRUE ~ 0L
  )
}

crash_clean <- crash_clean %>%
  mutate(
    Has_Passenger_Car = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "Passenger car"
    ),
    
    Has_Light_Truck = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "Light truck"
    ),
    
    Has_Heavy_Truck = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "Single-unit truck|Truck/trailer|Tractor|Truck tractor|Unknown heavy truck"
    ),
    
    Has_Bus = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "Bus"
    ),
    
    Has_Motorcycle = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "Motorcycle|MOPED"
    ),
    
    Has_Other_Vehicle = vehicle_indicator(
      Vehicle_Configuration,
      Number_of_Vehicles,
      "\\(Other\\)|Low Speed Vehicle|Motor home|All Terrain Vehicle"
    )
  )

# --------------------------------------------------
# 10. Process number of vehicles
# --------------------------------------------------

crash_clean <- crash_clean %>%
  mutate(
    Vehicle_Count = case_when(
      Number_of_Vehicles == 1 ~ "Single vehicle",
      Number_of_Vehicles == 2 ~ "Two vehicles",
      Number_of_Vehicles == 3 ~ "Three vehicles",
      Number_of_Vehicles >= 4 ~ "Four or more vehicles",
      TRUE ~ NA_character_
    ),
    
    Vehicle_Count = relevel(
      factor(Vehicle_Count),
      ref = "Two vehicles"
    )
  )

# --------------------------------------------------
# 11. Data verification
# --------------------------------------------------

# Dataset dimensions
print(dim(crash_data))
print(dim(unknown_outcomes))
print(dim(crash_clean))

# Duplicate crash IDs
print(sum(duplicated(crash_data$Crash_Number)))

# Missing values
print(colSums(is.na(crash_clean)))

# Outcome and categorical distributions
print(table(crash_clean$Injury))
print(table(crash_clean$Time_Period))
print(table(crash_clean$Collision_Type, useNA = "ifany"))
print(table(crash_clean$Weather, useNA = "ifany"))
print(table(crash_clean$Road_Condition, useNA = "ifany"))
print(table(crash_clean$Vehicle_Count, useNA = "ifany"))

# Vehicle indicator distributions
crash_clean %>%
  select(starts_with("Has_")) %>%
  lapply(table, useNA = "ifany") %>%
  print()

# Dataset structure
glimpse(crash_clean)

# --------------------------------------------------
# 12. Construct final analysis datasets
# --------------------------------------------------

# Dataset for exploratory data analysis
crash_eda <- crash_clean %>%
  select(
    Crash_Number,
    Year,
    Month,
    Hour,
    Injury,
    Time_Period,
    Collision_Type,
    Weather,
    Road_Condition,
    Vehicle_Count,
    starts_with("Has_")
  )

# Complete-case dataset for logistic regression
crash_model <- crash_eda %>%
  drop_na()

# Check dataset dimensions
print(dim(crash_eda))
print(dim(crash_model))

# Check missing values
print(colSums(is.na(crash_model)))

# Check number of excluded records
print(nrow(crash_eda) - nrow(crash_model))

# Check percentage of retained records
print(nrow(crash_model) / nrow(crash_eda) * 100)

# Compare injury distributions
print(prop.table(table(crash_eda$Injury)) * 100)
print(prop.table(table(crash_model$Injury)) * 100)

# Check final model dataset structure
glimpse(crash_model)