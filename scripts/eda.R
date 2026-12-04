library(dplyr)
library(ggplot2)
library(docopt)

usage <- "Generate exploratory summaries for the bank marketing training set.

Usage:
  eda.R --input=<file> --output-dir=<dir>

Options:
  --input=<file>      Path to the training CSV.
  --output-dir=<dir>  Directory for the EDA outputs.
"

args <- docopt::docopt(usage)
output_dir <- args[["output_dir"]]
bank_df <- readr::read_csv(args[["input"]], show_col_types = FALSE)

required_columns <- c(
  "age", "marital", "job", "education", "default",
  "balance", "housing", "loan", "y"
)

missing_columns <- setdiff(required_columns, names(bank_df))

if (length(missing_columns) > 0) {
  stop("Missing required columns: ", paste(missing_columns, collapse = ", "))
}

if (nrow(bank_df) == 0) {
  stop("The training CSV contains no rows.")
}

if (anyNA(bank_df$y) || !setequal(unique(bank_df$y), c("no", "yes"))) {
  stop("The target column 'y' must contain both 'no' and 'yes', with no missing values.")
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Class balance of the target (term deposit subscription).
bank_df |>
  rename(is_deposit = y) |>
  count(is_deposit) |>
  mutate(perc = round(n / sum(n) * 100, 2)) |>
  readr::write_csv(file.path(output_dir, "eda-target-distribution.csv"))

#### Filter the columns age, marital, job, education and the target column y
bank_demo_df <- bank_df |> select(age, marital, job, education, y) |>
  rename(is_deposit = y)

# Summary statistics for client age.
bank_demo_df |>
  summarise(
    mean = mean(age, na.rm = TRUE),
    sd = sd(age, na.rm = TRUE),
    min = min(age, na.rm = TRUE),
    q1 = quantile(age, 0.25, na.rm = TRUE),
    median = median(age, na.rm = TRUE),
    q3 = quantile(age, 0.75, na.rm = TRUE),
    max = max(age, na.rm = TRUE)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-age-summary.csv"))

age_distribution_plot <- ggplot(bank_demo_df, aes(x = age)) +
  geom_histogram(bins = 30, color = 'lightgrey') +
  labs(
    x = "Age (years)",
    y = "Number of clients",
    title = "Distribution of client age"
  )

ggsave(
  filename = file.path(output_dir, "eda-age-distribution.png"),
  plot = age_distribution_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Summary statistics for client age, by term deposit subscription.
bank_demo_df |>
  group_by(is_deposit) |>
  summarise(
    mean = mean(age, na.rm = TRUE),
    sd = sd(age, na.rm = TRUE),
    min = min(age, na.rm = TRUE),
    q1 = quantile(age, 0.25, na.rm = TRUE),
    median = median(age, na.rm = TRUE),
    q3 = quantile(age, 0.75, na.rm = TRUE),
    max = max(age, na.rm = TRUE)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-age-by-deposit.csv"))

age_density_by_deposit_plot <- ggplot(bank_demo_df, aes(x = age, fill = is_deposit)) +
  geom_density(alpha = 0.5) +
  labs(
    x = "Age (years)",
    y = "Density",
    fill = "Term deposit subscription",
    title = "Age by term deposit subscription"
  )

ggsave(
  filename = file.path(output_dir, "eda-age-density-by-deposit.png"),
  plot = age_density_by_deposit_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Term deposit subscription rate by age group.
bank_demo_df |>
  mutate(age_group = cut(
    age,
    breaks = c(17, 25, 35, 45, 55, 65, Inf),
    labels = c("18-25", "26-35", "36-45", "46-55", "56-65", "66+")
  )) |>
  group_by(age_group) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-age-group-subscription.csv"))

age_group_subscription_plot <- bank_demo_df |>
  mutate(age_group = cut(
    age,
    breaks = c(17, 25, 35, 45, 55, 65, Inf),
    labels = c("18-25", "26-35", "36-45", "46-55", "56-65", "66+")
  )) |>
  ggplot(aes(x = age_group, fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Age group (years)",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by age group"
  )

ggsave(
  filename = file.path(output_dir, "eda-age-group-subscription.png"),
  plot = age_group_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Marital status distribution and term deposit subscription rate.
bank_demo_df |>
  group_by(marital) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-marital-subscription.csv"))

marital_subscription_plot <- ggplot(bank_demo_df, aes(x = marital, fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Marital status",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by marital status"
  )

ggsave(
  filename = file.path(output_dir, "eda-marital-subscription.png"),
  plot = marital_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Job distribution and term deposit subscription rate.
bank_demo_df |>
  group_by(job) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-job-subscription.csv"))

#### Order jobs by subscription rate so the plot is easier to read
job_order <- bank_demo_df |>
  group_by(job) |>
  summarise(rate = mean(is_deposit == "yes")) |>
  arrange(rate) |>
  pull(job)

job_subscription_plot <- ggplot(bank_demo_df, aes(y = factor(job, levels = job_order), fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Proportion",
    y = "Job type",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by job type"
  )

ggsave(
  filename = file.path(output_dir, "eda-job-subscription.png"),
  plot = job_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Education distribution and term deposit subscription rate.
bank_demo_df |>
  group_by(education) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  readr::write_csv(file.path(output_dir, "eda-education-subscription.csv"))

education_subscription_plot <- ggplot(bank_demo_df,
                                      aes(x = factor(education, levels = c("primary", "secondary", "tertiary", "unknown")),
                                          fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Education level",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by education level"
  )

ggsave(
  filename = file.path(output_dir, "eda-education-subscription.png"),
  plot = education_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

#### Filter the columns default, balance, housing, loan and the target columns of y
bank_fin_df <- bank_df |> select(default, balance, housing, loan, y) |>
  rename(is_deposit = y)

# Credit default status and term deposit subscription rate.
bank_fin_df |>
  group_by(default) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-credit-default-subscription.csv"))

credit_default_subscription_plot <- ggplot(bank_fin_df, aes(x = default, fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Credit default",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by credit default status"
  )

ggsave(
  filename = file.path(output_dir, "eda-credit-default-subscription.png"),
  plot = credit_default_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Housing loan status and term deposit subscription rate.
bank_fin_df |>
  group_by(housing) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-housing-loan-subscription.csv"))

housing_loan_subscription_plot <- ggplot(bank_fin_df, aes(x = housing, fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Housing loan",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by housing loan status"
  )

ggsave(
  filename = file.path(output_dir, "eda-housing-loan-subscription.png"),
  plot = housing_loan_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Personal loan status and term deposit subscription rate.
bank_fin_df |>
  group_by(loan) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-personal-loan-subscription.csv"))

personal_loan_subscription_plot <- ggplot(bank_fin_df, aes(x = loan, fill = is_deposit)) +
  geom_bar(position = "fill") +
  labs(
    x = "Personal loan",
    y = "Proportion",
    fill = "Term deposit subscription",
    title = "Term deposit subscription by personal loan status"
  )

ggsave(
  filename = file.path(output_dir, "eda-personal-loan-subscription.png"),
  plot = personal_loan_subscription_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Any loan (housing or personal) and term deposit subscription rate.
bank_fin_df |>
  mutate(any_loan = if_else(housing == "yes" | loan == "yes", "Yes", "No")) |>
  group_by(any_loan) |>
  summarise(
    n = n(),
    n_yes = sum(is_deposit == "yes"),
    perc_yes = round(n_yes / n * 100, 2)
  ) |>
  mutate(perc = round(n / sum(n) * 100, 2), .after = n) |>
  arrange(desc(n)) |>
  readr::write_csv(file.path(output_dir, "eda-any-loan-subscription.csv"))

# Term deposit subscription rate by combination of housing and personal loans.
bank_fin_df |>
  mutate(loan_status = case_when(
    housing == "yes" & loan == "yes" ~ "Both loans",
    housing == "yes" ~ "Housing loan only",
    loan == "yes" ~ "Personal loan only",
    TRUE ~ "No loans"
  )) |>
  group_by(loan_status) |>
  summarise(
    n = n(),
    subscription_rate = round(mean(is_deposit == "yes") * 100, 2)
  ) |>
  arrange(desc(subscription_rate)) |>
  readr::write_csv(file.path(output_dir, "eda-loan-status-subscription.csv"))

# Summary statistics for client account balance.
bank_fin_df |>
  summarise(
    mean = mean(balance, na.rm = TRUE),
    sd = sd(balance, na.rm = TRUE),
    min = min(balance, na.rm = TRUE),
    q1 = quantile(balance, 0.25, na.rm = TRUE),
    median = median(balance, na.rm = TRUE),
    q3 = quantile(balance, 0.75, na.rm = TRUE),
    max = max(balance, na.rm = TRUE),
    perc_negative = round(mean(balance < 0, na.rm = TRUE) * 100, 2)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-balance-summary.csv"))

balance_distribution_plot <- ggplot(bank_fin_df, aes(x = balance)) +
  geom_histogram(bins = 30, color = 'lightgrey') +
  labs(
    x = "Average yearly account balance (euros)",
    y = "Number of clients",
    title = "Distribution of account balance (zoomed in)"
  ) +
  coord_cartesian(xlim = c(-2000, 15000))

ggsave(
  filename = file.path(output_dir, "eda-balance-distribution.png"),
  plot = balance_distribution_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Summary statistics for client account balance, by term deposit subscription.
bank_fin_df |>
  group_by(is_deposit) |>
  summarise(
    mean = mean(balance, na.rm = TRUE),
    sd = sd(balance, na.rm = TRUE),
    min = min(balance, na.rm = TRUE),
    q1 = quantile(balance, 0.25, na.rm = TRUE),
    median = median(balance, na.rm = TRUE),
    q3 = quantile(balance, 0.75, na.rm = TRUE),
    max = max(balance, na.rm = TRUE),
    perc_negative = round(mean(balance < 0, na.rm = TRUE) * 100, 2)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-balance-by-deposit.csv"))

balance_density_by_deposit_plot <- ggplot(bank_fin_df, aes(x = balance, fill = is_deposit)) +
  geom_density(alpha = 0.5) +
  labs(
    x = "Average yearly account balance (euros)",
    y = "Density",
    fill = "Term deposit subscription",
    title = "Account balance by term deposit subscription"
  ) +
  coord_cartesian(xlim = c(-1000, 10000))

ggsave(
  filename = file.path(output_dir, "eda-balance-density-by-deposit.png"),
  plot = balance_density_by_deposit_plot,
  width = 7,
  height = 5,
  dpi = 300
)

balance_boxplot_by_deposit_plot <- ggplot(bank_fin_df, aes(x = is_deposit, y = balance, fill = is_deposit)) +
  geom_boxplot(outlier.alpha = 0.1) +
  labs(
    x = "Term deposit subscription",
    y = "Average yearly account balance (euros)",
    fill = "Term deposit subscription",
    title = "Account balance by term deposit subscription (zoomed in)"
  ) +
  coord_cartesian(ylim = c(-1000, 5000))

ggsave(
  filename = file.path(output_dir, "eda-balance-boxplot-by-deposit.png"),
  plot = balance_boxplot_by_deposit_plot,
  width = 7,
  height = 5,
  dpi = 300
)

# Median and mean account balance by credit default status.
bank_fin_df |>
  group_by(default) |>
  summarise(
    median_balance = median(balance, na.rm = TRUE),
    mean_balance = mean(balance, na.rm = TRUE)
  ) |>
  readr::write_csv(file.path(output_dir, "eda-balance-by-default.csv"))
