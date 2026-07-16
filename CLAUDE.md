# claude-container

Shared mise tasks for running Claude Code in a Docker sandbox with docker-out-of-docker support (for testcontainers).

## Usage

Other repos include these tasks via their `mise.toml`:

```toml
task_config.includes = [
    "/Users/peterkementzey/Programming/claude-container"
]
```

The consuming repo must set the `CLAUDE_DOCKERFILE` env var to the path of the `Dockerfile` to build (choose from `dockerfiles/` or make your own) — for example in its `mise.toml`:

```toml
[env]
CLAUDE_DOCKERFILE = ".../claude-container/dockerfiles/scala.Dockerfile"
```

This can point at a project-specific file, or at one file shared across multiple projects (e.g. all Scala projects).

## Tasks

- `mise run claude-build` — Builds the Docker image from `$CLAUDE_DOCKERFILE`, tagged as `claude-code:<project-name>`.
- `mise run claude` — Runs Claude Code inside the container with `--dangerously-skip-permissions`.
- `mise run claude-container-shell` — Opens an interactive shell in the container for debugging.

## Conventions

- **Project name**: derived from `basename "$MISE_ORIGINAL_CWD"` of the invoking repo. These are shared tasks pulled in via `task_config.includes`, so mise runs them with cwd set to the task's own `config_root`, not the consuming repo — `$MISE_ORIGINAL_CWD` (the directory mise was actually invoked from) is used instead of `$PWD` everywhere the invoking repo's path is needed.
- **Image tag**: `claude-code:<project-name>` (one image per project, not shared).
- **Dockerfile path**: `$CLAUDE_DOCKERFILE` env var, required — set it in the consuming repo's `mise.toml`, pointing at a project-specific or shared Dockerfile.
- **Build context**: the parent directory of `$CLAUDE_DOCKERFILE`, not the invoking repo — so a shared Dockerfile can't `COPY`/`ADD` files from the consuming repo.
- **Claude config**: stored on host at `~/.claude-sandbox/<project-name>/`, mounted as `/claude` in the container.
- **Workspace**: the repo root is mounted at `/workspace` inside the container.
- **Docker socket**: mounted for docker-out-of-docker (testcontainers support).
