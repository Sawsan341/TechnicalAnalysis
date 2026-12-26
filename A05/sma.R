# Simple Moving Average (SMA)
sma <- function(data, period) {
  if (!is.numeric(data)) stop("data must be a numeric vector")
  if (length(period) != 1L || !is.numeric(period) ||
      !is.finite(period) || period < 1 || period != floor(period)) {
    stop("period must be a positive integer")
  }
  if (length(data) < period) {
    stop("Data length should be greater than or equal to the period")
  }

  # Each result corresponds to the end of a complete window.
  sma_values <- numeric(length(data) - period + 1L)
  for (i in seq_along(sma_values)) {
    current_window <- data[i:(i + period - 1L)]
    sma_values[i] <- sum(current_window) / period
  }
  return(sma_values)
}
