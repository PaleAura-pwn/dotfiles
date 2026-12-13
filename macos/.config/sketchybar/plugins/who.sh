#!/usr/bin/env bash
# App name (lit) + window title (dim). Title hidden when it just repeats the app name, like Logic.inFocus.
up() { tr '[:lower:]' '[:upper:]'; }
win=$(yabai -m query --windows --window 2>/dev/null)
app=$(jq -r '.app // empty' <<<"$win")
[ -z "$app" ] && app="$INFO"
title=$(jq -r '.title // empty' <<<"$win")
bare() { tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9'; }
[ "$(bare <<<"$title")" = "$(bare <<<"$app")" ] && title=""
sketchybar --set who label="$(up <<<"$app")" \
           --set who_title label="$(up <<<"$title")" drawing=$([ -n "$title" ] && echo on || echo off)
