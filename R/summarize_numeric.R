#' Summarize a numeric variable, optionally by group
#'
#' @param data A data frame containing the numeric column and any grouping
#'   column.
#' @param column The name of the numeric column to summarize, as a string.
#' @param group_col Optional. The name of a column to group by, as a string.
#'   Use `NULL` (the default) for one summary of the whole column.
#' @param ... Optional extra summaries, written as in `dplyr::summarise()`,
#'   e.g. `perc_negative = round(mean(balance < 0) * 100, 2)`. They are added
#'   after the standard columns.
#' @return A tibble with the grouping column (if given) followed by the
#'   mean, standard deviation (`sd`), minimum (`min`), first quartile (`q1`),
#'   median, third quartile (`q3`), maximum (`max`), and any extra summaries.
#'   Missing values are ignored.
summarize_numeric <- function(data, column, group_col = NULL, ...) {
  if (!is.data.frame(data)) {
    stop("data must be a data frame.", call. = FALSE)
  }

  if (!is.character(column) || length(column) != 1L ||
      is.na(column) || !column %in% names(data)) {
    stop("column must name an existing column in data.", call. = FALSE)
  }

  if (!is.numeric(data[[column]])) {
    stop("column must be numeric.", call. = FALSE)
  }

  data <- dplyr::as_tibble(data)

  if (!is.null(group_col)) {
    if (!is.character(group_col) || length(group_col) != 1L ||
        is.na(group_col) || !group_col %in% names(data)) {
      stop("group_col must be NULL or name an existing column in data.",
           call. = FALSE)
    }
    data <- dplyr::group_by(data, .data[[group_col]])
  }

  data |>
    dplyr::summarise(
      mean = mean(.data[[column]], na.rm = TRUE),
      sd = stats::sd(.data[[column]], na.rm = TRUE),
      min = min(.data[[column]], na.rm = TRUE),
      q1 = stats::quantile(.data[[column]], 0.25, na.rm = TRUE, names = FALSE),
      median = stats::median(.data[[column]], na.rm = TRUE),
      q3 = stats::quantile(.data[[column]], 0.75, na.rm = TRUE, names = FALSE),
      max = max(.data[[column]], na.rm = TRUE),
      ...,
      .groups = "drop"
    )
}