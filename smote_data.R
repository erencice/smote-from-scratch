# ==============================================================================
# smote_data.R — Data Preparation & Synthetic Sample Generation
# Depends on: smote_function.R (smote_custom)
# Exports: minority_matrix, combined_df, syn_custom_mat, syn_lib_df,
#          original_df, feature_labels
# ==============================================================================

data(iris)
minority_matrix   <- as.matrix(iris[iris$Species == "setosa", 1:4])
minority_df       <- as.data.frame(minority_matrix)
minority_df$class <- 1L

feature_labels <- c(
  Sepal.Length = "Sepal Length",
  Sepal.Width  = "Sepal Width",
  Petal.Length = "Petal Length",
  Petal.Width  = "Petal Width"
)

# ── Custom SMOTE ───────────────────────────────────────────────────────────────
set.seed(42)
syn_custom_mat        <- smote_custom(minority_matrix, N = 400, k = 3)
syn_custom_df         <- as.data.frame(syn_custom_mat)

# ── Library SMOTE ──────────────────────────────────────────────────────────────
lib_result  <- SMOTE(minority_df[, 1:4], minority_df$class, K = 3, dup_size = 4)
syn_lib_df  <- lib_result$syn_data[, 1:4]

# ── Tag & combine ──────────────────────────────────────────────────────────────
original_df          <- as.data.frame(minority_matrix)
original_df$source   <- "Original"
syn_custom_df$source <- "Custom SMOTE"
syn_lib_df$source    <- "Library SMOTE"

combined_df <- bind_rows(original_df, syn_custom_df, syn_lib_df)