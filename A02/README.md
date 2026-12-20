# Technical Analysis using R - Assignment 2
BDA400 | Sawsan Khalil

## Run the analysis
1. Install R and RStudio Desktop from their official websites (see report).
2. Open RStudio and set the working directory to this A02 folder.
3. Run `install.packages(c("quantmod", "TTR"))` in the Console.
4. Run `source("check_statistics.R")` for a small deterministic check.
5. Run `source("run_analysis.R")` for a direct Yahoo Finance download.
6. Read the console summary and the three PNG charts and CSV files in
   `results_yahoo/`. The R code also returns the named list of stock data frames.
7. If the Internet download fails, run `analysis <- run_analysis("snapshot")`
   in the same R session. It uses the provided historical snapshot instead
   and saves results to `results_snapshot/` (clearly identified as such).

The sample window is December 9 through December 18, 2026, inclusive (8 trading
days each); closing prices are USD and the SMA is 5 trading days.

## Files
- portfolio.txt: AAPL, MSFT, GOOGL (one ticker per line)
- stock_functions.R: portfolio reader, Yahoo loader, snapshot loader, statistics
- display_stock_data.R: console data and charts, CSV/PNG export
- run_analysis.R: main driver
- check_statistics.R: reproducible tests for statistics
- historical_snapshot.csv: 24 observed daily rows, transcribed from Yahoo Finance
- preview/: independent calculations and chart illustrations, not RStudio output
- Word and PDF report: evidence still required as indicated in report

## Data references
- https://finance.yahoo.com/quote/AAPL/history/
- https://finance.yahoo.com/quote/MSFT/history/?p=MSFT%2F
- https://finance.yahoo.com/quote/GOOGL/history/
- https://search.r-project.org/CRAN/refmans/quantmod/html/getSymbols.html
- https://search.r-project.org/CRAN/refmans/TTR/html/MovingAverages.html

## Finish the submission
Create GitHub repository TechnicalAnalysis, with the A02 folder containing the
assignment files. Insert the genuine repository URL and screenshots in the Word
report, save it, then export it to PDF. Submit the finished PDF to Moodle.
The supplied R scripts have been written but not executed in R in this workspace.
