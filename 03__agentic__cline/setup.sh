#!/bin/sh -e

# Install or update Cline CLI globally (requires Node.js 20+)
npm install -g cline

# Ensure Cline config directory exists and copy/link your default local profile
mkdir -p "${HOME}/.cline"
echo "Cline CLI installed. Run 'cline config' or use the helper below to point to your active local backend."
