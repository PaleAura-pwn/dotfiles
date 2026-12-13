#!/usr/bin/env bash
# "PLAYING ● Title" — click play/pause, right-click next, like folio.
source "$HOME/.config/sketchybar/colors.sh"
if [ "$SENDER" = "mouse.clicked" ]; then
  case "$BUTTON" in
    right) media-control next-track ;;
    other) media-control previous-track ;;
    *)     media-control toggle-play-pause ;;
  esac
  sleep 0.3
fi
info=$(media-control get 2>/dev/null)
title=$(jq -r '.title // empty' <<<"$info" 2>/dev/null)
if [ -z "$title" ]; then
  sketchybar --set media.word drawing=off --set media.dot drawing=off --set media.title drawing=off
  exit 0
fi
if [ "$(jq -r '.playing' <<<"$info")" = "true" ]; then w=PLAYING; dot="●"; else w=PAUSED; dot="○"; fi
sketchybar --set media.word drawing=off \
           --set media.dot drawing=on label="$dot" padding_left=0 \
           --set media.title drawing=on label="$(tr '[:lower:]' '[:upper:]' <<<"$title")"
