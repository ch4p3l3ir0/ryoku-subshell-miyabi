#!/bin/bash
# Records one window. niri does not say where a tiled window is on the screen,
# so Ryoku's own window selection finds nothing there; the desktop portal does
# it instead, and films the window itself, wherever it goes. Everything else
# (settings, file, pause, stop, what the bar shows) stays Ryoku's:
# ryoku-cmd-record runs as it is, and only the target it hands the recorder changes.
# Arguments: the sound options of ryoku-cmd-record.

gpu-screen-recorder() {
  local -a args=("$@")
  local i me=$BASHPID
  for i in "${!args[@]}"; do
    if [[ ${args[i]} == -w ]]; then args[i + 1]="${MIYABI_RECORD_TARGET:-portal}"; break; fi
  done
  # While the window is being chosen the recorder answers nobody, and a stop would
  # wait for it. The status says "choosing" until then (RecordBar.qml reads it), and
  # the clock starts with the picture.
  if declare -F lock_status read_status write_status unlock_status now_us us_to_seconds >/dev/null; then
    (
      mark() {
        lock_status
        if read_status && [[ $ST_PID == "$me" && $ST_STOPPING == false ]]; then
          if [[ $1 == choosing ]]; then ST_TARGET=choosing
          else ST_TARGET="$screen" ST_STARTED="$(us_to_seconds "$(now_us)")"; fi
          write_status
          unlock_status
          return 0
        fi
        unlock_status
        return 1
      }
      screen="$ST_TARGET"
      for _ in {1..40}; do mark choosing && break; sleep 0.05; done
      # the file is made when the filming starts
      while kill -0 "$me" 2>/dev/null; do
        if [[ -e $OUTPUT_PATH ]]; then mark filming; break; fi
        sleep 0.1
      done
    ) >/dev/null 2>&1 &
  fi
  exec gpu-screen-recorder "${args[@]}"
}

# Giving up on the choice (60, or a signal) is not a failure to report.
notify-send() {
  if [[ ${status:-} =~ ^(60|130|137|143)$ && $* == *"Screen recording failed"* ]]; then return 0; fi
  command notify-send "$@"
}

export -f gpu-screen-recorder notify-send
exec ryoku-cmd-record start --fullscreen "$@"
