# Build as linux/amd64 (targets x86_64, matching the upstream biocontainers
# image). On Apple Silicon hosts, build with:
#   docker buildx build --platform linux/amd64 --push -t quay.io/bioinfortools/gs-tama:1.0.4 .
#
# ========== Stage 1: Builder ==========
# python 3.12 slim base (via Docker Hub mirror); installs only the pip packages
# (pysam and biopython ship prebuilt manylinux wheels, no compilation needed).
FROM --platform=linux/amd64 docker.1ms.run/library/python:3.12-slim-bookworm AS builder

# Install Python packages into an isolated prefix so they can be copied cleanly
RUN pip install --no-cache-dir --prefix=/install biopython pysam

# ========== Stage 2: Final runtime ==========
FROM --platform=linux/amd64 docker.1ms.run/library/python:3.12-slim-bookworm

# Runtime system libraries + bioinformatics tools (Debian apt packages)
# procps provides `ps`/`pgrep` for monitoring helpers (e.g. Nextflow tasks).
RUN apt-get update && apt-get install -y --no-install-recommends \
        procps \
        libhts3 \
        libcurl4 \
        libssl3 \
        zlib1g \
        libbz2-1.0 \
        liblzma5 \
        samtools \
        bedtools \
        ncbi-blast+ \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Copy the Python packages installed in the builder stage
COPY --from=builder /install /usr/local

# Copy gs-tama source
WORKDIR /opt/gs-tama
COPY . .

# Make every tama_go utility script executable with a python shebang and place
# them on PATH (nf-core modules invoke them by name, e.g.
# tama_flnc_polya_cleanup.py). Some scripts ship without the executable bit.
RUN for f in $(find /opt/gs-tama/tama_go -name "*.py"); do \
        tmp=$(mktemp); \
        { printf '#!/usr/bin/env python\n\n'; cat "$f"; } > "$tmp"; \
        mv "$tmp" "$f"; \
        chmod +x "$f"; \
        ln -sf "$f" /usr/local/bin/; \
    done

# Fix file permissions so all scripts can run as an arbitrary (non-root) user.
# `chmod -R a+rX` grants read to all users while keeping the execute bit on
# directories and already-executable files: scripts shipped as 711 become 755,
# so Python/Nextflow can read them when running with -u $(id -u):$(id -g).
RUN chmod -R a+rX /opt/gs-tama

ENV PATH="/opt/gs-tama:/usr/local/bin:${PATH}" \
    LC_ALL=C

# Verify key dependencies are present
RUN python3 -c "from Bio import SeqIO; import pysam; print('biopython + pysam OK')" \
    && samtools --version | head -1 \
    && bedtools --version \
    && blastn -version | head -1

LABEL org.opencontainers.image.source="https://github.com/SiYangming/gs-tama" \
      org.opencontainers.image.version="1.0.4" \
      org.opencontainers.image.title="gs-tama" \
      org.opencontainers.image.description="Gene-Switch Transcriptome Annotation by Modular Algorithms (minimal apt multi-stage)"

CMD ["python3", "tama_collapse.py", "-h"]
