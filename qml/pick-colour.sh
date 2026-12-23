#!/bin/sh
# Used when the Miyabi bar, and so ColourPicker.qml, is not running.
# A colour off the screen, as #rrggbb on the clipboard. niri picks it itself:
# hyprpicker, which Ryoku's command runs, needs a screen capture protocol that
# niri does not offer and quits without a word.
if [ -z "$NIRI_SOCKET" ]; then exec ryoku-cmd-color-picker; fi
out=$(niri msg pick-color 2>&1) || { notify-send -a Miyabi -i material:colorize -- "$1" "$out"; exit 1; }
hex=$(printf '%s\n' "$out" | grep -oiE '#[0-9a-f]{6}' | head -n 1)
# nothing picked: cancelled with Escape
[ -n "$hex" ] || exit 0
printf '%s' "$hex" | wl-copy
notify-send -a Miyabi -i material:colorize -- "$hex" "$2"
