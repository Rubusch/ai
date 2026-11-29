#!/usr/bin/env python3
import argparse, json, statistics, time, urllib.request

def bench(base_url, model, prompt, max_tokens, api_key):
    url = f"{base_url.rstrip('/')}/chat/completions"
    payload = {
        "model": model,
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": max_tokens,
        "temperature": 0.0,
        "stream": True,
        "stream_options": {"include_usage": True},
    }
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {api_key}"},
    )
    t0 = time.perf_counter()
    first_token_t = None
    token_times = []
    usage = {}

    with urllib.request.urlopen(req, timeout=600) as resp:
        for raw in resp:
            line = raw.decode("utf-8", errors="ignore").strip()
            if not line.startswith("data: "):
                continue
            data = line[6:]
            if data == "[DONE]":
                break
            chunk = json.loads(data)
            if chunk.get("usage"):
                usage = chunk["usage"]
            choices = chunk.get("choices") or []
            if choices:
                delta = choices[0].get("delta") or {}
                if delta.get("content") or delta.get("reasoning_content"):
                    now = time.perf_counter()
                    if first_token_t is None:
                        first_token_t = now
                    token_times.append(now)

    t_end = time.perf_counter()
    if not token_times:
        print("No tokens received.")
        return

    ttft_ms = (first_token_t - t0) * 1000.0
    gen_time = max(t_end - first_token_t, 1e-9)
    n_tokens = usage.get("completion_tokens") or len(token_times)
    tok_s = n_tokens / gen_time
    itls = [(token_times[i] - token_times[i - 1]) * 1000.0 for i in range(1, len(token_times))]
    mean_itl = statistics.mean(itls) if itls else 0.0
    p95_itl = statistics.quantiles(itls, n=20)[18] if len(itls) >= 20 else mean_itl

    print(f"Model:          {model}")
    print(f"Prompt tokens:  {usage.get('prompt_tokens', 'N/A')}")
    print(f"Output tokens:  {n_tokens}")
    print(f"TTFT:           {ttft_ms:.1f} ms")
    print(f"ITL (mean/p95): {mean_itl:.2f} ms / {p95_itl:.2f} ms")
    print(f"Throughput:     {tok_s:.2f} tok/s (total time: {t_end - t0:.2f} s)")

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--url", required=True)
    p.add_argument("--model", required=True)
    p.add_argument("--max-tokens", type=int, default=256)
    p.add_argument("--api-key", default="not-needed")
    p.add_argument("--prompt", default="Write a Python function that parses a Vivado XML file and outputs a deterministic YAML summary.")
    args = p.parse_args()
    bench(args.url, args.model, args.prompt, args.max_tokens, args.api_key)
