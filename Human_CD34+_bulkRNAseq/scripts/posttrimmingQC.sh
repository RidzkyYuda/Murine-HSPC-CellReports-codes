#!/bin/bash -l
#SBATCH --job-name="PostTrimQC"
#SBATCH --output="PostTrimQClogfile"
#SBATCH --partition=defq
#SBATCH --time 00-00:45:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=2
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=12
#SBATCH --export=ALL
ml restore
module load fastqc
fastqc /scratch4/mjung9/ryuda1/YejiBulkRNAseqPreprocessingforTEsandGenes/Trimmed_FastqFiles/*trimmed.fq.gz
