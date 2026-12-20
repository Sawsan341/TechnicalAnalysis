# Small deterministic check for the statistical helper functions.
# Install TTR before running.
source("stock_functions.R")
example <- data.frame(Date = as.Date("2024-01-01") + 0:4,
                      Close = c(10, 11, 11, 12, 16))
result <- calculate_statistics(example, n = 3L, symbol = "TEST")
stopifnot(
  isTRUE(all.equal(result$summary$Mean, 12)),
  identical(result$summary$Mode, "11"),
  isTRUE(all.equal(result$summary$Median, 11)),
  isTRUE(all.equal(result$summary$StandardDeviation, sqrt(5.5))),
  isTRUE(all.equal(result$summary$LatestMovingAverage, 13)),
  identical(statistical_mode(1:5), "No mode"),
  identical(statistical_mode(c(1, 1, 2, 2)), "1, 2")
)
cat("All statistical checks passed.\n")
