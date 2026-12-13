#!/usr/bin/env bash
# "BAT 82" (lit), "CHG 82" while charging, red at 15% and below. Click for time remaining.
source "$HOME/.config/sketchybar/colors.sh"
case "$SENDER" in
  mouse.clicked)       sketchybar --set battery popup.drawing=toggle ;;
  mouse.exited.global) sketchybar --set battery popup.drawing=off; exit 0 ;;
esac
b=$(pmset -g batt)
pct=$(grep -Eo '[0-9]+%' <<<"$b" | head -1 | tr -d %)
[ -z "$pct" ] && { sketchybar --set battery drawing=off; exit 0; }
state=$(grep -Eo '(dis)?charging|charged|finishing charge|AC attached' <<<"$b" | head -1)
left=$(grep -Eo '[0-9]+:[0-9]+ remaining' <<<"$b" | head -1)
word=BAT; color=$FG
case "$state" in charging|"finishing charge"|charged|"AC attached") word=CHG ;; esac
(( pct <= 15 )) && [ "$word" = BAT ] && color=$SIGNAL
case "$state" in
  discharging) detail="${left:-calculating…}" ;;
  charging)    detail="${left:+${left/remaining/to full}}"; detail="${detail:-charging}" ;;
  *)           detail="${state:-on power}" ;;
esac
sketchybar --set battery drawing=on label="$word $pct" label.color=$color \
           --set battery.detail label="$(tr '[:lower:]' '[:upper:]' <<<"$pct% · $detail")"
