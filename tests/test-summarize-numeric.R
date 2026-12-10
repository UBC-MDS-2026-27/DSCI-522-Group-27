source("../R/summarize_numeric.R")

testthat::test_that("summarizes a numeric column without grouping", {
  data <- data.frame(age = c(1, 2, 3, 4, 5))

  result <- summarize_numeric(data, "age")

  testthat::expect_equal(
    result,
    tibble::tibble(
      mean = 3, sd = sqrt(2.5), min = 1, q1 = 2,
      median = 3, q3 = 4, max = 5
    )
  )
})

testthat::test_that("summarizes a numeric column by group", {
  data <- data.frame(
    balance = c(10, 20, 30, -5, 5),
    is_deposit = c("no", "no", "no", "yes", "yes")
  )

  result <- summarize_numeric(data, "balance", group_col = "is_deposit")

  testthat::expect_equal(
    result,
    tibble::tibble(
      is_deposit = c("no", "yes"),
      mean = c(20, 0),
      sd = c(10, sqrt(50)),
      min = c(10, -5),
      q1 = c(15, -2.5),
      median = c(20, 0),
      q3 = c(25, 2.5),
      max = c(30, 5)
    )
  )
})

testthat::test_that("adds extra summaries passed through ...", {
  data <- data.frame(
    balance = c(-10, 20, 30, -5),
    is_deposit = c("no", "no", "yes", "yes")
  )

  result <- summarize_numeric(
    data, "balance", group_col = "is_deposit",
    perc_negative = mean(balance < 0) * 100
  )

  testthat::expect_equal(names(result)[length(result)], "perc_negative")
  testthat::expect_equal(result$perc_negative, c(50, 50))
})

testthat::test_that("ignores missing values", {
  data <- data.frame(age = c(1, NA, 3))

  result <- summarize_numeric(data, "age")

  testthat::expect_equal(result$mean, 2)
  testthat::expect_equal(result$min, 1)
  testthat::expect_equal(result$max, 3)
})

testthat::test_that("rejects a column that does not exist", {
  data <- data.frame(age = c(1, 2))

  testthat::expect_error(
    summarize_numeric(data, "balance"),
    "column must name an existing column in data.",
    fixed = TRUE
  )
})

testthat::test_that("rejects a non-numeric column", {
  data <- data.frame(job = c("admin.", "technician"))

  testthat::expect_error(
    summarize_numeric(data, "job"),
    "column must be numeric.",
    fixed = TRUE
  )
})

testthat::test_that("rejects a grouping column that does not exist", {
  data <- data.frame(age = c(1, 2))

  testthat::expect_error(
    summarize_numeric(data, "age", group_col = "is_deposit"),
    "group_col must be NULL or name an existing column in data.",
    fixed = TRUE
  )
})

testthat::test_that("rejects input that is not a data frame", {
  testthat::expect_error(
    summarize_numeric(c(1, 2, 3), "age"),
    "data must be a data frame.",
    fixed = TRUE
  )
})