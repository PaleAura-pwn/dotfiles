#!/usr/bin/env bash
# folio BottomLine: "ddd d MMM" dim, HH:mm
sketchybar --set "$NAME" label="$(date "+%a %-d %b  %H:%M" | tr "[:lower:]" "[:upper:]")"
