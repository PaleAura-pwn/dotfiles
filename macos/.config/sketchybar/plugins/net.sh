#!/usr/bin/env bash
# "WIFI" lit when connected, dim when off/unconnected. Click opens the quick menu.
source "$HOME/.config/sketchybar/colors.sh"
case "$SENDER" in
  mouse.clicked)       sketchybar --set net popup.drawing=toggle ;;
  mouse.exited.global) sketchybar --set net popup.drawing=off; exit 0 ;;
esac
IF=en0
power=$(networksetup -getairportpower $IF | awk '{print $NF}')
ip=$(ipconfig getifaddr $IF 2>/dev/null)
ssid=$(ipconfig getsummary $IF 2>/dev/null | awk -F' SSID : ' '/ SSID : /{print $2; exit}')
[ "$ssid" = "<redacted>" ] && ssid=""
if [ "$power" != "On" ]; then
  word="WIFI"; c=$DIM; row="WI-FI   OFF"
elif [ -n "$ip" ]; then
  word="WIFI"; c=$FG; row="WI-FI   ${ssid:-CONNECTED}"
else
  word="WIFI"; c=$DIM; row="WI-FI   NO NETWORK"
fi
bt=$( [ "$(blueutil -p)" = 1 ] && echo ON || echo OFF )
sketchybar --set net label="$word" label.color=$c \
           --set net.wifi label="$(tr '[:lower:]' '[:upper:]' <<<"$row")" label.color=$( [ -n "$ip" ] && echo $FG || echo $DIM ) \
           --set net.bt label="BLUETOOTH   $bt" label.color=$( [ $bt = ON ] && echo $FG || echo $DIM )
