# deadbolt (container packaging)

Container image for [anomalyco/deadbolt](https://github.com/anomalyco/deadbolt) —
the headless Rust CLI and its daemon, built from a pinned upstream commit.

Upstream publishes no image. This repo exists so Coolify can run a Deadbolt
device (vault peer) on a server without a Rust toolchain on the host.

- Image: `ghcr.io/simpros/deadbolt:<upstream-sha12>` (immutable) and `:dev` (moves).
- No listening TCP port: the daemon speaks over a Unix socket in
  `$XDG_RUNTIME_DIR` and syncs peer-to-peer over iroh (outbound UDP/QUIC).
- State: `/data` (`DEADBOLT_HOME`), including `XDG_STATE_HOME=/data/.state`.
- Runs as uid 10001, no shell. `CMD deadbolt daemon`.

## First run inside the container

Create a vault (headless — the passphrase comes from the environment):

```sh
docker exec -e DEADBOLT_PASSPHRASE='…' <container> deadbolt init --json
```

Or join an existing vault from a device you already have:

```sh
docker exec <container> deadbolt join --device-name prod-1   # prints a code
# approve the code on your other device, then the passphrase comes from
# DEADBOLT_PASSPHRASE (set it on the exec, or on the container env)
```

Agent use, without a network listener at all: `docker exec -i <container>
deadbolt mcp` (metadata-only MCP over stdio).

## Builds

`.github/workflows/image.yml` resolves upstream `dev` to a commit and tags the
push with that commit. `workflow_dispatch` takes any upstream ref.

Upstream is MIT licensed; the packaging files here are MIT as well.
