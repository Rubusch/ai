# OpenCode
For day-to-day C, Rust, Python, Linux, and Zephyr development directly inside
your repositories over SSH, OpenCode runs natively on your host (or inside a
lightweight utility container) and switches between your 4 local backends via a
single Git-tracked opencode.json file.

### Host Installation
Why Native Host OpenCode Beats Dockerizing OpenCode Here

Because your Vivado/Yocto toolchain and Labgrid HIL environment already live inside their own dedicated Docker containers, running OpenCode natively on the host makes it the central orchestrator:
• No Docker-in-Docker complexity: Native OpenCode directly calls docker exec <vivado-container> ... and docker exec <labgrid-container> ... (or your wrapper scripts) without passing /var/run/docker.sock into yet another container.
• Direct access to shared bind-mounted folders: OpenCode reads and edits your Python scripts, XML hardware definitions, Yocto meta-layers, and Zephyr driver trees at native disk speed while your toolchains execute inside their respective containers.
• Works identically across machines: OpenCode itself uses zero GPU resources—it simply sends HTTP requests to your inference server (localhost:8001 or 192.168.123.7:8001), so the exact same Git-tracked 03__agentic__opencode/ setup runs on any workstation on your LAN.


### File Hierarchy
```
03__agentic__opencode/
├── setup.sh                  # Installs binary to /data/disk_20T/ai_agents/opencode & links configs
├── opencode.json             # All 4 inference engines (Strata default, vLLM, KTransformers, Ollama)
├── AGENTS.md                 # Global rules (no cloud APIs, container wrappers, YAML/XML rules)
├── bin/
│   ├── vivado-exec           # Wrapper for Vivado/Yocto container
│   └── lg-exec               # Wrapper for Labgrid HIL container
└── skills/
    ├── vivado-yocto.md       # Vivado/Yocto build & shell instructions
    ├── labgrid-hil.md        # Labgrid flashing & pytest HIL instructions
    └── zephyr-hil-loop.md    # End-to-end Zephyr driver + HIL verification loop
```


## Install
provide a path `./setup.sh <path>`, defaults to my home installation
```
$ ./setup.sh <path>
```

verify installation found the correct model
```
$ export PATH="${HOME}/.local/bin:${PATH}"
$ opencode run "Reply with only the word: CONNECTED"

> build · Qwen3.8-Flash-Next
CONNECTED
```

Uninstall
```
$ rm -rf "${HOME}/.opencode" "${HOME}/.local/bin/opencode" "${HOME}/.config/opencode" "${HOME}/.local/share/opencode" "<installation dir>"
```

## Usage
```
$ export PATH="${HOME}/.local/bin:${PATH}"
$ opencode run "Reply with only the word: CONNECTED"

> build · Qwen3.8-Flash-Next
    CONNECTED
```

using opencode
```
$ cd <source code repo>
$ opencode
```

## Misc
### Register a new skill
Create folder `skills`, inside write the skill as .md file, then update the setup.
```
$ cd /opt/opencode
$ ./setup.sh "$(pwd)"
```

### Verify adjusted JSON file
```
$ python3 -m json.tool ~/ai/03__agentic__opencode/opencode.json > /dev/null && echo "Valid JSON!"
```

### Reviewer Sub-Agent (here Google Gemini 4 Hydrogen, which is free)
- This setup then is not pure local anymore!
- You need to have a valid access key, to use the referring API, e.g. here google

How to invoke `@reviewer` inside OpenCode?
1. Export your API key in your shell first:
```
$ export GOOGLE_GENERATIVE_AI_API_KEY="AIza..."
```

2. Inside OpenCode's prompt box, type `@reviewer` followed by what you want inspected - for example:
```
    @reviewer Check the git diff of Yocto/LabConfigGen.py for subtle edge cases or false positives.
```

3. OpenCode spawns the reviewer subagent on `google/gemini-4-hydrogen`, runs the review in an isolated context,
and returns its findings to your main Strata session (press `Ctrl+X` then `Left/Right` or `Leader+Right` if you
want to inspect the subagent's session directly).
