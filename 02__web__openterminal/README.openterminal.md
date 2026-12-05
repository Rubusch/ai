# Open Terminal

Using Open Terminal for Coding: While oikb feeds static reference docs into your RAG database, Open Terminal gives your model an active workspace where it can actually run commands, edit files, and verify code outputs in real time.

- Reference: https://github.com/open-webui/open-terminal

### How Open Terminal Saves Context in Open WebUI

When you attach a machine via Open Terminal, Open WebUI stops stuffing uploaded files directly into your prompt or RAG pipeline. Instead, it handles files just like a developer working in a real Linux workspace:
• Zero Upfront Context Bloat: Uploading a large log, CSV, or config via the + button writes the file directly to the container's disk. The LLM only receives the file path and size—costing just a few dozen tokens instead of thousands.
• Surgical File Inspection: Rather than reading an entire 50 MB file at once, the model runs commands like grep, head, tail, or a quick Python script inside the container to extract only the specific lines or error messages it needs.
• Faster Response Times on Hybrid Hardware: Keeping your prompt small avoids long prompt-processing delays (Time-to-First-Token) on CPU-offloaded layers, leaving your 131k context window clean for actual reasoning and code generation.

## Build
```
$ docker build -t openterminal-local .
```

## Setup
```
$ ./setup.sh
```

## Usage
start
```
$ docker start openterminal
```

stop
```
$ docker stop openterminal
```

## Misc
### WebUI
- In Open WebUI, go to Admin Panel → Settings → Integrations → Machines and add:
- Name: openterminal-local
- URL: `http://openterminal:8000` (assuming your Open WebUI container is also attached to ollama-net; otherwise use `http://192.168.123.7:8083`)
- Auth: Bearer
- API Key: Paste the key printed at the end of setup.sh
- Chat Uploads: Filesystem ￼
(Note: Make sure Function Calling is set to Native on your Qwen3.8-Flash-Next model settings in Open WebUI, as Open Terminal requires native tool calling to execute commands.)

### Test WebUI
1. Start a New Chat and select your Qwen3.8-Flash-Next model.
2. Click the Terminal / Machine icon in the bottom message bar and select openterminal-local.
3. Send this test prompt:"Check which versions of python3, jq, yq, and rg are installed in your terminal environment, create a small test YAML file in /home/user/test.yaml, and parse one value from it using yq."
