#!/usr/bin/env python3
import argparse
import json
import math
import statistics
import sys
import time
import urllib.error
import urllib.request
import uuid

BASE_CONTEXT_BLOCK = (
    "<module name=\"zynqmp_ps_ddr\" bus_width=\"64\" dram_width=\"16\" cap_mbits=\"8192\">"
    "<interface type=\"AXI4\" clock_mhz=\"250\" addr_base=\"0x400000000\" />"
    "<peripheral name=\"qspi\" flash=\"s25fl512s\" size_mib=\"64\" />"
    "</module>\n"
)


def build_prompt(target_tokens: int, user_task: str) -> str:
    nonce = f"[cache-bust-{uuid.uuid4()}]\n"
    if target_tokens <= 32:
        return nonce + user_task
    target_chars = max(int(target_tokens * 2.2) - len(nonce) - len(user_task) - 64, 0)
    repeats = max(target_chars // len(BASE_CONTEXT_BLOCK), 1)
    filler = BASE_CONTEXT_BLOCK * repeats
    return f"{nonce}Context XML:\n{filler}\nTask: {user_task}"


def percentile(values, pct: float) -> float:
    if not values:
        return 0.0
    s = sorted(values)
    k = (len(s) - 1) * (pct / 100.0)
    f = math.floor(k)
    c = math.ceil(k)
    if f == c:
        return s[int(k)]
    return s[f] * (c - k) + s[c] * (k - f)


def single_run(base_url: str, model: str, prompt: str, max_tokens: int, api_key: str):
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
        data=json.dumps(payload).encode("utf-8"),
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
        raise RuntimeError("No tokens received from server.")

    ttft_ms = (first_token_t - t0) * 1000.0
    gen_time = max(t_end - first_token_t, 1e-9)
    n_tokens = usage.get("completion_tokens") or len(token_times)
    tok_s = n_tokens / gen_time
    itls = [(token_times[i] - token_times[i - 1]) * 1000.0 for i in range(1, len(token_times))]
    mean_itl = statistics.mean(itls) if itls else 0.0

    return {
        "prompt_tokens": usage.get("prompt_tokens", 0),
        "output_tokens": n_tokens,
        "ttft_ms": ttft_ms,
        "itl_ms": mean_itl,
        "tok_s": tok_s,
    }


def run_suite(base_url, model, prompt_sizes, warmup, runs, max_tokens, api_key, task):
    print(f"Endpoint: {base_url}")
    print(f"Model:    {model}")
    print(f"Config:   {warmup} warmup (discarded) + {runs} cache-busted runs | max_tokens={max_tokens}\n")

    header = (
        f"{'Target In':>9} | {'Actual In':>9} | {'Out':>5} | "
        f"{'TTFT p50':>10} | {'TTFT p95':>10} | "
        f"{'ITL p50':>9} | {'ITL p95':>9} | "
        f"{'Tok/s p50':>10} | {'Tok/s p95':>10}"
    )
    print(header)
    print("-" * len(header))

    for target_in in prompt_sizes:
        results = []
        total_iters = warmup + runs
        for i in range(total_iters):
            phase = "warmup" if i < warmup else f"run {i - warmup + 1}/{runs}"
            sys.stdout.write(f"\rRunning target_in={target_in} [{phase}]...   ")
            sys.stdout.flush()
            prompt = build_prompt(target_in, task)
            res = single_run(base_url, model, prompt, max_tokens, api_key)
            if i >= warmup:
                results.append(res)

        sys.stdout.write("\r" + " " * 60 + "\r")
        sys.stdout.flush()

        actual_in = int(statistics.median(r["prompt_tokens"] for r in results))
        actual_out = int(statistics.median(r["output_tokens"] for r in results))
        ttfts = [r["ttft_ms"] for r in results]
        itls = [r["itl_ms"] for r in results]
        tputs = [r["tok_s"] for r in results]

        print(
            f"{target_in:>9} | {actual_in:>9} | {actual_out:>5} | "
            f"{percentile(ttfts, 50):>7.1f} ms | {percentile(ttfts, 95):>7.1f} ms | "
            f"{percentile(itls, 50):>6.2f} ms | {percentile(itls, 95):>6.2f} ms | "
            f"{percentile(tputs, 50):>7.2f} /s | {percentile(tputs, 95):>7.2f} /s"
        )

    print("\nREADY.")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Cache-busted LLM latency & throughput benchmark")
    p.add_argument("--url", required=True, help="OpenAI-compatible base URL (e.g. http://localhost:8000/v1)")
    p.add_argument("--model", required=True, help="Served model name")
    p.add_argument("--prompt-sizes", default="512,4096,16384", help="Comma-separated target prompt token sizes")
    p.add_argument("--warmup", type=int, default=2, help="Number of initial warmup runs to discard (default: 2)")
    p.add_argument("--runs", type=int, default=10, help="Number of measured cache-busted runs (default: 10)")
    p.add_argument("--max-tokens", type=int, default=256, help="Max output tokens per run (default: 256)")
    p.add_argument("--api-key", default="not-needed")
    p.add_argument(
        "--prompt",
        default="Write a Python function that parses the XML snippet above and outputs a deterministic YAML summary.",
    )
    args = p.parse_args()

    sizes = [int(x.strip()) for x in args.prompt_sizes.split(",") if x.strip()]

    try:
        run_suite(args.url, args.model, sizes, args.warmup, args.runs, args.max_tokens, args.api_key, args.prompt)
    except urllib.error.HTTPError as e:
        detail = e.read().decode("utf-8", errors="ignore")
        print(f"\nBenchmark aborted: HTTP {e.code} {e.reason}: {detail}", file=sys.stderr)
        sys.exit(1)
    except (urllib.error.URLError, ConnectionResetError, TimeoutError, RuntimeError) as e:
        print(f"\nBenchmark aborted: {e}", file=sys.stderr)
        sys.exit(1)
