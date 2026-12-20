# Run this file from the A02 folder in RStudio.
# First-time setup: install.packages(c("quantmod", "TTR"))

source("stock_functions.R")
source("display_stock_data.R")

run_analysis <- function(data_source = c("yahoo", "snapshot")) {
  data_source <- match.arg(data_source)
  if (data_source == "yahoo") {
    stocks <- load_stock_data()
    label <- "Yahoo Finance - direct quantmod download"
  } else {
    stocks <- load_snapshot()
    label <- "Yahoo Finance - included historical snapshot"
  }
  results <- setNames(lapply(names(stocks), function(symbol) {
    calculate_statistics(stocks[[symbol]], n = 5L, symbol = symbol)
  }), names(stocks))
  summary <- save_outputs(results, output_dir = paste0("results_", data_source),
                          source_label = label)
  # Show the first stock in the RStudio Plots panel.
  if (interactive()) plot_stock_data(results[[1]], names(results)[1],
                                    source_label = label)
  invisible(list(stocks = stocks, results = results, summary = summary))
}

# Default: get data through quantmod. On a connection error, the function
# remains available so run_analysis("snapshot") can be tried explicitly.
analysis <- run_analysis("yahoo")
