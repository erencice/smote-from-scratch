# ==============================================================================
# smote_function.R — Custom SMOTE Implementation
# ==============================================================================

#' Synthetic Minority Over-sampling Technique (SMOTE)
#'
#' @param Sample  Numeric matrix of minority-class observations.
#' @param N       Over-sampling percentage (e.g. 400 = 4× synthetic samples).
#' @param k       Number of nearest neighbours used for interpolation.
#' @return        Matrix of generated synthetic samples (same number of columns
#'                as `Sample`).
smote_custom <- function(Sample, N, k) {
  if (!is.matrix(Sample)) Sample <- as.matrix(Sample)

  T   <- nrow(Sample)
  numattrs <- ncol(Sample)

  # If N < 100, randomly subsample and normalise to 100 %
  if (N < 100) {
    Sample  <- Sample[sample(T), , drop = FALSE]
    T  <- as.integer((N / 100) * T)
    N       <- 100
  }

  n_synth   <- as.integer(N / 100)
  out_rows  <- T * n_synth
  Synthetic <- matrix(NA_real_, nrow = out_rows, ncol = numattrs)
  new_idx   <- 1L

  for (i in seq_len(T)) {
    dists    <- sqrt(rowSums(sweep(Sample, 2L, Sample[i, ], "-")^2))
    dists[i] <- Inf
    nn_idx   <- order(dists)[seq_len(k)]

    for (rep in seq_len(n_synth)) {
      nn  <- sample.int(k, 1L)
      gap <- runif(numattrs)
      Synthetic[new_idx, ] <-
        Sample[i, ] + gap * (Sample[nn_idx[nn], ] - Sample[i, ])
      new_idx <- new_idx + 1L
    }
  }

  colnames(Synthetic) <- colnames(Sample)
  return(Synthetic)
}