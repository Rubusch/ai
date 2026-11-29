#!/bin/sh -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
AGENT_BASE="/data/disk_20T/ai_agents/opencode"
BIN_DIR="${AGENT_BASE}/bin"
CONFIG_DIR="${AGENT_BASE}/config/opencode"

mkdir -p "${BIN_DIR}" "${CONFIG_DIR}/skills" "${HOME}/.local/bin"

## Install opencode binary and move it onto /data/disk_20T/ai_agents/opencode/bin
if [ ! -x "${BIN_DIR}/opencode-bin" ]; then
  if [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
    INSTALL_URL="https://opencode.ai/install"
    curl -fsSL "${INSTALL_URL}" | bash -s -- --no-modify-path
  fi
  mv "${HOME}/.opencode/bin/opencode" "${BIN_DIR}/opencode-bin"
  rmdir "${HOME}/.opencode/bin" "${HOME}/.opencode" 2>/dev/null || true
fi

## Symlink Git-tracked configuration, global rules, and domain skills
[ -f "${SCRIPT_DIR}/opencode.json" ] && ln -sfn "${SCRIPT_DIR}/opencode.json" "${CONFIG_DIR}/opencode.json"
[ -f "${SCRIPT_DIR}/AGENTS.md" ] && ln -sfn "${SCRIPT_DIR}/AGENTS.md" "${CONFIG_DIR}/AGENTS.md"

for existing in "${CONFIG_DIR}"/skills/*.md; do
  [ -L "${existing}" ] && [ ! -e "${existing}" ] && rm -f "${existing}"
done
for skill in "${SCRIPT_DIR}"/skills/*.md; do
  [ -f "${skill}" ] && ln -sfn "${skill}" "${CONFIG_DIR}/skills/$(basename "${skill}")"
done

## Symlink container execution wrappers into /data/disk_20T/ai_agents/opencode/bin
for wrapper in "${SCRIPT_DIR}"/bin/*; do
  if [ -f "${wrapper}" ]; then
    chmod +x "${wrapper}"
    ln -sfn "${wrapper}" "${BIN_DIR}/$(basename "${wrapper}")"
  fi
done

## Create lightweight launcher in ~/.local/bin/opencode
cat << EOF > "${HOME}/.local/bin/opencode"
#!/bin/sh
export XDG_CONFIG_HOME="${AGENT_BASE}/config"
export PATH="${BIN_DIR}:\${PATH}"
exec "${BIN_DIR}/opencode-bin" "\$@"
EOF
chmod +x "${HOME}/.local/bin/opencode"

echo "OpenCode binary installed to ${BIN_DIR}/opencode-bin"
cat << 'EOF'
usage:
$ export PATH="${HOME}/.local/bin:${PATH}"
$ opencode --version
EOF
