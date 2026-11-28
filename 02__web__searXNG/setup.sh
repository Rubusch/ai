#!/bin/sh -e

SEARXNG_DIR="/data/disk_20T/ai_models/searxng"
mkdir -p "${SEARXNG_DIR}"

docker stop searxng 2>/dev/null || true
docker rm searxng 2>/dev/null || true
docker network create ollama-net 2>/dev/null || true

docker run -d \
  --name searxng \
  --network ollama-net \
  -p 8082:8080 \
  -v "${SEARXNG_DIR}:/etc/searxng" \
  -e SEARXNG_BASE_URL="http://192.168.123.7:8082/" \
  --restart unless-stopped \
  searxng-local

## Ensure JSON output is enabled in the mounted settings.yml after first boot
sleep 3
if docker exec searxng sh -c '[ -f /etc/searxng/settings.yml ] && ! grep -q "json" /etc/searxng/settings.yml'; then
  docker exec -u 0 searxng sh -c 'printf "\nsearch:\n  formats:\n    - html\n    - json\n" >> /etc/searxng/settings.yml'
  docker restart searxng
fi
