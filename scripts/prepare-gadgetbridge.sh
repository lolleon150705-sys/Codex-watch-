#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source_dir="$repo_root/.build/gadgetbridge"
revision=0a56a2c2a2e9c1ceb0b80703bd35b5cb28e5647f
upstream=https://codeberg.org/Freeyourgadget/Gadgetbridge.git
mirror=https://github.com/isarrider/Gadgetbridge.git
patch_file="$repo_root/patches/watch6.patch"
export GIT_TERMINAL_PROMPT=0

if [[ ! -d "$source_dir/.git" ]]; then
    git init --quiet "$source_dir"
fi
if ! git -C "$source_dir" rev-parse --verify HEAD >/dev/null 2>&1; then
    if ! git -C "$source_dir" fetch --quiet --depth=1 --no-tags "$upstream" "$revision"; then
        git -C "$source_dir" fetch --quiet --depth=1 --no-tags "$mirror" "$revision"
    fi
    [[ $(git -C "$source_dir" rev-parse FETCH_HEAD) == "$revision" ]]
    git -C "$source_dir" checkout --quiet --detach "$revision"
fi
if [[ $(git -C "$source_dir" rev-parse HEAD) != "$revision" ]]; then
    printf 'Unexpected Gadgetbridge revision in %s\n' "$source_dir" >&2
    exit 1
fi

if git -C "$source_dir" apply --reverse --check "$patch_file" 2>/dev/null; then
    printf 'Watch 6 patch is already applied in %s\n' "$source_dir"
else
    if ! git -C "$source_dir" apply --check "$patch_file"; then
        printf 'Move the existing checkout at %s aside and run this script again to prepare fresh source.\n' "$source_dir" >&2
        exit 1
    fi
    git -C "$source_dir" apply "$patch_file"
    printf 'Applied Watch 6 patch in %s\n' "$source_dir"
fi
