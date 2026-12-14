#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/skills/use-hln-api"

if [[ ! -f "$SRC/SKILL.md" ]]; then
  echo "Missing canonical skill at $SRC/SKILL.md" >&2
  exit 1
fi

# Hermes plugin wrapper sanity check (plugin.yaml name must match the skill dir)
if [[ -f "$ROOT/plugin.yaml" ]]; then
  plugin_name="$(sed -n 's/^name:[[:space:]]*//p' "$ROOT/plugin.yaml" | head -1)"
  if [[ "$plugin_name" != "use-hln-api" || ! -f "$ROOT/__init__.py" ]]; then
    echo "Hermes plugin wrapper out of shape: plugin.yaml name='$plugin_name', __init__.py present=$([[ -f "$ROOT/__init__.py" ]] && echo yes || echo no)" >&2
    exit 1
  fi
fi

if diff -q "$SRC/SKILL.md" "$ROOT/SKILL.md" >/dev/null 2>&1 \
  && diff -qr "$SRC/references" "$ROOT/references" >/dev/null 2>&1; then
  echo "Codex root files are already in sync with skills/use-hln-api/"
  exit 0
fi

rm -rf "$ROOT/references"
mkdir -p "$ROOT/references"

cp "$SRC/SKILL.md" "$ROOT/SKILL.md"
cp -R "$SRC/references/." "$ROOT/references/"

echo "Synced Codex root files from skills/use-hln-api/"
