#!/usr/bin/env bash
# "VOL 40" / "MUTED". Click toggles mute, scroll steps 2%, like folio.
source "$HOME/.config/sketchybar/colors.sh"
case "$SENDER" in
  mouse.clicked)
    if [ "$(osascript -e 'output muted of (get volume settings)')" = "true" ]; then
      osascript -e 'set volume without output muted'
    else
      osascript -e 'set volume with output muted'
    fi ;;
  mouse.scrolled)
    v=$(osascript -e 'output volume of (get volume settings)')
    step=$(( SCROLL_DELTA > 0 ? 2 : -2 ))
    osascript -e "set volume output volume $(( v + step ))" ;;
esac
muted=$(osascript -e 'output muted of (get volume settings)')
vol=$(osascript -e 'output volume of (get volume settings)')
if [ "$muted" = "true" ]; then
  sketchybar --set volume label="MUTED" label.color=$DIM
else
  sketchybar --set volume label="VOL $vol" label.color=$FG
fi
