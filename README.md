# Miyabi 雅

![Miyabi with quick settings open](preview.webp)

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

## Install

You need [Ryoku](https://github.com/Ryoku-dev) on **niri**. Device batteries also need
[BatteryHub](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) at
`~/.local/bin/wireless-battery`; without it that part just stays hidden.

```sh
git clone https://github.com/ch4p3l3ir0/ryoku-subshell-miyabi
cd ryoku-subshell-miyabi
ryostore test .
ryoku-shell barstyle miyabi
```

To go back, pick another bar in Ryoku Settings > Desktop > Bar.

## Pictures

| Devices | Calendar | Settings |
|---|---|---|
| ![](screenshots/devices.webp) | ![](screenshots/calendar.webp) | ![](screenshots/settings.webp) |

The wallpaper in the pictures belongs to its artist and is not part of this project.

## Credits

Miyabi is based on Karuma by feelyourwarmth, MIT licensed (see `LICENSE` and
`PROVENANCE.txt`). The bundled fonts keep their own OFL licences in `qml/assets/fonts/`.
