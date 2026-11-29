#!/bin/sh -e

# Usage: ./setup.sh [auto|ollama|vllm|strata|ktransformers]
# Default (no argument): "auto" (detects whichever backend is currently running)
MODE="${1:-auto}"

CONTAINER_NAME="llm-webui"
IMAGE_NAME="llm-webui"
DATA_DIR="/data/disk_20T/ai_models/webui"
mkdir -p "${DATA_DIR}"

case "${MODE}" in
  auto)
    ENABLE_OLLAMA="true"
    ENABLE_OPENAI="true"
    OPENAI_URLS="http://vllm:8000/v1;http://strata:8080/v1;http://ktransformers:8000/v1"
    OPENAI_KEYS="not-needed;not-needed-local-strata-key;not-needed"
    ;;
  ollama)
    ENABLE_OLLAMA="true"
    ENABLE_OPENAI="false"
    OPENAI_URLS=""
    OPENAI_KEYS=""
    ;;
  vllm)
    ENABLE_OLLAMA="false"
    ENABLE_OPENAI="true"
    OPENAI_URLS="http://vllm:8000/v1"
    OPENAI_KEYS="not-needed"
    ;;
  strata)
    ENABLE_OLLAMA="false"
    ENABLE_OPENAI="true"
    OPENAI_URLS="http://strata:8080/v1"
    OPENAI_KEYS="not-needed-local-strata-key"
    ;;
  ktransformers)
    ENABLE_OLLAMA="false"
    ENABLE_OPENAI="true"
    OPENAI_URLS="http://ktransformers:8000/v1"
    OPENAI_KEYS="not-needed"
    ;;
  *)
    echo "Unknown mode: ${MODE}. Use: auto | ollama | vllm | strata | ktransformers"
    exit 1
    ;;
esac

## stop and remove previous container cleanly so restarts never fail on name conflict
docker stop "${CONTAINER_NAME}" 2>/dev/null || true
docker rm "${CONTAINER_NAME}" 2>/dev/null || true

## assure network is around
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name "${CONTAINER_NAME}" \
  --network ollama-net \
  -p 3000:8080 \
  -v "${DATA_DIR}:/app/backend/data" \
  -e WEBUI_AUTH=True \
  -e ENABLE_PERSISTENT_CONFIG=true \
  -e ENABLE_OLLAMA_API="${ENABLE_OLLAMA}" \
  -e OLLAMA_BASE_URL="http://ollama:11434" \
  -e ENABLE_OPENAI_API="${ENABLE_OPENAI}" \
  -e OPENAI_API_BASE_URLS="${OPENAI_URLS}" \
  -e OPENAI_API_KEYS="${OPENAI_KEYS}" \
  --restart unless-stopped \
  "${IMAGE_NAME}"
