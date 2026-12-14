#!/bin/bash -l
#SBATCH --job-name="BamSorting"
#SBATCH --output="BamSortbyName"
#SBATCH --partition=defq
#SBATCH --time 00-02:30:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=30
#SBATCH --export=ALL
ml restore
module load samtools

samtools sort -n HSC_1_0mM.Aligned.out.bam -o sortedBAM/HSC_1_0mM.Aligned.sorted.bam
samtools sort -n HSC_2_0mMAligned.out.bam -o sortedBAM/HSC_2_0mM.Aligned.sorted.bam
samtools sort -n HSC_3_0mM.Aligned.out.bam -o sortedBAM/HSC_3_0mM.Aligned.sorted.bam
samtools sort -n HSC_4_50mM.Aligned.out.bam -o sortedBAM/HSC_4_50mM.Aligned.sorted.bam
samtools sort -n HSC_5_50mM.Aligned.out.bam -o sortedBAM/HSC_5_50mM.Aligned.sorted.bam
samtools sort -n HSC_6_50mM.Aligned.out.bam -o sortedBAM/HSC_6_50mM.Aligned.sorted.bam
