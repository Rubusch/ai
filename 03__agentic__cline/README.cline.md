# cline
Host CLI Setup + Git-Tracked Config

How to Use Them Without a Local Desktop GUI?
- Option A (Best if you code from a laptop/workstation): Connect to your server via VS Code Remote-SSH—Cline or Roo Code installs inside the remote VS Code server on your Debian host and talks directly to localhost:8001 / localhost:8000 over local loopback with zero latency.
- Option B (100% Browser-Based on Your Server): Run code-server (or OpenVSCode Server) in a Docker container on your host, install the Cline/Roo .vsix extension inside it, and access the full VS Code + Cline/Roo UI from any browser on your LAN (http:||192.168.123.7:8443).

## Build
```
$ ./setup.sh
$ ./setup.strata.sh
```

## Usage
```
$ cd ~/projects/my-zephyr-app
$ cline
```

apply cline in CLI mode
```
$ cline -y "Build the Zephyr project with west build and flash it via ~/bin/lg-exec"
```
