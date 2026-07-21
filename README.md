# Claude Sandbox

Shared [mise](https://mise.jdx.dev/) tasks for running Claude Code in a Docker sandbox with docker-out-of-docker support (for testcontainers). Tested on macOS. I recommend using Ghostty terminal because the default Apple terminal does not support some standard APIs that Claude uses.

## How it works

The mise tasks defined in this project create a Docker image per Dockerfile (the image tag is the Dockerfile's basename, e.g. `scala.Dockerfile` → `claude-code:scala`). Then you can run Claude Code in a container from that image, with the current working directory mounted into the container at `/workspace/$PROJECT_NAME`, and a single config folder (to persist login, etc) is mounted from `~/.claude-sandbox`. If you have multiple projects pointing at the same Dockerfile they will share the image, but not the container of course. For this reason I do not recommend having multiple disticnt Dockerfiles with the same name in different projects.

The same claude config folder is mounted in every container, so logging in, etc only has to be done once. Each project is mounted at `/workspace/$PROJECT_NAME` path in its container. Since these are different it enables Claude Code to track per-project state by path. This also means containers can run concurrently against the shared config without clobbering each other's state.

## Usage

Point mise to these tasks in the consuming repo's `mise.toml` or in your global `mise.toml` and set the required env variable for the Dockerfile. For example:

*mise.toml*

```toml
# replace $REPO_ROOT with the actual path of your copy of the repo
task_config.includes = [
    "$REPO_ROOT/claude-sandbox/mise-tasks"
]

env.CLAUDE_DOCKERFILE = "$REPO_ROOT/claude-sandbox/dockerfiles/scala.Dockerfile"
# if you create a custom image use this naming convention
# for the Dockerfile ($BUILD_CONTEXT/image-name.Dockerfile)
```

*This settings removes the default paths for mise tasks. If you want mise to use other mise tasks from other locations you need to re-add them. Please read more about this in the [mise docs (task-config-includes)](https://mise.jdx.dev/tasks/task-configuration.html#task-config-includes).*

`CLAUDE_DOCKERFILE` can point at a project-specific Dockerfile or one shared across projects (e.g. all Scala projects). The dockerfile's parent folder will be used for the docker build context. See example Dockerfiles in `dockerfiles/`.

## Tasks

- `mise run claude-build` — build the sandbox image
- `mise run claude` — run Claude Code in the sandbox
- `mise run claude-container-shell` — open a shell in the sandbox for debugging

## Logging in

Claude Code logs in via the browser. From the sandbox it's unable to open the browser, but (as the TUI suggests) you can press `c` to copy the login link and paste it into the browser.
