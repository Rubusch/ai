# ktransformers

## Models
- KTransformers: `https://ktransformers.net/docs/support-matrix`
- huggingface: `https://huggingface.co/models?pipeline_tag=text-generation&sort=trending`

1. Format: Look for Safetensors repositories ending in -FP8, -INT8, or -GPTQ-Int4 (avoid .gguf-only repos for sglang-kt, as kt run expects Hugging Face Safetensors folders).
2. Size Limit: Keep the total file size shown in the model's "Files and versions" tab under ~125 GB so it fits cleanly inside your 128 GB RAM + 40 GB VRAM without spilling to disk swap.

## Build
```
$ docker build -t ktransformers-local .
```
## Setup
(opt, but faster) setup a hugginface token, go
`https://huggingface.co/settings/tokens`, log in with email and password
```
$ HF_TOKEN="hf_<HUGGING FACE TOKEN>" ./setup.sh Qwen/Qwen3-Coder-Next-FP8 24 32768
```
follow logs until docker is fully up and llm is loaded
```
$ docker logs -f ktransformers
...
Capturing batches (bs=1 avail_mem=8.16 GB): 100%|██████████| 4/4 [00:41<00:00, 10.37s/it]
[2026-11-30 11:12:31 TP0] Capture cuda graph end. Time elapsed: 41.99 s. mem usage=0.24 GB. avail mem=8.12 GB.
[2026-11-30 11:12:32 TP1] Capture cuda graph end. Time elapsed: 42.01 s. mem usage=0.17 GB. avail mem=8.23 GB.
[2026-11-30 11:12:32 TP0] max_total_num_tokens=40000, chunked_prefill_size=4096, max_prefill_tokens=16384, max_running_requests=32, context_len=32768, available_gpu_mem=8.12 GB
[2026-11-30 11:12:33] INFO:     Started server process [162]
[2026-11-30 11:12:33] INFO:     Waiting for application startup.
[2026-11-30 11:12:33] Using default chat sampling params from model generation config: {'repetition_penalty': 1.0, 'temperature': 1.0, 'top_k': 40, 'top_p': 0.95}
[2026-11-30 11:12:33] INFO:     Application startup complete.
[2026-11-30 11:12:33] INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
[2026-11-30 11:12:34] INFO:     127.0.0.1:48638 - "GET /model_info HTTP/1.1" 200 OK
[2026-11-30 11:12:38 TP0] Prefill batch, #new-seq: 1, #new-token: 6, #cached-token: 0, full token usage: 0.00, mamba usage: 0.01, #running-req: 0, #queue-req: 0, input throughput (token/s): 0.00, cuda graph: False
[2026-11-30 11:12:39] INFO:     127.0.0.1:48642 - "POST /generate HTTP/1.1" 200 OK
[2026-11-30 11:12:39] The server is fired up and ready to roll!
```

## Usage
start
```
$ docker start ktransformers
```

stop
```
$ docker stop ktransformers
```

## Update
Update the `./setup.sh`, then
```
$ docker stop ktransformers
$ docker rm ktransformers
$ ./setup.sh
```

## verify
Watch download and GPU/RAM loading progress
```
$ docker logs -f ktransformers
```

Verify the live OpenAI-compatible endpoint (host port 8002)
```
$ curl -s http://localhost:8002/v1/models | jq .
```
