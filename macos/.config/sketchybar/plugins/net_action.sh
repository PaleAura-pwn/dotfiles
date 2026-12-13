#!/usr/bin/env bash
IF=en0
case "$1" in
  wifi) [ "$(networksetup -getairportpower $IF | awk '{print $NF}')" = On ] \
          && networksetup -setairportpower $IF off || networksetup -setairportpower $IF on ;;
  bt)   [ "$(blueutil -p)" = 1 ] && blueutil -p 0 || blueutil -p 1 ;;
  settings) sketchybar --set net popup.drawing=off
            open "x-apple.systempreferences:com.apple.wifi-settings-extension" ;;
esac
sleep 1
sketchybar --trigger wifi_change
