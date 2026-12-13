# CLAUDE.md

Dotfiles for two machines:

- **Omarchy (Arch + Hyprland) PC**: everything outside `macos/`. The "folio" rice is a Quickshell shell (`.config/quickshell/folio`), ported from seg6/dotfiles. `./sync` copies live config → repo.
- **MacBook Pro 14" M5 (Mac17,2), macOS 26 Tahoe, notch**: everything in `macos/`, at the same paths as under `~`. `./macos/sync` copies live config → repo; its `files=()` list is the source of truth for what's tracked. Omarchy/Asahi can't run on M5 bare metal yet (checked Dec 2026), so the Mac imitates folio instead.

## Rules

- **Never add `Co-Authored-By` or any Claude attribution to commits or PRs.** Commits are authored as the user, with plain messages.
- Edit the **live** files in `~` first, then run `./macos/sync`, then commit and push. Never edit only the repo copy.
- SIP is **enabled**. Don't suggest anything that needs the yabai scripting addition (space focus/create, window opacity) unless the user decides to turn SIP off.
- macOS rounds every normal window's corners (no setting; only SIP-off injection hacks change it). The fix is `.local/bin/folio-wallpaper`: a solid `#0d0d0e` desktop so the corners blend in (the user agreed, Dec 14; previous wallpaper was `~/Downloads/windows-xp-bliss-…-hd-wallpaper.png`). AppleScript `set picture` silently does nothing on macOS 26; the script uses NSWorkspace via folio-mac's PyObjC, per desk.
- Dock and menu bar both auto-hide. The native menu bar is fully disabled with `yabai -m config menubar_opacity 0.0` (works without SIP). Don't add shortcuts that reveal it: the user wants it never visible.

## Palette (folio, from `.config/quickshell/folio/Theme.qml`)

bg `#0d0d0e` · fg `#e6e1d5` · dim `#8b877d` · faint `#343330` · signal `#ff4a2b`.
Fonts: Departure Mono (bars), Fantasque Sans Mono + JetBrainsMono Nerd Font (kitty). Bar text is UPPERCASE.

## Mac stack

| piece | config | notes |
|---|---|---|
| kitty | `.config/kitty/kitty.conf`, `folio-theme.conf` | every window runs `tmux new -A -s main` |
| tmux | `.config/tmux/tmux.conf` | prefix `Ctrl+Space`; `Ctrl+hjkl` = panes + nvim splits (vim-tmux-navigator); `Alt+1-9` windows (creates the window if missing); popups: `o` sesh, `g` lazygit, `e` yazi (also `alt y`, no prefix), `b` btop, `f` fastfetch, `n` notes (nvim in `~/Documents/notes`), `s` scratch session (same key closes it); `w` window tree, `<`/`>` move window. Right status = `PREFIX` while held (date/time is in the bottom bar). Window names: program, or folder for a shell; Claude Code (process named after its version) shows as `claude`. Plugins via TPM in `~/.config/tmux/plugins` (not tracked: on a new Mac `git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm`, then prefix `I`): resurrect + continuum save every 15 min and auto-restore, Claude restored with `claude --continue`. `allow-passthrough on` for yazi image previews |
| yabai | `.yabairc` | bsp, gaps 8, `external_bar all:38:30`, signals trigger `sketchybar --trigger window_change` |
| skhd | `.skhdrc` | `alt` = WM modifier (alt-hjkl focus is taken here, so tmux uses Ctrl) |
| borders | started from `.yabairc` | folio: every window faint `#343330`, focused too (the user found accent `#e6e1d5` and dim `#8b877d` too loud), square, width 2, hidpi |
| top bar | `.config/sketchybar/sketchybarrc` + `plugins/` | port of folio `TopLine.qml` |
| bottom bar | `.config/sketchybar/bottomrc` | date + time, bottom-left (folio `BottomLine.qml`) |
| folio-mac | `.config/folio-mac/` (`main.py`, `qml/`), `.local/bin/folioctl`, `Library/LaunchAgents/com.user.folio-mac.plist` | Quickshell stand-in: PySide6 host running ported folio QML. See below |
| nvim | `.config/nvim/` (LazyVim) | folio via aether (`lua/plugins/theme.lua`, palette copied from Omarchy's `themes/folio/colors.toml`, as Omarchy 4 generates it), transparent bg, plus Omarchy's lualine-transparent, black-hole dashboard, no news, no scroll animation, `relativenumber` and autoformat off. Omarchy's `remote_clipboard.lua` is Linux-only and not ported. Keep the palette in step if folio's `colors.toml` changes |
| home desk | `.local/bin/home-desk` | port of Omarchy's `home-desk`, but as tmux window 1 (on the Mac the user's "spaces" are tmux windows): Afterglow top-left, **btop** bottom-left, **yazi** right (the user chose btop and yazi over Omarchy's fastfetch and terminal, Dec 13); half and half both ways. Quitting yazi leaves a shell in the folder it showed (`--cwd-file`, like `y`). Panes carry `@role` music/stats/files, the window `@home-desk 1`. Rerunning only goes there and reopens missing panes; a lone Afterglow already in window 1 is kept, any other window 1 is moved to a free index (nothing killed). Open with tmux prefix `h`; `alt m` (`afterglow-open`) focuses the `@role music` pane first. resurrect doesn't keep `@role`, so after a restore `home-desk` rebuilds window 1 (moving the restored one away). `.local/bin/fastfetch-window` (centred fastfetch, Esc closes, no logo if the pane is too short) is the Mac port of Omarchy's and no longer used by the desk |
| vim desk | `.local/bin/vim-desk [session] [dir]` | tmux window 2: terminal top-left (Claude Code runs here), lazygit bottom-left, nvim right; half and half. nvim and lazygit start in `dir` (default `~/.dotfiles`, since `~` isn't a git repo). Panes carry `@role` shell/git/editor, the window `@vim-desk 1`. Whatever runs alone in window 2 is kept as the terminal (it was built around Claude's own pane, Dec 14); a multi-pane non-desk window 2 is moved to a free index. Open with tmux prefix `v` |
| notes desk | `.local/bin/notes-desk`, `.local/bin/notes-edit`, `.config/nvim/lua/plugins/obsidian.lua` | tmux window 3, the stand-in for Obsidian: yazi on `~/Documents/Obsidian Vault` (left third) and nvim with obsidian.nvim (`obsidian-nvim/obsidian.nvim`, snacks picker, blink completion, its UI off; keys `<leader>o…`). nvim listens on `~/.local/state/nvim/notes.sock`; the yazi pane runs with `EDITOR=notes-edit`, which sends opened files to that nvim and focuses it. `@role` files/notes, `@notes-desk 1`. Open with tmux prefix `N` (`n` is still the `~/Documents/notes` popup) |
| Obsidian app | `.config/obsidian-folio/` (`folio.css`, `Folio/`), `.local/bin/obsidian-folio-sync` | Mac port of Omarchy's sync: installs `Folio/` as the vault's colour theme (written for the Mac, since Omarchy generates its own) and `folio.css` (copied from Omarchy's) as a snippet, enables both, and clears the vault's font settings so folio's type shows. Refuses to run while Obsidian is open. The vault's old appearance is in `.obsidian/appearance.json.bak-amber` (Amber Glass Phosphor, JetBrains Mono) |
| fastfetch | `.config/fastfetch/config.jsonc`, `logo.txt` | port of the Omarchy config (same vine logo and layout). Mac swaps: os = `sw_vers`, kernel `darwin`, wm = `yabai --version`, theme = `folio`; terminal and font are read from kitty and `kitty.conf` (inside tmux fastfetch would report tmux and no font); disk = `/System/Volumes/Data`; palette = four `printf` truecolor dots in folio fg, dim, faint, signal only (the user wants just the rice colours, not the ANSI set). Old Aug config kept untracked as `config-old.jsonc` / `logo-old.txt`. Popup: tmux prefix `f` |
| btop | `.config/btop/btop.conf`, `themes/folio.theme` | folio theme (mono, gradients warm to signal red), no theme background, square corners, vim keys. Popup: tmux prefix `b` |
| Afterglow | `.config/afterglow/config.toml`, `.local/bin/afterglow-open` | the user's own Spotify TUI (GitHub PaleAura-pwn/Afterglow-DSP, cloned to `~/Projects/Afterglow-DSP`, installed with `uv tool install --editable`). `alt m` (skhd) opens or focuses its tmux window. Engine on the Mac = Spotify desktop app (`open -gja Spotify`), device = the Mac's name; Omarchy uses the hidden Chrome web player. Colours: `theme_file` points at `folio.toml`, a copy of Omarchy's `themes/folio/colors.toml` (Omarchy reads its live theme file); keep it in step. Scope: on macOS `scope.py` runs `afterglow-tap` (Swift, `tools/afterglow-tap/` in the Afterglow repo, built by its `build.sh` to `~/.local/bin/afterglow-tap`): a Core Audio process tap giving the same s16le mono 22050 Hz stream as `parec`, no loopback driver. Needs System Audio Recording permission for kitty (granted). Bars visualizer (`cava`, pulse) still Linux-only; possible later via cava's fifo input fed by `afterglow-tap` |
| yazi | `.config/yazi/yazi.toml`, `theme.toml`, `folio.tmTheme` | folio theme (monochrome + signal red), hidden files shown, size linemode. The user wants **no colours outside the rice**: `theme.toml` carries yazi's whole built-in icon table (extracted from the binary) recoloured (folders fg, exec/broken signal, rest dim), and `syntect_theme` (absolute path) points at `folio.tmTheme` for code previews. A yazi flavor (`flavors/<name>.yazi/flavor.toml`) silently failed to load on 26.9, so don't move it back into one. Check colours by capturing the pane with `capture-pane -e` and listing the RGB codes |
| shell | `~/.zshrc` (not tracked), `.config/starship.toml` | zoxide, starship, eza/bat aliases, `y` = yazi cd |

### SketchyBar details

- **Two instances.** SketchyBar names an instance after its executable. The top bar is `sketchybar` (brew service). The bottom bar runs via the symlink `~/.local/bin/bottombar` → sketchybar, launched by `Library/LaunchAgents/com.user.sketchybar-bottom.plist`. Bottom-bar commands **must** use `bottombar`: plain `sketchybar` hits the top bar. `BAR_NAME` does NOT select the instance.
- **Notch layout** (`plugins/desks.sh`): desks pack into position `q` (left of the notch) and overflow to `e`. Widths are estimated with `CW=8.1`pt per char at 13pt. The window title (`who_title`) is hidden when it would push desks into the right-side items. `q` lays out right-to-left, so it uses `--reorder`. Its right-width estimate reads the labels of `media.title`, `volume`, `battery` and `net`: update it when adding right-side items.
- Desk names: `desk-names.json` (fixed) or the most common app in the space with `+N`, or `HERE`.
- Right side: media (`media-control`), volume (click mute / scroll ±2), `WIFI` (popup: Wi-Fi toggle, Bluetooth toggle via `blueutil`, settings), `BAT n` / `CHG n` (red ≤15%, popup with time left).
- SSID needs `sudo ipconfig setverbose 1` (may need redoing after a reboot); otherwise it shows `CONNECTED`.
- Desk click falls back to Mission Control `Ctrl+N` (needs those shortcuts enabled), since `yabai -m space --focus` needs SIP off.
- Claude can't take screenshots (no Screen Recording permission), so ask the user for one to check layout.

### folio-mac (Quickshell stand-in)

- Quickshell needs Wayland, but Qt Quick runs on macOS, so folio's QML is ported piece by piece. `main.py` (PySide6 + PyObjC) loads `qml/shell.qml`, registers `ShellState` as the `FolioMac` singleton, and runs as an accessory app (no Dock icon; yabai ignores its windows).
- Porting a piece: `PanelWindow` → `Window` (frameless, on top); `Quickshell.*` services → Python. Give the window an `objectName` in `shell.qml` and wrap it in `Overlay(...)` in `main.py`, which sizes it to the screen under the pointer, floats it above the bars on every Space, and gives focus back on close. PySide can't convert a QML window returned by `property()`; use `findChild(QQuickWindow, name)`.
- Commands come over `~/.local/state/folio-mac/folio.sock`: `folioctl keys [on|off]`. skhd: `alt /` → key sheet.
- venv: `~/.local/share/folio-mac/venv` (`pip install -r requirements.txt`). Fonts: Departure Mono, Newsreader (`brew install --cask font-newsreader`). Log: `/tmp/folio-mac.log`. Restart: `launchctl kickstart -k gui/$(id -u)/com.user.folio-mac`.
- Ported: `KeySheet` (Mac bindings). Not portable: `Lock` (PAM lock screen), `Notices` (notification server), `TrayMenu` (menu bar extras). Candidates: `Media`/`Lyrics`, `Dial`, `Ask`, `Desktop`.

## Status / open threads

Last session ended Dec 14, 2026; the user said "that's it for now". Done in it: kitty fills the screen; tmux (status, persistence, alt+N creates windows, popups, alt+y yazi); nvim, btop, yazi, fastfetch, Afterglow and the Obsidian app all in folio colours; folio-mac with the key sheet; the three tmux desks; solid wallpaper; faint borders.

- **Preferences learned:** no colours outside the rice anywhere (check with `capture-pane -e`); quiet over loud (borders went accent → dim → faint); the user calls tmux windows "spaces"; build things around what's already running instead of restarting it.
- tmux: window 1 = home desk (Afterglow, btop, yazi), window 2 = vim desk (Claude Code runs in its top-left pane), window 3 = notes desk, window 4 = a spare shell moved out of window 3.
- Afterglow runs and plays on the Mac (the user had it going in window 1), so `device_name` works. Scope works (System Audio Recording granted to kitty). The macOS scope is on Afterglow branch `mac-scope`, pushed, **not merged**: the user chose not to (Dec 13). Don't offer again; merge only if they ask. The clone is on `mac-scope`, and the editable uv install runs from it.
- Wallpaper: set to solid `#0d0d0e` only on the desk that was focused; unconfirmed whether the other macOS desks still show Bliss (fix: "Show on all Spaces" or run `folio-wallpaper` there).
- Obsidian app: Folio theme + snippet installed, but nobody has looked at it yet. Ask how it looks.
- Offered, not taken up (raise only if relevant): make the desks build themselves when kitty/tmux starts; point tmux prefix `n` (popup on `~/Documents/notes`) at the notes desk; make prefix `v` use the current folder; Afterglow's bars visualizer via cava's fifo input fed by `afterglow-tap`.
- Parked by the user (Dec 13): port more folio pieces to folio-mac (`Media`/`Lyrics`, `Dial`, `Ask`, `Desktop`).
- Top bar layout: the user confirmed it's fine (Dec 13). Don't ask for screenshots again unless they raise it.
- yazi in a *detached* tmux session (tests) takes ~5 s to quit on `q`; attached it's instant. Wait for it when testing. Test desk scripts on a scratch session (with a stand-in for Afterglow, so a second copy doesn't grab playback) before touching `main`.
- `~/dotfiles` (no dot) is an old Nov 8 manual backup, not this repo. Leave it alone.
