#!/bin/bash
# Install the obsidian-minimal hook into Omarchy and apply the current theme.
#
#   ./install.sh                   symlink the hook, write the snippet now
#   ./install.sh --enable-snippet  also turn the snippet on in every vault whose
#                                  theme is Minimal (close Obsidian first)
#
# The hook is symlinked, not copied, so `git pull` in this checkout updates it.

set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/obsidian-minimal"
hooks="$HOME/.config/omarchy/hooks/theme-set.d"
link="$hooks/obsidian-minimal"

args=()
case "${1:-}" in
  "") ;;
  --enable-snippet) args=(--enable) ;;
  *)
    echo "Usage: $0 [--enable-snippet]" >&2
    exit 2
    ;;
esac

for cmd in jq omarchy-theme-color; do
  if ! command -v "$cmd" >/dev/null; then
    echo "Missing $cmd: this needs Omarchy 4 or later." >&2
    exit 1
  fi
done

if [[ -e $link && ! -L $link ]]; then
  echo "$link exists and is not a symlink; move it away first." >&2
  exit 1
fi

mkdir -p "$hooks"
chmod +x "$src"
ln -sfn "$src" "$link"
echo "Linked $link -> $src"

"$src" "${args[@]}"
echo "Wrote omarchy-minimal.css to the snippets folder of every Obsidian vault."
if (( ${#args[@]} == 0 )); then
  echo "Turn it on once per vault: Settings > Appearance > CSS snippets > omarchy-minimal."
fi
