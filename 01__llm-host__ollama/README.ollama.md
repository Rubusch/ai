# OLLAMA Container
The LLM environment, several LLMs can be installed. The LLM storage is persistent.

## References
Models: https://ollama.com/search

## Build OLLAMA container
First usage:
```
$ docker build -t ollama-local .
$ docker network create --driver bridge --subnet 172.20.0.0/16 ollama-net
```
## Setup
```
$ ./setup.sh
```

follow logs until docker is fully up and llm is loaded
```
$ docker logs -f ollama
```

check available models
```
$ curl -s http://localhost:11434/api/tags | jq .
```

### Start Container
start
```
$ docker start ollama
```
-> **OLLAMA** is reachable at: http://localhost:11434

stop
```
$ docke stop ollama
```

### legacy, cpu only (no GPU), etc
```
(legacy)01$ run -d --name ollama --network ollama-net --gpus all --shm-size=32g -e OLLAMA_GPU_OVERHEAD=1024 -e OLLAMA_NUM_PARALLEL=1 -e OLLAMA_CONTEXT_LENGTH=8192 -p 11434:11434 -v ollama-data:/root/.ollama ollama-local
```

(opt) Alternatively, do the CPU only version
```
$ docker run -d --name ollama --network ollama-net -p 11434:11434 -v ollama-data:/root/.ollama ollama-local
```

(opt) Remove a stale container (removes also chat history)
```
$ docker rm -f ollama
```

## LLMs
### Install LLMs for OLLAMA Container
Find available models here: https://www.ollama.com/  

[01/2026]: Given a focus on C/C++/Python/Rust for Zephyr RTOS, Linux kernel, U-boot with a limitation here of 20GB:
- Primary pick: Qwen3-Coder (quantized 30B) - best on benchmarked code tasks, huge context helps Linux/U-boot code.
- Alternative: DevStral-Small-2
- General pick: Mistral2
- Alternative: qwen3:14b

List installed LLMs
```
$ docker start ollama
$ docker exec ollama ollama list
    NAME                    ID              SIZE      MODIFIED
    cogito:32b              0b4aab772f57    19 GB     About an hour ago
    cogito:14b              d0cac86a2347    9.0 GB    2 hours ago
    mistral-small3.2:24b    5a408ab55df5    15 GB     4 hours ago
    mistral:7b              6577803aa9a0    4.4 GB    2 weeks ago
    qwen3-coder:30b         06c1097efce0    18 GB     5 weeks ago
```
Install LLM, note the in some cases billion params needs to be specified, e.g.
`qwen3:14b` or `qwen3-coder:30b`. Note, OLLAMA takes care of quantization, so in
case of this system 30 billion params are actually too much, anyway, OLLAMA
downloads the quantized version (if available), anyway it occupies 18GB disk
space.

### Higher paremetrization vs higher quantization
Quantization trades numerical precision for memory savings.
Effect:
- Slightly worse reasoning stability
- Slightly higher hallucination rate
- Slightly weaker long-chain logic
- Usually still better than a smaller full-precision 7b model

So the real question is not "is it quantized?" -  The question is: Does a 24b quantized model outperform an 8b full model for your
particular use case?   

The 24b class model will:
- track multi-layer context better
- reason about people with more nuance
- produce less shallow advice
- handle longer structured planning

The tradeoff with a localized system will be:
- run close to VRAM limit
- possibly see slower token generation
- maybe experience small quality degradation vs full precision

```
$ docker exec -it ollama ollama pull qwen3-coder
```
or remove a model
```
$ docker exec -it ollama ollama rm qwen3:14b
```
The new model should appear in the above list. From webui, use the Model
Selector Dropdown to select a model. Or, re-run the docker command to build it
as default model.  

Check the LLM in local container and shell access
```
$ docker exec -it ollama bash
$ ollama run qwen3-coder:30b
```
or
```
$ docker exec -it ollama ollama run qwen3-coder:30b
```

## Ollama Tuning
Possibilities of focussing a LLM on a particular task and context are:
1. Continue Pretraining
  - a huge dataset, i.e. huge amount of GPUs
  - for local setup unrealistic

2. Full Fine-Tuning (all weights change)
  - for 30B models equally unrealistic

3. Parameter-efficient fine-tuning (LoRA / QLoRA)
  - realistic for local setups
  - Retrieval-Augmented Generation (RAG)

### Modelfile: specific for a particular LLM
Find the Modelfile (similar syntax for other LLMs). Here is an example for qwen3-coder-next:latest
```
$ docker run -d --name ollama --network ollama-net --gpus all --shm-size=32g \
	-e OLLAMA_GPU_OVERHEAD=512 \
	-e OLLAMA_NUM_PARALLEL=1 \
	-e OLLAMA_CONTEXT_LENGTH=32768 \
	-e OLLAMA_SCHED_SPREAD=1 \
	-e OLLAMA_MAX_LOADED_MODELS=1 \
	-p 11434:11434 \
	-v ollama-data:/root/.ollama ollama-local

    1503071a4f160bf24786d5c7ad5b3e1e921d580c858ae6aa4c2ce632f09d4c7a

$ docker cp Modelfile ollama:/root/Modelfile
    Successfully copied 2.56kB to ollama:/root/Modelfile

$ docker exec -it ollama ollama create qwen3-coder-32k -f /root/Modelfile
    gathering model components 
    using existing layer sha256:30e51a7cb1cf1333b9e298b90b4c7790fe2572d8736b002482a0ac96328a2ffb 
    using existing layer sha256:7339fa418c9ad3e8e12e74ad0fd26a9cc4be8703f9c110728a992b193be85cb2 
    creating new layer sha256:7c4606d08e6e59c799e29711b3f106183a5fb63f5c07362629b793b1cbe5f34c 
    writing manifest 
    success 
```
