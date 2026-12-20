# Integration checks on Bazzite

Run these from the repository root in your normal Bazzite terminal. The Work
session could not bind a localhost listener or resolve external tool endpoints.

## Rojo live sync and reversal

1. Make a local place snapshot using the [backup runbook](backup.md). Open the
   intended place `126445305039712` in **Edit** mode. The checked-in Rojo
   allowlist targets that place.
2. If the Rojo toolbar button is missing, install the free **Rojo 7** Studio
   plugin from the Creator Store link in the [Rojo installation guide](https://rojo.space/docs/v7/getting-started/installation/).
   It connects Studio to the installed Rojo CLI. In Vinegar use Studio's
   **Plugins Folder** button if you install the matching release's `.rbxm`
   manually. Keep the repository's place allowlist and ownership settings.
3. Run `make serve` in one terminal and leave it running. In Studio open the
   Rojo plugin, connect to `127.0.0.1:34872`, and inspect the confirmation
   diff before applying. The three `MeanestKid` folders are the expected
   mounts. Cancel if the patch includes changes outside those mounts, except
   for creating their missing parent containers. Verify the banner says
   **Connected** in the **the meanest kid** window and the three folders are
   visible in its Explorer. A network connection alone does not complete the
   initial sync. If they are missing, capture the plugin's status or pending
   confirmation and the exact Studio Output error. In a separate host
   terminal, run `pwd` and `git rev-parse --show-toplevel` from the repository
   where the server was launched to confirm it serves this checkout.
4. In a second terminal, run the following from the repository root.

```bash
(
  set -eu
  probe=$(mktemp --suffix=.luau src/shared/Phase15SyncProbeXXXXXX)
  trap 'rm -f -- "$probe"' EXIT
  printf '%s\n' '--!strict' 'return "phase-1.5 sync probe"' > "$probe"
  printf 'Find the ModuleScript %s in ReplicatedStorage.MeanestKid.\n' "$(basename "$probe" .luau)"
  read -r -p 'Open its source in Studio, verify the marker, then press Enter to remove the probe. ' _
)
git status --short
```

5. With Rojo still connected, confirm the module disappears from Explorer.
   Disconnect Rojo and stop `make serve` with Ctrl+C. The probe is temporary,
   and the Git status should match its pre-test state. Saving to Roblox or
   publishing is outside this check.

## Roblox-specific lint and type checking

Fetch the Roblox type declarations from the same upstream used by the installed
Luau LSP extension. Use the ordinary in-experience API definition set.

```bash
mkdir -p .tooling
curl --fail --location \
  'https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau' \
  --output .tooling/globalTypes.d.luau
selene generate-roblox-std
make check-roblox ROBLOX_TYPES=.tooling/globalTypes.d.luau
```

To exercise a Roblox API in both validators, run this additional probe. It
creates a ModuleScript on disk briefly. Leave Rojo live sync disconnected.

```bash
(
  set -eu
  probe=$(mktemp --suffix=.luau src/shared/Phase15ApiProbeXXXXXX)
  trap 'rm -f -- "$probe"; make sourcemap' EXIT
  printf '%s\n' '--!strict' 'local id: number = game.PlaceId' 'return id' > "$probe"
  make check-roblox ROBLOX_TYPES=.tooling/globalTypes.d.luau
  printf '%s\n' '--!strict' 'local id: string = game.PlaceId' 'return id' > "$probe"
  if luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json \
      --definitions:@roblox=.tooling/globalTypes.d.luau "$probe"; then
    printf '%s\n' 'Expected a type error for assigning PlaceId to a string.' >&2
    exit 1
  fi
)
```

The second analysis should report a number-to-string type mismatch at the
assignment. A missing definitions file, an unknown `game` global or a tool
startup error does not verify the check.

## Wally registry

```bash
GIT_TERMINAL_PROMPT=0 git ls-remote https://github.com/UpliftGames/wally-index HEAD
make registry-check
git status --short
```

Expect a Git HEAD and a Wally search result for `promise`. The search writes
its normal local cache and leaves the manifest and dependency count alone.

## VSCodium Flatpak

```bash
make sourcemap
flatpak run com.vscodium.codium "$PWD"
```

Open `src/shared/ProjectInfo.luau`. Verify the Luau extension is enabled for
the folder, inspect **View → Output → Luau Language Server**, and hover over
`table.freeze`. With Auto Save disabled for the check, type
`local phase15Probe: number = "probe"` above the return. Confirm the number/string
diagnostic appears and undo the edit without saving.

For a sourcemap check, use a new terminal to run `make sourcemap-watch`.
Type this text above the return in the same editor buffer without saving:

```luau
local replicated = game:GetService("ReplicatedStorage")
local phase15Module = replicated.MeanestKid.ProjectInfo
```

Use **Go to Definition** on `ProjectInfo` and confirm it resolves back to the
mapped module in the repository. Undo both lines. On-disk changes should be
empty after this check.

## Studio MCP smoke test

Verified against place `126445305039712`. The edit viewport returned a JPEG.
The inspected runtime services contained no enabled scripts before play.
MCP started Play, reported Client and Server DataModels, and executed a
client-only probe that asserted a running simulation and a local player.
The console returned its marker, and Stop returned Studio to Edit mode.
The probe existed only in the play session.
