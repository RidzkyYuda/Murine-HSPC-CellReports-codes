# ==============================================================================
# config.R  -  paths and project-wide constants for the scRNA-seq analysis
# Sourced at the top of every Rmd:  source("../R/config.R")
#
# EDIT ONLY THIS FILE when moving the project to a new machine (e.g. Biowulf).
# Paths can also be set through environment variables, so no edit is needed:
#   SCRNA_ROOT   - folder holding the Seurat objects produced by the pipeline
#   SCRNA_GENES  - folder holding external gene lists (see gene_lists/README.md)
#   SCRNA_REPO   - the scRNA-seq/ folder itself (only needed if the working directory is not scRNA-seq/pipeline/)
# ==============================================================================

set.seed(1)

# ---- paths -------------------------------------------------------------------
repo_root  <- Sys.getenv("SCRNA_REPO", unset = normalizePath(file.path(getwd(), ".."), mustWork = FALSE))   # = scRNA-seq/ folder
data_dir   <- Sys.getenv("SCRNA_ROOT",  unset = file.path(repo_root, "objects"))   # .rds Seurat objects (NOT in git)
gene_dir   <- Sys.getenv("SCRNA_GENES", unset = file.path(repo_root, "gene_lists"))
results_dir <- file.path(repo_root, "results")                            # tables / pdfs written here (NOT in git)
dir.create(data_dir,    showWarnings = FALSE, recursive = TRUE)
dir.create(results_dir, showWarnings = FALSE, recursive = TRUE)

# Object file names (written by pipeline/, read by the figure scripts)
obj_files <- list(
  merged     = "LSK.merged.seurat.object.rds",            # 00
  filtered   = "HSPC_filtered_seurat_object.rds",         # 01
  sct        = "HSPC_SCT_seurat_data.rds",                # 02
  cc_scored  = "HSPC_SCtransformed_CC.Score.rds",         # 02
  integrated = "IntegratedHSPCwithCC.Score.rds",          # 02
  annotated  = "combined3Cluster.Seurat.rds",             # 03  (clustered + renamed idents; input to everything below)
  scored     = "CombinedCluster_scored.rds"               # 04  (annotated + all module scores)
)

# ---- experimental design -----------------------------------------------------
# 10x library -> sample -> group.  RY22 and RY23 are two Old-alcohol libraries
# that are analysed together as one group ("Old alcohol").
sample_table <- data.frame(
  library = c("RY22", "RY23", "RY26", "RY33", "RY36"),
  sample  = c("Old alcohol1", "Old alcohol2", "Old control", "Young alcohol", "Young control"),
  group   = c("Old alcohol", "Old alcohol", "Old control", "Young alcohol", "Young control"),
  stringsAsFactors = FALSE
)
group_levels <- c("Young control", "Young alcohol", "Old control", "Old alcohol")
group_short  <- c("Young control" = "YC", "Young alcohol" = "YA", "Old control" = "OC", "Old alcohol" = "OA")

# ---- cell-type annotation ----------------------------------------------------
# cluster_labels.csv maps the 32 Seurat clusters (final clustering: dims 1:15 of integrated.dr, resolution 1.2;
# see pipeline/03) to
#   label_submitted : labels used in the submitted figures (Fig 3-5, Table S1)
# All subsetting (LT-HSC, MPP, GMP ...) uses label_submitted.
cluster_labels <- read.csv(file.path(repo_root, "cluster_labels.csv"), stringsAsFactors = FALSE)

# Order = legend order of the submitted Fig 3A (this is the order in which the 15 colours below were assigned in the original code)
celltype_levels_submitted <- c("LT-HSC", "ST-HSC", "MPP2", "MPP3", "MPP4/LMPP", "MEP", "CLP", "GMP", "CDP", "MDP",
                               "Baso-Mast-Prog", "pDC/DC-prog", "T cell prog", "B cell prog", "Unknown")

# named version: old label -> colour (taken from 2026-11-06_Final_Additional_Analysis.rmd)
colors_old_named <- c("LT-HSC" = "#e3d132", "ST-HSC" = "#99bd4b", "MPP2" = "#5fc26f", "MPP3" = "#1F78B4",
                      "MPP4/LMPP" = "#A6CEE3", "MEP" = "#E31A1C", "CLP" = "#E3751C", "GMP" = "#600078",
                      "CDP" = "#33A02C", "MDP" = "#FDBF6F", "Baso-Mast-Prog" = "#526317",
                      "pDC/DC-prog" = "#ae5e93", "T cell prog" = "#784620", "B cell prog" = "#edbbe3",
                      "Unknown" = "#eb5252")
colors_submitted <- colors_old_named   # named: safe regardless of factor level order

