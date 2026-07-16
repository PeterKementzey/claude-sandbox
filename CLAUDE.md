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

- `mise run claude-build` — Builds the Docker image from `$CLAUDE_DOCKERFILE`, tagged as `claude-code:<image-name>`.
- `mise run claude` — Runs Claude Code inside the container with `--dangerously-skip-permissions`.
- `mise run claude-container-shell` — Opens an interactive shell in the container for debugging.

## Conventions

- **Project name**: derived from `basename "$MISE_ORIGINAL_CWD"` of the invoking repo. These are shared tasks pulled in via `task_config.includes`, so mise runs them with cwd set to the task's own `config_root`, not the consuming repo — `$MISE_ORIGINAL_CWD` (the directory mise was actually invoked from) is used instead of `$PWD` everywhere the invoking repo's path is needed. Used only for the per-project workspace path inside the container.
- **Image name**: derived from `basename "$CLAUDE_DOCKERFILE" .Dockerfile` (e.g. `scala.Dockerfile` → `scala`). Keyed off the Dockerfile, not the project, so every project pointing at the same Dockerfile shares one image.
- **Image tag**: `claude-code:<image-name>` (one image per Dockerfile, shared across projects that use it).
- **Dockerfile path**: `$CLAUDE_DOCKERFILE` env var, required by all tasks — set it in the consuming repo's `mise.toml`, pointing at a project-specific or shared Dockerfile.
- **Build context**: the parent directory of `$CLAUDE_DOCKERFILE`, not the invoking repo — so a shared Dockerfile can't `COPY`/`ADD` files from the consuming repo.
- **Claude config**: stored on host at `~/.claude-sandbox/`, mounted as `/claude` in the container. A single config shared by every project and image, so you log in once. Claude Code keys its per-directory state (history, permissions, transcripts) by the absolute working-directory path, so distinct workspace paths keep that state separate even though the config is shared — including across containers running concurrently.
- **Workspace**: the repo root is mounted at `/workspace/<project-name>` inside the container, and Claude runs with that as its working directory. The per-project path keeps Claude Code's per-directory state distinct within the shared config.
- **Docker socket**: mounted for docker-out-of-docker (testcontainers support).
- **Shared setup logic**: `dockerfiles/setup.sh` holds the user/group creation, docker-group wiring, apt installs, and Claude Code install shared by every Dockerfile in `dockerfiles/`. Each Dockerfile `COPY`s and runs it — this only works for Dockerfiles that live in `dockerfiles/`, since the build context is that directory (see above). A custom Dockerfile placed elsewhere needs its own equivalent setup or must live alongside a copy of the script.
