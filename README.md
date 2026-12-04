# arda-bioscience-pod

Reproducible **Fedora Linux** container environment (`Podman` / `Docker`) for **Bioinformatics, Genomics, Transcriptomics, and Data Science** — built with **Micromamba (conda-forge + bioconda)** and designed to pair seamlessly with **Imladris** and **Belfalas** (the Middle-Earth Suite).

## What's Included

- **Data Retrieval & QC**: `sra-tools` (`fasterq-dump`, `prefetch`, `fastq-dump`), `entrez-direct`, `fastqc`, `fastp`, `multiqc`, `cutadapt`, `trimmomatic`, `seqkit`
- **Alignment, Assembly & Quantification**: `bwa`, `bwa-mem2`, `bowtie2`, `hisat2`, `STAR`, `minimap2`, `salmon`, `kallisto`, `spades`
- **BAM / VCF / BED & Counting**: `samtools`, `bcftools`, `htslib` (`tabix`, `bgzip`), `bedtools`, `subread` (`featureCounts`), `macs3`, `picard`
- **Sequence Search & Phylogenetics**: `blast` (`blastn`, `blastp`), `mafft`, `muscle`, `iqtree`
- **Workflow & Publishing**: `nextflow`, `snakemake`, `quarto`, `pigz`, `parallel`
- **Python Stack**: `biopython`, `pysam`, `anndata`, `scanpy`, `polars`, `pandas`, `numpy`, `scipy`, `scikit-learn`, `statsmodels`, `matplotlib`, `seaborn`, `jupyterlab`
- **R & Bioconductor**: `R`, `tidyverse`, `data.table`, `survival`, `pheatmap`, `rmarkdown`, `DESeq2`, `edgeR`, `limma`, `clusterProfiler`

## Quick Start (Podman or Docker)

### 1. Build the Image
```bash
podman build -t localhost/arda-bioscience-pod:latest -f Containerfile .
# Or with Docker:
docker build -t localhost/arda-bioscience-pod:latest -f Containerfile .
```

### 2. Verify All Tools
```bash
./arda-pod verify
```

### 3. Run Bioinformatics Commands in Any Project Directory
Mount your current project folder into `/workspace` (preserving your host UID via `--userns=keep-id` in Podman):
```bash
# Download & convert SRA reads cleanly
./arda-pod run prefetch SRR12345678
./arda-pod run fasterq-dump --threads 8 --split-files SRR12345678

# Run FastQC & fastp
./arda-pod run fastqc *.fastq.gz
./arda-pod run fastp -i R1.fastq.gz -I R2.fastq.gz -o R1.clean.fq.gz -O R2.clean.fq.gz

# Interactive shell
./arda-pod shell

# JupyterLab on http://127.0.0.1:8888
./arda-pod jupyter
```

## Reproducibility

At build time, `Containerfile` generates:
- `/etc/arda-bioscience/environment.lock.yml` — full pinned conda environment export
- `/etc/arda-bioscience/packages.txt` — exact package/build/channel list

Export the exact lockfile into any project repository so collaborators can reproduce the identical environment:
```bash
./arda-pod lock environment.lock.yml
```

## License

Apache-2.0 — Antonio De Gaetano ([Antux912012](https://github.com/Antux912012))
