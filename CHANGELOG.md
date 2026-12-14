# Changelog

## Fixes from earlier feedback (Milestone 4)

-   **Peer review (reviewer: @AnushkaSeth):** rephrase threshold choice for readability.
    Rewrote methods section in `analysis/bank-term-deposit-prediction.qmd`. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @NitpreetB):** fixed threshold inconsistency with classification metric.
    Rewrote methods section to explain choice of F1 and recall in `analysis/bank-term-deposit-prediction.qmd`. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @ThatOperaNerd, comment 3):** Remove redundant comments.
    Removed the comment above the training data import in `scripts/model_evaluation_and_fitting.R` and two comments that repeated column selections in `scripts/eda.R`. ([#105](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/105))
-   **Peer review (reviewer: @ThatOperaNerd, comment 4):** Update the outdated reference to re-knitting.
    Updated the comment in `scripts/download_data.R` to explain that the script reuses the existing ZIP archive. ([#105](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/105))
-   **Peer review (reviewer: @vespersword, comment 1):** Fix tidyverse style errors in `cleaning_validation_split.R` (lines 38-44).
    Changed the four threshold constants to use `<-` for assignment instead of `=`, matching the tidyverse style guide and the rest of the script. ([#110](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/110))
-   **Peer review (reviewer: @NitpreetB, comment 2):** removed outdated template comments.
    Rewrote the comments in `Dockerfile` and `docker-compose.yml` so they describe the current setup. ([#<PR>](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/<PR>))
-   **Peer review (reviewer: @AnushkaSeth, comment 3):** improved writing clarity in the report.
    Corrected the Methods description of preprocessing and fixed capitalization in the training-set evaluation section. ([#<PR>](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/<PR>))
-   **TA feedback:** code for training the model was not shown but executed.
    Moved model training into `scripts/model_evaluation_and_fitting.R` ([#58](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/58)), and changed the report to only read the saved tables and figures from `results/model/` ([#62](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/62)).
-   **TA feedback and peer review (reviewer: @AnushkaSeth, comment 1):** renamed the repository to `DSCI-522-Group-27-Term-Deposit-Predictor`.
    Updated the GitHub About description and the links in `README.md` and `LICENSE.md`. ([#<PR>](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27-Term-Deposit-Predictor/pull/<PR>))
