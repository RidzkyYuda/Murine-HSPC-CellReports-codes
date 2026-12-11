#!/bin/bash -l
#SBATCH --job-name="scTE_analysis"
#SBATCH --output="scTE_analysis.log"
#SBATCH --partition=bigmem
#SBATCH -A mjung9_bigmem
#SBATCH --time 00-06:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=40
#SBATCH --mem-per-cpu=20GB
#SBATCH --export=ALL
ml purge
ml samtools
ml scTE
samtools view filtered.bam -h | awk '/^@/ || /UB:/' | samtools view -h -b > filtered_clean.UMI.bam
scTE -i filtered_clean.UMI.bam -o LSK_RY22 -x ~/scratch4-mjung9/ryuda1/RY27_LSK_scRNA-seq_scTE/mm39_idx/custome.exclusive.idx -p 40 --hdf5 True -CB CB -UMI UB


