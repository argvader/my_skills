#!/usr/bin/env bash
# Links this repository into omp's user directory. Never overwrites existing files.
set -eu
src="$(cd "$(dirname "$0")" && pwd)"
dest="${PI_CODING_AGENT_DIR:-$HOME/.omp/agent}"
mkdir -p "$dest/skills" "$dest/rules"

link() {
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then echo "ok      $2"; return; fi
  if [ -e "$2" ] || [ -L "$2" ]; then echo "SKIPPED $2 (already exists)"; return; fi
  ln -s "$1" "$2"; echo "linked  $2"
}

link "$src/RULES.md" "$dest/RULES.md"
for f in "$src"/rules/*.md; do link "$f" "$dest/rules/$(basename "$f")"; done
for d in "$src"/skills/*/; do d="${d%/}"; link "$d" "$dest/skills/$(basename "$d")"; done
