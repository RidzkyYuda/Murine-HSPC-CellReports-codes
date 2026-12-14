# ==============================================================================
# helpers.R  -  small functions shared by all Rmd files
# Sourced after config.R:   source("../R/config.R"); source("../R/helpers.R")
# ==============================================================================

suppressPackageStartupMessages({
  library(Seurat); library(ggplot2); library(dplyr); library(tidyr)
})

# ---- I/O ---------------------------------------------------------------------
obj_path <- function(key) file.path(data_dir, obj_files[[key]])

# Output folder for one Rmd:  fig_dir("Fig3")  ->  results/Fig3/
fig_dir <- function(name) {
  d <- file.path(results_dir, name); dir.create(d, showWarnings = FALSE, recursive = TRUE); d
}

# Save a ggplot as vector PDF into the figure's results folder (no dates in file names -
# the git history keeps the version).
save_pdf <- function(plot, file, outdir, width = 10, height = 8) {
  ggsave(file.path(outdir, file), plot, device = cairo_pdf, width = width, height = height, units = "in")
}

# Write a table to xlsx in the results folder
save_xlsx <- function(x, file, outdir, ...) {
  writexl::write_xlsx(x, file.path(outdir, file), ...)
}

# ---- annotation --------------------------------------------------------------
# Adds $CellType (submitted labels) from
# cluster_labels.csv, relevels $group, and returns the object.
# Replaces the 'labels <- c("LT-HSC", ...)' block that was copy-pasted in 6 files.
annotate_celltypes <- function(obj) {
  cl <- as.character(obj$seurat_clusters)
  idx <- match(cl, as.character(cluster_labels$seurat_cluster))
  stopifnot(!anyNA(idx))
  obj$CellType        <- factor(cluster_labels$label_submitted[idx], levels = celltype_levels_submitted)
  obj$group <- factor(obj$group, levels = group_levels)
  obj$group_short <- factor(group_short[as.character(obj$group)], levels = unname(group_short))
  obj
}

celltype_col    <- function() "CellType"
celltype_colors <- function() colors_submitted
celltype_lv     <- function() celltype_levels_submitted

# Load the annotated object (output of pipeline/03) with CellType / group set up
# and Idents = CellType.
load_annotated <- function(key = "annotated") {
  obj <- readRDS(obj_path(key))
  # Safety check (combined3 only): the saved Idents are the cell-type names given by RenameIdents() in
  # pipeline/03 (old spelling, e.g. "MPP4", "Baso/Mast progenitor"). They must agree with the labels
  # derived from cluster_labels.csv - otherwise the object or the csv is not the one used for the figures.
  if (key == "annotated") {
    spelling <- c("MPP4" = "MPP4/LMPP", "Baso/Mast progenitor" = "Baso-Mast-Prog",
                  "pDC/DC progenitor" = "pDC/DC-prog", "T cell progenitor" = "T cell prog")
    idn <- as.character(Idents(obj))
    idn <- ifelse(idn %in% names(spelling), spelling[idn], idn)
    expected <- cluster_labels$label_submitted[match(as.character(obj$seurat_clusters),
                                                     as.character(cluster_labels$seurat_cluster))]
    if (!all(idn == expected, na.rm = TRUE))
      warning("Idents of the annotated object do not match cluster_labels.csv for ",
              sum(idn != expected, na.rm = TRUE), " cells - check the object/labels before plotting.")
    message("Clusters in object: ", nlevels(factor(obj$seurat_clusters)), " (expected 32); cells: ", ncol(obj))
  }
  obj <- annotate_celltypes(obj)
  Idents(obj) <- "CellType"
  obj
}

# Standard populations used throughout the figures. Always defined from the
# submitted labels so that the cell sets are identical in both label schemes.
get_populations <- function(obj) {
  list(
    LTHSC = subset(obj, CellType %in% "LT-HSC"),
    STHSC = subset(obj, CellType %in% "ST-HSC"),
    MPP2  = subset(obj, CellType %in% "MPP2"),
    MPP3  = subset(obj, CellType %in% "MPP3"),
    MPP4  = subset(obj, CellType %in% "MPP4/LMPP"),
    MEP   = subset(obj, CellType %in% "MEP"),
    GMP   = subset(obj, CellType %in% "GMP"),
    HSC   = subset(obj, CellType %in% c("LT-HSC", "ST-HSC")),
    MPP   = subset(obj, CellType %in% c("MPP2", "MPP3", "MPP4/LMPP")),
    HSPC  = subset(obj, CellType %in% c("LT-HSC", "ST-HSC", "MPP2", "MPP3", "MPP4/LMPP"))
  )
}

# ---- plotting ----------------------------------------------------------------
# UMAP coloured by CellType (display scheme), optionally for one group
umap_celltype <- function(obj, grp = NULL, pt.size = 0.1, title = "All Group UMAP") {
  if (!is.null(grp)) obj <- subset(obj, group %in% grp)
  DimPlot(obj, reduction = "umap", group.by = celltype_col(), cols = celltype_colors(),
          pt.size = pt.size, label = FALSE) +
    ggtitle(title) + theme(plot.title = element_text(hjust = 0.5))
}

# Stacked proportion bar of cell types per group
celltype_proportion_plot <- function(obj) {
  pt <- as.data.frame(table(obj[[celltype_col()]][, 1], obj$group))
  pt$Var2 <- factor(pt$Var2, levels = group_levels)
  ggplot(pt, aes(x = Var2, y = Freq, fill = Var1)) +
    theme_bw(base_size = 15) + geom_col(position = "fill", width = 0.6) +
    xlab("Group") + ylab("Cell type proportion") +
    scale_fill_manual(values = celltype_colors()) +
    theme(legend.title = element_blank(), axis.text.x = element_text(size = rel(1), angle = 0))
}

# Run a DEG comparison for one population with the Wilcoxon rank-sum test.
# Replaces the 5-line x 12-cluster copy/paste blocks.
#   obj must have Idents = "<CellType>_<group>"  (see make_celltype_stim_idents)
make_celltype_stim_idents <- function(obj, celltype_col = "CellType") {
  obj$celltype.stim <- paste(obj[[celltype_col]][, 1], obj$group, sep = "_")
  Idents(obj) <- "celltype.stim"
  PrepSCTFindMarkers(obj)
}

deg_comparisons <- list(
  OAvsOC = c("Old alcohol",   "Old control"),
  YAvsYC = c("Young alcohol", "Young control"),
  OCvsYC = c("Old control",   "Young control"),
  OAvsYC = c("Old alcohol",   "Young control"),
  YAvsOC = c("Young alcohol", "Old control")
)

run_deg_all <- function(obj, celltype, comparisons = deg_comparisons, test.use = "wilcox") {
  lapply(comparisons, function(g) {
    res <- FindMarkers(obj, ident.1 = paste(celltype, g[1], sep = "_"),
                       ident.2 = paste(celltype, g[2], sep = "_"),
                       test.use = test.use, verbose = FALSE)
    res$genes <- rownames(res)
    res
  })
}

# Significance bracket helper used by violin plots (Wilcoxon)
wilcox_comparisons <- list(c("Young control", "Young alcohol"), c("Young control", "Old control"),
                           c("Old control", "Old alcohol"), c("Young control", "Old alcohol"),
                           c("Young alcohol", "Old alcohol"), c("Young alcohol", "Old control"))
