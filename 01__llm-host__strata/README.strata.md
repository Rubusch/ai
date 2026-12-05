# strataLLM

## Notes
| Attribute | `IQ3_S` (~3.1 bpw) | `Q4_K_M` / `UD-IQ4_XS` (~4.2–4.8 bpw) |
| :--- | :--- | :--- |
| **Disk Footprint (20 TB Drive)** | ~48–50 GB | ~65–75 GB (~120 GB total for both side-by-side) |
| **Memory Split (40 GB VRAM + DDR5 RAM)** | ~34–36 GB in VRAM + **~14–18 GB in RAM** | ~34–36 GB in VRAM + **~35–42 GB in RAM** |
| **Decode Speed (`DFlash2` Speculative)** | **Fastest (~45–55 tok/s)** — ~70% of weights stay on GPU | **~25–35% slower (~30–40 tok/s)** — more experts stream from DDR5 RAM |
| **Coding & Schema Precision** | Very strong for general Python, refactoring, and scripts | **Slightly sharper on strict nested schemas**, complex regex/XML edge cases, and subtle syntax details |
| **Best Use Case** | Fast interactive exploration, multi-step OpenCode loops, daily coding | Final `ConfigGen.py` generation, complex YAML schema alignment, tricky bugfixes |

### Inject long prompts
Copy paste into the prompt window can be tedious, use this approach
```
$ opencode run "$(cat TASK.md)"
```
Use `@TASK.md` inside the interactive TUI

## Build
```
$ docker build -t strata-local .
```

## Setup
Build `IQ3_s` quantization, 3.1bits - Qwen3.8-Flash-Next: generic LLM Q3
At `IQ3_S` (~48-54 GB total), roughly 70% of the model fits directly in fast GPU
VRAM and only ~14-18 GB spills into host DDR5 RAM—letting DFlash2 speculative
decoding maintain ~45-55 tok/s.
```
$ ./setup.sh
```

Build `Q4_K_M` quantization, 4bits and slower
```
$ ./setup.sh UD-IQ4_XS unsloth
```

or, a even higher 4bit quantization
```
$ ./setup.sh UD-Q4_K_XL unsloth 131072
```

follow logs until docker is fully up and llm is loaded
```
$ docker logs -f strata
...
    Loading the model… 420 s
    Loading the model… 435 s
    Loading the model… 450 s
    The model is loaded and answering.
    Ready: http://127.0.0.1:8080, http://172.18.0.4:8080
    Strata is serving.

Strata is serving.
  This computer  http://127.0.0.1:8080/v1
  Network        http://172.18.0.4:8080/v1
  Anthropic apps http://127.0.0.1:8080   (Claude Code: ANTHROPIC_BASE_URL, no /v1 at the end)
  API key        not-needed••••••••   (show it: strata launch --show-key --preset "docker")
  Engine log     /data/state/strata/launch/docker.engine.log   (follow it: strata logs --follow)
[!] DFlash2 answers one request at a time, so Strata set this model to one request at a time.
  Watch it:    STRATA_API_KEY=$(strata launch --show-key) strata monitor --url http://127.0.0.1:8080 --credential-env STRATA_API_KEY
  Connect an app:  strata connect opencode      Stop:  strata launch --stop --preset "docker"
Serving on port 8080. Watch it: docker exec -it <container> strata monitor    Stop: docker stop <container>
```
## Usage
start
```
$ docker start strata
```

stop
```
$ docker stop strata
```

## Update

Update the `./setup.sh` then
```
$ docker stop strata
$ docker rm strata
$ ./setup.sh
```

## Troubleshooting
delete a quantization model, first verify and find path
```
$ docker inspect strata --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -E '^(MODEL|FAMILY)='

$ rm -rf /data/disk_20T/ai_models/strata/<exact_dir_from_step_1>
```

verify
```
$ curl -s -H "Authorization: Bearer not-needed-local-strata-key" http://localhost:8001/v1/models | jq .
```

view live RAM/VRAM expert placement and tokens/sec via
```
$ docker exec -it strata strata monitor
```
