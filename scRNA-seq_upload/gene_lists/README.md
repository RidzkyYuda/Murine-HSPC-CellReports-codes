# External files expected in this folder (`gene_lists/`, or `$SCRNA_GENES`)

These files were read by the original notebooks from personal working folders. Put copies here (check licences before
making the repo public; MSigDB files should be downloaded by the user instead of committed).

| File | Used by | Content |
|---|---|---|
| `interferon_stimulated_genes.csv` | 04 | ISG list, Bouman et al., Life Sci Alliance 2024 (`;`-separated, column `Gene`) |
| `biological_process_marker_genes.csv` | 04 | columns `myeloid_TFs`, `neutrophil_differentiation` (first 24 rows used), `monocyte_differentiation` (first 26 used); Bouman et al. |
| `IRG_list1.txt` | 04 | Interferome IRGs (AvgLFC >= 0.58, padj <= 0.05), column `Gene.Name` |
| `Reactome_Regulation_Endogenous_Retroelement.txt` | 04 | one symbol per line; entries 79:105 = KRAB-ZFPs |
| `PRR_and_downstream_signaling.xlsx` | 04 | inflammation / PRR signalling genes (Sheet1) |
| `AgingSignature2.xlsx` | 04 | aging HSC signature, Svendsen et al. Blood 2021 (column `Gene`) |
| `Erythroid_survival_genes.csv`, `Erythroid_differentiation_genes_1.csv`, `Erythroid_differentiation_genes_2.csv` | 04 (optional, orthogene) | human CRISPR-screen genes mapped to mouse |
| `Imbeault_KZFP_mouse.xlsx` | 03b | KZFP table of Imbeault et al. 2017 (*Nature* 543:550-554, https://doi.org/10.1038/nature21683) filtered to *Mus musculus*; columns `Label`, `Type`, `domain configuration` are used |
| `KZFP_Imbeault2017_mouse_expressed.txt` | written by 03b, read by 04 (optional block) | one mouse gene symbol per line: KZFPs taken from the Supplementary Tables of Imbeault M, Helleboid PY, Trono D. *Nature* 543:550-554 (2017), https://doi.org/10.1038/nature21683, the 339 expressed mouse KZFP genes used for the KZFP module score (Fig S7A). |
| `Johnson_GATA2.xlsx` | FigAdditional | Johnson et al. JEM 2020 supplementary table (columns "Gene symbol", "RNA log2 fold change (mut/WT)") |

Other run-time needs: scTE `.h5ad` files (`$SCRNA_H5AD`), internet for tinyatlas / AnnotationHub / orthogene.
