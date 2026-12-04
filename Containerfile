# syntax=docker/dockerfile:1
FROM registry.fedoraproject.org/fedora:latest

LABEL org.opencontainers.image.title="arda-bioscience-pod" \
      org.opencontainers.image.description="Reproducible Fedora-based Bioinformatics & Data Science container (SRA-Toolkit, FastQC, fastp, MultiQC, BWA, HISAT2, STAR, Salmon, Samtools, BCFtools, Bedtools, Nextflow, Snakemake, R/Bioconductor, Python/Scanpy, Quarto)" \
      org.opencontainers.image.authors="Antonio De Gaetano <Antux912012@users.noreply.github.com>" \
      org.opencontainers.image.source="https://github.com/Antux912012/arda-bioscience-pod" \
      org.opencontainers.image.licenses="Apache-2.0"

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    MAMBA_ROOT_PREFIX=/opt/conda \
    PATH=/opt/conda/envs/arda-bio/bin:/opt/conda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    JAVA_HOME=/opt/conda/envs/arda-bio/lib/jvm \
    MPLCONFIGDIR=/tmp/matplotlib \
    NUMBA_CACHE_DIR=/tmp/numba_cache \
    XDG_CACHE_HOME=/tmp/.cache \
    NXF_HOME=/tmp/.nextflow

# Base Fedora system utilities (minimal, clean, cached)
RUN dnf -y install \
      bash \
      bzip2 \
      ca-certificates \
      coreutils \
      curl \
      findutils \
      gawk \
      git \
      gzip \
      jq \
      less \
      procps-ng \
      tar \
      unzip \
      which \
      xz \
      zlib \
    && dnf clean all \
    && rm -rf /var/cache/dnf

# Install Micromamba for fast, deterministic Conda-Forge + Bioconda resolution
RUN mkdir -p /opt/conda/bin /etc/arda-bioscience \
    && curl -fsSL "https://micro.mamba.pm/api/micromamba/linux-64/latest" \
       | tar -xj -C /opt/conda/bin --strip-components=1 bin/micromamba \
    && chmod +x /opt/conda/bin/micromamba

COPY environment.yml /etc/arda-bioscience/environment.yml
COPY verify.sh /usr/local/bin/arda-verify

# Create reproducible bioinformatics environment and export exact lock manifest
RUN micromamba config set channel_priority strict \
    && micromamba create -y -n arda-bio -f /etc/arda-bioscience/environment.yml \
    && micromamba env export -n arda-bio > /etc/arda-bioscience/environment.lock.yml \
    && micromamba list -n arda-bio > /etc/arda-bioscience/packages.txt \
    && micromamba clean -a -y \
    && chmod +x /usr/local/bin/arda-verify

# Default non-root-friendly workspace
WORKDIR /workspace

CMD ["/bin/bash"]
