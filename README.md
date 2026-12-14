# Chronic alcohol exposure drives inflammaging and transposon derepression in hematopoietic stem progenitor cells

Analysis code for the manuscript *Chronic alcohol exposure drives inflammaging and transposon derepression in hematopoietic
stem progenitor cells* (Yuda et al.). Preprint: bioRxiv, <https://doi.org/10.64898/2025.12.25.696246>. The repository contains the code for the single-cell, chromatin
accessibility, dsRNA-IP and bulk RNA-seq analyses, organised by assay. Each folder has its own README with the steps,
parameters, inputs and the figure panels it relates to.

## Repository contents

| Folder | Assay | Organism / reference | Manuscript panels |
|---|---|---|---|
| [`scRNA-seq/`](scRNA-seq/) | Single-cell RNA-seq of sorted LSK cells (YC, YA, OC, OA); genes and transposable elements counted with scTE; Seurat | Mouse, mm39 | Fig 3, 4, 5A-B, 5D; S4-S7, S10A, S11B-C |
| [`scATACseq/`](scATAC-seq/) | Single-cell ATAC-seq of LSK cells (10x Genomics); ArchR | Mouse, mm10 | Fig 5E-M; S8, S9, S11A |
| [`dsRIPseq/`](Murine-dsRIP-seq-analysis/) | dsRNA immunoprecipitation (J2-RIP) sequencing of bone marrow; genes and TEs | Mouse, mm10 | Fig 5C; S6C-E |
| [`bulkRNAseq_human/`](Human_CD34+_bulkRNAseq/) | Bulk RNA-seq of human bone-marrow CD34+ cells treated with 0 or 50 mM alcohol; TEtranscripts, DESeq2 | Human, GRCh38 | Fig 7C |
Groups used throughout: YC = young control, YA = young alcohol, OC = old control, OA = old alcohol.

## How the folders are organised

* `scRNA-seq/` contains `original_notebooks/` (the R Markdown notebooks as they were run), `pipeline/` (the same analysis in
  numbered steps with shared settings in `R/config.R`), `figures/` (R Markdown files that plot the manuscript panels) and
  `ScriptToProcessSCTE/` (the shell scripts that generate the scTE count matrices).
* `scATACseq/original_notebooks/` contains the ArchR notebooks, from fragment files to clustering, peak calling and the
  transposable-element analyses.
* `dsRIPseq/` contains the preprocessing, counting and differential-enrichment scripts and the scripts for the figure panels.
* `bulkRNAseq_human/` contains the SLURM scripts for preprocessing and TEtranscripts (`scripts/`) and the R Markdown
  notebooks for the TE and gene analyses (`R/`).

Hard-coded paths in the original notebooks and scripts refer to the HPC environment where the analyses were run and have to be adapted.

## Data

Raw scRNA-seq sequencing data: Johns Hopkins Research Data Repository, <https://doi.org/10.7281/T1UUZVON>.
Accession numbers of the other data sets are given in the *Resource availability* section and the key resources table of the manuscript.

Large objects (Seurat objects, ArchR arrow files, BAM files) are not stored in this repository.

## Software

R with Seurat v5, ArchR, DESeq2, edgeR and ggplot2; STAR v2.7.10a,
Cutadapt, fastp, samtools, featureCounts (Subread), UMI-tools, fgbio, TEtranscripts and scTE for the command-line steps.
Versions are recorded in the individual folders and notebooks.

## License

See [`LICENSE`](LICENSE).

## Citation

If you use this code, please cite the manuscript above.
