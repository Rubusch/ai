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
## First Usage
(opt, but faster) setup a hugginface token, go
`https://huggingface.co/settings/tokens`, log in with email and password
```
$ HF_TOKEN="hf_<HUGGING FACE TOKEN>" ./setup.sh Qwen/Qwen3-Coder-Next-FP8 24 32768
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
