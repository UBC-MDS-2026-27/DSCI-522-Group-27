library(docopt)
library(pointblank)
library(dplyr)
library(readr)
library(rsample)

usage <- "Clean, validate, and split raw data into training and test sets.

Usage:
  cleaning_validation_split.R --input=<file> --output-dir=<dir>

Options:
  --input=<file>      Path to the raw data file (semicolon-delimited, with a header).
  --output-dir=<dir>  Directory for the training and test data splits.
"

args <- docopt::docopt(usage)
output_dir <- args[["output_dir"]]

VALUE_RANGES <- list(
  age = c(18, 120),
  job = c('admin.', 'blue-collar', 'entrepreneur', 'housemaid', 'management', 'retired', 'self-employed', 'services', 'student', 'technician', 'unemployed', 'unknown'),
  education = c('primary', 'secondary', 'tertiary', 'unknown'),
  default = c('yes', 'no'),
  balance = c(-8200, 110000),
  housing = c('yes', 'no'),
  loan = c('yes', 'no'),
  poutcome = c('unknown', 'success', 'failure', 'other'),
  marital = c('divorced', 'single', 'married')
)
FEATURES <- names(VALUE_RANGES)
COLUMN_NAMES <- c("y", FEATURES)
TARGET_LEVELS <- c("no", "yes")
# correlation checks only cover these features for now
NUMERIC_FEATURES <- c("age", "balance")

# the data set is documented to have none
MAX_MISSING <- 0
# each class should make up at least this share of the rows
MIN_CLASS_SHARE <- 0.1
# a feature that almost gives away the choice suggests a data leak
MAX_TARGET_CORRELATION <- 0.9
# a pair of features this similar suggests a copied column...
MAX_FEATURE_CORRELATION <- 0.95

# Stops with a readable list of every failed step in an interrogated agent
stop_if_failed <- function(agent, message) {
  if (!isTRUE(all_passed(agent))) {
    vs <- agent$validation_set
    failed <- vs[!(vs$all_passed %in% TRUE), ]
    stop(
      paste0(message, "\n",
             paste0("  - step ", failed$i, ": ", failed$brief, collapse = "\n")),
      call. = FALSE
    )
  }
}

raw_data <- args[["input"]]
# check 1: file format (stays outside pointblank, since it's about the file, not the data)
if (!endsWith(raw_data, ".csv")) {
  stop(sprintf("Expected a .csv file, but got %s.", raw_data), call. = FALSE)
}
if (!file.exists(raw_data)) {
  stop(sprintf("File not found: %s", raw_data), call. = FALSE)
}

# check 2 (part): the header must contain every column we need
# (outside pointblank, since it's about the file's header)
header <- tryCatch(
  names(readr::read_delim(raw_data, delim = ";", n_max = 0, show_col_types = FALSE)),
  error = function(e) {
    stop(sprintf("%s is not a semicolon-delimited file: %s", raw_data, conditionMessage(e)),
         call. = FALSE)
  }
)
missing_cols <- setdiff(COLUMN_NAMES, header)
if (length(missing_cols) > 0) {
  stop(sprintf("Missing expected columns: %s. Is the file semicolon-delimited with a header?",
               paste(missing_cols, collapse = ", ")),
       call. = FALSE)
}

# If passes, read in data
bank_raw <- readr::read_delim(
  raw_data,
  delim = ";",
  skip_empty_rows = FALSE,
  show_col_types = FALSE
)

# check 6: no duplicate observations (on the full file, before dropping columns)
n_dup <- sum(duplicated(bank_raw))
if (n_dup > 0) {
  stop(sprintf("Found %d duplicate rows in the raw data.", n_dup), call. = FALSE)
}

# keep only the columns we use, in the expected order (y first)
bank_raw <- bank_raw |> select(all_of(COLUMN_NAMES))

# check 3: no empty observations
# We stop here, because an empty row would also fail most checks below.
empty <- which(rowSums(!is.na(bank_raw)) == 0)
if (length(empty) > 0) {
  stop(
    "Empty rows found on these lines of the file: ",
    paste(empty + 1, collapse = ", "),   # +1 for the header line
    call. = FALSE
  )
}

# Validating the raw data (before cleaning, so bad values can't be silently
# turned into NA by factor())
column_types <- c(
  y = "character",
  setNames(ifelse(vapply(VALUE_RANGES, is.numeric, logical(1)), "numeric", "character"),
           FEATURES)
)

raw_agent <- create_agent(tbl = bank_raw, tbl_name = "raw bank data") |>
  # checks 2 and 5: correct column names, order, and data types
  col_schema_match(
    schema = do.call(col_schema, as.list(column_types)),
    complete = TRUE,
    in_order = TRUE,
    brief = "Columns have the expected names, order and data types"
  ) |>
  # check 4: missing values not beyond the threshold
  specially(
    fn = \(x) all(colMeans(is.na(x)) <= MAX_MISSING),
    brief = sprintf("No column has more than %.0f%% missing values", MAX_MISSING * 100)
  ) |>
  # check 8: correct category levels (target)
  col_vals_in_set(
    columns = all_of("y"),
    set = TARGET_LEVELS,
    brief = "y only contains the levels no and yes"
  )

# check 7 (numeric ranges) and check 8 (category levels) for every feature
for (f in FEATURES) {
  r <- VALUE_RANGES[[f]]
  if (is.numeric(r)) {
    raw_agent <- raw_agent |>
      col_vals_between(
        columns = all_of(f), left = r[1], right = r[2],
        brief = sprintf("%s is between %s and %s", f, r[1], r[2])
      )
  } else {
    raw_agent <- raw_agent |>
      col_vals_in_set(
        columns = all_of(f), set = r,
        brief = sprintf("%s only contains the expected levels", f)
      )
  }
}

raw_agent <- raw_agent |>
  # check 9: target follows the expected distribution
  specially(
    fn = \(x) all(prop.table(table(factor(x$y, levels = TARGET_LEVELS))) >= MIN_CLASS_SHARE),
    brief = sprintf("Each class has at least %.0f%% of the rows", MIN_CLASS_SHARE * 100)
  ) |>
  interrogate()

stop_if_failed(raw_agent, "The raw data failed validation:")

# Cleaning the data
bank_clean <- bank_raw |>
  mutate(
    across(where(is.character), as.factor),
    y      = factor(y, levels = c("no", "yes"))
  )

#| label: split-data
set.seed(522)
bank_split <- initial_split(bank_clean, prop = 0.8, strata = y)
bank_train <- training(bank_split)
bank_test  <- testing(bank_split)

# The correlation checks use the training data only,
# so we don't learn anything from the test data.
train_agent <- create_agent(tbl = bank_train, tbl_name = "training data") |>
  # a constant feature has no correlation (NaN), so checks 10 and 11 can't check it
  specially(
    fn = \(x) all(vapply(x[NUMERIC_FEATURES], \(col) n_distinct(col) > 1, logical(1))),
    brief = "age and balance each have more than one value"
  ) |>
  # check 10: no anomalous correlations between target and features
  specially(
    fn = \(x) {
      r <- suppressWarnings(cor(x[NUMERIC_FEATURES], as.numeric(x$y == "yes")))
      all(abs(r) <= MAX_TARGET_CORRELATION, na.rm = TRUE)
    },
    brief = sprintf("Neither age nor balance correlates with the target above %s",
                    MAX_TARGET_CORRELATION)
  ) |>
  # check 11: no anomalous correlations between features
  specially(
    fn = \(x) {
      r <- suppressWarnings(abs(cor(x[NUMERIC_FEATURES])))
      all(r[upper.tri(r)] <= MAX_FEATURE_CORRELATION, na.rm = TRUE)
    },
    brief = sprintf("age and balance do not correlate above %s", MAX_FEATURE_CORRELATION)
  ) |>
  interrogate()

stop_if_failed(train_agent, "The training data failed validation:")

# Only write data once every check has passed
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write_csv(bank_train, file.path(output_dir, "bank_train.csv"))
write_csv(bank_test,  file.path(output_dir, "bank_test.csv"))