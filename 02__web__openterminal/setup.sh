#!/bin/sh -e
OPENTERMINAL_DIR="/data/disk_20T/ai_models/openterminal"
WORKSPACE_DIR="${OPENTERMINAL_DIR}/workspace"
KEY_FILE="${OPENTERMINAL_DIR}/.api_key"

mkdir -p "${WORKSPACE_DIR}"

if [ ! -f "${KEY_FILE}" ]; then
  openssl rand -hex 24 > "${KEY_FILE}"
  chmod 600 "${KEY_FILE}"
fi
API_KEY="$(cat "${KEY_FILE}")"

docker stop openterminal 2>/dev/null || true
docker rm openterminal 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name openterminal \
  --network ollama-net \
  -p 8083:8000 \
  -v "${WORKSPACE_DIR}:/home/user" \
  -e OPEN_TERMINAL_API_KEY="${API_KEY}" \
  -e OPEN_TERMINAL_EXECUTE_TIMEOUT="30" \
  --restart unless-stopped \
  openterminal-local

echo "--------------------------------------------------------"
echo "Open Terminal is running as 'openterminal' (openterminal-local)"
echo "Internal URL (for Open WebUI on ollama-net): http://openterminal:8000"
echo "LAN URL (optional):                          http://192.168.123.7:8083"
echo "API Key:                                     ${API_KEY}"
echo "--------------------------------------------------------"
