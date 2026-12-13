#' Plot term deposit subscription proportions by category
#'
#' Draws a stacked bar chart in which each bar is one category of `column`
#' and is scaled to 100%, so the share of "yes" and "no" subscriptions can be
#' compared across categories.
#'
#' @param data A data frame containing the grouping column and an
#'   `is_deposit` column with "yes" and "no" values.
#' @param column The name of the categorical column to plot, as a string.
#' @param x_label Label for the category axis. Defaults to `column`.
#' @param title Plot title. If `NULL` (the default), the title is
#'   "Term deposit subscription by <x_label>" in lower case.
#' @param order How to order the categories. `NULL` (the default) keeps the
#'   existing order of the column. `"rate"` orders categories from the lowest
#'   to the highest subscription rate. A character vector sets the order
#'   explicitly and must include every category found in the data.
#' @param horizontal If `TRUE`, draw horizontal bars (useful for long
#'   category names). The first category is then at the bottom.
#' @return A `ggplot` object. Save it with `ggsave()`.
plot_subscription_by_category <- function(data,
                                          column,
                                          x_label = column,
                                          title = NULL,
                                          order = NULL,
                                          horizontal = FALSE) {
  if (!is.data.frame(data)) {
    stop("data must be a data frame.", call. = FALSE)
  }

  if (!is.character(column) || length(column) != 1L ||
      is.na(column) || !column %in% names(data)) {
    stop("column must name an existing column in data.", call. = FALSE)
  }

  if (!"is_deposit" %in% names(data)) {
    stop("data must contain an is_deposit column.", call. = FALSE)
  }

  if (!is.character(x_label) || length(x_label) != 1L || is.na(x_label)) {
    stop("x_label must be a single string.", call. = FALSE)
  }

  if (!is.null(title) &&
      (!is.character(title) || length(title) != 1L || is.na(title))) {
    stop("title must be NULL or a single string.", call. = FALSE)
  }

  if (!is.logical(horizontal) || length(horizontal) != 1L || is.na(horizontal)) {
    stop("horizontal must be TRUE or FALSE.", call. = FALSE)
  }

  categories <- data[[column]]

  if (identical(order, "rate")) {
    rates <- tapply(data$is_deposit == "yes", categories, mean)
    order <- names(sort(rates))
  }

  if (!is.null(order)) {
    if (!is.character(order) ||
        !all(unique(as.character(categories[!is.na(categories)])) %in% order)) {
      stop("order must be NULL, \"rate\", or a character vector that ",
           "includes every category in column.", call. = FALSE)
    }
    categories <- factor(categories, levels = order)
  }

  if (is.null(title)) {
    title <- paste("Term deposit subscription by", tolower(x_label))
  }

  plot_data <- data.frame(category = categories, is_deposit = data$is_deposit)

  plot <- ggplot2::ggplot(
    plot_data,
    ggplot2::aes(x = .data$category, fill = .data$is_deposit)
  ) +
    ggplot2::geom_bar(position = "fill") +
    ggplot2::labs(
      x = x_label,
      y = "Proportion",
      fill = "Term deposit subscription",
      title = title
    )

  if (horizontal) {
    plot <- plot + ggplot2::coord_flip()
  }

  plot
}
