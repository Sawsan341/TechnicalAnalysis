# Run from the A05 directory: source("tests/run_tests.R")
source("load_indicators.R")

check <- function(label, actual, expected) {
  if (!isTRUE(all.equal(actual, expected, tolerance = 1e-7))) {
    stop(paste("FAIL:", label, paste(all.equal(actual, expected), collapse = "; ")))
  }
  cat("PASS:", label, "\n")
}
check_error <- function(label, expression) {
  out <- tryCatch({ force(expression); FALSE }, error = function(e) TRUE)
  stopifnot(out)
  cat("PASS:", label, "\n")
}

x <- c(10, 12, 15, 20, 18, 22, 25, 24, 21)
check("SMA example", sma(x, 3), c(37, 47, 53, 60, 65, 71, 70) / 3)
check("SMA period one", sma(x, 1), x)
check_error("SMA short data", sma(x, 20))
check_error("SMA invalid period", sma(x, 0))

check("EMA example", ema(x, 3),
      c(10, 11, 13, 16.5, 17.25, 19.625, 22.3125, 23.15625, 22.078125))
check("EMA period one", ema(x, 1), x)
check("EMA empty vector", ema(numeric(0), 3), numeric(0))
check_error("EMA bad period", ema(x, 2.5))

m <- macd(seq(100, 130, 5), 3, 5, 2)
check("MACD field names", names(m), c("macd_line", "signal_line", "histogram"))
check("MACD line", m$macd_line,
      c(0, .8333333333, 1.8055555556, 2.6620370370,
        3.3371913580, 3.8393775720, 4.2002100480))
check("MACD signal", m$signal_line,
      c(0, .5555555556, 1.3888888889, 2.2376543210,
        2.9706790123, 3.5498113855, 3.9834104938))
check("MACD histogram", m$histogram,
      c(0, .2777777778, .4166666667, .4243827160,
        .3665123457, .2895661866, .2167995542))
check("MACD flat prices", macd(rep(5, 5), 2, 3, 2)$histogram, rep(0, 5))

check("STDEV example", stdev(x), 4.94662873101157)
check("STDEV of constant values", stdev(rep(5, 4)), 0)
check("STDEV of single element", stdev(7), 0)
check_error("STDEV empty input", stdev(numeric(0)))

lr <- linreg(c(3, 5, 7, 9, 11, 13), 4, 1)
check("LINREG slope", lr$slope, 2)
check("LINREG intercept", lr$intercept, 5)
check("LINREG predictions", lr$predicted_values, c(7, 9, 11))
check("LINREG offset zero", linreg(c(3, 5, 7, 9, 11, 13), 4, 0)$predicted_values,
      c(5, 7, 9, 11, 13))
check_error("LINREG length too big", linreg(x, 10, 0))
check_error("LINREG offset too big", linreg(x, 4, 4))
check_error("LINREG invalid subset", linreg(x, 4, 3))

z <- c(45, 50, 48, 55, 52, 49, 58, 60, 65, 62)
check("RSI assignment example", rsi(z, 5),
      c(rep(NA_real_, 5), 50.52631579, 68.92561983, 71.83520599,
        78.21079319, 66.85966406))
check("RSI increasing", rsi(1:5, 2), c(NA, NA, 100, 100, 100))
check("RSI decreasing", rsi(5:1, 2), c(NA, NA, 0, 0, 0))
check("RSI constant", rsi(rep(5, 5), 2), c(NA, NA, 50, 50, 50))
check("RSI insufficient history", rsi(z, 14), rep(NA_real_, 10))

sr <- stoch_rsi(z, 3, 2, 2)
check("STOCH field names", names(sr), c("k_line", "d_line"))
check("STOCH K", sr$k_line,
      c(rep(NA_real_, 3), .7352, .2352, .3191516894, .6814038314,
        .8128345995, .6144557257))
check("STOCH D", sr$d_line,
      c(rep(NA_real_, 3), .4852, .2771758447, .5002777604,
        .7471192155, .7136451626))
check("STOCH short assignment example", stoch_rsi(z, 14, 3, 3),
      list(k_line = rep(NA_real_, 8), d_line = rep(NA_real_, 6)))
check("STOCH constant RSI", stoch_rsi(rep(5, 8), 2, 2, 2)$k_line,
      c(NA, NA, 0, 0, 0, 0, 0))

a <- c(1, 2, 3, 2, 1, 2, 3)
b <- rep(2, length(a))
check("CROSSOVER both directions", crossover(a, b),
      c("None", "None", "Up", "None", "Down", "None", "Up"))
check("CROSSUNDER", crossunder(a, b),
      c("None", "False", "False", "False", "True", "False", "False"))
check("CROSSOVER single value", crossover(2, 1), "None")
check("CROSSUNDER empty input", crossunder(numeric(0), numeric(0)), character(0))
check_error("CROSSOVER unequal inputs", crossover(1:2, 1:3))
check_error("CROSSUNDER unequal inputs", crossunder(1:2, 1:3))

cat("\nAll indicator tests completed successfully.\n")
