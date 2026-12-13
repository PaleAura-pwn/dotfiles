# macOS (Apple silicon) — live in tmux

Omarchy doesn't run on M5 yet, so this is the Mac stand-in: kitty fullscreen → tmux as the "window manager",
folio palette everywhere, yabai + skhd + borders for the few GUI apps.

Install:

```sh
brew install --cask kitty font-fantasque-sans-mono font-jetbrains-mono-nerd-font
brew install tmux sesh zoxide yazi btop starship eza bat fzf lazygit fastfetch yabai skhd felixkratz/formulae/borders felixkratz/formulae/sketchybar media-control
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
| `Alt+M` | show the hidden macOS menu bar (arrows to browse, Esc to close) |

## SketchyBar

Port of folio's `TopLine.qml`: focused app + title on the left, desks packed left of the notch
(current one lit + underlined, named after its most common app or `desk-names.json`), media / volume / clock on the right.
Departure Mono font: copy `.local/share/fonts/folio/DepartureMono-Regular.otf` to `~/Library/Fonts`.
Hide the macOS menu bar: `defaults write NSGlobalDomain _HIDE_MENU_BAR -bool true` (or System Settings → Control Center → "Automatically hide and show the menu bar" → Always).
`brew services start sketchybar`.
