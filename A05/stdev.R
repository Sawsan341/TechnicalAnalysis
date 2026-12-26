# Population standard deviation
stdev <- function(data) {
  if (!is.numeric(data) || length(data) == 0L) {
    stop("data must be a non-empty numeric vector")
  }
  mean_value <- sum(data) / length(data)
  diff_values <- data - mean_value
  squared_diff <- diff_values * diff_values

  # The assignment uses the population denominator n, not n - 1.
  variance <- sum(squared_diff) / length(squared_diff)
  standard_deviation <- sqrt(variance)
  return(standard_deviation)
}
