# omarchy-obsidian-minimal

Make kepano's [Minimal](https://github.com/kepano/obsidian-minimal) Obsidian theme follow your [Omarchy](https://omarchy.org) theme.

On every `omarchy theme set`, a small hook reads the new theme's colours and writes a CSS snippet, `omarchy-minimal.css`, into every Obsidian vault. Obsidian reloads an enabled snippet when the file changes, so an open vault recolours without a restart, usually about a second after the switch. The hook runs after Omarchy's own app retints, so a switch that plays a wallpaper intro, or the first switch after login, can take several seconds.

Minimal, Minimal Theme Settings and Style Settings are left alone. The snippet only overrides colours. Fonts and layout still come from Minimal.

The same vault under two Omarchy themes, Tokyo Night and Flexoki Light:

![Minimal recoloured by Omarchy's Tokyo Night theme](screenshots/tokyo-night.png)
![Minimal recoloured by Omarchy's Flexoki Light theme](screenshots/flexoki-light.png)

## Install

Requires Omarchy 4 or later, which provides `jq` and `omarchy-theme-color`, and the Minimal theme in your vault.

```bash
git clone https://github.com/corbinheist/omarchy-obsidian-minimal ~/.local/share/omarchy-obsidian-minimal
~/.local/share/omarchy-obsidian-minimal/install.sh
```

`install.sh` symlinks the hook into `~/.config/omarchy/hooks/theme-set.d/` and runs it once to apply the current theme. Because it's a symlink, `git pull` in the checkout updates the hook.

Then, once per vault: **Settings → Appearance → CSS snippets → omarchy-minimal** (on).

Also set **Settings → Appearance → Base color scheme** to **Adapt to system**. Omarchy switches the desktop between light and dark with the theme. The snippet only recolours the matching mode, so a light Omarchy theme recolours Obsidian's light mode.

To have the installer turn the snippet on for you in every vault whose theme is Minimal, close Obsidian and run:

```bash
./install.sh --enable-snippet
```

## Uninstall

```bash
./uninstall.sh
```

This removes the hook and deletes the snippet from every vault. Close Obsidian first, so it doesn't write its old settings back.

## How the colours map

The hook gets the theme's colours from `omarchy-theme-color --all`. That reads both the current `colors.toml` format (`background`, `muted`, `selection`, `mode`, …) and the older one (`color0..15`, `selection_background`).

| Minimal | From the Omarchy theme |
| --- | --- |
| `--bg1` | `background` |
| `--bg2` | `dark_background` |
| `--bg3` | `foreground`, 7% over transparent (hover) |
| `--ui1`, `--ui2`, `--ui3` | `foreground` mixed into `background` at 10%, 17% and 25% (borders) |
| `--tx1` | `foreground` |
| `--tx2`, `--tx4` | `foreground` mixed into `background` at 62% and 80% |
| `--tx3` | `muted` |
| `--ax1`, `--ax3` | `accent` |
| `--ax2` | `accent`, mixed 20% toward `foreground` (hover) |
| `--hl1` | `selection` |
| `--hl2` | `yellow`, 35% over transparent (`==highlights==`) |
| `--sp1` | `background` (text on accent) |
| `--color-red` … `--color-pink`, and their `-rgb` forms | `red`, `orange`, `yellow`, `green`, `cyan`, `blue`, `purple`, `bright_magenta` (callouts, tags, graph) |
| `--color-accent` | `accent` |

The rule is `body.theme-dark.theme-dark.theme-dark` (or `theme-light`). Minimal sets these variables on `<body>` with up to three classes, such as `.theme-light.minimal-flexoki-light.minimal-light-tonal`. The repeated class beats that without `!important`.

## Known gaps

- **Light contrast mode.** Minimal's "contrast" light variant sets its own dark palette directly on the title bar, sidebars and ribbon. Those panels keep Minimal's colours.
- **Black and white variants.** "Dark black" and "light white" in Minimal Theme Settings set `--background-primary` and related variables directly, so those backgrounds stay black or white.
- **Colours from Style Settings.** Colours you set in Style Settings, such as heading colours, still apply.
- **Only the matching mode is recoloured.** If Obsidian is fixed to dark while Omarchy is light, nothing changes. Use **Adapt to system**.

## Prior art and credits

- [Minimal](https://github.com/kepano/obsidian-minimal) by Steph Ango (kepano), whose small set of colour variables makes this possible.
- [sonldv/obsidian-omarchy-theme](https://github.com/sonldv/obsidian-omarchy-theme), a standalone Omarchy theme for Obsidian installed through the same hook mechanism.
- Omarchy itself ships an "Omarchy" Obsidian theme (`omarchy-theme-set-obsidian`). Use it if you don't need Minimal; this repo is for keeping Minimal's look.
- A comment on [nix-community/home-manager#6487](https://github.com/nix-community/home-manager/pull/6487) templates Minimal's colours through Style Settings' `data.json`. This repo writes a snippet instead, because plugin data only loads when Obsidian starts.

## License

MIT
