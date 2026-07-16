# claude-container

Shared mise tasks for running Claude Code in a Docker sandbox with docker-out-of-docker support (for testcontainers).

## Usage

Point mise to these tasks in the consuming repo's `mise.toml` or in your global `mise.toml` and set the required env variable:

```toml
task_config.includes = [
    "~/Programming/claude-container"
]

[env]
CLAUDE_DOCKERFILE = "~/Programming/claude-container/dockerfiles/scala.Dockerfile"
```

If you want mise to use tasks from other locations as well you need to include those folders as well. Please read more about it in the [mise docs (task-config-includes)](https://mise.jdx.dev/tasks/task-configuration.html#task-config-includes).

`CLAUDE_DOCKERFILE` can point at a project-specific Dockerfile or one shared across projects (e.g. all Scala projects). The dockerfile's parent folder will be used for the docker build context. See example Dockerfiles in `dockerfiles/`.

## Tasks

- `mise run claude-build` — build the sandbox image
- `mise run claude` — run Claude Code in the sandbox
- `mise run claude-container-shell` — open a shell in the sandbox for debugging
