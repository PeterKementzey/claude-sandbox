FROM sbtscala/scala-sbt:eclipse-temurin-21.0.8_9_1.12.0_2.13.18

ARG CLAUDE_UID=1000
ARG CLAUDE_GID=1000
ARG DOCKER_GID=20

USER root
# Create a non-root user for safer execution (align with host UID/GID)
RUN groupadd -g "$CLAUDE_GID" claude || true \
    && useradd -m -u "$CLAUDE_UID" -g "$CLAUDE_GID" claude \
    # Find the group name for DOCKER_GID and add claude to it
    && DOCKER_GROUP=$(getent group "$DOCKER_GID" | cut -d: -f1) \
    && usermod -aG "$DOCKER_GROUP" claude \
    && apt-get update \
    && apt-get install -y npm docker.io \
    && rm -rf /var/lib/apt/lists/*

# Switch to non-root user
USER claude

ENV HOME=/home/claude
ENV PATH=/home/claude/.local/bin:$PATH

WORKDIR /workspace

# Install Claude code for the claude user
RUN curl -fsSL https://claude.ai/install.sh | bash

ENTRYPOINT ["claude"]
