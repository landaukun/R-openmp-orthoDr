#!/usr/bin/env Rscript

# Small example showing how to use orthoDr with OpenMP
# and compare runtime for different OMP_NUM_THREADS values.

# Avoid X11/rgl warnings in headless (e.g. Docker) environments
options(rgl.useNULL = TRUE)

suppressWarnings(suppressPackageStartupMessages({
  library(orthoDr)
}))

cat("Using orthoDr with OpenMP-enabled BLAS / internal code\n")
cat("OMP_NUM_THREADS =", Sys.getenv("OMP_NUM_THREADS"), "\n\n")

# -------------------------------------------------------------------------
# Example: generate some toy data and call an orthoDr routine
# -------------------------------------------------------------------------

set.seed(123)
n <- 2000
p <- 2

X <- matrix(rnorm(n * p), nrow = n, ncol = p)
colnames(X) <- paste0("x", seq_len(p))

# Simple regression signal in the first coordinate
Y <- -1 + X[, 1] + rnorm(n)

# Compare runtimes for different OpenMP thread counts
thread_settings <- c(1L, 4L)
timings <- numeric(length(thread_settings))
fits <- vector("list", length(thread_settings))

for (i in seq_along(thread_settings)) {
  tval <- thread_settings[i]
  cat("\n--- Running with OMP_NUM_THREADS =", tval, "---\n")
  Sys.setenv(OMP_NUM_THREADS = tval)
  gc()

  # orthoDr_reg has an ncore argument:
  #  - ncore = 0 uses the package default (usually max threads)
  #  - ncore > 0 requests that many threads; the underlying
  #    computations are parallelized via OpenMP.

  tmr <- system.time({
    fits[[i]] <- orthoDr_reg(
      x       = X,
      y       = Y,
      method  = "sir",
      ndr     = 1,
      ncore   = tval,
      verbose = FALSE
    )
  })

  timings[i] <- unname(tmr["elapsed"])
  cat("Elapsed time:", sprintf("%.3f", timings[i]), "seconds\n")
}

cat("\nTiming summary (elapsed seconds):\n")
for (i in seq_along(thread_settings)) {
  cat("  OMP_NUM_THREADS =", thread_settings[i], ":",
      sprintf("%.3f", timings[i]), "sec\n")
}

# Show the direction estimated in the last run (typically 4 threads)
fit_last <- fits[[length(fits)]]
cat("\nModel fitted (last run). First column of B (direction):\n")
print(fit_last$B[, 1, drop = FALSE])

cat("\nTo rerun this example from R, execute:\n")
cat("  source('orthoDr_openmp_example.R')\n")
