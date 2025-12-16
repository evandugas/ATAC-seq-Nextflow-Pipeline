# ATAC-seq Pipeline (BF528 Final Project)

Author: Evan Dugas  
Course: BF528 – Bioinformatics  
Workflow: Nextflow DSL2

---

## Overview

This repository contains a Nextflow DSL2 pipeline for processing **ATAC-seq data** from raw sequencing reads through **quality control, alignment, peak calling, and differential accessibility analysis**.

The workflow was developed and run on the **Boston University Shared Computing Cluster (SCC)** and is fully reproducible.

---

## Workflow Description

The pipeline proceeds through the following steps **in order**:

### 1. Input Metadata
- A sample sheet provides sample names, conditions, replicates, and SRA accessions.
- The sample sheet is parsed into metadata used throughout the workflow.

---

### 2. Reference Genome Preparation
- A Bowtie2 index is built from the provided reference genome FASTA.
- This index is reused for all alignment steps.

---

### 3. Download Raw Reads
- Raw FASTQ files are downloaded from the SRA using accession IDs.
- This ensures reproducible access to raw sequencing data.

---

### 4. Raw Read Quality Control
- FastQC is run on all raw FASTQ files.
- Results are later summarized with MultiQC.

---

### 5. Adapter Trimming
- Reads are trimmed using Trimmomatic to remove adapters and low-quality bases.
- Trimmed FASTQ files are passed forward.

---

### 6. Post-trimming Quality Control
- FastQC is run again on trimmed reads to confirm quality improvement.

---

### 7. Alignment to the Genome
- Trimmed reads are aligned to the reference genome using Bowtie2.
- Output BAM files contain mapped reads.

---

### 8. Filtering and Cleanup
- Mitochondrial reads are removed.
- PCR duplicates are removed.
- Final BAM files are indexed for downstream analysis.

---

### 9. Alignment Quality Control
- SAMtools flagstat reports are generated.
- Fragment size distributions are computed.
- FRiP (Fraction of Reads in Peaks) scores are calculated.

---

### 10. Signal Track Generation and PCA
- Normalized bigWig files are generated from BAM files.
- deepTools is used to compute PCA to assess sample similarity.

---

### 11. Peak Calling
- MACS2 is used to identify regions of open chromatin.
- Peaks are called independently for each sample.

---

### 12. Differential Accessibility Analysis
- DiffBind is run once using all peak sets and sample metadata.
- Differentially Accessible Regions (DARs) are identified between conditions.

---

### 13. Peak Annotation and Motif Analysis
- HOMER is used to annotate DARs to genomic features.
- Motif enrichment analysis is performed on DARs.

---

### 14. TSS Enrichment Analysis
- Signal is aggregated around transcription start sites.
- TSS enrichment plots are generated as an additional QC metric.

---

### 15. Report Generation
- MultiQC aggregates all QC results into a single report.
- Final results are written to the `results/` directory.

---

## Inputs

- `samplesheet.csv` – sample metadata and SRA accessions  
- Reference genome FASTA file  
- TSS BED file for enrichment analysis  
- Adapter FASTA for trimming (`refs/TruSeq3-SE.fa`)
- HOMER genome (`mm10`)
- Effective genome size (mm10 default)


---

## Output Directory

Key results are written to the `results/` directory, including:

- FastQC and MultiQC reports  
- Aligned and filtered BAM files  
- bigWig signal tracks  
- PCA plots  
- Peak files (MACS2)  
- DiffBind results  
- HOMER annotations and motif outputs  

---

## Notes

- This pipeline is designed for **single-end ATAC-seq** data.
- DiffBind is executed once after peak calling completes.
- All steps are modular and reproducible using Nextflow.
- This pipeline employs Conda envs.

---

## Acknowledgments

Developed for the BF528 Bioinformatics course at Boston University.
