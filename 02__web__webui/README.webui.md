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
