#!/bin/sh -e

# Usage: ./setup.sh [strata|vllm|ktransformers|ollama]
# Default (no argument): "strata"
BACKEND="${1:-strata}"

CONTAINER_NAME="lightrag"
IMAGE_NAME="lightrag-local"
BASE_DIR="/data/disk_20T/ai_models/lightrag"
STORAGE_DIR="${BASE_DIR}/rag_storage"
INPUTS_DIR="${BASE_DIR}/inputs"

mkdir -p "${STORAGE_DIR}" "${INPUTS_DIR}"

case "${BACKEND}" in
  strata)
    LLM_BINDING="openai"
    LLM_MODEL="Qwen3.8-Flash-Next"
    LLM_HOST="http:||strata:8080|v1"
    LLM_KEY="not-needed-local-strata-key"
    ;;
  vllm)
    LLM_BINDING="openai"
    LLM_MODEL="Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8"
    LLM_HOST="http:||vllm:8000|v1"
    LLM_KEY="not-needed"
    ;;
  ktransformers)
    LLM_BINDING="openai"
    LLM_MODEL="Qwen3-Coder-Next-FP8"
    LLM_HOST="http:||ktransformers:8000|v1"
    LLM_KEY="not-needed"
    ;;
  ollama)
    LLM_BINDING="ollama"
    LLM_MODEL="qwen3-coder:30b"
    LLM_HOST="http:||ollama:11434"
    LLM_KEY="not-needed"
    ;;
  *)
    echo "Unknown backend: ${BACKEND}. Use: strata | vllm | ktransformers | ollama"
    exit 1
    ;;
esac

## Stop and remove previous container cleanly so restarts never fail on name conflict
docker stop "${CONTAINER_NAME}" 2>/dev/null || true
docker rm "${CONTAINER_NAME}" 2>/dev/null || true

## Assure network is around
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name "${CONTAINER_NAME}" \
  --network ollama-net \
  -p 9621:9621 \
  -v "${STORAGE_DIR}:/app/data/rag_storage" \
  -v "${INPUTS_DIR}:/app/data/inputs" \
  -e WORKING_DIR="/app/data/rag_storage" \
  -e INPUT_DIR="/app/data/inputs" \
  -e LLM_BINDING="${LLM_BINDING}" \
  -e LLM_MODEL="${LLM_MODEL}" \
  -e LLM_BINDING_HOST="${LLM_HOST}" \
  -e LLM_BINDING_API_KEY="${LLM_KEY}" \
  -e EMBEDDING_BINDING="hf" \
  -e EMBEDDING_MODEL="BAAI/bge-small-en-v1.5" \
  -e EMBEDDING_DIM="384" \
  -e MAX_ASYNC="1" \
  --restart unless-stopped \
  "${IMAGE_NAME}"

echo "LightRAG running on http:||192.168.123.7:9621 (backend: ${BACKEND})"
