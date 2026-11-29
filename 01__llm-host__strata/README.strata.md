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
verify
```
$ curl -s -H "Authorization: Bearer not-needed-local-strata-key" http://localhost:8001/v1/models | jq .
```

view live RAM/VRAM expert placement and tokens/sec via
```
$ docker exec -it strata strata monitor
```
