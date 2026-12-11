# scTE preprocessing (BAM -> gene + TE count matrix)

Shell scripts used to turn Cell Ranger BAM files into scTE count matrices (`.h5ad`) for the murine LSK scRNA-seq libraries
(RY22, RY23, RY26, RY33, RY36). Scripts are SLURM job scripts written for an HPC cluster; account names, partitions and paths
are specific to that cluster and must be adapted. The full procedure (Cell Ranger v8.0 alignment to mm39, scTE index build,
barcode and UMI filtering, scTE quantification) is described in the STAR Methods.

## Order of steps

| Step | Script | What it does |
|---|---|---|
| 0 | (Cell Ranger; not a script in this folder) | alignment and counting with Cell Ranger v8.0 against mm39 (see Methods) |
| 1 | `barcodeCall.sh` | lists cell barcodes (`CB:Z:` tags) found in `possorted_genome_bam.bam` -> `cell_barcodes.txt` |
| 2 | `tag.sh` | keeps alignments whose barcode is in `cell_barcodes.txt` -> `filtered.bam` |
| 3 | `scTE.LSK-RY22.sh` | removes reads without a UMI tag (`UB:`) and runs `scTE` with the custom TE index (`-CB CB -UMI UB`) -> `LSK_RY22.h5ad` |

`removeReadswithoutBarcode.sh` and `removeReadswithoutUMI.sh` are helper scripts that remove reads lacking a barcode or UMI tag.

## Limitations of this record

* Only the script for library **RY22** is available; it is provided as the worked example of the procedure.
* The Cell Ranger command and the command that built the scTE index are not included in this record.

## Data

Raw sequencing data: Johns Hopkins Research Data Repository, https://doi.org/10.7281/T1UUZVON

The processed Seurat object (`combined3Cluster.Seurat.rds`, input to `pipeline/04` and `pipeline/05`) will be deposited in the same repository; its DOI will be added here.
