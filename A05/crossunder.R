# Crossunder: report downward crossings using the template's strings.
crossunder <- function(arr1, arr2) {
  if (length(arr1) != length(arr2)) {
    stop("Both arrays should have the same length")
  }
  if (!is.numeric(arr1) || !is.numeric(arr2)) {
    stop("Both arrays must be numeric")
  }
  n <- length(arr1)
  crossunder_signals <- rep("False", n)
  if (n > 0L) crossunder_signals[1L] <- "None"
  if (n >= 2L) {
    for (i in 2:n) {
      if (anyNA(c(arr1[i], arr2[i], arr1[i - 1L], arr2[i - 1L]))) next
      if (arr1[i] < arr2[i] && arr1[i - 1L] >= arr2[i - 1L]) {
        crossunder_signals[i] <- "True"
      }
    }
  }
  return(crossunder_signals)
}
