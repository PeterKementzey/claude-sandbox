FROM sbtscala/scala-sbt:eclipse-temurin-21.0.8_9_1.12.0_2.13.18

ARG CLAUDE_UID=1000
ARG CLAUDE_GID=1000
ARG DOCKER_GID=20

USER root
COPY setup.sh /tmp/setup.sh
RUN chmod +x /tmp/setup.sh && /tmp/setup.sh "$CLAUDE_UID" "$CLAUDE_GID" "$DOCKER_GID" && rm /tmp/setup.sh

# Switch to non-root user
USER claude

ENV HOME=/home/claude
ENV PATH=/home/claude/.local/bin:$PATH

ENTRYPOINT ["claude"]
