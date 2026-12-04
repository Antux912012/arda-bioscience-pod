#!/usr/bin/env bash
set -euo pipefail

echo "=== arda-bioscience-pod Tool Verification ==="
failed=0

check_cmd() {
  local name="$1"
  local flag="${2:---version}"
  if command -v "$name" >/dev/null 2>&1; then
    local ver
    ver="$($name $flag 2>&1 | head -n 1 || true)"
    printf "  [OK] %-18s %s\n" "$name" "$ver"
  else
    printf "  [FAIL] %-16s MISSING\n" "$name" >&2
    failed=1
  fi
}

check_cmd fasterq-dump "--version"
check_cmd prefetch "--version"
check_cmd fastqc "--version"
check_cmd fastp "--version"
check_cmd multiqc "--version"
check_cmd cutadapt "--version"
check_cmd seqkit "version"
check_cmd bwa ""
check_cmd bwa-mem2 "version"
check_cmd bowtie2 "--version"
check_cmd hisat2 "--version"
check_cmd STAR "--version"
check_cmd minimap2 "--version"
check_cmd salmon "--version"
check_cmd kallisto "version"
check_cmd spades.py "--version"
check_cmd samtools "--version"
check_cmd bcftools "--version"
check_cmd bedtools "--version"
check_cmd featureCounts "-v"
check_cmd macs3 "--version"
check_cmd blastn "-version"
check_cmd mafft "--version"
check_cmd iqtree "--version"
check_cmd nextflow "-version"
check_cmd snakemake "--version"
check_cmd quarto "--version"
check_cmd R "--version"
check_cmd python3 "--version"

echo ""
echo "=== Python Bioinformatics Packages ==="
python3 -c "
for pkg in ['Bio', 'pysam', 'anndata', 'scanpy', 'polars', 'pandas', 'scipy', 'sklearn']:
    m = __import__(pkg)
    print(f'  [OK] {pkg:16s} {getattr(m, \"__version__\", \"installed\")}')
"

echo ""
echo "=== R / Bioconductor Packages ==="
Rscript -e "
pkgs <- c('DESeq2', 'edgeR', 'limma', 'clusterProfiler', 'tidyverse', 'survival')
for (p in pkgs) {
  if (!requireNamespace(p, quietly=TRUE)) stop(paste('Missing R package:', p))
  cat(sprintf('  [OK] %-16s %s\n', p, as.character(packageVersion(p))))
}
"

if [ "$failed" -ne 0 ]; then
  echo "Verification FAILED" >&2
  exit 1
fi

echo ""
echo "All arda-bioscience-pod checks PASSED."
