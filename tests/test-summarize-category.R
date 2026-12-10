source("../R/summarize_category.R")

testthat::test_that("summarizes subscriptions by marital status", {
  data <- data.frame(
    marital = c("single", "married", "single"),
    is_deposit = c("yes", "no", "no")
  )
  
  result <- summarize_category(data, "marital")
  
  testthat::expect_equal(
    result,
    tibble::tibble(
      marital = c("married", "single"),
      n = c(1L, 2L),
      perc = c(33.33, 66.67),
      n_yes = c(0L, 1L),
      perc_yes = c(0, 50)
    )
  )
})

testthat::test_that("summarizes subscriptions by job", {
  data <- data.frame(
    job = c("management", "technician", "technician", "technician"),
    is_deposit = c("yes", "yes", "yes", "no")
  )
  
  result <- summarize_category(data, "job")
  
  testthat::expect_equal(
    result,
    tibble::tibble(
      job = c("management", "technician"),
      n = c(1L, 3L),
      perc = c(25, 75),
      n_yes = c(1L, 2L),
      perc_yes = c(100, 66.67)
    )
  )
})

testthat::test_that("handles data with only one category", {
  data <- data.frame(
    education = c("secondary", "secondary"),
    is_deposit = c("no", "no")
  )
  
  result <- summarize_category(data, "education")
  
  testthat::expect_equal(
    result,
    tibble::tibble(
      education = "secondary",
      n = 2L,
      perc = 100,
      n_yes = 0L,
      perc_yes = 0
    )
  )
})

testthat::test_that("rejects a grouping column that does not exist", {
  data <- data.frame(is_deposit = c("yes", "no"))
  
  testthat::expect_error(
    summarize_category(data, "marital"),
    "column must name an existing column in data.",
    fixed = TRUE
  )
})

testthat::test_that("rejects data without an is_deposit column", {
  data <- data.frame(marital = c("single", "married"))
  
  testthat::expect_error(
    summarize_category(data, "marital"),
    "data must contain an is_deposit column.",
    fixed = TRUE
  )
})