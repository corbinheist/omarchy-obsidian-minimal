#!/bin/bash
# Remove the obsidian-minimal hook and its snippet from every Obsidian vault.
# Close Obsidian first: a running Obsidian may write appearance.json back.

set -euo pipefail

link="$HOME/.config/omarchy/hooks/theme-set.d/obsidian-minimal"
vaults_json="${XDG_CONFIG_HOME:-$HOME/.config}/obsidian/obsidian.json"
snippet="omarchy-minimal"

if [[ -L $link ]]; then
  rm -f "$link"
  echo "Removed $link"
fi

[[ -f $vaults_json ]] || exit 0

jq -r '.vaults // {} | .[] | .path // empty' "$vaults_json" 2>/dev/null |
  while IFS= read -r vault; do
    [[ -d $vault/.obsidian ]] || continue

    if [[ -f $vault/.obsidian/snippets/$snippet.css ]]; then
      rm -f "$vault/.obsidian/snippets/$snippet.css"
      echo "Removed the snippet from $vault"
    fi

    appearance="$vault/.obsidian/appearance.json"
    [[ -f $appearance ]] || continue
    jq -e --arg s "$snippet" '(.enabledCssSnippets // []) | index($s)' "$appearance" >/dev/null 2>&1 || continue
    tmp=$(mktemp "$vault/.obsidian/.appearance.XXXXXX")
    if jq --arg s "$snippet" '.enabledCssSnippets -= [$s]' "$appearance" >"$tmp" &&
      chmod --reference="$appearance" "$tmp" && mv -f "$tmp" "$appearance"; then
      echo "Turned the snippet off in $vault"
    else
      rm -f "$tmp"
    fi
  done || true
