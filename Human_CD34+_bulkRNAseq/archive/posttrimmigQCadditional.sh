#!/bin/bash -l
#SBATCH --job-name="PostTrimQC"
#SBATCH --output="PostTrimQClogfile"
#SBATCH --partition=defq
#SBATCH --time 00-00:45:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=2
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=15
#SBATCH --export=ALL
ml restore
module load fastqc
fastqc HSC_6_50mM_1.trimmed.fq.gz HSC_6_50mM_2.trimmed.fq.gz
