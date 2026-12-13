#!/usr/bin/env bash
# folio BottomLine: "ddd d MMM" dim, "HH:mm:ss" lit
sketchybar --set "$NAME" label="$(date '+%a %-d %b' | tr '[:lower:]' '[:upper:]')  $(date '+%H:%M:%S')"
