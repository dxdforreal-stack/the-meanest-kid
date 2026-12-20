#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    printf 'Usage: %s BACKUP_DIRECTORY STUDIO_PLACE.rbxl[x]\n' "$0" >&2
    exit 2
fi

parent=$(realpath -e -- "$1")
place=$(realpath -e -- "$2")
root=$(git -C "$(dirname -- "$0")" rev-parse --show-toplevel)
case "$parent/" in
    "$root/"*) printf 'Choose a backup directory outside the repo.\n' >&2; exit 2 ;;
esac
case "$place" in
    *.rbxl|*.rbxlx) [[ -f "$place" && -s "$place" ]] ;;
    *) printf 'Provide a local Studio .rbxl or .rbxlx snapshot.\n' >&2; exit 2 ;;
esac

cd "$root"
if [[ -n "$(git status --porcelain --untracked-files=all -- . ':(exclude)assets')" ]]; then
    printf 'Commit source changes before backing up. Asset working files are captured separately.\n' >&2
    exit 1
fi

snapshot=$(mktemp -d -- "$parent/the-meanest-kid-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
trap 'printf "Incomplete backup at %s\n" "$snapshot" >&2' ERR

git rev-parse HEAD > "$snapshot/source-commit.txt"
git bundle create "$snapshot/source.bundle" --all HEAD
git bundle verify "$snapshot/source.bundle"
tar -czf "$snapshot/assets.tar.gz" -C "$root" assets
cp -- "$place" "$snapshot/place.${place##*.}"

(
    cd "$snapshot"
    sha256sum source-commit.txt source.bundle assets.tar.gz place.rbxl* > SHA256SUMS
    sha256sum -c SHA256SUMS
)
printf '%s\n' "$snapshot"
