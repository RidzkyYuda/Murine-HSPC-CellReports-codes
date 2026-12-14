# ==============================================================================
# helpers_violin.R  -  plotting helpers for violins / split UMAPs of module scores and genes
# across the four groups (YC, YA, OC, OA).
# Used by figures/Fig4_myeloid_programs.Rmd and figures/FigS10A_FigS11BC_Gata2_MHCII_erythroid.Rmd
# Sourced AFTER config.R and helpers.R:   source("../R/helpers_violin.R")
#
# Gene expression is read from the SCT assay ("data" slot); module scores are metadata columns.
# No differential-expression function is called here; significance stars are Wilcoxon rank-sum
# tests drawn by wilcox_brackets() in helpers_brackets.R (raw pairwise p-values, as in the figure legends).
# ==============================================================================

suppressPackageStartupMessages({
  library(ggpubr); library(patchwork); library(RColorBrewer)
})

# ---- colours -----------------------------------------------------------------
# Default group colours (blue / light blue / red / salmon).
group_colors <- c("Young control" = "#1F78B4", "Young alcohol" = "#A6CEE3",
                  "Old control"   = "#E31A1C", "Old alcohol"   = "#FB8072")
# Palette of the published Fig 4 and Fig S10A violins (YC blue, YA red, OC grey, OA orange)
fig4_cols <- c("Young control" = "blue", "Young alcohol" = "red", "Old control" = "grey", "Old alcohol" = "orange")
# Palette of the published Fig S11B-C violins
s11_cols  <- c("Young control" = "#e3d132", "Young alcohol" = "#5fc26f", "Old control" = "#A6CEE3", "Old alcohol" = "#600078")

# The four pairwise comparisons named in the figure legends (YC-YA, YC-OC, YC-OA, OC-OA)
legend_comparisons <- list(c("Young control", "Young alcohol"), c("Young control", "Old control"),
                           c("Young control", "Old alcohol"),   c("Old control",   "Old alcohol"))

# ---- guards ------------------------------------------------------------------
# TRUE if the module-score (metadata) column exists
has_score <- function(obj, col) col %in% colnames(obj@meta.data)

# TRUE if the gene is present in the assay
has_gene <- function(obj, gene, assay = "SCT") gene %in% rownames(obj[[assay]])

# ---- values ------------------------------------------------------------------
# numeric vector (one value per cell): metadata column or gene expression (assay "data" slot)
feature_values <- function(obj, feature, assay = "SCT") {
  if (has_score(obj, feature)) return(as.numeric(obj@meta.data[[feature]]))
  if (!has_gene(obj, feature, assay)) stop("Feature '", feature, "' is neither a metadata column nor a gene of assay ", assay)
  as.numeric(GetAssayData(obj, assay = assay, slot = "data")[feature, colnames(obj)])
}

# ---- violin plots ------------------------------------------------------------
# internal: df with columns pop, value, group
.violin_core <- function(df, ylim, title, ylab, cols, comparisons, hide_ns, italic_title,
                         facet, legend, x_labels) {
  df$group <- factor(df$group, levels = group_levels)
  p <- ggplot(df, aes(x = group, y = value, fill = group)) +
    geom_violin(scale = "width", trim = TRUE) +
    geom_boxplot(width = 0.1, color = "black", alpha = 0.5, outlier.size = 0.3) +
    wilcox_brackets(df, comparisons, hide_ns = hide_ns, ylim = ylim, levels_x = group_levels,
                    facet = if (facet) "pop" else NULL) +
    scale_fill_manual(values = cols, labels = group_short[names(cols)], name = NULL) +
    labs(x = NULL, y = ylab, title = title) +
    theme_classic() +
    theme(plot.title = element_text(hjust = 0.5, face = if (italic_title) "italic" else "plain"),
          legend.position = legend)
  if (facet) {
    p <- p + facet_wrap(~pop, nrow = 1, strip.position = "bottom") +
      theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(),
            strip.background = element_blank(), strip.placement = "outside")
  } else if (x_labels) {
    p <- p + scale_x_discrete(labels = group_short)
  } else {
    p <- p + theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())
  }
  p
}

# Violin (+ inner boxplot) of one gene / module score in one Seurat object across the four groups,
# with Wilcoxon rank-sum significance stars (p.signif).
#   obj          Seurat object (e.g. get_populations(obj)$LTHSC), group column "group"
#   feature      gene symbol (read from `assay`) or metadata column (module score)
#   ylim         optional y range (coord_cartesian, i.e. no cells are dropped; brackets are placed above the data)
#   cols         named fill colours (names = group_levels)
#   hide_ns      TRUE hides the non-significant brackets
#   legend       "none", "right", "top" ...
violin_group <- function(obj, feature, ylim = NULL, title = feature,
                         comparisons = legend_comparisons, assay = "SCT",
                         ylab = "Expression Level", cols = group_colors, hide_ns = FALSE,
                         italic_title = FALSE, legend = "none", x_labels = TRUE) {
  df <- data.frame(pop = "", value = feature_values(obj, feature, assay),
                   group = as.character(obj$group), stringsAsFactors = FALSE)
  .violin_core(df, ylim, title, ylab, cols, comparisons, hide_ns, italic_title,
               facet = FALSE, legend = legend, x_labels = x_labels)
}

# Same plot for several populations side by side (e.g. HSC | MPP), one facet per population.
#   pops : named list of Seurat objects; names become the labels below the facets
violin_pops <- function(pops, feature, ylim = NULL, title = feature,
                        comparisons = legend_comparisons, assay = "SCT",
                        ylab = "Expression Level", cols = fig4_cols, hide_ns = FALSE,
                        italic_title = FALSE, legend = "none") {
  df <- do.call(rbind, lapply(names(pops), function(nm) {
    data.frame(pop = nm, value = feature_values(pops[[nm]], feature, assay),
               group = as.character(pops[[nm]]$group), stringsAsFactors = FALSE)
  }))
  df$pop <- factor(df$pop, levels = names(pops))
  .violin_core(df, ylim, title, ylab, cols, comparisons, hide_ns, italic_title,
               facet = TRUE, legend = legend, x_labels = FALSE)
}

# ---- split UMAP --------------------------------------------------------------
# UMAP of one gene / module score, one panel per group (YC | YA | OC | OA), with a symmetric diverging
# colour scale (RdBu, reversed) clipped at +-lim. lim is read from the colour bars of the published figures:
# module scores +-0.2, Cebpa / Cebpd +-1, Irf8 +-4, Gata2 +-2.
#   row_label : text written at the left of the first panel (e.g. the gene name)
umap_by_group <- function(obj, feature, lim, pt.size = 0.1, row_label = NULL, italic_label = FALSE) {
  p1 <- FeaturePlot(obj, features = feature, reduction = "umap",
                    max.cutoff = lim, min.cutoff = -lim,
                    pt.size = pt.size, split.by = "group",
                    label = FALSE, combine = FALSE)
  fix.sc <- scale_colour_gradientn(colours = rev(brewer.pal(n = 11, name = "RdBu")), limits = c(-lim, lim))
  grp <- levels(obj$group)[levels(obj$group) %in% as.character(obj$group)]
  p2 <- lapply(seq_along(p1), function(i) {
    p <- p1[[i]] + fix.sc + ggtitle(group_short[[grp[i]]]) +
      theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank(),
            axis.title.x = element_blank(), axis.title.y = element_blank(),
            axis.title.y.right = element_blank(), axis.text.y.right = element_blank(),
            axis.ticks.y.right = element_blank(),
            panel.border = element_rect(colour = "black", fill = NA, size = 0.5),
            plot.title = element_text(hjust = 0.5, face = "plain"))
    if (i == 1 && !is.null(row_label))
      p <- p + labs(y = row_label) +
        theme(axis.title.y = element_text(face = if (italic_label) "italic" else "plain"))
    p
  })
  patchwork::wrap_plots(p2, nrow = 1, guides = "collect")
}
