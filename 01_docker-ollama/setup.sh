#!/bin/sh -e

## note
#docker stop ollama
#docker rm ollama

docker run -d \
  --name ollama \
  --network ollama-net \
  --gpus all \
  --shm-size=32g \
  -e OLLAMA_NUM_PARALLEL=1 \
  -e OLLAMA_FLASH_ATTENTION=1 \
  -e OLLAMA_KV_CACHE_TYPE="q8_0" \
  -p 11434:11434 \
  -v ollama-data:/root/.ollama \
  ollama-local
