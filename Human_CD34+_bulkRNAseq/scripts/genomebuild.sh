#!/bin/bash -l
#SBATCH --job-name="BuildingStarGenomeIndex"
#SBATCH --output="StarGenomeIndex"
#SBATCH --partition=defq
#SBATCH --time 00-02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=3
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=15
#SBATCH --export=ALL
ml restore
module load samtools
module load STAR/2.7.10a
STAR --runMode genomeGenerate --genomeDir /scratch4/mjung9/ryuda1/YejiBulkRNAseqPreprocessingforTEsandGenes/genome/STAR_index --genomeFastaFiles /scratch4/mjung9/ryuda1/YejiBulkRNAseqPreprocessingforTEsandGenes/genome/humanreferencegenome/GRCh38.p14.genome.fa --runThreadN 20 --outFileNamePrefix /scratch4/mjung9/ryuda1/YejiBulkRNAseqPreprocessingforTEsandGenes/genome/STAR_index --genomeSAindexNbases 12
