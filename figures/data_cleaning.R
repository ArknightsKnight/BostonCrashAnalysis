# DS 5110 | Boston crash analysis | clean the December 6 export.
# Run from the repository root. One observation is one reported crash.
file_path <- 'data/CrashDetails_3502go4l2hwczltwv4fti1x4.csv'
dir.create('results', showWarnings = FALSE)
dir.create('figures', showWarnings = FALSE)
crash_raw <- read.csv(file_path, check.names = FALSE, colClasses = 'character',
                      na.strings = c('', 'NA'), fill = TRUE)
# The export includes three non-crash footer rows. Filter explicitly.
valid <- grepl('^[0-9]+$', crash_raw[['Crash Number']]) &
  trimws(crash_raw[['City Town Name']]) == 'BOSTON'
raw <- crash_raw[which(valid), ]
clean_category <- function(x) {
  x <- trimws(gsub('[[:space:]]+', ' ', x))
  x[tolower(x) %in% c('', 'unknown', 'not reported')] <- NA_character_
  x
}
crash_data <- data.frame(
  Crash_Number = raw[['Crash Number']],
  Crash_Date = as.Date(raw[['Crash Date']], format = '%m/%d/%Y'),
  Crash_Time = clean_category(raw[['Crash Time']]),
  Crash_Severity = clean_category(raw[['Crash Severity']]),
  Number_of_Vehicles = as.integer(raw[['Number of Vehicles']]),
  Total_Nonfatal_Injuries = as.integer(raw[['Total Non-Fatal Injuries']]),
  Total_Fatal_Injuries = as.integer(raw[['Total Fatalities']]),
  Manner_of_Collision = clean_category(raw[['Manner of Collision']]),
  Vehicle_Configuration = clean_category(raw[['Vehicle Configuration (All Vehicles)']]),
  Road_Surface_Condition = clean_category(raw[['Road Surface Condition']]),
  Weather_Condition = clean_category(raw[['Weather Conditions']]), stringsAsFactors = FALSE)
crash_data$Year <- as.integer(format(crash_data$Crash_Date, '%Y'))
crash_data$Month <- as.integer(format(crash_data$Crash_Date, '%m'))
stopifnot(!anyNA(crash_data$Year), all(crash_data$Year == as.integer(raw[['Crash Year']])))
crash_data <- subset(crash_data, Year >= 2017 & Year <= 2023)
stopifnot(!anyDuplicated(crash_data$Crash_Number))
# Do not infer an outcome from missing injury counts.
crash_data$Injury <- ifelse(crash_data$Crash_Severity %in% c('Fatal injury', 'Non-fatal injury'), 1L,
  ifelse(crash_data$Crash_Severity %in% 'Property damage only (none injured)', 0L, NA_integer_))
# Parse 12-hour AM/PM time, independent of system locale/time zone.
clock <- crash_data$Crash_Time
ok <- !is.na(clock) & grepl('^[0-9]{1,2}:[0-9]{2} [AP]M$', clock)
crash_data$Hour <- NA_integer_
crash_data$Hour[ok] <- as.integer(sub(':.*', '', clock[ok])) %% 12L +
  12L * grepl('PM$', clock[ok])
crash_data$Time_Period <- cut(crash_data$Hour, breaks = c(-1,5,11,17,23),
  labels = c('Night','Morning','Afternoon','Evening'))
crash_data$Time_Period <- relevel(crash_data$Time_Period, 'Morning')
# Retain the original collision labels; reference categories are explicit.
crash_data$Collision_Type <- relevel(factor(crash_data$Manner_of_Collision), 'Rear-end')
w <- crash_data$Weather_Condition
weather <- rep(NA_character_, length(w))
# Mixed conditions: winter > other adverse > rain > cloudy > clear.
weather[grepl('Clear', w)] <- 'Clear'
weather[grepl('Cloudy', w)] <- 'Cloudy'
weather[grepl('Rain', w)] <- 'Rain'
weather[grepl('Fog|crosswinds|Blowing sand|Other', w)] <- 'Other adverse weather'
weather[grepl('Snow|Sleet', w)] <- 'Winter precipitation'
weather[grepl('Unknown|Not Reported', w, ignore.case = TRUE)] <- NA_character_
crash_data$Weather <- relevel(factor(weather), 'Clear')
r <- crash_data$Road_Surface_Condition
road <- rep(NA_character_, length(r))
road[r %in% 'Dry'] <- 'Dry'
road[r %in% c('Wet','Water (standing, moving)')] <- 'Wet'
road[r %in% c('Snow','Ice','Slush')] <- 'Snow/Ice'
road[r %in% c('Sand, mud, dirt, oil, gravel','Other')] <- 'Other'
crash_data$Road_Condition <- relevel(factor(road), 'Dry')
# A type observed in an incomplete description is a known positive;
# absence is unknown unless all vehicle descriptions are valid and present.
vehicle_indicator <- function(x, n, pattern) {
  matches <- gregexpr('V[0-9]+:', ifelse(is.na(x), '', x))
  count <- lengths(regmatches(ifelse(is.na(x), '', x), matches))
  incomplete <- is.na(x) | is.na(n) | n < 1 | count != n |
    grepl('Unknown vehicle configuration|Reported but invalid|\\(Passen$', x)
  ifelse(grepl(pattern, x), 1L, ifelse(incomplete, NA_integer_, 0L))
}
patterns <- c(Has_Passenger_Car='Passenger car', Has_Light_Truck='Light truck',
  Has_Heavy_Truck='Single-unit truck|Truck/trailer|Tractor|Truck tractor|Unknown heavy truck',
  Has_Bus='Bus', Has_Motorcycle='Motorcycle|MOPED',
  Has_Other_Vehicle='\\(Other\\)|Low Speed Vehicle|Motor home|All Terrain Vehicle')
for (v in names(patterns)) crash_data[[v]] <- vehicle_indicator(
  crash_data$Vehicle_Configuration, crash_data$Number_of_Vehicles, patterns[[v]])
n <- crash_data$Number_of_Vehicles
crash_data$Vehicle_Count <- factor(ifelse(n == 1, 'Single vehicle',
  ifelse(n == 2, 'Two vehicles', ifelse(n == 3, 'Three vehicles',
  ifelse(n >= 4, 'Four or more vehicles', NA_character_)))),
  levels = c('Two vehicles','Single vehicle','Three vehicles','Four or more vehicles'))
unknown_outcomes <- subset(crash_data, is.na(Injury))
crash_clean <- subset(crash_data, !is.na(Injury))
predictors <- c('Time_Period','Collision_Type','Weather','Road_Condition','Vehicle_Count',names(patterns))
crash_eda <- crash_clean[c('Crash_Number','Year','Month','Hour','Injury',predictors)]
crash_model <- crash_eda[complete.cases(crash_eda), ]
stopifnot(!anyNA(crash_model), all(crash_model$Injury %in% 0:1))
flow <- data.frame(stage=c('CSV rows including footer','Boston crash records','Study-period crashes',
  'Known outcomes','Unknown outcomes','Complete cases','Known outcomes excluded'),
  n=c(nrow(crash_raw),nrow(raw),nrow(crash_data),nrow(crash_eda),nrow(unknown_outcomes),
  nrow(crash_model),nrow(crash_eda)-nrow(crash_model)))
missingness <- data.frame(variable=names(crash_eda), missing=colSums(is.na(crash_eda)))
write.csv(flow,'results/data_flow.csv',row.names=FALSE)
write.csv(missingness,'results/missingness.csv',row.names=FALSE)
write.csv(crash_eda,'data/crash_eda.csv',row.names=FALSE)
write.csv(crash_model,'data/crash_model.csv',row.names=FALSE)
print(flow); print(missingness); print(prop.table(table(crash_eda$Injury))); print(prop.table(table(crash_model$Injury)))
