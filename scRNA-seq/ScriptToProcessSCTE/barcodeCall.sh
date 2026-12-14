#!/bin/bash -l
#SBATCH --job-name="barcode_extract"
#SBATCH --output="barcode_extract.log"
#SBATCH --partition=shared
#SBATCH --time 00-02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL
ml purge
ml samtools

samtools view possorted_genome_bam.bam | cut -f 12- | tr "\t" "\n" | grep "CB:Z:" | uniq > cell_barcodes.txt
