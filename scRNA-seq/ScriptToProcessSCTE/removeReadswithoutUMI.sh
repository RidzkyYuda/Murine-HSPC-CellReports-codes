#!/bin/bash -l
#SBATCH --job-name="removeReadswithoutUMI"
#SBATCH --output="remove.log"
#SBATCH --partition=shared
#SBATCH --time 00-02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL
ml purge
ml samtools

samtools view possorted_genome_bam.clean.bam -h | awk '/^@/ || /UB:/' | samtools view -h -b > possorted_genome_bam.clean.UMI.bam

