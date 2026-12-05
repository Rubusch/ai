# - Reference: https://github.com/open-webui/oikb

## Build
```
$ docker build -t oikb-local .
```

## Setup
```
$ ./setup.sh
```

## Misc
### WebUI
1. **Create Knowledge Bases in Open WebUI:**
   - Go to **Workspace → Knowledge → + New Knowledge** and create `OpenWebUI-Docs`, `OpenCode-Docs`, and `Local-Notes`.
   - Copy each Knowledge Base's `<kb-id>` UUID from the browser URL (`.../knowledge/<kb-id>`).
2. Turn On API Keys Globally (Admin)
   - Click your profile icon (bottom-left) and open Admin Panel → Settings → Authentication (or General, depending on your Open WebUI version).
   - Find the API Keys toggle, switch it On, and click Save.
3. **Generate an Open WebUI API Key:**
   - Click your profile icon (bottom-left) → **Settings → Account → API Keys** → **Create new secret key**.
4. **Populate Secrets & Config on AI PC:**
   - Run `./setup.sh` once to generate `/data/disk_20T/ai_models/oikb/.env` and `.oikb.yaml`.
   - Add your `OPEN_WEBUI_API_KEY` to `.env` (and optionally a `GITHUB_TOKEN` to avoid GitHub rate limits).
   - Paste the `<kb-id>` UUIDs into `.oikb.yaml`.
   - Re-run `./setup.sh`.
6. Clone docs from github.com repo
   ```
   $ mkdir -p /data/disk_20T/ai_models/oikb/repos
   $ cd /data/disk_20T/ai_models/oikb/repos

   $ git clone --depth 1 https://github.com/open-webui/docs.git openwebui-docs
   $ git clone --depth 1 https://github.com/anomalyco/opencode.git opencode
   ```
5. **Validate & Trigger First Sync:**
   ```bash
   docker exec oikb oikb validate
   docker exec oikb oikb sync --name openwebui-docs
   docker exec oikb oikb sync --name opencode-docs
   ```

### WebUI
- **Attach Knowledge to Chats:** Type `#` in any chat input bar to reference `#OpenWebUI-Docs` or `#OpenCode-Docs` on demand without bloating every conversation.
- **Optional Tool Server Integration:** Register `http://oikb:8080` (with `OIKB_API_KEY` from `.env`)
- In your Open WebUI build, it lives under Admin Panel → Settings → Integrations → Tools → External Tool Servers, and your modal settings match what oikb expects:
• Type: OpenAPI
• Name: oikb
• URL: http://oikb:8080
• Auth: Bearer + your OIKB_API_KEY from /data/disk_20T/ai_models/oikb/.env
- **Status & Health Check:** `http://192.168.123.7:8084/` and `http://192.168.123.7:8084/health`

### New Document Project: Setting Up `project_foo` (One-Time Setup)
Because `/data/disk_20T/ai_models/oikb/sources` is already bind-mounted into the container as `/sources`, you do not even need to touch `setup.sh` or rebuild anything:
#### Create the folder & Knowledge Base:
	• Create `/data/disk_20T/ai_models/oikb/sources/project_foo` on your AI PC.
	• Create a new `Knowledge Base Project-Foo` in Open WebUI and copy its <kb-id> UUID.
#### Add it to `/data/disk_20T/ai_models/oikb/.oikb.yaml`:
(Tip: Override interval: 5m on your local project so changes sync every 5 minutes instead of waiting 6 hours like the GitHub docs.)yaml
  - name: `project-foo`
  - source: `/sources/project_foo`
  - kb-id: `<paste-project-foo-kb-uuid>`
  - interval: `5m`
  - filter:
  ```
      exclude:
        - "**/.git/**"
        - "**/.DS_Store"
  ```
  - Reload the daemon once:bash
  ```
  $ docker restart oikb
  ```
#### Copying New Files Into `project_foo` Later (Zero Commands Needed)
Once project-foo is registered in `.oikb.yaml`, you do not need to run any Docker commands or restart anything when you add, edit, or delete files inside `/data/disk_20T/ai_models/oikb/sources/project_foo`:
- Automatic Sync: Every 5 minutes (or whatever interval you set), the running oikb daemon scans `/sources/project_foo`, detects new or modified files via SHA-256 checksums, and uploads them to Open WebUI automatically.
- Instant Sync (Optional — only if you don't want to wait 5 minutes):
  • Ask Qwen directly in Open WebUI chat (with the oikb tool enabled): "Sync project-foo now."
  • Or run: `docker exec oikb oikb sync --name project-foo`

### github repos
- IMPORTANT: go to `/data/disk_20T/ai_models/oikb/repos` and `git pull` from time to time, to update the documentation!
