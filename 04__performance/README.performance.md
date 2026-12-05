# Performance
## Measurements
### TTFT (Time To First Token)
- Measures the elapsed milliseconds from sending the HTTP request until the very first output token arrives.
- Reflects prompt prefill speed (reading your repo context, XML files, and conversation history). Low TTFT (< 500 ms) makes interactive chat feel instantaneous; higher TTFT (~4.8 s at 15.7k tokens) is the one-time wait while the GPU digests a large codebase file.

### ITL (Inter Token Latency)
- Measures the average time in milliseconds between consecutive output tokens after the first token arrives.
- Measures streaming smoothness. An ITL of 11.8 ms means ~85 updates per second-text flows smoothly like live typing without pauses or jitter.

### Token / seconds
- Total output tokens generated divided by the decode duration `(output_tokens / (t_end - t_first_token))`
- Measures how fast full code files or multi-step tool calls finish. At 85 tok/s, a 500-token Python function completes in under 6 seconds, keeping OpenCode edit-and-test loops fast.

### Remarks on Measuring
- Execute the call multiple times, and discard  the first 2 times
- Defeat Prefix Caching when measuring true prefill TTFT
- Test realistic prompt lengths (512, 4096, 16384 tokens)
- We report the Median (p50) and p95 instead of raw min/max, perform 10 warmed cache-busted runs. That means p50 is the Median - 50th Percentile, and p95: 95th Percentile - Tail Latency.

## Ollama
```
$ python3 ./bench_llm.py --url "http://localhost:11434/v1" --model "qwen3-coder:30b"
Endpoint: http://localhost:11434/v1
Model:    qwen3-coder:30b
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       437 |   256 |   214.3 ms |   216.8 ms |  12.76 ms |  12.84 ms |   91.33 /s |   91.66 /s
     4096 |      3839 |   256 |  1380.5 ms |  1390.4 ms |  14.45 ms |  14.54 ms |   79.36 /s |   79.62 /s
    16384 |     15706 |   256 |  7128.9 ms |  7194.5 ms |  22.23 ms |  22.34 ms |   51.39 /s |   51.93 /s

READY.
```

## vLLM
```
$ python3 ./bench_llm.py --url "http://localhost:8000/v1" --model "Qwen3-Coder-30B-A3B-Instruct-FP8"
Endpoint: http://localhost:8000/v1
Model:    Qwen3-Coder-30B-A3B-Instruct-FP8
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       435 |   256 |   169.5 ms |   170.6 ms |  11.79 ms |  11.80 ms |   85.14 /s |   85.31 /s
     4096 |      3841 |   256 |  1058.2 ms |  1060.2 ms |  12.26 ms |  12.31 ms |   81.91 /s |   82.46 /s
    16384 |     15708 |   256 |  4819.9 ms |  4829.2 ms |  13.85 ms |  13.90 ms |   72.51 /s |   72.93 /s

READY.
```

## Strata

### Qwen3.8-Flash-Next (125B + 51B N-gram + A6B) Benchmarks
- Qwen: https://qwen.ai/blog?id=qwen3.8-flash-next
- LiveCodeBench: https://www.vals.ai/benchmarks/lcb
- SWEbenchPro: https://labs.scale.com/leaderboard/swe_bench_pro
- Unsloth GGUF quantizations: https://unsloth.ai/docs/basics/dynamic-3.0-ggufs

| Benchmark & Source | Local: `Qwen3.8-Flash-Next` *(FP16 Base)* | Copilot Pro Frontier Models *(Paid $10/mo)* | Free Google Chat (`Gemini 3.5 Flash-Lite`) | Paid Google Flash (`Gemini 3.8 Flash` — Reference) |
| :--- | :--- | :--- | :--- | :--- |
| **[SWE-bench Pro](https://scale.com)** *(Multi-file GitHub issues)* | **62.5%** ([Qwen Blog](https://qwen.ai)) | **63.2%** (Claude Sonnet 5)<br>**64.3% – 69.2%** (Claude Opus 4.7 / 4.8)<br>**57.7% – 58.6%** (GPT-5.4 / 5.5) | **54.2%** ([AI Release Tracker](https://aireleasetracker.com)) | **61.6%** ([Google Cloud Docs](https://google.com)) |
| **DeepSWE 1.1** *(End-to-end agentic SWE)* | **58.7%** (Qwen Blog) | **59.0%** (Claude Opus 4.8)<br>**70.0% – 73.0%** (Claude Fable 5 / GPT-5.6 Sol) | **Not published** *(~35–40% est., below 3.5 Flash's 37%)* | **73.7%** ([Vellum Benchmarks](https://vellum.ai)) |
| **[LiveCodeBench v6](https://vals.ai)** *(Algorithmic coding & repair)* | **91.9%** (Qwen Blog) | **88.8%** (Claude Opus 4.6 Max via Qwen Blog) | **Not published** *(~75–80% est. for Flash-Lite tier)* | **89.5%** ([Vals AI](https://vals.ai)) |
| **Toolathlon Verified** *(Multi-tool selection & sequencing)* | **73.5%** (Qwen Blog) | **~73% – 78%** (Claude / GPT-5 class via [Artificial Analysis](https://artificialanalysis.ai)) | **Not published** *(~45–49% est., near 3.0 Flash's 49.4%)* | **Not published** *(90.8% on Terminal-Bench 2.1 via Google Cloud Docs)* |


### Qwen3.8-Flash-Next, `IQ3_S` (3.1bit quantization)
```
$ python3 ./bench_llm.py --url "http://localhost:8001/v1" --model "Qwen3.8-Flash-Next" --api-key "not-needed-local-strata-key"
Endpoint: http://localhost:8001/v1
Model:    Qwen3.8-Flash-Next
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       482 |   256 |  1041.3 ms |  1046.1 ms |  16.20 ms |  16.78 ms |   61.98 /s |   65.34 /s
     4096 |      3885 |   256 |  3584.6 ms |  3603.4 ms |  17.87 ms |  18.40 ms |   56.19 /s |   59.62 /s
    16384 |     15754 |   256 | 11084.3 ms | 11156.3 ms |  17.63 ms |  18.82 ms |   56.93 /s |   63.10 /s

READY.
```

### Qwen3.8-Flash-Next, `UD-IQ4_XS` (4-bit quantization)
Interpretation: `UD-IQ4_XS` (~4.25 bits per weight, ~95 GB total): Uses non-linear 4-bit importance-matrix quantization (`IQ4_XS`) for the bulk MoE routed experts while keeping attention, shared experts, and router layers
at higher precision (`Q6_K` / `Q8_0`). Because the file is ~10-12 GB smaller than `UD-Q4_K_XL`, Strata fits more weights inside your 40 GB VRAM and moves fewer bytes per token from your 128 GB system RAM-which directly explains the ~18% faster speed (56.6 vs. 47.3 tok/s) you measured.
```
$ python3 ./bench_llm.py --url "http://localhost:8001/v1" --model "Qwen3.8-Flash-Next" --api-key "not-needed-local-strata-key"
Endpoint: http://localhost:8001/v1
Model:    Qwen3.8-Flash-Next
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       481 |   256 |  1010.6 ms |  1030.3 ms |  17.75 ms |  18.66 ms |   56.57 /s |   61.45 /s
     4096 |      3887 |   256 |  3413.6 ms |  3436.3 ms |  18.26 ms |  19.63 ms |   54.98 /s |   58.37 /s
    16384 |     15753 |   256 | 11534.2 ms | 11571.8 ms |  18.67 ms |  20.23 ms |   53.77 /s |   61.75 /s

READY.
```

### Qwen3.8-Flash-Next, `UD-Q4_K_XL` (4-bit quantization)
Interpretation: `UD-Q4_K_XL` (~4.6-4.8 bits per weight, ~107 GB total): Upgrades the routed MoE experts from 4.25-bit `IQ4_XS` to 4.5-bit `Q4_K_M` alongside 6-bit/8-bit critical layers.
```
$ python3 ./bench_llm.py --url "http://localhost:8001/v1" --model "Qwen3.8-Flash-Next" --api-key "not-needed-local-strata-key"
Endpoint: http://localhost:8001/v1
Model:    Qwen3.8-Flash-Next
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       481 |   256 |  1311.3 ms |  1356.6 ms |  21.28 ms |  22.22 ms |   47.26 /s |   49.40 /s
     4096 |      3885 |   256 |  3800.5 ms |  3848.2 ms |  22.18 ms |  22.94 ms |   45.25 /s |   47.65 /s
    16384 |     15754 |   256 | 12924.0 ms | 12972.2 ms |  22.39 ms |  23.68 ms |   44.84 /s |   46.21 /s

READY.
```

## KTransformers
```
$ python3 ./bench_llm.py --url "http://localhost:8002/v1" --model "Qwen3-Coder-Next-FP8"
Endpoint: http://localhost:8002/v1
Model:    Qwen3-Coder-Next-FP8
Config:   2 warmup (discarded) + 10 cache-busted runs | max_tokens=256

Target In | Actual In |   Out |   TTFT p50 |   TTFT p95 |   ITL p50 |   ITL p95 |  Tok/s p50 |  Tok/s p95
---------------------------------------------------------------------------------------------------------
      512 |       437 |   256 | 17612.6 ms | 18579.5 ms |  58.68 ms |  59.88 ms |   17.11 /s |   17.22 /s
     4096 |      3839 |   256 | 152226.6 ms | 158651.3 ms |  58.50 ms |  60.41 ms |   17.16 /s |   17.19 /s
    16384 |     15708 |   256 | 120214.1 ms | 123813.6 ms |  59.25 ms |  60.97 ms |   16.94 /s |   17.07 /s

READY.
```
Note: Why KTransformers was 17.6 s TTFT / 17.1 tok/s:
- Upstream KTransformers + KT-Kernel is tuned around SGLang + KT-Kernel with chunked prefill (--chunked-prefill-size 4096) and P-core-only NUMA/CPU inference (--kt-cpuinfer 16 + --kt-num-gpu-experts filling VRAM). Without chunked GPU prefill and P-core pinning, CPU threads contend on E-cores and prefill runs on CPU instead of your Ada GPUs.
- Even after tuning, KTransformers is single-GPU and lacks DFlash2 multi-token speculative drafting, so it will still trail Strata (~55 tok/s) and vLLM (~85 tok/s)
