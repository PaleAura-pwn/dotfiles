#!/usr/bin/env bash
# yabai space focus needs its scripting addition (SIP off); fall back to Mission Control's Ctrl+N.
yabai -m space --focus "$1" 2>/dev/null && exit 0
codes=(0 18 19 20 21 23 22 26 28 25)
osascript -e "tell application \"System Events\" to key code ${codes[$1]} using control down"
