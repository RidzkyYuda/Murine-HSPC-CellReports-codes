#!/bin/bash -l
#SBATCH --job-name="CBfiltering"
#SBATCH --output="CBfiltering.log"
#SBATCH --partition=shared
#SBATCH --time 00-03:30:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL
ml purge
ml samtools

export BAM_FILE='possorted_genome_bam.bam'

# Save the header lines
samtools view -H $BAM_FILE > SAM_header

# Filter alignments using cell_barcodes.txt. Use LC_ALL=C to set C locale instead of UTF-8
samtools view $BAM_FILE | LC_ALL=C grep -F -f cell_barcodes.txt > filtered_SAM_body

# Combine header and body
cat SAM_header filtered_SAM_body | samtools view -b > filtered.bam

# Convert filtered.sam to BAM format
#samtools view -b filtered.sam > filtered.bam

