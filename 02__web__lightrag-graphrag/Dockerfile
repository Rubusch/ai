FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

## Install system dependencies (curl for healthchecks, build-essential for native wheels)
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl build-essential && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

## Install LightRAG API server and local CPU embedding support
RUN pip install --no-cache-dir "lightrag-hku[api]" sentence-transformers

## Persistent storage for knowledge graph, vectors, and uploaded manuals
VOLUME ["/app/data/rag_storage", "/app/data/inputs"]

EXPOSE 9621

CMD ["lightrag-server", "--host", "0.0.0.0", "--port", "9621"]
