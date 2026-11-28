#!/bin/sh -e

# Usage: ./setup.sh [MODEL_ID_OR_NAME] [CPU_THREADS] [MAX_CTX]
# Examples:
#   ./setup.sh Qwen/Qwen3-Coder-Next-FP8 24 32768
#   ./setup.sh Qwen/Qwen3.8-Flash-Next 24 32768
#   ./setup.sh Qwen/Qwen3.5-122B-A10B-FP8 24 32768
MODEL="${1:-Qwen/Qwen3-Coder-Next-FP8}"
GPU_EXPERTS="${2:-80}"
MAX_CTX="${3:-32768}"
MODEL_SHORT="${MODEL##*/}"

HF_CACHE_DIR="/data/disk_20T/ai_models/huggingface"
mkdir -p "${HF_CACHE_DIR}/kt_models" "${HF_CACHE_DIR}/kt_config"

HF_TOKEN="${HF_TOKEN:-}"

docker stop --time 60 ktransformers 2>/dev/null || true
docker rm ktransformers 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name ktransformers \
  --network ollama-net \
  --gpus all \
  --ipc=host \
  --ulimit memlock=-1:-1 \
  --cap-add SYS_NICE \
  -p 8002:8000 \
  -v "${HF_CACHE_DIR}:/root/.cache/huggingface" \
  -v "${HF_CACHE_DIR}/kt_config:/root/.ktransformers" \
  -e HF_TOKEN="${HF_TOKEN}" \
  -e NCCL_P2P_DISABLE=1 \
  ktransformers-local \
  sh -c "
    MODEL_DIR=\"/root/.cache/huggingface/kt_models/${MODEL_SHORT}\"
    hf download \"${MODEL}\" --local-dir \"\${MODEL_DIR}\" && \
    (kt model add \"\${MODEL_DIR}\" || true) && \
    printf 'n\n' | kt run \"${MODEL_SHORT}\" \
      --host 0.0.0.0 \
      --port 8000 \
      --served-model-name \"${MODEL_SHORT}\" \
      --tensor-parallel-size 2 \
      --kt-method FP8 \
      --kt-num-gpu-experts ${GPU_EXPERTS} \
      --kt-cpuinfer 16 \
      --mem-fraction-static 0.90 \
      --context-length ${MAX_CTX}
  "
