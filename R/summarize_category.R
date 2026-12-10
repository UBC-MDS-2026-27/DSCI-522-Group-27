#' Summarize term deposit subscriptions by category
#'
#' @param data A data frame containing the grouping column and an
#'   `is_deposit` column with "yes" and "no" values.
#' @param column The name of the grouping column as a string.
#' @return A table with the grouping column, the count (`n`), the percentage
#'   of all rows (`perc`), the number of subscriptions (`n_yes`), and the
#'   percentage of subscriptions within the group (`perc_yes`).
summarize_category <- function(data, column) {
  if (!is.character(column) || length(column) != 1L ||
      is.na(column) || !column %in% names(data)) {
    stop("column must name an existing column in data.", call. = FALSE)
  }
  
  if (!"is_deposit" %in% names(data)) {
    stop("data must contain an is_deposit column.", call. = FALSE)
  }
  
  data |>
    dplyr::group_by(.data[[column]]) |>
    dplyr::summarise(
      n = dplyr::n(),
      n_yes = sum(is_deposit == "yes"),
      perc_yes = round(n_yes / n * 100, 2)
    ) |>
    dplyr::mutate(perc = round(n / sum(n) * 100, 2), .after = n)
}