# Run from A05: source("tests/check_snapshot.R")
source("examples/stock_workflow.R")
expected <- read.csv("tests/expected_snapshot_summary.csv",
                     stringsAsFactors = FALSE,
                     colClasses = c("character", "character", rep("numeric", 11),
                                    "character", "character", "character"))
stopifnot(nrow(summary_results) == 3L,
          all(vapply(stocks, nrow, integer(1)) == 8L),
          identical(as.character(summary_results$symbol), expected$symbol),
          identical(as.character(summary_results$date), expected$date))
numeric_columns <- names(expected)[vapply(expected, is.numeric, logical(1))]
for (column in numeric_columns) {
  if (!isTRUE(all.equal(summary_results[[column]], expected[[column]],
                        tolerance = 1e-7))) {
    stop(paste("Mismatch in", column))
  }
}
for (column in c("cross", "cross_under", "rule")) {
  stopifnot(identical(as.character(summary_results[[column]]), expected[[column]]))
}
cat("PASS: Assignment 2 snapshot summary matches independent references.\n")
