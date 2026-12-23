# Miyabi 雅

A personal paper-and-ink bar for Ryoku on niri. The name means refined elegance.

## What it does

- App icons on each workspace, in the order of niri's columns.
- The clock on the exact middle of the screen, the weather beside it.
- Batteries of wireless devices as kanji and a percentage, read from BatteryHub
  (`wireless-battery`), which is needed for that part only.
- A tray that is always open; left and right click both open an app's menu.
- Sheets that open at the button you click.

## How you use it

- 設 opens quick settings; a right click on it opens the bar's own settings.
- Click the weather, the clock, a battery, the network or the volume for its sheet.
- `ryoku-shell ipc call miyabi devices | weather | sound | network | notifications | openSettings`

## Credits

Miyabi is based on Karuma by feelyourwarmth, MIT licensed (see `LICENSE` and
`PROVENANCE.txt`). The bundled fonts keep their own OFL licences in `qml/assets/fonts/`.
