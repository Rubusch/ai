#!/bin/sh -e
## Usage:
## $./setup.sh [AGENT_BASE_DIR]
## Or:
## $ AGENT_BASE=/custom/path ./setup.sh
## Default fallback: /data/disk_20T/ai_agents/opencode

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEFAULT_AGENT_BASE="/data/disk_20T/ai_agents/opencode"
AGENT_BASE="${1:-${AGENT_BASE:-${DEFAULT_AGENT_BASE}}}"

echo "Installing OpenCode using AGENT_BASE=${AGENT_BASE}"

BIN_DIR="${AGENT_BASE}/bin"
CONFIG_DIR="${AGENT_BASE}/config/opencode"

mkdir -p "${BIN_DIR}" "${CONFIG_DIR}/skills" "${HOME}/.local/bin"

## Install opencode binary and move it into ${BIN_DIR}/opencode-bin
if [ ! -x "${BIN_DIR}/opencode-bin" ]; then
  if [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
    INSTALL_URL="https://opencode.ai/v2/install"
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

## Symlink container execution wrappers into ${BIN_DIR}
for wrapper in "${SCRIPT_DIR}"/bin/*; do
  if [ -f "${wrapper}" ]; then
    target="${BIN_DIR}/$(basename "${wrapper}")"
    if [ "${wrapper}" != "${target}" ] && [ ! -e "${target}" ]; then
      chmod +x "${wrapper}"
      ln -s "${wrapper}" "${target}"
    fi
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
echo "READY."
