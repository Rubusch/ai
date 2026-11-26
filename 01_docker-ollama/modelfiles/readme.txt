Modelfile Usage

this file is not automatically applied, to use it, do the following
$ docker cp qwen3-coder-32k.Modelfile ollama:/root/Modelfile
$ docker exec -it ollama ollama create qwen3-coder-32k -f /root/Modelfile
