# ==============================================================================
# SMOTE Comparative Analysis — Main Entry Point
# Run this file only; it sources all modules in order.
# ==============================================================================

# ── 1. Dependencies ────────────────────────────────────────────────────────────
required_pkgs <- c("smotefamily", "ggplot2", "patchwork", "dplyr", "tidyr", "png")
new_pkgs <- required_pkgs[!sapply(required_pkgs, requireNamespace, quietly = TRUE)]
if (length(new_pkgs)) install.packages(new_pkgs)

library(smotefamily)
library(ggplot2)
library(patchwork)
library(dplyr)
library(tidyr)
library(png)
library(grid)

# ── 2. Modules ─────────────────────────────────────────────────────────────────
source("smote_function.R")   # Custom SMOTE implementation
source("smote_data.R")       # Data preparation & synthetic generation
source("smote_plots.R")      # Plot definitions
source("smote_compose.R")    # Layout & render