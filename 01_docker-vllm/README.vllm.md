# vLLM

## Setup Architectur

• Shared Hugging Face Cache (/srv/models/huggingface): Instead of trapping
weights inside a Docker-managed named volume, we mount a host directory. Later,
when we set up Strata or KTransformers, they can read the exact same downloaded
Safetensors models without downloading them twice.

• Tensor Parallelism (`--tensor-parallel-size 2`): Splits the model weights and
compute evenly across both RTX 4000 Ada GPUs via PCIe/NCCL, doubling memory
bandwidth and significantly boosting tokens/sec.

• FP8 KV Cache (`--kv-cache-dtype fp8`): Your RTX 4000 Ada cards (`sm_89` Ada
Lovelace architecture) have native hardware FP8 Tensor Cores. Enabling FP8
KV-cache doubles your available context memory with virtually zero quality loss.

• Tool Calling Enabled (`--enable-auto-tool-choice`): Essential so your agents
(OpenHands, OpenCode, Cline) can execute shell commands, edit files, and run
Labgrid tests.

## docker

build
```
$ docker build -t vllm-local .
$ sudo mkdir -p /srv/models/huggingface
$ sudo chown -R "$(id -u):$(id -g)" /srv/models
```

run
```
$ ./setup.sh
```

or
```
$ ./setup.sh Qwen/Qwen3.8-27B-AWQ hermes 32768
```

start/stop
```
$ docker start vllm
```

or
```
$ docker stop vllm
```

## Configuration

Find models at: https://huggingface.co/models  

Choose a model that fits comfortably inside 40 GB VRAM + 32k KV cache:
Recommended coding models (FP8 / AWQ):
  - Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8   (~31 GB weights, ultra-fast MoE)
  - mistralai/Devstral-Small-2-24B-Instruct-2512 (~24 GB in FP8)
  - Qwen/Qwen3.8-27B-AWQ                    (~17 GB weights, strong reasoning)
