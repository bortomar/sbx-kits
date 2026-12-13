# sbx-kit-vscodium-state

Docker Sandboxes (`sbx`) mixin kit (v3) that keeps the VSCodium remote server
(`~/.vscodium-server`: server binary, extensions, user data) on the host, so it
survives `sbx rm`.

## How it works

- `com.docker.sandbox/host-mount@1` mounts an sbx-managed host directory at
  `/home/agent/vscodium-state`.
- An install hook (uid 1000) symlinks `~/.vscodium-server` to a per-sandbox
  directory whose `bin/` and `extensions/` point to a shared directory.

The host directory is shared by all sandboxes using this kit. Server builds and
extensions are stored once; per-sandbox state (`data/`, pid/token/log files)
is namespaced by sandbox name. Recreating a sandbox with the same name
reattaches its previous state.

```
~/.local/share/sandboxes/sandboxes/kit-host-mounts/<kit-id>/<path-id>/
├── shared/
│   ├── bin/<commit>/        # VSCodium server builds
│   └── extensions/
└── sandboxes/<sandbox-name>/   # = ~/.vscodium-server
    ├── bin -> shared/bin
    ├── extensions -> shared/extensions
    └── data/
```

Caveats of sharing:

- No locking: installing/removing extensions from two sandboxes at the same
  time may race on `extensions.json`.
- Old server builds accumulate in `shared/bin/` after VSCodium updates; remove
  the ones not matching your current VSCodium commit.

## Usage

Allow this repository as a kit source (keep the prefixes you already use):

```bash
sbx settings set kit.allowedSources '["docker.io/","github.com/docker/","github.com/<user>/"]'
```

```bash
sbx create --name my-project claude \
  --kit "git+https://github.com/<user>/sbx-kit-vscodium-state.git#ref=v1.1.0&dir=vscodium-state" \
  . --clone
```

Combine with `sbx/claude-sessions` to keep Claude Code history as well:

```bash
sbx create --name my-project claude \
  --kit sbx/claude-sessions:latest \
  --kit "git+https://github.com/<user>/sbx-kit-vscodium-state.git#ref=v1.1.0&dir=vscodium-state" \
  . --clone
```

Local checkout:

```bash
sbx create --name my-project claude --kit ./vscodium-state .
```

## Notes

- A different kit source (local path vs. Git URL vs. registry image) gets a
  separate host directory. Move `shared/` and `sandboxes/<sandbox-name>/`
  between them to migrate.
- Stale `.<commit>.pid` / `.<commit>.token` files from a removed sandbox stay on
  the host. Delete them if VSCodium fails to connect after recreating a sandbox.
- Removing a sandbox does not remove its state; delete
  `<kit-id>/<path-id>/sandboxes/<sandbox-name>/` on the host manually.
