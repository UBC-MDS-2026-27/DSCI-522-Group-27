# Makefile for the bank term deposit analysis.
# Run inside the Docker container from the project root, for example:
#   docker compose run --rm analysis-env make all
#   docker compose run --rm analysis-env make clean

DATA_URL = https://archive.ics.uci.edu/static/public/222/bank+marketing.zip

.PHONY: all clean

all: docs/index.html

# 1. Download the raw data
data/raw/bank-full.csv: scripts/download_data.R
	Rscript scripts/download_data.R \
		--url=$(DATA_URL) \
		--output-dir=data/raw

# 2. Clean, validate and split the data
data/processed/bank_train.csv data/processed/bank_test.csv: scripts/cleaning_validation_split.R data/raw/bank-full.csv
	Rscript scripts/cleaning_validation_split.R \
		--input=data/raw/bank-full.csv \
		--output-dir=data/processed

# 3. Exploratory data analysis tables and figures
results/eda/eda-target-distribution.csv: scripts/eda.R R/summarize_category.R R/summarize_numeric.R R/plot_subscription_by_category.R data/processed/bank_train.csv
	Rscript scripts/eda.R \
		--input=data/processed/bank_train.csv \
		--output-dir=results/eda

# 4. Threshold tuning, model fitting and test-set evaluation
results/model/bank_test_scores.csv: scripts/model_evaluation_and_fitting.R R/validate_threshold.R data/processed/bank_train.csv data/processed/bank_test.csv
	Rscript scripts/model_evaluation_and_fitting.R \
		--input=data/processed/bank_train.csv \
		--test=data/processed/bank_test.csv \
		--output-dir=results/model

# 5. Render the report and copy it to docs/ for GitHub Pages
docs/index.html: analysis/bank-term-deposit-prediction.qmd results/eda/eda-target-distribution.csv results/model/bank_test_scores.csv
	quarto render analysis/bank-term-deposit-prediction.qmd
	cp analysis/bank-term-deposit-prediction.html docs/index.html

# Remove everything the pipeline creates
clean:
	rm -f data/raw/*
	rm -f data/processed/*
	rm -f results/eda/*
	rm -f results/model/*
	rm -f analysis/bank-term-deposit-prediction.html
	rm -f docs/index.html