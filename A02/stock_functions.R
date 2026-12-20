# BDA400 Assignment 2 - Technical Analysis, Preliminary Stage
# Sawsan Khalil
# Functions for importing daily stock data and calculating statistics.

read_portfolio <- function(file = "portfolio.txt") {
  if (!file.exists(file)) stop("Missing portfolio file: ", file)
  symbols <- toupper(trimws(readLines(file, warn = FALSE)))
  symbols <- unique(symbols[nzchar(symbols)])
  if (!length(symbols)) stop("The portfolio is empty.")
  if (any(!grepl("^[A-Z0-9.^=-]+$", symbols))) {
    stop("The portfolio contains an invalid stock symbol.")
  }
  symbols
}

# Returns a named list, with a separate data frame for each stock.
load_stock_data <- function(file = "portfolio.txt",
                            from = "2026-12-09", to = "2026-12-19") {
  symbols <- read_portfolio(file)
  from <- as.Date(from)
  to <- as.Date(to)
  if (from >= to) stop("The start date must precede the end date.")
  stocks <- setNames(vector("list", length(symbols)), symbols)
  for (symbol in symbols) {
    x <- tryCatch(
      quantmod::getSymbols(symbol, src = "yahoo", from = from, to = to,
                           auto.assign = FALSE),
      error = function(e) stop("Could not download ", symbol, ": ",
                               conditionMessage(e), call. = FALSE)
    )
    # quantmod returns OHLCV and adjusted closing prices in an xts object.
    data <- data.frame(
      Date = as.Date(zoo::index(x)),
      Open = as.numeric(quantmod::Op(x)),
      High = as.numeric(quantmod::Hi(x)),
      Low = as.numeric(quantmod::Lo(x)),
      Close = as.numeric(quantmod::Cl(x)),
      Adjusted = as.numeric(quantmod::Ad(x)),
      Volume = as.numeric(quantmod::Vo(x))
    )
    data <- data[data$Date >= from & data$Date < to, , drop = FALSE]
    stocks[[symbol]] <- data[order(data$Date), , drop = FALSE]
    if (!nrow(stocks[[symbol]])) stop("No data returned for ", symbol)
  }
  stocks
}

# Optional alternative: use the included verified historical snapshot
# if Yahoo Finance is inaccessible. This is not a live API download.
load_snapshot <- function(file = "portfolio.txt",
                          snapshot = "historical_snapshot.csv") {
  symbols <- read_portfolio(file)
  data <- read.csv(snapshot, stringsAsFactors = FALSE)
  data$Date <- as.Date(data$Date)
  stocks <- setNames(vector("list", length(symbols)), symbols)
  for (symbol in symbols) {
    stock <- data[data$Symbol == symbol, setdiff(names(data), "Symbol"),
                  drop = FALSE]
    if (!nrow(stock)) stop("No snapshot data for ", symbol)
    stocks[[symbol]] <- stock[order(stock$Date), , drop = FALSE]
  }
  stocks
}

# Statistical mode, not the R storage-type function mode().
# Prices are rounded to cents; ties are retained, and all-unique data
# are labelled "No mode" rather than inventing a repeated value.
statistical_mode <- function(x) {
  x <- round(x[is.finite(x)], 2)
  if (!length(x)) return("No mode")
  counts <- table(x)
  if (max(counts) == 1L) return("No mode")
  paste(names(counts)[counts == max(counts)], collapse = ", ")
}

# Returns a structured list with the full SMA series and a summary row.
calculate_statistics <- function(stock_data, n = 5L, symbol = "Stock") {
  if (!all(c("Date", "Close") %in% names(stock_data))) {
    stop("A stock data frame must have Date and Close columns.")
  }
  if (length(n) != 1L || is.na(n) || n < 1L || n != as.integer(n)) {
    stop("n must be a positive whole number.")
  }
  stock_data <- stock_data[order(stock_data$Date), , drop = FALSE]
  stock_data <- stock_data[is.finite(stock_data$Close), , drop = FALSE]
  prices <- stock_data$Close
  if (length(prices) < n) stop("Not enough closing prices for SMA.")
  stock_data$MovingAverage <- as.numeric(TTR::SMA(prices, n = n))
  summary <- data.frame(
    Symbol = symbol,
    Observations = length(prices),
    Mean = mean(prices),
    Mode = statistical_mode(prices),
    Median = median(prices),
    StandardDeviation = sd(prices),
    LatestMovingAverage = tail(stock_data$MovingAverage, 1),
    stringsAsFactors = FALSE
  )
  list(data = stock_data, summary = summary, window = n)
}
