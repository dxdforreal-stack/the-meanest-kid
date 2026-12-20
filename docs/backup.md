# Backup and rollback

Take a snapshot before the first live Rojo sync, before a large asset import,
and before changes that affect both code and the Studio scene.

## Create and verify a snapshot

1. Save open creative projects to the project asset folders. Commit source
   changes and finish or pause asset edits during the snapshot.
2. In the intended Studio place, use **File → Save to File** (or
   **Download a Copy**) to put a local `.rbxl` or `.rbxlx` in a backup directory.
   Prefer Save to File to capture the current working scene. Close any dialogs
   before recording the file path.
3. From the repo folder, run the script against the local place file.

```bash
mkdir -p "$HOME/RobloxBackups"
./scripts/backup.sh "$HOME/RobloxBackups" "$HOME/RobloxBackups/the-meanest-kid.rbxl"
```

The script prints the new snapshot directory. It contains a Git bundle for
the committed source and refs, the exact source commit, a tarball of the
working asset tree, the Studio scene, and SHA-256 checksums. Files outside
the repo's `assets/` directory require their own backup if used as source art.
Roblox account assets, moderation state, permissions and DataStores live
outside the snapshot. Keep a second copy on a separate disk when available.

## Rehearse a restore

Run this against the snapshot directory printed by the script.

```bash
cd /absolute/path/to/snapshot
sha256sum -c SHA256SUMS
restore_dir=$(mktemp -d)
git clone ./source.bundle "$restore_dir/source"
git -C "$restore_dir/source" switch --detach "$(cat source-commit.txt)"
git -C "$restore_dir/source" remote remove origin
mkdir "$restore_dir/asset-snapshot"
tar -xzf assets.tar.gz -C "$restore_dir/asset-snapshot"
make -C "$restore_dir/source" check
printf '%s\n' "$restore_dir"
```

Review the restored asset snapshot alongside the Git checkout. Open the copied
place file in Studio as a separate local place with Rojo disconnected. Confirm
that Explorer and the scene match the intended snapshot and verify referenced
assets still load under the intended experience owner.

## Roll back a bad change

- For a committed source change, disconnect Rojo, run
  `git revert <bad-commit>`, inspect the new commit, run `make check`, and
  review the next Rojo patch before applying it.
- For a scene change, work from a duplicate of the verified local place
  snapshot. Recover selected objects by comparing that copy with the current
  scene. Keep both scene files until the recovered version passes inspection.
- For an asset, restore its editable source from Git or the asset snapshot
  and compare its reviewed export and recorded asset ID with the live
  reference before replacing either.
