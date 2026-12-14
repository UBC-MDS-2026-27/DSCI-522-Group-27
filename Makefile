# Makefile for the bank term deposit analysis.
# Run every command inside the Docker container from the project root:
#   docker compose run --rm analysis-env make all      # run the whole analysis and publish the report
#   docker compose run --rm analysis-env make publish  # copy the rendered report to docs/
#   docker compose run --rm analysis-env make clean    # remove everything the pipeline made, except docs/

DATA_URL = https://archive.ics.uci.edu/static/public/222/bank+marketing.zip
REPORT = analysis/bank-term-deposit-prediction

# Every table and figure written by scripts/eda.R (all are shown in the report)
EDA_OUTPUTS = $(addprefix results/eda/, \
  eda-target-distribution.csv eda-age-summary.csv eda-age-distribution.png \
  eda-age-by-deposit.csv eda-age-density-by-deposit.png \
  eda-age-group-subscription.csv eda-age-group-subscription.png \
  eda-marital-subscription.csv eda-marital-subscription.png \
  eda-job-subscription.csv eda-job-subscription.png \
  eda-education-subscription.csv eda-education-subscription.png \
  eda-credit-default-subscription.csv eda-credit-default-subscription.png \
  eda-housing-loan-subscription.csv eda-housing-loan-subscription.png \
  eda-personal-loan-subscription.csv eda-personal-loan-subscription.png \
  eda-any-loan-subscription.csv eda-loan-status-subscription.csv \
  eda-balance-summary.csv eda-balance-distribution.png \
  eda-balance-by-deposit.csv eda-balance-density-by-deposit.png \
  eda-balance-boxplot-by-deposit.png eda-balance-by-default.csv)

# Every table and figure written by scripts/model_evaluation_and_fitting.R
MODEL_OUTPUTS = $(addprefix results/model/, \
  bank_thresholds.csv bank_test_scores.csv bank_test_confusion_matrix.csv \
  bank_test_metrics.png bank_test_confusion.png)

.PHONY: all clean publish

# Run the whole analysis, from downloading the data to publishing the report
all: publish

# 1. Download and extract the raw data from the UCI repository.
#    touch updates the file's timestamp, because the script skips extracting
#    when the file already exists, and Make would otherwise rerun this step every time.
data/raw/bank-full.csv: scripts/download_data.R
	Rscript scripts/download_data.R \
		--url=$(DATA_URL) \
		--output-dir=data/raw
	touch $@

# 2. Clean and validate the data, then split it into training and test sets
data/processed/bank_train.csv data/processed/bank_test.csv &: scripts/cleaning_validation_split.R data/raw/bank-full.csv
	Rscript scripts/cleaning_validation_split.R \
		--input=data/raw/bank-full.csv \
		--output-dir=data/processed

# 3. Exploratory data analysis tables and figures from the training set
$(EDA_OUTPUTS) &: scripts/eda.R R/summarize_category.R R/summarize_numeric.R R/plot_subscription_by_category.R data/processed/bank_train.csv
	Rscript scripts/eda.R \
		--input=data/processed/bank_train.csv \
		--output-dir=results/eda

# 4. Threshold tuning with cross-validation, model fitting and test-set evaluation
$(MODEL_OUTPUTS) &: scripts/model_evaluation_and_fitting.R R/validate_threshold.R data/processed/bank_train.csv data/processed/bank_test.csv
	Rscript scripts/model_evaluation_and_fitting.R \
		--input=data/processed/bank_train.csv \
		--test=data/processed/bank_test.csv \
		--output-dir=results/model

# 5. Render the report from the .qmd, its references, and every table and figure it shows
$(REPORT).html: $(REPORT).qmd analysis/references.bib $(EDA_OUTPUTS) $(MODEL_OUTPUTS)
	quarto render $(REPORT).qmd

# 6. Publish: copy the rendered report to docs/ for GitHub Pages
publish: docs/index.html

docs/index.html: $(REPORT).html
	mkdir -p docs
	cp $(REPORT).html docs/index.html
	touch docs/.nojekyll

# Remove everything the pipeline made, so make all can start fresh.
# docs/ is kept: GitHub Pages serves the report from it, and the next make all replaces it.
clean:
	rm -f data/raw/*
	rm -f data/processed/*
	rm -f results/eda/*
	rm -f results/model/*
	rm -f $(REPORT).html
