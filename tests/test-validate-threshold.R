source("../R/validate_threshold.R")

testthat::test_that("text input is converted to a number", {
  testthat::expect_equal(validate_threshold("0.15"), 0.15)
})

testthat::test_that("numeric input is returned unchanged", {
  testthat::expect_equal(validate_threshold(0.5), 0.5)
})

testthat::test_that("the boundary values 0 and 1 are accepted", {
  testthat::expect_equal(validate_threshold("0"), 0)
  testthat::expect_equal(validate_threshold(1), 1)
})

testthat::test_that("a non-number gives an error", {
  testthat::expect_error(
    validate_threshold("abc"),
    "threshold must be a single number between 0 and 1.",
    fixed = TRUE
  )
})