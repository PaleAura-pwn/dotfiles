#!/usr/bin/env bash
# Desk labels like Logic.deskName: fixed name from desk-names.json, else the most common app (+N others), else "here".
# Layout like TopLine.placeDesks with a notch: pack desks against the left of the notch, overflow to the right of it.
# The window title is shown only if everything still fits (a 14" notch leaves ~650pt per side).
source "$HOME/.config/sketchybar/colors.sh"
NAMES="$HOME/.config/sketchybar/desk-names.json"
CW=8.1; NUMW=12; PAD=32; NOTCH=200; EDGE=36; GAP=24; TITLE_MAX=26
cw() { awk -v n="$1" -v c=$CW 'BEGIN{print int(n*c + 0.5)}'; }

spaces=$(yabai -m query --spaces --display 2>/dev/null) || exit 0
windows=$(yabai -m query --windows 2>/dev/null)
W=$(yabai -m query --displays --display | jq '.frame.w | floor')
names='{}'; [ -f "$NAMES" ] && names=$(cat "$NAMES")

win=$(yabai -m query --windows --window 2>/dev/null)
app=$(jq -r '.app // ""' <<<"$win"); title=$(jq -r '.title // ""' <<<"$win")
bare() { tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9'; }
[ "$(bare <<<"$title")" = "$(bare <<<"$app")" ] && title=""
tl=${#title}; (( tl > TITLE_MAX )) && tl=$TITLE_MAX

# right group width, from what's on the bar now
lab() { sketchybar --query "$1" 2>/dev/null | jq -r 'if .geometry.drawing == "on" then .label.value else "" end'; }
mt=$(lab media.title); right=$(( $(cw ${#mt}) + $(cw "$(lab clock | wc -m)") + $(cw "$(lab volume | wc -m)") + $(cw "$(lab battery | wc -m)") + $(cw "$(lab net | wc -m)") + 104 ))
[ -n "$mt" ] && right=$(( right + 46 ))
notch_left=$(( (W - NOTCH) / 2 )); notch_right=$(( (W + NOTCH) / 2 ))
room_e=$(( W - EDGE - right - GAP - notch_right - GAP ))
app_end=$(( EDGE + $(cw ${#app}) ))
room_q_bare=$(( notch_left - GAP - app_end - GAP ))
room_q_title=$(( room_q_bare - 14 - $(cw $tl) ))

ids=(); labels=(); widths=(); args=()
for i in $(seq 1 9); do
  sp=$(jq -c --argjson i "$i" '.[] | select(.index == $i)' <<<"$spaces")
  if [ -z "$sp" ]; then args+=(--set desk.$i drawing=off); continue; fi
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
  if [ "$(jq -r '."has-focus"' <<<"$sp")" = "true" ]; then c=$FG; u=on; else c=$DIM; u=off; fi
  ids+=($i); widths+=($(( $(cw ${#name}) + NUMW + PAD )))
  args+=(--set desk.$i drawing=on label="$name" label.color=$c icon.color=$c background.drawing=$u)
done

# greedy split; returns "k eside_width"
split() { local room=$1 used=0 k=0 rest=0 w
  for w in "${widths[@]}"; do
    if (( rest == 0 && used + w <= room )); then used=$((used + w)); k=$((k + 1)); else rest=$((rest + w)); fi
  done; echo "$k $rest"; }
read k rest <<<"$(split $room_q_title)"
show_title=on
if [ -z "$title" ] || (( rest > room_e )); then
  show_title=off; read k rest <<<"$(split $room_q_bare)"
fi
[ -z "$title" ] && show_title=off

qside=(); eside=()
for (( n=0; n<${#ids[@]}; n++ )); do
  i=${ids[$n]}
  if (( n < k )); then qside=("desk.$i" "${qside[@]}"); args+=(--set desk.$i position=q)
  else eside+=("desk.$i"); args+=(--set desk.$i position=e); fi
done
sketchybar "${args[@]}" --set who_title drawing=$show_title --reorder "${qside[@]}" "${eside[@]}"
