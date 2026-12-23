# Miyabi 雅

![Miyabi with quick settings open](preview.webp)

A personal paper-and-ink bar for Ryoku on niri. The name means refined elegance.

## What it does

- App icons on each workspace, in the order of niri's columns.
- The clock on the exact middle of the screen, the weather beside it.
- Batteries of wireless devices as kanji and a percentage, with no other app running.
- Quick settings show how much of a Claude plan is used (5 hours and week), through
  Ryoku's own collector and Claude Code's login; hidden without them. From 80 % on, 知
  appears in the bar; for that the figures are asked for every 15 minutes.
- Quick settings also take a picture, a recording, text, a QR code or a colour off the screen.
- The clock's sheet has the country's public holidays, a countdown with a note, and a pomodoro;
  the time left stands beside the clock.
- A line of ink moves under the song's name while it plays. 新 appears when Ryoku announces updates.
- Its own volume and brightness pop-up and notification cards.
- Optional: no background, with ink that turns light or dark to suit the wallpaper.
- A tray that is always open; left and right click both open an app's menu.
- Sheets that open at the button you click.
- The sound sheet switches outputs, sends each app to its own, turns the equalizer on, and shows the
  microphone's level, who is using it, and a test that records three seconds and plays them back. Rain, storm, stream, waves,
  fireplace, wind, birds and night play alone or together, with the sheet closed too
  (`ryoku-shell ipc call miyabi ambience rain`, `ambience off`). The recordings come from
  [Blanket](https://github.com/rafaelmardojai/blanket); authors and licences in
  [LICENSES.md](qml/assets/ambience/LICENSES.md).
- The network sheet shows traffic, whether a bad call is your home's fault or the provider's (it pings
  the router and 1.1.1.1 while open), the DNS in use with others to pick, and a held button to reconnect.

## How you use it

- 設 opens quick settings; a right click on it opens the bar's own settings.
- Click the weather, the clock, a battery, the network or the volume for its sheet.
- `ryoku-shell ipc call miyabi devices | weather | sound | network | notifications | calendar | quick | openSettings`
- `ryoku-shell ipc call miyabi timer 25` starts a countdown, `timer 0` stops it, `pomodoro` starts one, `timerPause` pauses or resumes;
  `pickColour` opens the colour picker, `record` the recording bar (or ends a recording).
- The pop-up and the cards are picked in Ryoku Settings, under Notifications, or with the Miyabi preset.

## Install

You need [Ryoku](https://github.com/Ryoku-dev) on **niri**.

```sh
git clone https://github.com/ch4p3l3ir0/ryoku-subshell-miyabi
cd ryoku-subshell-miyabi
ryostore test .
ryoku-shell barstyle miyabi
```

To go back, pick another bar in Ryoku Settings > Desktop > Bar.

## Device batteries

| Devices | What they need |
|---|---|
| Everything UPower knows: most Bluetooth devices, Logitech, many gamepads | nothing |
| Headsets supported by [HeadsetControl](https://github.com/Sapd/HeadsetControl) | `sudo pacman -S headsetcontrol`, then plug the receiver in again |
| Attack Shark X11 (receiver `1d57:fa60`) | the access rule below |

```sh
sudo install -m644 data/udev/70-miyabi-devices.rules /etc/udev/rules.d/
sudo udevadm control --reload && sudo udevadm trigger
```

With none of these devices, that part of the bar stays hidden.

## Pictures

| Sound | Network |
|---|---|
| ![](screenshots/sound.webp) | ![](screenshots/network.webp) |

| Devices | Calendar | Settings |
|---|---|---|
| ![](screenshots/devices.webp) | ![](screenshots/calendar.webp) | ![](screenshots/settings.webp) |

| Before a recording | While recording, with a note and the volume |
|---|---|
| ![](screenshots/record.webp) | ![](screenshots/popups.webp) |

The wallpaper in the pictures belongs to its artist and is not part of this project.

## Credits

The X11's battery report was documented by
[attack-shark-x11-driver](https://github.com/HarukaYamamoto0/attack-shark-x11-driver) and
[BatteryHub](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor).

Miyabi is based on Karuma by feelyourwarmth, MIT licensed (see `LICENSE` and
`PROVENANCE.txt`). The bundled fonts keep their own OFL licences in `qml/assets/fonts/`.
