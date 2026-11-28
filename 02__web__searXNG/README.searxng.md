# SearXNG
web browsing MCP service

## Build
```
$ docker build -t searxng-local .
```

## Setup
```
$ ./setup.sh
```

## Usage
start
```
$ docker start searxng
```

stop
```
$ docker stop searxng
```

## Misc
### OpenHands via MCP
Add SearXNG to OpenHands (Settings → MCP)
- Open http://192.168.123.7:3001 in your browser.
- Click the Settings (gear icon) in the bottom-left sidebar → MCP.
- Click the gold Add Server button in the top-right corner and fill in:
	• Server Type: `STDIO` (stdio)
	• Name: `searxng`
	• Command: `npx`
	• Arguments: `-y, mcp-searxng`
	• Environment Variables: `SEARXNG_URL=http://192.168.123.7:8082`

Alternatively use an Agent.md skill and/or prompt searching and accessing the searxng container.
