# Exponential Moving Average (EMA)
ema <- function(data, period) {
  if (!is.numeric(data)) stop("data must be a numeric vector")
  if (length(period) != 1L || !is.numeric(period) ||
      !is.finite(period) || period < 1 || period != floor(period)) {
    stop("period must be a positive integer")
  }
  multiplier <- 2 / (period + 1)
  ema_values <- numeric(length(data))

  # The first data value is the seed, as specified in the template.
  for (i in seq_along(data)) {
    if (i == 1L) {
      ema_values[i] <- data[i]
    } else {
      ema_values[i] <- (data[i] - ema_values[i - 1L]) *
        multiplier + ema_values[i - 1L]
    }
  }
  return(ema_values)
}
