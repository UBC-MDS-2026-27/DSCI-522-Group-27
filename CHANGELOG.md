# Changelog

## Fixes from earlier feedback (Milestone 4)

-   **Peer review (reviewer: @AnushkaSeth):** rephrase threshold choice for readibility.
    Rewrote methods section in `bank-term-deposit-prediction'. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @NitpreetB):** fixed threshold inconsistency with classification metric.
    Rewrote methods section to explain choice of F1 and recall in `bank-term-deposit-prediction'. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @ThatOperaNerd, comment 3):** Remove redundant comments.
    Removed the comment above the training data import in `scripts/model_evaluation_and_fitting.R` and two comments that repeated column selections in `scripts/eda.R`. 
-   **Peer review (reviewer: @ThatOperaNerd, comment 4):** Update the outdated reference to re-knitting.
    Updated the comment in `scripts/download_data.R` to explain that the script reuses the existing ZIP archive. 
-   **TA feedback (item 4.6):** Model training still ran during report rendering even though the training code was hidden.
    Moved model training to `scripts/model_evaluation_and_fitting.R` and updated the Quarto report to read the saved model outputs during rendering. ([#62](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/62))
