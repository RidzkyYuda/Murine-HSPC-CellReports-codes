#!/bin/bash -l
#SBATCH --job-name="QC"
#SBATCH --output="QClogfile"
#SBATCH --partition=defq
#SBATCH --time 00-00:30:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=8
#SBATCH --account=mjung9_defq
#SBATCH --cpus-per-task=8
#SBATCH --export=ALL
ml gcc openmpi
module load fastqc
fastqc /data/mjung9/ryuda1/bulkRNASeq_Yeji/*.fq.gz 
