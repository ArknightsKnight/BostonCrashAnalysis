# DS 5110 | Exploratory Data Analysis (EDA)
# Counts refer to all crashes; injury rates use known outcomes.

# Setup and Helper Functions
=

if (!exists('crash_eda')) source('data_cleaning.R')

library(ggplot2)

rate_table <- function(d, variable) {
  d <- d[!is.na(d[[variable]]), ]
  groups <- split(d$Injury, d[[variable]], drop=TRUE)
  
  data.frame(
    group=names(groups),
    total=sapply(groups,length),
    known=sapply(groups,function(x) sum(!is.na(x))),
    injury=sapply(groups,function(x) sum(x==1,na.rm=TRUE)),
    row.names=NULL
  ) |>
    transform(
      rate=ifelse(known>0, injury/known, NA_real_),
      unknown=total-known
    )
}

export <- function(d,name) 
  write.csv(d,paste0('results/',name,'.csv'),row.names=FALSE)

save_plot <- function(p,name,w=8,h=4.5) 
  ggsave(paste0('figures/',name,'.png'),p,
         width=w,height=h,dpi=160,bg='white')

style <- theme_minimal(base_size=12) + 
  theme(
    panel.grid.minor=element_blank(),
    plot.title.position='plot'
  )


# 1. Crash Severity Distribution


severity <- data.frame(
  group=c('No injury','Injury','Unknown'),
  n=c(
    sum(crash_data$Injury==0,na.rm=TRUE),
    sum(crash_data$Injury==1,na.rm=TRUE),
    sum(is.na(crash_data$Injury))
  )
)

severity$percent <- 100*severity$n/sum(severity$n)

export(severity,'severity')

save_plot(
  ggplot(severity,aes(group,n))+
    geom_col(fill='#286582')+
    geom_text(aes(label=n),vjust=-.4)+
    labs(
      title='Reported crash outcomes',
      x=NULL,
      y='Crashes'
    )+
    style,
  'severity'
)



# 2. Annual Crash Trends
# 3. Monthly Crash Patterns
# 4. Hourly Crash Frequency and Injury Rates

for (v in c('Year','Month','Hour')) {
  
  t <- rate_table(crash_data,v)
  t$group <- as.integer(t$group)
  t <- t[order(t$group),]
  
  export(t,tolower(v))
  
  save_plot(
    ggplot(t,aes(group,total))+
      geom_line(color='#286582')+
      geom_point(color='#286582')+
      labs(
        title=paste('Crash frequency by',tolower(v)),
        x=v,
        y='All crashes'
      )+
      style,
    paste0(tolower(v),'_count')
  )
  
  save_plot(
    ggplot(t,aes(group,100*rate))+
      geom_line(color='#286582')+
      geom_point(color='#286582')+
      labs(
        title=paste('Injury rate by',tolower(v)),
        x=v,
        y='Injury among known outcomes (%)'
      )+
      style,
    paste0(tolower(v),'_rate')
  )
}


# 4. Time Period Analysis
# 5. Collision Type Analysis
# 6. Weather Condition Analysis
# 7. Road Condition Analysis
# 9. Vehicle Count Analysis


for (v in c('Time_Period','Collision_Type','Weather',
            'Road_Condition','Vehicle_Count')) {
  
  t <- rate_table(crash_data,v)
  
  export(t,tolower(v))
  
  save_plot(
    ggplot(t,aes(reorder(group,total),total))+
      geom_col(fill='#286582')+
      coord_flip()+
      labs(
        title=paste('Crash counts:',gsub('_',' ',v)),
        x=NULL,
        y='All crashes'
      )+
      style,
    paste0(tolower(v),'_count')
  )
  
  save_plot(
    ggplot(t,aes(reorder(group,rate),100*rate))+
      geom_col(fill='#286582')+
      coord_flip()+
      labs(
        title=paste('Injury rates:',gsub('_',' ',v)),
        x=NULL,
        y='Injury among known outcomes (%)'
      )+
      style,
    paste0(tolower(v),'_rate')
  )
}



# 8. Vehicle Type Indicators and Injury Rates


vehicle <- do.call(
  rbind,
  lapply(names(patterns),function(v) 
    transform(rate_table(crash_data,v),vehicle=v))
)

export(vehicle,'vehicle_indicators')

save_plot(
  ggplot(vehicle,aes(vehicle,100*rate,fill=factor(group)))+
    geom_col(position='dodge')+
    coord_flip()+
    labs(
      title='Injury rates with and without each vehicle type',
      x=NULL,
      y='Known outcomes (%)',
      fill='Involved (1=yes)'
    )+
    style,
  'vehicle_indicators'
)


# 10. Unknown Injury Outcomes Analysis


# Annual Proportion of Unknown Outcomes

y <- rate_table(crash_data,'Year')

y$unknown_rate <- y$unknown/y$total

export(y,'unknown_by_year')

save_plot(
  ggplot(y,aes(as.integer(group),100*unknown_rate))+
    geom_line(color='#a55a32')+
    geom_point(color='#a55a32')+
    labs(
      title='Unknown injury outcomes by year',
      x='Year',
      y='Unknown / all crashes (%)'
    )+
    style,
  'unknown_by_year'
)


# Comparison of Known and Unknown Outcome Records

compare <- do.call(
  rbind,
  lapply(predictors,function(v) {
    
    group <- ifelse(
      is.na(crash_data[[v]]),
      'Missing predictor',
      as.character(crash_data[[v]])
    )
    
    known <- !is.na(crash_data$Injury)
    
    a <- as.data.frame(
      table(group,outcome=ifelse(known,'Known','Unknown'))
    )
    
    a$share <- a$Freq/ave(a$Freq,a$outcome,FUN=sum)
    a$variable <- v
    
    a
  })
)

export(compare,'known_unknown_comparison')


# 11. EDA Summary and Results

print(severity)
print(y)
print(vehicle)