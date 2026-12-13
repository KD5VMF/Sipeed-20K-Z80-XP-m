#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build logs tools
while read -r name repo revision; do
  dest="tools/$name"
  echo "$repo @ $revision"
  if [[ ! -d "$dest/.git" ]]; then
    git init -q "$dest"
    git -C "$dest" remote add origin "https://github.com/$repo.git"
  fi
  if ! git -C "$dest" rev-parse --verify HEAD >/dev/null 2>&1; then
    git -C "$dest" fetch -q --depth=1 origin "$revision"
    git -C "$dest" checkout -q --detach "$revision"
  fi
  if [[ $(git -C "$dest" rev-parse HEAD) != "$revision" || -n $(git -C "$dest" status --porcelain) ]]; then
    echo "Unexpected checkout in $dest. Move it aside and retry." >&2
    exit 1
  fi
done <sources.lock
