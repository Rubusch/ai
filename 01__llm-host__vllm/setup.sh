#!/bin/sh -e

# Usage: ./setup.sh [HF_MODEL_ID] [TOOL_PARSER] [MAX_CTX]
# Example: ./setup.sh Qwen/Qwen3.8-27B-AWQ hermes 32768

MODEL="${1:-Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8}"
TOOL_PARSER="${2:-qwen3_coder}"
MAX_CTX="${3:-24576}"

## Automatically derive a clean short name from the repo ID (e.g. "Qwen3-Coder-30B-A3B-Instruct-FP8")
SERVED_NAME="${MODEL##*/}"

HF_CACHE_DIR="/data/disk_20T/ai_models/huggingface"
mkdir -p "${HF_CACHE_DIR}"

HF_TOKEN="${HF_TOKEN:-}"

docker stop vllm 2>/dev/null || true
docker rm vllm 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name vllm \
  --network ollama-net \
  --gpus all \
  --ipc=host \
  -p 8000:8000 \
  -v "${HF_CACHE_DIR}:/root/.cache/huggingface" \
  -e HF_TOKEN="${HF_TOKEN}" \
  -e NCCL_P2P_DISABLE=1 \
  -e PYTORCH_CUDA_ALLOC_CONF="expandable_segments:True" \
  vllm-local \
  "${MODEL}" \
  --served-model-name "${SERVED_NAME}" \
  --tensor-parallel-size 2 \
  --disable-custom-all-reduce \
  --max-model-len "${MAX_CTX}" \
  --max-num-batched-tokens 2048 \
  --max-num-seqs 4 \
  --gpu-memory-utilization 0.90 \
  --kv-cache-dtype fp8 \
  --enable-auto-tool-choice \
  --tool-call-parser "${TOOL_PARSER}"
