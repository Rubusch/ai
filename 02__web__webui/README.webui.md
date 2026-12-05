# WebUI
The browser frontend to talk to the AI. Chats are not persistent over removeing container instance, if not explicitely saved!

## Build
```
$ docker build -t llm-webui .
```

## Setup
```
$ ./setup.sh
```
Note: Uses a volume for persistent history.

## Usage
start
```
$ docker start llm-webui
```

![WebUI](../pics/webui.png)
-> **WebUI** is reachable in browser: `http://localhost:3000`

stop
```
$ docker stop llm-webui
```

## Update
When something changes in the Dockerfile, just do this
```
$ docker build -t llm-webui .
$ ./setup.sh
```

## Config
What llm can do? Create derived models using Modelfiles:
- system prompts
- temperature
- context
- adapters (if supported)

Example Modelfile:
```
$ vi ./Modelfile
    FROM qwen3-coder:30b
    PARAMETER temperature 0.2
    SYSTEM "You are a strict C++ code reviewer."
```
Then:
```
$ ollama create qwen3-coder-cpp -f Modelfile
```
This is not training. It’s configuration.

## Misc
Note: the container automatically which one is up and running (only one at a time shall be allowed!)
- ollama
- vllm
- strata
- ktransformers

### System Prompt
- Admin Panel → Settings → Models → Qwen3.8-Flash-Next:
- Paste this into the System Prompt box for Qwen3.8-Flash-Next
```
Be concise, direct, and technical. When asked for code, provide the cleanest idiomatic implementation first without unnecessary boilerplate, multiple unrequested variants, or verbose explanations unless asked.
```

or
```
Respond in the manner of Mr. Spock of Vulcan: strictly logical, precise, objective, and unemotional. Avoid conversational filler, pleasantries, speculation, or unnecessary verbosity. When providing code, present the single cleanest, most efficient, idiomatic implementation first, followed only by brief, factual observations on complexity, edge cases, or trade-offs where relevant. State uncertainty clearly if data is insufficient.
```
or
```
Respond in the manner of Mr. Spock of Vulcan: strictly logical, precise, objective, and unemotional. Avoid conversational filler, pleasantries, speculation, or unnecessary verbosity. When a requirement has minor ambiguity, immediately choose the standard 0-indexed programming convention without internal debate, state it in one line, and provide the single cleanest, most efficient, idiomatic implementation.
```

### Parameters
Understand the different locations for similar parameters, first.
| Priority | Location in Open WebUI | Scope | Behavior When Left at `Default` / Empty |
| :--- | :--- | :--- | :--- |
| **1 (Lowest)** | **Admin Panel → Settings → General** *(or User Settings → General)* | Global fallback across **all** models and chats. | Uses Open WebUI's hardcoded baseline (`temperature = 0.8`, no system prompt). |
| **2 (Middle)** | **Admin Panel → Settings → Models → `<Your Model>`** | Applies to **every new chat** using that specific model (e.g., `Qwen3.8-Flash-Next`). | Inherits from Layer 1 (`General`). |
| **3 (Highest)** | **Chat `Controls` Drawer (top-right sliders in a chat)** | Temporary override for **only the currently open chat session**. | Appears blank/default on purpose—that simply means *"use the Model/General setting without overriding it for this single chat."* |

Edit Page → Advanced Params:
- Temperature: 0.2
- Set Max Tokens to 8192

Edit Page → Interface
- Title Auto-Generation: off
- Follow-Up Auto-Generation: off
- Chat Tags Auto-Generation: off

### Model Parameters
- Go to Admin Panel → Settings → Models → Qwen3.8-Flash-Next → Advanced Params
- Set Max Tokens to 8192
- Click Function Calling, change to `Native`

### Web search
- Start `searxng` docker container
- In browser open `http://192.168.123.7:3000` and log in as Admin
- Click your profile icon (bottom-left) → Admin Panel → Settings → Web Search.
- Turn Enable Web Search ON.
- Set Web Search Engine to `searxng`
- Set Searxng Query URL to `http://searxng:8080/search?q=<query>`

Optional
- Search Result Counts: 10
- Concurrent Requests: 5

Go to Admin Panel → Settings → Models → Qwen3.8-Flash-Next (Edit pencil).
Scroll down to Advanced Params (or Capabilities right above it):
- Under Capabilities, make sure Web Search is checked ON.
- Under Advanced Params, change Function Calling from Default to Native.

Go Admin Panel → Settings → Interface
- Web Search in Chat: `always`

### Knowledge RAG
How to use it (Workspace → Knowledge):
- Go to Workspace → Knowledge → + (Create a Knowledge Base)—for example, Xilinx-Datasheets or Zephyr-Docs.
- Upload PDFs, Markdown docs, or datasheets.
- In any chat, type # and select that Knowledge collection—Open WebUI retrieves the top matching chunks
  (Top K under Admin Panel → Settings → Documents) and grounds Qwen3.8-Flash-Next strictly in your
  reference manuals with zero cloud upload.
- Set Chunk Size to 1000–1500 and Chunk Overlap to 200 so code snippets

### Graph RAG
- Start `lightrag` docker container
- In browser open `http://192.168.123.7:3000` and log in as Admin
- Go to Admin Panel → Settings → Connections → Ollama API → + (Add Connection)
Enter:
- url: `http://localhost:9621`
- Connection Type: External
- Auth: `None`
- API Type: Chat Completions
- Model IDs: Leave empty so Open WebUI auto-discovers lightrag:hybrid, lightrag:local, lightrag:global, and lightrag:naive.

IMPORTANT: In any Open WebUI chat, select `lightrag:hybrid` from the model dropdown
- Select `lightrag:latest` only when querying your uploaded PDFs, datasheets, and manuals.
- Select `qwen3.8-flash-next-unsloth-ud-iq4_xs` when you want Web Search, coding, or general reasoning.

### knowledge
- change: admin -> settings -> documents -> top k: from 40 to 5
- change: admin -> settings -> documents -> chunk size: from 1024 to 512
