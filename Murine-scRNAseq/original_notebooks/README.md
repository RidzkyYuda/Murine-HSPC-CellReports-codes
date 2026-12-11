# Original notebooks

These R Markdown notebooks are the versions that were run to generate the results. They are provided unchanged for
provenance. Paths (`~/scratch4-...`) refer to the original HPC account and will not work elsewhere; use `../pipeline/`
for a portable version of the same steps.

| Notebook | Corresponding step |
|---|---|
| `2024-09-30_scTE_load_hd5ad_file.Rmd` | `pipeline/00_load_scTE_counts.Rmd` |
| `2024-10-01_scTE_filtering_qc.Rmd` | `pipeline/01_qc_filtering.Rmd` |
| `2024-10-01_SCTransformation.Rmd` | `pipeline/02_sctransform_cellcycle_integration.Rmd` |
| `2024-10-02_cluster_annotation.Rmd` | `pipeline/03_clustering_annotation.Rmd` |
| `2025-01-12_Reanalysis_DEG_DEG-sections-only.Rmd` | `pipeline/05_DEG_by_celltype.Rmd`. Copy of the notebook that keeps only the data preparation, aging-score and Wilcoxon DEG sections (original lines 1-856). Later sections (volcano plots, gene-set enrichment, transposable-element plots) were removed from this copy; the kept code is unchanged. |

The module-score code for `pipeline/04_module_scores.Rmd` comes from notebooks that also contain figure code; these will be added together with the figure scripts.
