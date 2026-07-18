#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y npm docker.io curl ca-certificates
rm -rf /var/lib/apt/lists/*

# Install Claude Code once, system-wide, so it is on PATH for any runtime UID.
# The installer drops a self-contained binary under $HOME/.local; we point HOME
# at a fixed shared location and make it world-readable/executable. Auto-update
# is disabled because the runtime user cannot write to this root-owned dir
# (update instead by rebuilding the image).
export HOME=/opt/claude
mkdir -p "$HOME"
curl -fsSL https://claude.ai/install.sh | bash
chmod -R a+rX "$HOME"

# Provide a writable HOME for the (arbitrary) runtime user. Owned by group 0 and
# group-writable, so any user launched with `--group-add 0` can write here for
# caches/scratch. Persistent config lives elsewhere via CLAUDE_CONFIG_DIR.
mkdir -p /home/claude
chown root:0 /home/claude
chmod 775 /home/claude
