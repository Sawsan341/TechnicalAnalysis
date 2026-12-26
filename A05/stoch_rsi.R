# Stochastic RSI (StochRSI)
# Dependencies: rsi.R and sma.R must be sourced before use.
stoch_rsi <- function(data, period, k_period, d_period) {
  rsi_values <- rsi(data, period)
  if (length(k_period) != 1L || !is.numeric(k_period) ||
      !is.finite(k_period) || k_period < 1 || k_period != floor(k_period) ||
      length(d_period) != 1L || !is.numeric(d_period) ||
      !is.finite(d_period) || d_period < 1 || d_period != floor(d_period)) {
    stop("k_period and d_period must be positive integers")
  }

  # Normalize across the available RSI series as in the pseudocode.
  # Keep warm-up NAs so output windows retain their time alignment.
  k_values <- rep(NA_real_, length(rsi_values))
  valid <- is.finite(rsi_values)
  if (any(valid)) {
    min_rsi <- min(rsi_values[valid])
    max_rsi <- max(rsi_values[valid])
    if (max_rsi == min_rsi) {
      # A constant RSI has no normalizable range.
      k_values[valid] <- 0
    } else {
      k_values[valid] <- (rsi_values[valid] - min_rsi) /
        (max_rsi - min_rsi)
    }
  }

  # Smooth twice. If a full window is unavailable, return an empty line.
  k_line <- if (length(k_values) >= k_period) {
    sma(k_values, k_period)
  } else numeric(0)
  d_line <- if (length(k_line) >= d_period) {
    sma(k_line, d_period)
  } else numeric(0)

  result <- list(k_line = k_line, d_line = d_line)
  return(result)
}
