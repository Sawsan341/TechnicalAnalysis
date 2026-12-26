# Relative Strength Index (RSI)
rsi <- function(data, period) {
  if (!is.numeric(data)) stop("data must be a numeric vector")
  if (length(period) != 1L || !is.numeric(period) ||
      !is.finite(period) || period < 1 || period != floor(period)) {
    stop("period must be a positive integer")
  }
  n <- length(data)
  rsi_values <- rep(NA_real_, n)
  if (n <= period) return(rsi_values)

  diff_values <- diff(data)
  gains <- pmax(diff_values, 0)
  losses <- pmax(-diff_values, 0)
  avg_gain <- sum(gains[seq_len(period)]) / period
  avg_loss <- sum(losses[seq_len(period)]) / period

  # Follow the assignment's explicit Wilder update loop, including
  # its first update at index period + 1.
  for (i in (period + 1L):n) {
    avg_gain <- (avg_gain * (period - 1) + gains[i - 1L]) / period
    avg_loss <- (avg_loss * (period - 1) + losses[i - 1L]) / period
    if (is.na(avg_gain) || is.na(avg_loss)) {
      rsi_values[i] <- NA_real_
    } else if (avg_loss == 0 && avg_gain == 0) {
      rsi_values[i] <- 50
    } else if (avg_loss == 0) {
      rsi_values[i] <- 100
    } else {
      rs <- avg_gain / avg_loss
      rsi_values[i] <- 100 - 100 / (1 + rs)
    }
  }
  return(rsi_values)
}
