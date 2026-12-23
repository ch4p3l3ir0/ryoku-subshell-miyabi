#!/usr/bin/env bash
# Hear yourself: three seconds of the default microphone, then played back.
# Says "speak", "play" and "done" for SoundPage.qml. The recording is a file
# with no name from the start, so nothing of it can be left behind.
# mic-check.sh [source] [sink]: other devices than the default ones.
set -u
f=$(mktemp -p "${XDG_RUNTIME_DIR:-/tmp}" miyabi-mic.XXXXXX) || exit 1
exec 3<>"$f"
rm -f -- "$f"
take=/proc/$$/fd/3
child=
trap '[ -z "$child" ] || kill "$child" 2>/dev/null; exit 1' TERM INT HUP
echo speak
pw-record ${1:+--target "$1"} --container wav --rate 48000 --channels 1 "$take" & child=$!
sleep 3
kill -INT "$child" 2>/dev/null
wait "$child"
child=
[ "$(stat -Lc %s "$take")" -gt 4096 ] || exit 3    # nothing was heard from it
echo play
pw-play ${2:+--target "$2"} "$take" & child=$!
wait "$child" || exit 1
echo done
