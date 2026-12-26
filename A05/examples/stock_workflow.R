# Educational technical analysis of the Assignment 2 portfolio and snapshot.
# Run source("examples/stock_workflow.R") from the A05 directory.
source("load_indicators.R")

read_stock_data <- function(path) {
  quotes <- read.csv(path, stringsAsFactors = FALSE)
  names(quotes) <- tolower(names(quotes))
  required <- c("symbol", "date", "open", "high", "low",
                "close", "adjusted", "volume")
  if (!all(required %in% names(quotes))) stop("Missing required stock columns")
  quotes <- quotes[required]
  quotes$symbol <- toupper(trimws(quotes$symbol))
  quotes$date <- as.Date(quotes$date)
  if (anyNA(quotes$date) || anyNA(quotes$symbol) ||
      any(!nzchar(quotes$symbol))) stop("Invalid date or symbol")
  for (field in required[3:8]) {
    if (!is.numeric(quotes[[field]]) || any(!is.finite(quotes[[field]]))) {
      stop(paste("Invalid numeric column:", field))
    }
  }
  if (any(quotes$volume < 0) ||
      any(quotes$high < pmax(quotes$open, quotes$low, quotes$close)) ||
      any(quotes$low > pmin(quotes$open, quotes$high, quotes$close))) {
    stop("Invalid OHLC or volume values")
  }
  if (anyDuplicated(quotes[c("symbol", "date")])) stop("Duplicate symbol/date")
  quotes <- quotes[order(quotes$symbol, quotes$date), ]
  split(quotes, quotes$symbol)
}

# Choose a date range, timeframe and calculation source.
filter_stock <- function(quotes, from, to, timeframe = "daily") {
  quotes <- quotes[quotes$date >= as.Date(from) &
                     quotes$date <= as.Date(to), , drop = FALSE]
  if (timeframe == "daily" || nrow(quotes) == 0L) return(quotes)
  if (timeframe != "weekly") stop("timeframe must be daily or weekly")
  weeks <- split(quotes, format(quotes$date, "%Y-%W"))
  do.call(rbind, lapply(weeks, function(w) {
    data.frame(symbol = w$symbol[1], date = tail(w$date, 1),
               open = w$open[1], high = max(w$high), low = min(w$low),
               close = tail(w$close, 1), adjusted = tail(w$adjusted, 1),
               volume = sum(w$volume))
  }))
}

analyze_stock <- function(quotes, price_source = "close") {
  if (!price_source %in% c("open", "high", "low", "close", "adjusted")) {
    stop("Choose open, high, low, close or adjusted")
  }
  if (nrow(quotes) < 5) stop("At least five observations are needed")
  prices <- quotes[[price_source]]
  quotes$sma_3 <- c(rep(NA_real_, 2), sma(prices, 3))
  quotes$ema_3 <- ema(prices, 3)
  m <- macd(prices, 3, 5, 2)
  quotes$macd <- m$macd_line
  quotes$signal <- m$signal_line
  quotes$histogram <- m$histogram

  # The snapshot has only eight records per symbol. Shorter periods
  # give finite sample RSI and both Stochastic RSI lines.
  quotes$rsi_3 <- rsi(prices, 3)
  sr <- stoch_rsi(prices, 3, 2, 2)
  quotes$stoch_k <- c(rep(NA_real_, nrow(quotes) - length(sr$k_line)), sr$k_line)
  quotes$stoch_d <- c(rep(NA_real_, nrow(quotes) - length(sr$d_line)), sr$d_line)
  quotes$cross <- crossover(quotes$macd, quotes$signal)
  quotes$cross_under <- crossunder(quotes$macd, quotes$signal)
  quotes$rule <- ifelse(quotes$cross == "Up", "Buy signal",
                        ifelse(quotes$cross_under == "True", "Sell signal", "Hold"))
  list(quotes = quotes, population_stdev = stdev(prices),
       regression = linreg(prices, 5, 0))
}

# Read the unmodified Assignment 2 files and select portfolio symbols.
portfolio <- unique(toupper(trimws(readLines("data/portfolio.txt", warn = FALSE))))
portfolio <- portfolio[nzchar(portfolio)]
stocks <- read_stock_data("data/historical_snapshot.csv")
if (!all(portfolio %in% names(stocks))) stop("A portfolio symbol is absent from the snapshot")
stocks <- stocks[portfolio]

from <- "2026-12-09"
to <- "2026-12-18"
results <- lapply(stocks, function(q) {
  analyze_stock(filter_stock(q, from, to, "daily"), "close")
})
summary_results <- do.call(rbind, lapply(names(results), function(symbol) {
  item <- results[[symbol]]
  q <- item$quotes
  last <- q[nrow(q), ]
  data.frame(symbol = symbol, date = last$date, close = last$close,
             sma_3 = last$sma_3, ema_3 = last$ema_3,
             macd = last$macd, signal = last$signal,
             histogram = last$histogram, rsi_3 = last$rsi_3,
             stoch_k = last$stoch_k, stoch_d = last$stoch_d,
             population_stdev = item$population_stdev,
             regression_slope = item$regression$slope,
             cross = last$cross, cross_under = last$cross_under, rule = last$rule)
}))
row.names(summary_results) <- NULL
for (symbol in names(results)) {
  cat("\nSymbol:", symbol, "\n")
  print(results[[symbol]]$quotes)
  cat("Population standard deviation:", results[[symbol]]$population_stdev, "\n")
  print(results[[symbol]]$regression)
}
cat("\nLatest observation per symbol:\n")
print(summary_results)

# Filter all crossing events. Illustrative rules, not trading advice.
signals <- lapply(results, function(x) {
  q <- x$quotes
  q[q$rule != "Hold", c("symbol", "date", "close", "rule")]
})
print(signals)

# The short supplied data covers only two weeks, so demonstrate the
# aggregation without computing five-observation indicators on it.
weekly_quotes <- lapply(stocks, filter_stock, from = from, to = to, timeframe = "weekly")
cat("\nWeekly aggregated data:\n")
print(weekly_quotes)
