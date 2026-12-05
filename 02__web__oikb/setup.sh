#!/bin/sh -e

OIKB_DIR="/data/disk_20T/ai_models/oikb"
SOURCES_DIR="${OIKB_DIR}/sources"
CONFIG_FILE="${OIKB_DIR}/.oikb.yaml"
ENV_FILE="${OIKB_DIR}/.env"

mkdir -p "${SOURCES_DIR}"

# Generate starter .env if missing
if [ ! -f "${ENV_FILE}" ]; then
  DAEMON_KEY="$(openssl rand -hex 24)"
  cat <<EOF > "${ENV_FILE}"
OPEN_WEBUI_URL=http://open-webui:8080
OPEN_WEBUI_API_KEY=sk-REPLACE_WITH_YOUR_OPENWEBUI_API_KEY
OIKB_API_KEY=${DAEMON_KEY}
# Optional: avoids GitHub API rate limits (60 req/hr unauthenticated vs 5000/hr with token)
GITHUB_TOKEN=
EOF
  chmod 600 "${ENV_FILE}"
  echo "Created ${ENV_FILE} — please populate OPEN_WEBUI_API_KEY and re-run ./setup.sh"
fi

# Generate starter .oikb.yaml if missing
if [ ! -f "${CONFIG_FILE}" ]; then
  cat <<EOF > "${CONFIG_FILE}"
defaults:
  interval: 6h
  concurrency: 4
  filter:
    max-size: 50mb

sources:
  - name: openwebui-docs
    source: github:open-webui/docs
    kb-id: REPLACE_WITH_OPENWEBUI_DOCS_KB_UUID
    filter:
      include:
        - "docs/**/*.md"
        - "docs/**/*.mdx"

  - name: opencode-docs
    source: github:anomalyco/opencode
    kb-id: REPLACE_WITH_OPENCODE_DOCS_KB_UUID
    filter:
      include:
        - "packages/web/src/content/docs/**/*.mdx"
        - "packages/web/src/content/docs/**/*.md"
        - "README.md"

  - name: local-notes
    source: /sources
    kb-id: REPLACE_WITH_LOCAL_NOTES_KB_UUID
    filter:
      exclude:
        - "**/.git/**"
        - "**/.DS_Store"
EOF
  echo "Created ${CONFIG_FILE} — please populate your kb-id UUIDs and re-run ./setup.sh"
fi

docker stop oikb 2>/dev/null || true
docker rm oikb 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name oikb \
  --network ollama-net \
  --env-file "${ENV_FILE}" \
  -p 8084:8080 \
  -v "${CONFIG_FILE}:/app/.oikb.yaml:ro" \
  -v "${SOURCES_DIR}:/sources:ro" \
  -v "${OIKB_DIR}/repos:/repos:ro" \
  -e LOG_FORMAT=json \
  --restart unless-stopped \
  oikb-local
