# Performance

## Ollama
```
$ python3 ./bench_llm.py --url "http://localhost:11434/v1" --model "qwen3-coder:30b"

Model:          qwen3-coder:30b
Prompt tokens:  26
Output tokens:  256
TTFT:           87323.5 ms
ITL (mean/p95): 13.38 ms / 32.28 ms
Throughput:     88.55 tok/s (total time: 90.21 s)
```

## vLLM
```
$ python3 ./bench_llm.py --url "http://localhost:8000/v1" --model "Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8"
TODO
```

## Strata
Qwen3.8-Flash-Next, `IQ3_S` (3.1bit quantization)
```
$ python3 ./bench_llm.py --url "http://localhost:8001/v1" --model "Qwen3.8-Flash-Next" --api-key "not-needed-local-strata-key"
Model:          Qwen3.8-Flash-Next
Prompt tokens:  70
Output tokens:  256
TTFT:           668.2 ms
ITL (mean/p95): 17.60 ms / 37.86 ms
Throughput:     57.03 tok/s (total time: 5.16 s)
```

Qwen3.8-Flash-Next, `Q4_K_M` (4-bit quantization)
```
$ python3 ./bench_llm.py --url "http://localhost:8001/v1" --model "Qwen3.8-Flash-Next" --api-key "not-needed-local-strata-key"
Model:          Qwen3.8-Flash-Next
Prompt tokens:  70
Output tokens:  256
TTFT:           856.1 ms
ITL (mean/p95): 18.31 ms / 48.90 ms
Throughput:     54.82 tok/s (total time: 5.53 s)
```

## KTransformers
```
$ python3 ./bench_llm.py --url "http://localhost:8002/v1" --model "Qwen3-Coder-Next-FP8"
```

