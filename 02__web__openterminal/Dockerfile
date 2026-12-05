FROM ghcr.io/open-webui/open-terminal:latest

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    jq \
    yq \
    ripgrep \
    fd-find \
    tree \
    unzip \
    p7zip-full \
    zstd \
    xxd \
    file \
    netcat-openbsd \
    iputils-ping \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir \
    pyyaml \
    tomlkit \
    pydantic \
    tabulate

USER user

EXPOSE 8000
