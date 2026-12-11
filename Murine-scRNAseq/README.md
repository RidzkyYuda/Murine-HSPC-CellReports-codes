# scRNA-seq analysis (murine LSK cells; scTE gene + transposable-element counts)

Analysis code for the scRNA-seq part of the manuscript. Five scTE libraries (YC, YA, OC and two OA libraries) are
processed from `.h5ad` files to an annotated, integrated Seurat object, module scores and differential expression tables.

## Status of this folder

* `original_notebooks/` - the R Markdown notebooks as they were run to generate the results (hard-coded paths of the
  original HPC accounts and German comments are left untouched on purpose).
* `pipeline/` - the same analysis re-organised into numbered steps with shared settings (`R/config.R`), English
  comments and no hard-coded paths. **These re-organised files were prepared for readability and have not been
  re-executed since re-organisation.** The original notebooks are the reference for what produced the results;
  analysis steps, functions and parameters were kept unchanged. Validation of the re-organised pipeline is in progress.
* Figure-generating scripts are not part of this release yet. Code for scATAC-seq and dsRIP-seq is in the sibling folders.

## Pipeline

| Step | File | Original notebook | Output |
|---|---|---|---|
| 00 | `pipeline/00_load_scTE_counts.Rmd` | `2024-09-30_scTE_load_hd5ad_file.Rmd` | merged Seurat object from 5 scTE `.h5ad` libraries |
| 01 | `pipeline/01_qc_filtering.Rmd` | `2024-10-01_scTE_filtering_qc.Rmd` | filtered object (nUMI >= 500, nGene >= 250, log10 genes/UMI > 0.80) |
| 02 | `pipeline/02_sctransform_cellcycle_integration.Rmd` | `2024-10-01_SCTransformation.Rmd` | SCTransform (v2), cell-cycle scoring, CCA integration |
| 03 | `pipeline/03_clustering_annotation.Rmd` | `2024-10-02_cluster_annotation.Rmd` | clustering (dims 1:15 of the integrated reduction, resolution 1.2; 32 clusters) and annotation -> `combined3Cluster.Seurat.rds` |
| 04 | `pipeline/04_module_scores.Rmd` | module-score sections of the figure notebooks (to be released with the figure code after validation) | module scores added to the annotated object |
| 05 | `pipeline/05_DEG_by_celltype.Rmd` | `2025-01-12_Reanalysis_DEG_DEG-sections-only.Rmd` | Wilcoxon DEGs per cell type and comparison |

Run the steps in numeric order. The 15 cell-type labels and their colours are defined once in `cluster_labels.csv` and
`R/config.R` (cluster 0-31 -> label; the same labels as in Table S1).

The shell scripts that generate the scTE `.h5ad` files are in `ScriptToProcessSCTE/`.

## Notes for users

* Edit paths only in `R/config.R`, or set `SCRNA_ROOT` (Seurat objects), `SCRNA_GENES` (gene lists) and `SCRNA_H5AD` (scTE output).
  Seurat objects and result tables are not stored in this repository.
* External gene lists and MSigDB-derived files are listed in `gene_lists/README.md`. Step 04 also contains a clearly marked
  block (corepressor / coactivator / KZFP scores) that runs only if a KZFP gene list is supplied.
* The pipeline uses Seurat v5 functions (`LayerData`, `IntegrateLayers`) and SCTransform v2. Each Rmd ends with `sessionInfo()`.
* Annotation relies on internet access (tinyatlas, AnnotationHub); Ensembl versions are not pinned.

## Cell-type labels

`cluster_labels.csv` maps the 32 Seurat clusters (0-31) to the 15 cell-type labels used in the manuscript figures and Table S1.
