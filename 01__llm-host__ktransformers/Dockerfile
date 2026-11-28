FROM nvidia/cuda:12.8.1-devel-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV HF_XET_HIGH_PERFORMANCE=1

## Target Ada Lovelace GPUs (sm_89) and Intel i9-14900K (AVX2, no AVX512)
ENV TORCH_CUDA_ARCH_LIST="8.9"
ENV CPUINFER_CPU_INSTRUCT="AVX2"
ENV USE_NUMA=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-dev \
    python3-venv \
    git \
    cmake \
    ninja-build \
    build-essential \
    libnuma-dev \
    libhwloc-dev \
    pkg-config \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

## Create an isolated venv so Ubuntu 24.04 PEP 668 externally-managed-environment does not block pip
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN pip install --no-cache-dir --upgrade pip setuptools wheel packaging ninja cpufeature numpy huggingface-hub

## Install PyTorch (CUDA 12.8) + KTransformers & SGLang-KT
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cu128 && \
    pip install --no-cache-dir "ktransformers>=0.7.0" "sglang-kt>=0.7.0" && \
    pip install --no-cache-dir "transformers==4.57.1"

WORKDIR /workspace
EXPOSE 8000
