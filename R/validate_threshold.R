#' Check and convert a classification threshold
#'
#' @param x A single character or numeric value, e.g. "0.15" from docopt.
#' @return The threshold as a single number between 0 and 1.
validate_threshold <- function(x) {
  value <- suppressWarnings(as.numeric(x))
  if (length(value) != 1L || is.na(value) || value < 0 || value > 1) {
    stop("threshold must be a single number between 0 and 1.", call. = FALSE)
  }
  value
}