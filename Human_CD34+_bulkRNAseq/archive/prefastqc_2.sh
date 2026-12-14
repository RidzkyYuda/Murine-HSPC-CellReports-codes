#!/bin/bash -l
#SBATCH --job-name="QC"
#SBATCH --output="QClogfile"
#SBATCH --partition=defq
#SBATCH --time 00-01:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=8
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=6
#SBATCH --export=ALL
ml restore
module load fastqc
fastqc /data/mjung9/ryuda1/bulkRNASeq_Yeji/*.fq.gz 
