# OpenHands (devin)

## Build
```
$ docker build -t openhands-local .
```

## Run
Make sure a LLM inference engine is running e.g. vllm, strata or ollama
```
$ ./setup.sh
```

## Usage
Make sure a LLM inference engine is running e.g. vllm, strata or ollama
```
$ docker start openhands
```

stop
```
$ docker stop openhands $(docker ps -q --filter "name=oh-agent-server") 2>/dev/null || true
```

verify
```
$ docker ps --filter "name=openhands" --filter "name=oh-agent-server"
```

## Config
Connecting OpenHands to Any of Your 4 Backends (in the OpenHands UI)
Open http://192.168.123.7:3001 → Settings (Gear Icon) → LLM → Advanced 

## Misc
TODO
### Configure Model
Custom Model: openai/huihui_ai/Qwen3.8-abliterated:latest
Base URL: http://192.168.123.7:11434/v1
Click Save Changes.

TODO cleanup

1. Profile 1: ollama (Currently Open on Your Screen)

• Name (Optional): ollama
• Custom Model: ollama/huihui_ai/Qwen3.8-abliterated:latest (or ollama/qwen3-coder:30b)
• Base URL: http:||host.docker.internal:11434 (replace | with /)
• API Key: not-needed
• Click Save Changes.

2. Profile 2: strata (Click < Back to LLM profiles list → Add Profile)

You can save a second profile right alongside it so you can switch between them with one click:
• Name (Optional): strata
• Custom Model: openai/Qwen3.8-Flash-Next
• Base URL: http:||host.docker.internal:8001|v1 (replace | with /)
• API Key: not-needed-local-strata-key
• Click Save Changes.

3. Profile 3: vllm (Optional, Same Steps)

• Name (Optional): vllm
• Custom Model: openai/Qwen3-Coder-30B-A3B-Instruct-FP8
• Base URL: http:||host.docker.internal:8000|v1 (replace | with /)
• API Key: not-needed
• Click Save Changes.

4. Profile 4: ktransformers (Optional, Same Steps)

• Name (Optional): ktransformers
• Custom Model: openai/Qwen3-Coder-Next-FP8
• Base URL: http:||host.docker.internal:8002|v1 (replace | with /)
• API Key: not-needed
• Click Save Changes.



- For vllm (:8000):
	• Custom Model: openai/Qwen3-Coder-30B-A3B-Instruct-FP8
	• Base URL: http://docker.internal
	• API Key: not-needed

- For strata (:8001):
	• Custom Model: openai/Qwen3.8-Flash-Next (or anthropic/Qwen3.8-Flash-Next with Base URL http://docker.internal)
	• Base URL: http://docker.internal
	• API Key: not-needed-local-strata-key

- For ktransformers (:8002):
	• Custom Model: openai/Qwen/Qwen3-Coder-Next-FP8
	• Base URL: http://docker.internal
	• API Key: not-needed

- For ollama (:11434):
	• Custom Model: ollama/qwen3-coder:30b
	• Base URL: http://docker.internal
	• API Key: not-needed

- For ollama special verification tests:
	• Custom Model: `ollama/huihui_ai/Qwen3.8-abliterated:latest`
	• Base URL: http://docker.internal
	• API Key: not-needed


### Web Search: searxng container connection
Agent skill
```
cat << 'EOF' > /data/disk_20T/ai_models/openhands_workspace/AGENTS.md
# Workspace Environment & Tools

## Local Web Search (SearXNG)
- Never use Tavily or external paid search APIs.
- Query our private local SearXNG instance via HTTP JSON API at:
  `http://192.168.123.7:8082/search?q=<url_encoded_query>&format=json`
- For image searches, append `&categories=images` and read the `img_src` field from each object in `.results`.
- Note: The `requests` and `file` utilities are not preinstalled in the base Python sandbox; use Python standard library modules (`urllib.request`, `json`, `os`) and check image magic bytes (`\xff\xd8\xff` for JPEG, `\x89PNG` for PNG).

## Reusable Scripts
- `/workspace/tools/fetch_images.py`: Reusable CLI image downloader (`--query`, `--count`, `--out-dir`) that queries local SearXNG, validates image magic bytes, saves images, and generates an `index.html` thumbnail gallery in the output directory. Always prefer calling this script for image download requests instead of rewriting a new script.

## Workspace Rules
- Save all downloaded media, scripts, and outputs inside `/workspace/` (which maps to `/data/disk_20T/ai_models/openhands_workspace` on the host).
EOF
```

### Enable prompt-based tool calling
Settings → LLM → ollama and toggle Native Tool Calling OFF

### Test prompt
```
Run a python script in /workspace to query our local SearXNG at http://192.168.123.7:8082/search?q=apple+fruit&categories=images&format=json and download the first 3 image URLs into /workspace/apples/.
```

Find images and scripts in `/data/disk_20T/ai_models/openhands_workspace/`. A follow up then could be:
```
Refactor /workspace/download_apples.py into a general-purpose CLI tool at /workspace/tools/fetch_images.py that accepts --query, --count, and --out-dir, validates magic bytes, generates an index.html thumbnail gallery in the output folder, and also save a short OpenHands skill file at /workspace/.openhands/skills/fetch-images.md documenting how to run it.
```
