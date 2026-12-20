# BDA400 Assignment 2 - Display functions
# Sawsan Khalil

display_stock_data <- function(results, rows = 6L) {
  for (symbol in names(results)) {
    cat("\n", symbol, " - recent observations\n", sep = "")
    print(tail(results[[symbol]]$data, rows), row.names = FALSE)
  }
  statistics <- do.call(rbind, lapply(results, function(x) x$summary))
  rownames(statistics) <- NULL
  cat("\nPortfolio summary (prices in USD)\n")
  print(statistics, row.names = FALSE, digits = 6)
  invisible(statistics)
}

plot_stock_data <- function(result, symbol, filename = NULL,
                            source_label = "Yahoo Finance") {
  stock <- result$data
  if (!is.null(filename)) {
    grDevices::png(filename, width = 1200, height = 700, res = 120)
    on.exit(grDevices::dev.off(), add = TRUE)
  }
  plot(stock$Date, stock$Close, type = "o", pch = 16, lwd = 2,
       col = "#165A8A", xlab = "Date", ylab = "Price (USD)",
       main = paste(symbol, "daily closing price"),
       sub = source_label,
       ylim = range(c(stock$Close, stock$MovingAverage), na.rm = TRUE))
  grid(col = "gray85")
  lines(stock$Date, stock$MovingAverage, type = "o", pch = 17,
        lwd = 2, col = "#D2691E")
  legend("topleft", legend = c("Close", paste(result$window, "day SMA")),
         col = c("#165A8A", "#D2691E"), lty = 1, lwd = 2,
         pch = c(16, 17), bty = "n")
}

save_outputs <- function(results, output_dir = "results",
                         source_label = "Yahoo Finance") {
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  summary <- display_stock_data(results)
  write.csv(summary, file.path(output_dir, "portfolio_statistics.csv"),
            row.names = FALSE)
  for (symbol in names(results)) {
    result <- results[[symbol]]
    write.csv(result$data, file.path(output_dir, paste0(symbol, "_data.csv")),
              row.names = FALSE)
    plot_stock_data(result, symbol,
                    file.path(output_dir, paste0(symbol, "_chart.png")),
                    source_label)
  }
  writeLines(c(paste("Data source:", source_label),
               paste("Analysis time:", Sys.time()),
               paste("SMA trading days:", results[[1]]$window),
               capture.output(sessionInfo())),
             file.path(output_dir, "session_info.txt"))
  invisible(summary)
}
