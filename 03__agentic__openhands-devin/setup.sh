#!/bin/sh -e
## uses: MCP / searXNG container must be up and running!
## models:
## openai/Qwen3.8-Flash-Next
## openai/Qwen3-Coder-30B-A3B-Instruct-FP8
OPENHANDS_STATE_DIR="/data/disk_20T/ai_models/openhands"
WORKSPACE_DIR="/data/disk_20T/ai_models/openhands_workspace"
mkdir -p "${OPENHANDS_STATE_DIR}" "${WORKSPACE_DIR}"

docker rm -f $(docker ps -aq --filter "name=oh-agent-server") 2>/dev/null || true
docker stop openhands 2>/dev/null || true
docker rm openhands 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name openhands \
  --network ollama-net \
  -p 3001:3000 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "${OPENHANDS_STATE_DIR}:/.openhands" \
  -v "${WORKSPACE_DIR}:/opt/workspace_base" \
  -e SANDBOX_USER_ID="$(id -u)" \
  -e SANDBOX_VOLUMES="${WORKSPACE_DIR}:/workspace:rw" \
  -e OH_SANDBOX_CONTAINER_URL_PATTERN="http://192.168.123.7:{port}" \
  -e OH_SANDBOX_HOST_PORT="3001" \
  -e OH_WEB_URL="http://192.168.123.7:3001" \
  -e OH_PERMITTED_CORS_ORIGINS='["http://192.168.123.7:3001"]' \
  --add-host host.docker.internal:host-gateway \
  --restart unless-stopped \
  openhands-local
