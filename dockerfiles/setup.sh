#!/usr/bin/env bash
set -euo pipefail

CLAUDE_UID="$1"
CLAUDE_GID="$2"
DOCKER_GID="$3"

# Create a non-root user for safer execution (align with host UID/GID)
groupadd -g "$CLAUDE_GID" claude || true
useradd -m -u "$CLAUDE_UID" -g "$CLAUDE_GID" claude

# Find the group name for DOCKER_GID and add claude to it
DOCKER_GROUP=$(getent group "$DOCKER_GID" | cut -d: -f1)
usermod -aG "$DOCKER_GROUP" claude

apt-get update
apt-get install -y npm docker.io
rm -rf /var/lib/apt/lists/*

# Install Claude Code for the claude user
su - claude -c "curl -fsSL https://claude.ai/install.sh | bash"
