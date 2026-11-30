# vLLM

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

## Build
```
$ docker build -t vllm-local .
$ sudo mkdir -p /srv/models/huggingface
$ sudo chown -R "$(id -u):$(id -g)" /srv/models
```

## Setup
```
$ ./setup.sh
```

or
```
$ ./setup.sh Qwen/Qwen3.8-27B-AWQ hermes 32768
```

follow logs until docker is fully up and llm is loaded
```
$ docker logs -f vllm
```
## Usage
start
```
$ docker start vllm
```

stop
```
$ docker stop vllm
```

## Update
Change `./setup.sh`, then
```
$ docker stop vllm
$ docker rm vllm
$ ./setup.sh
```

## Logs
```
$ docker logs -f vllm
W1126 19:29:06.552000 1 torch/_opaque_base.py:6] torch._opaque_base is deprecated, use torch._custom_class_base instead
W1126 19:29:06.553000 1 torch/_library/opaque_object.py:288] register_opaque_type is deprecated, use register_custom_class instead
W1126 19:29:06.553000 1 torch/_library/opaque_object.py:211] typ='value' is deprecated, use typ='constant' instead
/usr/local/lib/python3.12/dist-packages/huggingface_hub/constants.py:302: FutureWarning: The `HF_HUB_ENABLE_HF_TRANSFER` environment variable is deprecated as 'hf_transfer' is not used anymore. Please use `HF_XET_HIGH_PERFORMANCE` instead to enable high performance transfer with Xet. Visit https://huggingface.co/docs/huggingface_hub/package_reference/environment_variables#hfxethighperformance for more details.
  warnings.warn(
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38] 
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38]        █     █     █▄   ▄█
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38]  ▄▄ ▄█ █     █     █ ▀▄▀ █  version 0.34.0
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38]   █▄█▀ █     █     █     █  model   Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38]    ▀▀  ▀▀▀▀▀ ▀▀▀▀▀ ▀     ▀
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:38] 
(APIServer pid=1) INFO 11-26 19:29:11 [startup.py:96] non-default args: {'model_tag': 'Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8', 'enable_auto_tool_choice': True, 'tool_call_parser': 'qwen3_coder', 'model': 'Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8', 'max_model_len': 32768, 'served_model_name': ['Qwen3-Coder-30B-A3B-Instruct-FP8'], 'tensor_parallel_size': 2, 'gpu_memory_utilization': 0.9, 'kv_cache_dtype': 'fp8'}
(APIServer pid=1) INFO 11-26 19:29:18 [model.py:761] Resolved architecture: Qwen3MoeForCausalLM
(APIServer pid=1) INFO 11-26 19:29:18 [model.py:2214] Using max model len 32768
(APIServer pid=1) INFO 11-26 19:29:19 [cache.py:519] Using fp8 data type to store kv cache. It reduces the GPU memory footprint and boosts the performance. Meanwhile, it may cause accuracy drop without a proper scaling factor
(APIServer pid=1) INFO 11-26 19:29:19 [kernel.py:517] Final IR op priority after setting platform defaults: IrOpPriorityConfig(rms_norm=['native'], fused_add_rms_norm=['native'], gelu_and_mul_sparse=['triton', 'native'])
(APIServer pid=1) INFO 11-26 19:29:19 [compilation.py:393] Enabled custom fusions: norm_quant, act_quant
Fetching 12 files: 100%|██████████| 12/12 [00:00<00:00, 1980.08it/s]
...
```

verify
```
$ curl -s http://localhost:8000/v1/models | jq .
{
  "object": "list",
  "data": [
    {
      "id": "Qwen3-Coder-30B-A3B-Instruct-FP8",
      "object": "model",
      "created": 1795728191,
      "owned_by": "vllm",
      "root": "Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8",
      "parent": null,
      "max_model_len": 24576,
      "permission": [
        {
          "id": "modelperm-bd617b9458c9e186",
          "object": "model_permission",
          "created": 1795728191,
          "allow_create_engine": false,
          "allow_sampling": true,
          "allow_logprobs": true,
          "allow_search_indices": false,
          "allow_view": true,
          "allow_fine_tuning": false,
          "organization": "*",
          "group": null,
          "is_blocking": false
        }
      ]
    }
  ]
}
```

## Configuration

Find models at: https://huggingface.co/models  

Choose a model that fits comfortably inside 40 GB VRAM + 32k KV cache:
Recommended coding models (FP8 / AWQ):
  - Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8   (~31 GB weights, ultra-fast MoE)
  - mistralai/Devstral-Small-2-24B-Instruct-2512 (~24 GB in FP8)
  - Qwen/Qwen3.8-27B-AWQ                    (~17 GB weights, strong reasoning)
