# code-server-state kit (sbx mixin, v3)

Shares code-server settings and extensions across all sandboxes that use this kit, via a sbx host mount. Per-sandbox state stays inside each sandbox.

## Layout

Host: `~/.local/share/sandboxes/sandboxes/kit-host-mounts/<kit-id>/<path-id>/`

```
shared/User/                 settings.json, keybindings.json, snippets/ ...   (shared)
  History, workspaceStorage,
  globalStorage, caches      -> ~/.local/share/code-server/per-sandbox/*     (per sandbox)
shared/extensions/                                                            (shared)
sandboxes/<name>/User        -> shared/User         (replace with a real dir on the host = private sandbox)
sandboxes/<name>/extensions  -> shared/extensions
```

Sandbox (not persisted, removed by `sbx rm`): `~/.local/share/code-server/per-sandbox/{History,workspaceStorage,globalStorage,caches}`. They start empty at creation; code-server fills them through the symlink chain.

## Design decisions

- **Per-sandbox subdirs are not shared**: `globalStorage` / `workspaceStorage` contain SQLite DBs (`state.vscdb`) that must not be written by several code-servers at once (each sandbox is a separate VM; file locking over the host mount is not reliable). `History` holds copies of project files.
- **Per-sandbox subdirs are not persisted**: caches regenerate, History is covered by git, workspaceStorage only holds tabs/layout/indexes. Persist `globalStorage` per sandbox only if extension logins/licences become annoying.
- **Indirection `sandboxes/<name>/X -> shared/X`** allows opting a single sandbox out of sharing.
- The shared symlinks point to `~/.local/share/code-server/per-sandbox/*`, an absolute path that is the same string in every sandbox but resolves inside each sandbox's own filesystem.
- Host mount is keyed on kit identity + path: a different kit source (local path / Git / registry) gets a new host directory.

## Risks

- An agent in one sandbox can modify shared extensions or `settings.json`; the change reaches all sandboxes and survives `sbx rm`. Host is still protected by the browser boundary (code-server UI runs in the browser).
- Concurrent extension installs from two sandboxes may race on `extensions.json`.
- Audit from the host: `git init` in the host mount dir, commit a baseline, check `git status` / `git diff`.
