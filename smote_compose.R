# ==============================================================================
# smote_compose.R — Layout Composition & Render
# Depends on: smote_plots.R
# ==============================================================================

row1 <- scatter_custom | scatter_overlay | scatter_lib
row2 <- sim_plot       | density_plot

final_plot <- (row1 / row2) +
  plot_layout(heights = c(1, 0.9)) +
  plot_annotation(
    title    = "SMOTE: Custom Implementation vs. smotefamily",
    subtitle = "Iris setosa — 4× over-sampling, k = 3 neighbours",
    caption  = "Data: iris (Fisher, 1936)  •  Package: smotefamily",
    theme    = theme(
      plot.title      = element_text(face = "bold", size = 17,
                                     colour = "#1a1a2e", margin = margin(b = 3)),
      plot.subtitle   = element_text(size = 12, colour = "#666666",
                                     margin = margin(b = 10)),
      plot.caption    = element_text(size = 9, colour = "#999999", hjust = 1),
      plot.background = element_rect(fill = "white", colour = NA),
      plot.margin     = margin(14, 14, 10, 14)
    )
  )

# Save at fixed dimensions then render back into the RStudio viewer
output_file <- "smote_comparison.png"   # ← buradan isim/yol değiştirilir
ggsave(output_file, plot = final_plot, width = 16, height = 9, dpi = 150, bg = "white")

img <- png::readPNG(output_file)
grid::grid.newpage()
grid::grid.raster(img)