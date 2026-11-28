FROM searxng/searxng:latest

## Enable JSON format alongside HTML so OpenHands MCP and Open WebUI can query SearXNG
RUN sed -i 's/- html/- html\n    - json/' /etc/searxng/settings.yml || true

EXPOSE 8080
