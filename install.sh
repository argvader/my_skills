#!/usr/bin/env bash
# Links this repository into an agent's user directory. Never overwrites existing files.
# Usage: ./install.sh [omp|claude]   (default: omp)
set -eu
src="$(cd "$(dirname "$0")" && pwd)"
target="${1:-omp}"

case "$target" in
  omp)    dest="${PI_CODING_AGENT_DIR:-$HOME/.omp/agent}"; values="$dest/RULES.md" ;;
  claude) dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; values="$dest/rules/engineering-values.md" ;;
  *)      echo "Usage: $0 [omp|claude]" >&2; exit 2 ;;
esac
mkdir -p "$dest/skills" "$dest/rules" "$dest/agents"

link() {
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then echo "ok      $2"; return; fi
  if [ -e "$2" ] || [ -L "$2" ]; then echo "SKIPPED $2 (already exists)"; return; fi
  ln -s "$1" "$2"; echo "linked  $2"
}

# Claude Code loads a rule without paths: in every session, so omp-only rules stay out.
supported() { [ "$target" = omp ] || grep -q '^paths:' "$1"; }

link "$src/RULES.md" "$values"
for f in "$src"/rules/*.md; do
  if supported "$f"; then link "$f" "$dest/rules/$(basename "$f")"; fi
done
for f in "$src"/agents/*.md; do link "$f" "$dest/agents/$(basename "$f")"; done
for d in "$src"/skills/*/; do d="${d%/}"; link "$d" "$dest/skills/$(basename "$d")"; done
