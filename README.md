# The Meanest Kid

Roblox project infrastructure for Bazzite with Roblox Studio running through
Vinegar. The repo contains the Phase 1 scaffold, integration runbooks and a small project metadata
module used by the test harness.

## Start here

Run these commands from the project folder in a Bazzite terminal.

```bash
make versions
make check
```

The installed Rokit tools need to be on the terminal's PATH. On another machine
with Rokit already installed, run `rokit install` to fetch the pinned CLI versions.
The project also uses Git, GNU Make and Python 3. The current scaffold has zero
third-party Wally dependencies.

Open the project folder in VSCodium, then run `make sourcemap` on the host.
For VSCodium Flatpak, run `make sourcemap-watch` from a separate host terminal
during development. The installed Luau Language Server extension uses that map
for Studio instance paths while its Roblox platform provides editor language support.

## Project layout

| Path | Purpose |
| --- | --- |
| `src/client/` | Code for StarterPlayerScripts |
| `src/server/` | Code for ServerScriptService |
| `src/shared/` | Modules and types replicated through ReplicatedStorage |
| `tests/` | Local Luau smoke test and Rojo artifact checks |
| `assets/` | Editable originals and reviewed imports |
| `default.project.json` | Source mappings, ownership settings and place allowlist |
| `AGENTS.md` | Coding and project rules |

Rojo owns the `MeanestKid` folder at each source mount. The cloud place owns the
rest of the scene. The repo targets place `126445305039712` and preserves
unknown children at the DataModel and mapped service levels. A file built by
Rojo contains the mapped source tree. Use your actual Studio place for existing
scene content and assets.

## Validation commands

| Command | Result |
| --- | --- |
| `make check` | Checks formatting, lint, strict Luau typing, Lune smoke test, Wally manifest and Rojo artifact layout. Works offline for the current scaffold. |
| `make format` | Formats Luau sources and tests. |
| `make test` | Runs the local Lune smoke test. Add new Lune tests to this target as the project grows. |
| `make build` | Writes the standalone place to `build/the-meanest-kid.rbxlx`. |
| `make sourcemap` | Regenerates the editor's Rojo sourcemap. |
| `make sourcemap-watch` | Refreshes that map as the Rojo tree changes. |
| `make check-roblox ROBLOX_TYPES=/path/to/globalTypes.d.luau` | Uses Roblox API linting and sourcemap-aware CLI type checking for engine code. |
| `make registry-check` | Searches Wally's registry without adding a package. |
| `make deps` | Runs Wally's registry-backed dependency installation. |

The default lint and type check use plain Luau. For source that calls Roblox APIs,
use the Roblox check above with a readable Luau LSP definitions file and a
network-enabled terminal on the first Selene run to fetch its Roblox API data.
See the [Luau LSP configuration](https://github.com/JohnnyMorganz/luau-lsp/blob/main/editors/README.md)
and [Selene Roblox setup](https://github.com/Kampfkarren/selene/blob/main/docs/src/roblox.md).
If Wally dependencies are added later, commit the generated lockfile and map
each package directory to the appropriate client-visible or server-only service.
Keep package output generated.

## Roblox Studio workflow

1. To inspect the build in isolation, run `make build` and open
   `build/the-meanest-kid.rbxlx` in Studio as a local place. Check the three
   source mounts in Explorer.
2. For a reversible live-sync trial and the remaining editor and tool checks,
   follow the [integration runbook](docs/integration.md).

## Git and asset workflow

Run `git status --short` and inspect the diff before staging. Commit related changes
together after validation. Configure your own Git name and email for future commits.
This repo starts with local history and has no remote. Follow the
[asset workflow](assets/README.md) for production files and import tracking.
Use the [backup and rollback runbook](docs/backup.md) before Studio changes
that need a recoverable source, asset and scene snapshot.

## Phase 1.5 verification

| Capability | Status | Result |
| --- | --- | --- |
| Rojo live sync | Blocked | The plugin and host connection were reported by the user. MCP found none of the three source mounts in the target place and never observed the temporary module. |
| Source edit and reversal through Rojo | Partially verified | Offline Rojo builds reflected the added and removed probe. Live propagation still needs the host check. |
| Roblox-specific Luau and Selene | Blocked | Roblox definitions and API-dump endpoints were unavailable from the session. Plain Luau checks passed. |
| Wally registry | Blocked | The index host did not resolve, including with a writable cache. Manifest validation passed. |
| VSCodium language server | Partially verified | The installed extension's server returned a hover response and strict diagnostic over LSP. Editor UI and Roblox path navigation require the host check. |
| Studio MCP | Verified | Edit screenshot, Play, client probe, console marker and return to Edit. |
| Creative application automation | Partially verified | Installed apps inventoried and programmatic entry points documented. Work session could not launch the Inkscape Flatpak. |
| Asset export and import | Partially verified | Documented repeatable export, review, import and tracking steps. Desktop app export and Studio import remain to be rehearsed. |
| Backup and rollback | Partially verified | Git, asset archive, place fixture and checksum recovery rehearsed. Restore of the live scene snapshot in Studio remains a desktop check. |
| Offline validation | Verified | Formatter, linter, strict Luau, Lune, Wally manifest and Rojo build checks passed. |

## Licensing

No standalone project license was supplied in this snapshot. Existing third-party notices and bundled dependency licenses are retained where present. Do not assume general permission to redistribute or modify the project.
