# Changelog

## Fixes from earlier feedback (Milestone 4)

-   **Peer review (reviewer: @AnushkaSeth):** rephrase threshold choice for readibility.
    Rewrote methods section in `bank-term-deposit-prediction'. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @NitpreetB):** fixed threshold inconsistency with classification metric.
    Rewrote methods section to explain choice of F1 and recall in `bank-term-deposit-prediction'. ([#96](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/96))
-   **Peer review (reviewer: @ThatOperaNerd, comment 3):** Remove redundant comments.
    Removed the comment above the training data import in `scripts/model_evaluation_and_fitting.R` and two comments that repeated column selections in `scripts/eda.R`. ([#105](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/105))
-   **Peer review (reviewer: @ThatOperaNerd, comment 4):** Update the outdated reference to re-knitting.
    Updated the comment in `scripts/download_data.R` to explain that the script reuses the existing ZIP archive. ([#105](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/105))
-   **Peer review (reviewer: @vespersword, comment 1):** Fix tidyverse style errors in `cleaning_validation_split.R` (lines 38-44).
    Changed the four threshold constants to use `<-` for assignment instead of `=`, matching the tidyverse style guide and the rest of the script. ([#110](https://github.com/UBC-MDS-2026-27/DSCI-522-Group-27/pull/110))