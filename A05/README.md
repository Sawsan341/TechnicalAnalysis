# BDA400 Assignment 5 - Technical Analysis Using R

**Student:** Sawsan Mohammad Khalil  
**Course:** BDA400 - Data Science Tools and Techniques  
**Stage:** Development phase (15%)  
**Repository:** https://github.com/Sawsan341/TechnicalAnalysis  
**Intended assignment folder:** https://github.com/Sawsan341/TechnicalAnalysis/tree/main/A05 (available after upload)

## Requirements

R (base R only). No add-on libraries are needed. The functions follow the provided R templates and pseudocode; their argument names and returned list fields are preserved.

| Script | Function | Output |
|---|---|---|
| sma.R | sma(data, period) | Numeric vector of complete moving windows |
| ema.R | ema(data, period) | Numeric vector, first observation as seed |
| macd.R | macd(data, short_period, long_period, signal_period) | List: macd_line, signal_line, histogram |
| stdev.R | stdev(data) | Population standard deviation |
| linreg.R | linreg(regressionSource, regressionLength, regressionOffset) | List: slope, intercept, predicted_values |
| rsi.R | rsi(data, period) | Numeric vector with leading NA values |
| stoch_rsi.R | stoch_rsi(data, period, k_period, d_period) | List: k_line, d_line |
| crossover.R | crossover(arr1, arr2) | Character vector: None, Up, Down |
| crossunder.R | crossunder(arr1, arr2) | Character vector: None, True, False |

## Run in RStudio or R

Download the repository, open the A05 folder and set it as the working directory in RStudio (Session > Set Working Directory > Choose Directory).

```r
source("load_indicators.R")
data <- c(10, 12, 15, 20, 18, 22, 25, 24, 21)
print(sma(data, 3))
print(ema(data, 3))
print(stdev(data))
source("tests/run_tests.R")
source("examples/stock_workflow.R")
```

From a terminal in A05: `Rscript tests/run_tests.R`.

## Implementation choices

- SMA returns only complete windows; EMA starts with the first input value, per pseudocode.
- MACD reuses EMA; the three output vectors match the input length.
- Standard deviation divides by n (population variance).
- Regression uses the exact inclusive indices given by the assignment, which can yield a subset with a different count from regressionLength. An offset that leaves fewer than two observations is rejected.
- RSI follows the stated smoothing loop starting at period + 1, even though it reuses the last seeded change at its first update. This differs from the common Wilder initialization. Missing warm-up values are NA; zero gain and loss are mapped to 50.
- Stochastic RSI uses the available full-series RSI minimum and maximum, as in the pseudocode. It preserves missing warm-up observations and uses 0 for a constant RSI. The example with ten prices and RSI period 14 cannot produce a valid RSI, so it produces all NA in its two smoothed lines. A smaller-period example is included in the tests. Full-series normalization is suitable for the class exercise, not a look-ahead-free live strategy.
- The crossing descriptions mention Booleans, but the pseudocode explicitly returns strings. The implementation uses the exact pseudocode strings. Missing input pairs do not generate a crossing.

## Data and validation

Assignment 5 describes the earlier preliminary stage as Assignment 1, but in the student's LMS it is **Assignment 2**. The unmodified files `data/historical_snapshot.csv` and `data/portfolio.txt` are supplied from the A02 GitHub folder. They contain 24 daily records (8 each for AAPL, MSFT and GOOGL), dated December 9–18, 2026. All three portfolio symbols are selected. The original columns include an adjusted closing price. Market data provenance beyond the supplied snapshot was not independently verified.

The workflow demonstrates date and timeframe filtering, daily and weekly OHLCV data, selectable price sources (including adjusted close), all nine indicators, and illustrative Buy/Sell/Hold signal classification. With only eight daily observations per symbol, the workflow uses SMA/EMA periods of 3; MACD periods of 3, 5 and 2; RSI period of 3; StochRSI periods of 3, 2 and 2; and regression length 5 with offset 0. Weekly data is aggregated for display only because it has too few observations for these periods. These are classroom examples, not investment recommendations.

`tests/expected_snapshot_summary.csv` contains independently calculated Python reference values for the final observation for each portfolio symbol, not actual R output. To compare the R workflow with these references, run:

```r
source("tests/check_snapshot.R")
```

Expected numeric test values were independently calculated with Python from the specified formulas. R is not available in the preparation environment, so the included R test scripts have **not** been executed. Run the tests and review the output before final submission.

## AI assistance

ChatGPT helped draft the nine R implementations, explanatory documentation, test cases and stock-data workflow using the files supplied by the student. The student should review and verify the code, confirm the course's AI-use policy, and submit only after completing those checks.

Source: CDI College, BDA400 Assignment 5 instructions, pp. 1-20, supplied by student.
