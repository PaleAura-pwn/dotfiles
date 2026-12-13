# macOS (Apple silicon) — live in tmux

Omarchy doesn't run on M5 yet, so this is the Mac stand-in: kitty fullscreen → tmux as the "window manager",
folio palette everywhere, yabai + skhd + borders for the few GUI apps.

Install:

```sh
brew install --cask kitty font-fantasque-sans-mono font-jetbrains-mono-nerd-font
brew install tmux sesh zoxide yazi btop starship eza bat fzf lazygit fastfetch yabai skhd felixkratz/formulae/borders felixkratz/formulae/sketchybar media-control blueutil
```

Copy everything in `macos/` into `~` (same paths). `./macos/sync` copies live → repo.

Keys (tmux prefix = `Ctrl+Space`):

| key | does |
|---|---|
| `Alt+Q` | new kitty (skhd) — attaches to tmux session `main` |
| `prefix o` | sesh session picker (fzf + zoxide) |
| `prefix l` | last session |
| `prefix \|` / `prefix -` | split right / down |
| `Ctrl+h/j/k/l` | move between tmux panes *and* nvim splits |
| `Alt+1..9` | jump to tmux window |
| `prefix z` | zoom pane |
| `prefix g / e / b / f` | lazygit / yazi / btop / fastfetch popup |
| `prefix r` | reload tmux config |

## SketchyBar

Port of folio's `TopLine.qml`: focused app + title on the left, desks packed left of the notch
(current one lit + underlined, named after its most common app or `desk-names.json`), media / volume / clock on the right.
Departure Mono font: copy `.local/share/fonts/folio/DepartureMono-Regular.otf` to `~/Library/Fonts`.
Hide the macOS menu bar: auto-hide it (`osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true'`), and `.yabairc` sets `menubar_opacity 0.0` so it never reveals on hover.
`brew services start sketchybar`.

### Bottom bar (folio BottomLine: date + time, bottom-left)

A second SketchyBar instance. SketchyBar names an instance after its executable, so:

```sh
mkdir -p ~/.local/bin && ln -sf /opt/homebrew/opt/sketchybar/bin/sketchybar ~/.local/bin/bottombar
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.user.sketchybar-bottom.plist
```

Talk to it with `bottombar --…` (plain `sketchybar` is the top bar). The plist hardcodes `/Users/afan`.
