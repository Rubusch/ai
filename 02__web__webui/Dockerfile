FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

## Install ffmpeg so pydub / audio features work without warnings
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg curl && \
    rm -rf /var/lib/apt/lists/*

## Persist Admin Panel & model settings saved in /app/backend/data/webui.db across restarts
ENV ENABLE_PERSISTENT_CONFIG=true

## Default backends on the shared Docker bridge network (ollama-net)
ENV ENABLE_OLLAMA_API=true
ENV OLLAMA_BASE_URL=http://ollama:11434

ENV ENABLE_OPENAI_API=true
ENV OPENAI_API_BASE_URLS="http://vllm:8000/v1;http://strata:8080/v1;http://ktransformers:8000/v1"

## Deactivate anonymous telemetry
ENV SCARF_ANALYTICS=false
ENV DO_NOT_TRACK=true

RUN pip install --no-cache-dir open-webui

EXPOSE 8080

VOLUME ["/app/backend/data"]

## note: the following won't work, are old versions or anyway broken
#CMD ["open-webui", "--host", "0.0.0.0", "--port", "8080"]  ## no --host
#CMD ["open-webui", "--bind", "0.0.0.0:8080"]               ## no --bind
#CMD ["open-webui", "serve", "--bind", "0.0.0.0:8080"]      ## no --bind
CMD ["open-webui", "serve", "--port", "8080"]
