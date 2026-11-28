#!/bin/sh -e
OLLAMA_DATA_DIR="/data/disk_20T/ai_models/ollama"
mkdir -p "${OLLAMA_DATA_DIR}"

docker stop --time 120 ollama 2>/dev/null || true
docker rm ollama 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name ollama \
  --network ollama-net \
  --gpus all \
  --shm-size=32g \
  -e OLLAMA_NUM_PARALLEL=1 \
  -e OLLAMA_FLASH_ATTENTION=1 \
  -e OLLAMA_KV_CACHE_TYPE="q8_0" \
  -p 11434:11434 \
  -v "${OLLAMA_DATA_DIR}:/root/.ollama" \
  ollama-local
