#!/usr/bin/env bash
# Desk labels like Logic.deskName: fixed name from desk-names.json, else the most common app (+N others), else "here".
source "$HOME/.config/sketchybar/colors.sh"
NAMES="$HOME/.config/sketchybar/desk-names.json"
spaces=$(yabai -m query --spaces --display 2>/dev/null) || exit 0
windows=$(yabai -m query --windows 2>/dev/null)
names='{}'; [ -f "$NAMES" ] && names=$(cat "$NAMES")
args=()
for i in $(seq 1 9); do
  sp=$(jq -c --argjson i "$i" '.[] | select(.index == $i)' <<<"$spaces")
  if [ -z "$sp" ]; then args+=(--set desk.$i drawing=off); continue; fi
  focused=$(jq -r '."has-focus"' <<<"$sp")
  name=$(jq -r --arg i "$i" '.[$i] // empty' <<<"$names")
  if [ -z "$name" ]; then
    name=$(jq -r --argjson i "$i" '
      [.[] | select(.space == $i and ."is-minimized" == false and ."is-hidden" == false) | .app] as $a
      | if ($a|length) == 0 then "here" else
          ($a | group_by(.) | max_by(length)) as $top
          | $top[0] + (if ($a|unique|length) > 1 then " +" + (($a|length) - ($top|length) | tostring) else "" end)
        end' <<<"$windows")
  fi
  name=$(tr '[:lower:]' '[:upper:]' <<<"$name")
  if [ "$focused" = "true" ]; then c=$FG; u=on; else c=$DIM; u=off; fi
  args+=(--set desk.$i drawing=on label="$name" label.color=$c icon.color=$c background.drawing=$u)
done
sketchybar "${args[@]}"
