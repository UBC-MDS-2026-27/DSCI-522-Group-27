usage <- "Evaluate model on training data and fit best model from cross-validation on test.

Usage:
  model_evaluation_and_fitting.R --input=<file> --test=<file> --output-dir=<dir> [--threshold=<t>] [--seed=<n>]

Options:
  --input=<file>       Path to the training CSV.
  --test=<file>        Path to the test CSV.
  --output-dir=<dir>   Directory for the graph (.png) and table (.csv) outputs.
  --threshold=<t>      Classification threshold used on the test set [default: 0.15].
  --seed=<n>           Random seed for the cross-validation folds [default: 522].
"

suppressPackageStartupMessages({
  library(docopt)
  library(tidyverse)
  library(tidymodels)
})

args <- docopt::docopt(usage)

input_path <- args[["--input"]]
test_path  <- args[["--test"]]
output_dir <- args[["--output-dir"]]
threshold  <- as.numeric(args[["--threshold"]])
seed       <- as.integer(args[["--seed"]])

if (is.na(threshold) || threshold < 0 || threshold > 1) {
  stop("--threshold must be a number between 0 and 1.")
}
if (is.na(seed)) {
  stop("--seed must be a whole number.")
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Read in training data
train_df <- read_csv(input_path, show_col_types = FALSE)

predictor_cols <- c(
  "age", "marital", "job", "education", "default", "balance",
  "housing", "loan", "poutcome")

training_data <- train_df |>
  select(all_of(c(predictor_cols, "y"))) |>
  mutate(y = factor(y, levels = c("yes", "no")))

# preprocessor
preprocessor <- recipe(y ~ ., data = training_data) |>
  step_dummy(marital, job, education, default, housing, loan, poutcome) |>
  step_normalize(age, balance)

# logistic regression
logistic_model <- logistic_reg() |>
  set_engine("glm") |>
  set_mode("classification")

pipe_logistic <- workflow() |>
  add_recipe(preprocessor) |>
  add_model(logistic_model)

# 5-fold cross validation (seeded so the folds are the same every run)
set.seed(seed)
folds <- vfold_cv(training_data, v = 5, strata = y)
cv_metrics <- metric_set(accuracy, recall, precision, f_meas, roc_auc)

logistic_cv <- fit_resamples(
  pipe_logistic,
  resamples = folds,
  metrics = cv_metrics,
  control = control_resamples(save_pred = TRUE))

preds <- collect_predictions(logistic_cv)
thresholds <- seq(0.05, 0.50, by = 0.05)

# Precision, recall, and F1 at each threshold
multi_metrics <- metric_set(f_meas, precision, recall, accuracy)

threshold_full <- map(thresholds, \(t) {
  preds |>
    mutate(.pred_class = factor(if_else(.pred_yes >= t, "yes", "no"),
                                levels = c("yes", "no"))) |>
    group_by(id) |>
    multi_metrics(truth = y, estimate = .pred_class) |>
    group_by(.metric) |>
    summarise(mean = mean(.estimate, na.rm = TRUE)) |>
    mutate(threshold = t)
}) |>
  list_rbind()

# Table: mean cross-validation scores per candidate threshold, ranked by F1
threshold_table <- threshold_full |>
  pivot_wider(names_from = .metric, values_from = mean) |>
  arrange(desc(f_meas)) |>
  select(Threshold = threshold,
         `F1 (%)` = f_meas,
         `Precision (%)` = precision,
         `Recall (%)` = recall,
         `Accuracy (%)` = accuracy) |>
  mutate(Threshold = round(Threshold, 2),
         across(-Threshold, \(x) round(100 * x, 2)))

write_csv(threshold_table, file.path(output_dir, "bank_thresholds.csv"))

# Test data evaluation
test_data <- read_csv(test_path, show_col_types = FALSE)

# Fit on the full training data and predict on test data
logistic_fit <- fit(pipe_logistic, data = training_data)

# Adjust the threshold (default 0.15)
logistic_prob <- predict(logistic_fit, test_data, type = "prob")$.pred_yes
actual_yes <- test_data$y == "yes"
logistic_yes <- logistic_prob >= threshold

test_accuracy  <- mean(logistic_yes == actual_yes)
test_precision <- mean(actual_yes[logistic_yes])
test_recall    <- mean(logistic_yes[actual_yes])

# Calculate F1 and other metric scores
scores <- rbind(
  "Logistic regression" = c(
    accuracy = test_accuracy,
    precision = test_precision,
    recall = test_recall,
    f1 = 2 * test_precision * test_recall / (test_precision + test_recall)
  )
)

# Table: test-set scores
test_table <- data.frame(
  Model = rownames(scores),
  `F1 (%)` = round(100 * scores[, "f1"], 2),
  `Precision (%)` = round(100 * scores[, "precision"], 2),
  `Recall (%)` = round(100 * scores[, "recall"], 2),
  `Accuracy (%)` = round(100 * scores[, "accuracy"], 2),
  check.names = FALSE,
  row.names = NULL
)

write_csv(test_table, file.path(output_dir, "bank_test_scores.csv"))

# Confusion matrix on the test set
test_preds_class <- tibble(
  y = factor(test_data$y, levels = c("yes", "no")),
  .pred_class = factor(if_else(logistic_prob >= threshold, "yes", "no"),
                       levels = c("yes", "no"))
)

cm_test <- conf_mat(test_preds_class, truth = y, estimate = .pred_class)

# Table: confusion matrix (rows = predicted, columns = actual)
cm_table <- as_tibble(cm_test$table) |>
  pivot_wider(names_from = Truth, values_from = n, names_prefix = "Actual_") |>
  rename(Predicted = Prediction)

write_csv(cm_table, file.path(output_dir, "bank_test_confusion_matrix.csv"))

# Figure: test-set metrics bar chart
metric_plot_data <- data.frame(
  metric = factor(
    c("Accuracy", "Precision", "Recall", "F1"),
    levels = rev(c("Accuracy", "Precision", "Recall", "F1"))
  ),
  percent = 100 * unname(scores["Logistic regression", c("accuracy", "precision", "recall", "f1")])
)

metrics_plot <- ggplot(metric_plot_data, aes(x = percent, y = metric)) +
  geom_col(fill = "blue", width = 0.5) +
  geom_text(
    aes(label = sprintf("%.2f%%", percent)),
    hjust = 0,
    size = 4
  ) +
  scale_x_continuous(
    breaks = seq(0, 100, by = 20),
    expand = expansion(mult = c(0, 0.02))
  ) +
  coord_cartesian(xlim = c(0, 100)) +
  labs(x = "Test-set score (%)", y = NULL) +
  theme_minimal(base_size = 12)

ggsave(
  file.path(output_dir, "bank_test_metrics.png"),
  plot = metrics_plot, width = 6, height = 3.5, dpi = 300
)

# Figure: test-set confusion matrix heatmap
cm_plot <- autoplot(cm_test, type = "heatmap")

ggsave(
  file.path(output_dir, "bank_test_confusion.png"),
  plot = cm_plot, width = 6, height = 4, dpi = 300
)