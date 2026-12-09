# AGENTS.md

## What this repo is

Dotfile collection for a Linux **Wayland** desktop (Qtile WM + Zsh + app configs). Not a software project — no build, test, or lint steps. `README.md` (and `README.es.md`) is partly stale: it describes an X11 setup (xrandr, feh, sxhkd) that the scripts no longer use. Trust the scripts over the README.

## Key paths

| Path | Purpose |
|------|---------|
| `.config/qtile/config.py` | Qtile entry point; only wires hooks + imports `settings/` modules |
| `.config/qtile/config.json` | Active theme name + workspace `groups` (window-matching rules) |
| `.config/qtile/autostart.sh` | Runs on `startup_once`: env vars, then starts `qtile-session.service` |
| `.config/qtile/complete.sh` | Runs on `startup_complete`: wallpaper, swhkd, cliphist, dunst, kitty, version check |
| `.config/qtile/settings/` | Python modules: keys, groups, layouts, widgets, screens, theme |
| `.config/qtile/themes/` | Theme **directories** (`colors.json` + `dunstrc`) and single-file `*.json` themes |
| `.config/qtile/config_glass.py` | Unused alternate config — nothing references it |
| `.config/systemd/user/` | User units (`qtile-session.service`, `hotkey.service`) the session starts |
| `.config/km/scripts/` | Executable helper scripts (theme-selector, powermenu, swhkd/swhks, …) |
| `config.json` (repo root) | **Package lists** for INSTALL.sh (`dnf_requirements` + `brew_requirements`) — not a theme file; easy to confuse with `.config/qtile/config.json` |
| `.zshrc` | Zsh config with aliases, prompt, completions |
| `INSTALL.sh` | Fedora/dnf installer — see caveat below |

## Session startup flow

- `config.py` hooks: `startup_once` → `autostart.sh`, `startup_complete` → `complete.sh`.
- `autostart.sh` does **not** launch apps; it exports XDG env vars and runs `systemctl --user start qtile-session.service`.
- `complete.sh` is the real launcher: `swaybg` (wallpaper), `swhkd -c sxhkdrc`, `swhks`, cliphist watchers, `dunst -config themes/$THEME/dunstrc`, `kitty`. It restarts `xdg-desktop-portal-wlr` / `xdg-desktop-portal`.
- This is Wayland: grim/slurp/swaybg/wlr tools. `sxhkdrc` filename is kept but the binary used is **swhkd**.

## Theme system

- Active theme: `.config/qtile/config.json` → `{"theme": "nord", "groups": [...]}` (currently `nord`).
- Loader: `settings/theme.py:load_theme()` reads `themes/<name>/colors.json` and **raises** if missing — so only directory themes work. The single-file themes (`cyberpunk.json`, `dracula.json`, …) are not loadable as-is.
- `km/scripts/theme-selector` is the single switch: it rewrites rofi/eww/kitty defaults, `.config/qtile/config.json`, Firefox `theme.css`, `~/.icons/km/` SVGs, and `~/.config/km/.wallpaper`, then `qtile cmd-obj -o cmd -f reload_config`. Wallpaper paths are hardcoded per-theme in its `case` block — new themes need an entry there.
- Generated files, all gitignored: `.config/{kitty/themes/default.conf,rofi/themes/default.rasi,eww/colors.scss,km/.wallpaper}`, `firefox/chrome/theme.css`, `**/__pycache__/`.
- `~/.config/km/.wallpaper` is read by `complete.sh` on every start but only written by theme-selector (or the commented-out installer) — it may not exist on a fresh clone.

## Version check

`.config/qtile/VERSION` (currently `0.0.4`) is compared by `complete.sh` against the raw file on GitHub `main`. Bumping VERSION in a merged commit is what triggers the "update pending" notification for users.

## Installation

`./INSTALL.sh` — reads package lists from root `config.json`, installs jq if missing, enables COPRs (lazygit, qtile), installs via dnf + homebrew. **Caveat:** as currently written, the call to `install_with_dnf` and all config copy/symlink logic are commented out — the script only bootstraps jq and defines functions. It also has a `prinf` typo in `install_with_dnf`. Do not assume it deploys anything; check the script before documenting or extending it.

## Conventions

- `config.py` imports `settings.*` as a top-level package (`from settings.keys import ...`), so `settings/` must stay a direct child of `.config/qtile/` — that dir must be on `sys.path` (Qtile adds its config dir).
- Shell scripts assume XDG paths (`~/.config/km`, `~/.config/qtile`) and jq being installed.
- Commits use conventional-commit style with scopes: `feat(qtile): ...`, `feat(zellij): ...`.
- No test suite; for a quick sanity check of the Python: `python3 -m py_compile .config/qtile/config.py .config/qtile/settings/*.py` (syntax only — it does not verify Qtile runtime behavior).
