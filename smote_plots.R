# ==============================================================================
# smote_plots.R — Plot Definitions
# Depends on: smote_data.R
# Exports: scatter_custom, scatter_lib, scatter_overlay, sim_plot, density_plot
# ==============================================================================

# ── Shared theme & palette ─────────────────────────────────────────────────────
palette <- c(
  "Original"      = "#1a1a2e",
  "Custom SMOTE"  = "#e94560",
  "Library SMOTE" = "#0f3460"
)

shape_map <- c("Original" = 16, "Custom SMOTE" = 17, "Library SMOTE" = 15)

base_theme <- theme_minimal(base_size = 13) +
  theme(
    text             = element_text(family = "sans", colour = "#2d2d2d"),
    plot.title       = element_text(face = "bold", size = 14, colour = "#1a1a2e",
                                    margin = margin(b = 4)),
    plot.subtitle    = element_text(size = 11, colour = "#666666",
                                    margin = margin(b = 8)),
    axis.title       = element_text(size = 11),
    axis.text        = element_text(size = 10, colour = "#555555"),
    legend.position  = "bottom",
    legend.title     = element_blank(),
    legend.text      = element_text(size = 10),
    legend.key.size  = unit(0.9, "lines"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(colour = "#e8e8e8"),
    plot.background  = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "#f9f9fb", colour = NA),
    plot.margin      = margin(10, 14, 10, 14)
  )

# ── Plot A: Custom scatter ─────────────────────────────────────────────────────
stats_custom <- combined_df %>%
  filter(source == "Custom SMOTE") %>%
  summarise(n       = n(),
            pl_mean = round(mean(Petal.Length), 3),
            pl_sd   = round(sd(Petal.Length),   3),
            pw_mean = round(mean(Petal.Width),  3),
            pw_sd   = round(sd(Petal.Width),    3))

label_custom <- paste0(
  "n = ", stats_custom$n,
  "\nPL: ", stats_custom$pl_mean, " ± ", stats_custom$pl_sd,
  "\nPW: ", stats_custom$pw_mean, " ± ", stats_custom$pw_sd
)

scatter_custom <- ggplot() +
  geom_point(data   = filter(combined_df, source == "Custom SMOTE"),
             aes(x  = Petal.Length, y = Petal.Width),
             colour = "#e94560", shape = 17, size = 2.2, alpha = 0.72) +
  annotate("label", x = -Inf, y = Inf, label = label_custom,
           hjust = -0.05, vjust = 1.1, size = 3.2,
           fill = "#fff0f3", colour = "#b0002a", label.size = 0.3,
           fontface = "bold", lineheight = 1.4) +
  labs(title = "Custom SMOTE", x = "Petal Length", y = "Petal Width") +
  base_theme

# ── Plot B: Library scatter ────────────────────────────────────────────────────
stats_lib <- combined_df %>%
  filter(source == "Library SMOTE") %>%
  summarise(n       = n(),
            pl_mean = round(mean(Petal.Length), 3),
            pl_sd   = round(sd(Petal.Length),   3),
            pw_mean = round(mean(Petal.Width),  3),
            pw_sd   = round(sd(Petal.Width),    3))

label_lib <- paste0(
  "n = ", stats_lib$n,
  "\nPL: ", stats_lib$pl_mean, " ± ", stats_lib$pl_sd,
  "\nPW: ", stats_lib$pw_mean, " ± ", stats_lib$pw_sd
)

scatter_lib <- ggplot() +
  geom_point(data   = filter(combined_df, source == "Library SMOTE"),
             aes(x  = Petal.Length, y = Petal.Width),
             colour = "#0f3460", shape = 15, size = 2.2, alpha = 0.72) +
  annotate("label", x = -Inf, y = Inf, label = label_lib,
           hjust = -0.05, vjust = 1.1, size = 3.2,
           fill = "#eef2ff", colour = "#0f3460", label.size = 0.3,
           fontface = "bold", lineheight = 1.4) +
  labs(title = "smotefamily Library", x = "Petal Length", y = "Petal Width") +
  base_theme

# ── Plot C: Overlay scatter ────────────────────────────────────────────────────
overlay_df <- bind_rows(
  mutate(as.data.frame(syn_custom_mat), source = "Custom SMOTE"),
  mutate(syn_lib_df[, 1:4],             source = "Library SMOTE")
)

scatter_overlay <- ggplot(overlay_df,
                          aes(x = Petal.Length, y = Petal.Width,
                              colour = source, shape = source)) +
  geom_point(alpha = 0.50, size = 2.0) +
  geom_point(data = original_df,
             aes(x = Petal.Length, y = Petal.Width),
             colour = palette["Original"], shape = 16, size = 3.0,
             inherit.aes = FALSE) +
  scale_colour_manual(values = palette[c("Custom SMOTE", "Library SMOTE")]) +
  scale_shape_manual(values  = shape_map[c("Custom SMOTE", "Library SMOTE")]) +
  labs(title    = "Overlay: Custom vs. Library",
       subtitle = "Original shown in black  •  overlap = consistent behaviour",
       x        = "Petal Length", y = "Petal Width") +
  base_theme

# ── Plot D: Similarity metrics heatmap ────────────────────────────────────────
features    <- c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")
feat_labels <- c("Sepal Length", "Sepal Width", "Petal Length", "Petal Width")

cust_mat <- as.data.frame(syn_custom_mat)
lib_mat  <- syn_lib_df[, 1:4]

sim_rows <- lapply(seq_along(features), function(i) {
  f  <- features[i]
  xc <- cust_mat[[f]]
  xl <- lib_mat[[f]]
  data.frame(
    Feature = feat_labels[i],
    Metric  = c("Mean diff", "SD diff"),
    Value   = c(
      round(abs(mean(xc) - mean(xl)), 4),
      round(abs(sd(xc)   - sd(xl)),   4)
    )
  )
})

sim_df <- bind_rows(sim_rows) %>%
  group_by(Metric) %>%
  mutate(fill_val = (Value - min(Value)) /
           (max(Value) - min(Value) + 1e-9)) %>%
  ungroup()

sim_plot <- ggplot(sim_df, aes(x = Metric, y = Feature, fill = fill_val)) +
  geom_tile(colour = "white", linewidth = 1.2) +
  geom_text(aes(label = Value), size = 3.5, fontface = "bold",
            colour = "#1a1a2e") +
  scale_fill_gradient(low = "#d4edda", high = "#f8d7da", guide = "none") +
  scale_x_discrete(position = "top") +
  labs(title    = "Custom vs. Library: Similarity Metrics",
       subtitle = "Green = more similar  •  Red = more divergent",
       x = NULL, y = NULL) +
  base_theme +
  theme(axis.text.x   = element_text(face = "bold", size = 10),
        axis.text.y   = element_text(size = 10),
        panel.grid    = element_blank(),
        plot.subtitle = element_text(size = 10))

# ── Plot E: Feature-wise density ──────────────────────────────────────────────
density_df <- combined_df %>%
  pivot_longer(cols      = c(Sepal.Length, Sepal.Width, Petal.Length, Petal.Width),
               names_to  = "Feature",
               values_to = "Value") %>%
  mutate(Feature = recode(Feature, !!!feature_labels))

density_plot <- ggplot(density_df,
                       aes(x = Value, colour = source, fill = source)) +
  geom_density(alpha = 0.18, linewidth = 0.9) +
  scale_colour_manual(values = palette) +
  scale_fill_manual(values   = palette) +
  facet_wrap(~ Feature, scales = "free", nrow = 1) +
  labs(title    = "Feature-wise Density Comparison",
       subtitle = "Closer curves indicate more faithful over-sampling",
       x = NULL, y = "Density") +
  base_theme +
  theme(strip.text       = element_text(face = "bold", size = 11),
        strip.background = element_rect(fill = "#e8eaf6", colour = NA),
        panel.spacing    = unit(1.2, "lines"))