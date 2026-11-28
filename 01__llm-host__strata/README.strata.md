# strataLLM

## Build
```
$ docker build -t strata-local .
```

## Setup
```
$ ./setup.sh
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
