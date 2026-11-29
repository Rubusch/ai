#!/bin/sh -e

## Usage: ./setup.sh [MODEL_QUANT] [FAMILY] [CONTEXT]
## Examples:
##   ./setup.sh                          -> Qwen3.8-Flash-Next IQ3_S (recommended for 128GB RAM + 40GB VRAM)
##   ./setup.sh UD-IQ4_XS unsloth        -> Unsloth 4-bit dynamic quant (~95GB RAM+VRAM)
##   ./setup.sh SQ-96 hy4-flash          -> Tencent Hy4-Flash 96GB pack
MODEL="${1:-IQ3_S}"
FAMILY="${2:-qwen}"
CONTEXT="${3:-65536}"

STRATA_DATA_DIR="/data/disk_20T/ai_models/strata"
mkdir -p "${STRATA_DATA_DIR}"

## Must be >= 16 chars; match this in 02_docker-webui/setup.sh
STRATA_API_KEY="${STRATA_API_KEY:-not-needed-local-strata-key}"

docker stop --time 120 strata 2>/dev/null || true
docker rm strata 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name strata \
  --network ollama-net \
  --gpus all \
  --ulimit memlock=-1:-1 \
  --shm-size 2g \
  --stop-timeout 120 \
  -p 8001:8080 \
  -v "${STRATA_DATA_DIR}:/data" \
  -e FAMILY="${FAMILY}" \
  -e MODEL="${MODEL}" \
  -e CONTEXT="${CONTEXT}" \
  -e KV="int8" \
  -e VISION="off" \
  -e DRAFTING="auto" \
  -e DRAFT_VOCAB="en" \
  -e GPUS="0,1" \
  -e API_KEY="${STRATA_API_KEY}" \
  strata-local
