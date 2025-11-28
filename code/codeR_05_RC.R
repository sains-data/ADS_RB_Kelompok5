# List of required packages
required_packages <- c("dplyr", "ggplot2", "stringr", "readr", "gplots")

# Check which packages are not installed
missing_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]

# Install missing packages
if(length(missing_packages) > 0) {
  install.packages(missing_packages)
}

# Load all packages
lapply(required_packages, library, character.only = TRUE)

raw_df <- read_csv("data/ads-dataset.csv", show_col_types = FALSE)

clean_hours <- function(text) {
  text_lower <- tolower(text)
  hours <- as.numeric(str_extract(text_lower, "\\d+"))
  
  # If digits are not found return NA
  if (is.na(hours)) {
    return(NA)
  }
  
  is_per_day <- str_detect(text_lower, "hari|perhari|per hari|/hari")
  is_per_week <- str_detect(text_lower, "minggu|perminggu|per minggu|/minggu")
  
  if (is_per_day) {
    hours_per_week <- hours * 7 # Converts daily to weekly
  } else {
    hours_per_week <- hours
  }
  
  if (is.na(hours_per_week) || hours_per_week == 0 || hours_per_week > 84) {
    return(NA)
  }
  
  return(hours_per_week)
}

text_time <- raw_df$`Rata-rata belajar perminggu (dalam jam) :`

df <- data.frame(
  program =raw_df$`Program Studi :`,
  hours_per_week = sapply(text_time, clean_hours)
)

df_clean <- df %>% 
  filter(!is.na(hours_per_week))

# ================================================

standardize_majors <- function(data, column_name) {
  library(stringr)
  
  # Function to categorize programs
  categorize_program <- function(value) {
    # Convert to lowercase and trim whitespace
    clean_value <- str_trim(tolower(as.character(value)))
    
    # Check if it starts with "teknik"
    if (str_starts(clean_value, "teknik")) {
      return("Teknik Program")
    }
    
    # Check if it's one of the science programs
    science_programs <- c("biologi", "fisika", "matematika", "kimia")
    if (clean_value %in% science_programs || str_starts(clean_value, "sains")) {
      return("Sains Program")
    }
    
    # Everything else is "Other Programs"
    return("Other Programs")
  }
  
  # Apply categorization to the specified column
  new_col_name <- paste0(column_name, "_standardized")
  data[[new_col_name]] <- sapply(data[[column_name]], categorize_program)
  
  return(data)
}

df_clean <- standardize_majors(df_clean, "program")


# Shows the program distribution
barplot(
  table(df_clean$program_standardized),
  main = "Distribusi Program Studi",
  xlab = "Program Studi",
  ylab = "Frekuensi",
  col = c("lightblue", "lightgreen", "grey"),
  border = "black"
)

# Undersampling due to skewed distribution
balance_groups <- function(data, group_column) {
  library(dplyr)
  
  # Count observations per group (excluding "Other Programs")
  group_counts <- data %>%
    filter(get(group_column) != "Other Programs") %>%
    count(!!sym(group_column))
  
  # Find the minimum count between Teknik and Sains
  min_count <- min(group_counts$n)
  
  # Sample equally from each group
  balanced_data <- data %>%
    filter(get(group_column) != "Other Programs") %>%
    group_by(!!sym(group_column)) %>%
    slice_sample(n = min_count) %>%
    ungroup()
  
  # Add back "Other Programs" if you want to keep them
  other_data <- data %>%
    filter(get(group_column) == "Other Programs")
  
  final_data <- bind_rows(balanced_data, other_data)
  
  return(final_data)
}

df_bal <- balance_groups(df_clean, "program_standardized")

# Shows the new program distribution
barplot(
  table(df_bal$program_standardized),
  main = "Distribusi Program Studi",
  xlab = "Program Studi",
  ylab = "Frekuensi",
  col = c("lightblue", "lightgreen", "grey"),
  border = "black"
)


# Shows the distribution of data points based on gender
violin <- df_bal%>% 
  ggplot(aes(x=program_standardized, y=hours_per_week, fill=program_standardized))+
  geom_violin() +
  xlab("Program Studi")

violin + geom_boxplot(width=0.2)


# ANOVA TEST
model <- aov(
  hours_per_week ~ program_standardized,
  data = df_bal
)

summary(model)

anova_p <- 0.00172
if (anova_p < 0.05) {
  cat("Reject the null hypotheses and Accept the alternative")
} else {
  cat("Fail to reject the null hypotheses, Accept the null hypotheses")
}

# Interval plots comparison
library(gplots)

plotmeans(
  hours_per_week ~ program_standardized, 
  data=df_clean,
  p=0.95,
  n.label = FALSE)


# Tukey's Test

df_bal$program_standardized <- factor(
  df_bal$program_standardized,
  labels = c("S", "T", "O")
)

model2 <- aov(
  hours_per_week ~ program_standardized,
  data = df_bal
)

plot(TukeyHSD(model2, conf.level=0.95))
