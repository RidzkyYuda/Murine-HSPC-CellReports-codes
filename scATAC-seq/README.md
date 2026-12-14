# scATAC-seq analysis (murine LSK cells, ArchR)

Analysis code for the scATAC-seq part of the manuscript (Fig 5E-M, Fig S8, S9 and S11A). Two 10x Genomics scATAC-seq
libraries (RY41 and RY46) were processed from Cell Ranger ATAC `fragments.tsv.gz` files (mouse genome mm10) with
[ArchR](https://www.archrproject.com/).

## Contents of this folder

`original_notebooks/` - the R Markdown notebooks as they were run to generate the results (hard-coded paths of the
original HPC accounts are left untouched on purpose).

| Notebook | Content |
|---|---|
| `ATAC_preprocessing_2025-06-18.Rmd` | Arrow files from the fragment files, QC (TSS enrichment, number of fragments, doublet enrichment), filtering, iterative LSI, clustering and UMAP |
| `ATAC_preprocessing_2025-06-18_NEW.Rmd` | Arrow files (minTSS 4, minFrags 1000), doublet scores, ArchR project, QC plots and doublet filtering |
| `ATAC_seq_peak_calling_by_clusters.Rmd` | Gene scores, integration with the scRNA-seq object, cluster annotation, cell-type proportions, pseudobulk coverage, peak calling per cluster, marker peaks |
| `ATAC_seq_subset_analysis-2025-07-17.Rmd` | LT-HSC1 / LT-HSC2 analysis: differential peaks (OA vs OC), overlap of open chromatin regions with RepeatMasker transposable elements, genomic annotation, motif enrichment, browser tracks |
| `AdditionalAnalysisNov2026.Rmd` | Overlap of transposable-element open chromatin regions with published histone-mark signal (H3K27ac, H3K4me1, H3K4me3, H3K27me3) in aged HSCs: heatmaps, bivalent regions, Fisher tests |

## Inputs and external data

* Cell Ranger ATAC output of the two libraries: `fragments.tsv.gz` (`RY41_ATAC/outs`, `RY46_ATAC/outs`).
* RepeatMasker annotation of mm10 (UCSC Table Browser, `rmsk.txt.gz`).
* Published histone-mark tracks used in `AdditionalAnalysisNov2026.Rmd`: GSM5723336 (H3K27ac), GSM5723335 (H3K4me1),
  GSM4954700 and GSM4954702 (H3K27me3), GSM4954710 and GSM4954711 (H3K4me3).
* The scRNA-seq object used for the integration step is described in `../scRNA-seq/`.

## Software

R with ArchR, ChIPseeker, EnrichedHeatmap, ggseqlogo, GenomicRanges, BSgenome.Mmusculus.UCSC.mm10,
TxDb.Mmusculus.UCSC.mm10.knownGene and org.Mm.eg.db.
