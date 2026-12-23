import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "Lang.js" as L
import "BatteryEstimate.js" as Estimate

/*
 * Wireless device batteries (Miyabi), with no other app needed.
 *
 * UPower gives every device the system knows (Bluetooth, Logitech, gamepads).
 * devices.py adds the ones it does not: headsets through HeadsetControl, if
 * installed, and Attack Shark X11 mice. The bar (MiyabiTray) and the sheet
 * (DevicesPage) both read `devices`.
 */
Item {
    id: hub
    visible: false

    readonly property int low: 20

    readonly property var glyphs: ({ mouse: "鼠", keyboard: "鍵", headset: "耳", gamepad: "遊",
        phone: "携", speaker: "響", touchpad: "触", pen: "筆" })
    // The same kinds as icons, for the Devices sheet.
    readonly property var icons: ({ mouse: "mouse", keyboard: "keyboard", headset: "headset_mic", gamepad: "sports_esports",
        phone: "smartphone", speaker: "speaker", touchpad: "trackpad_input", pen: "stylus" })
    // UPower's device type numbers.
    readonly property var kinds: ({ 5: "mouse", 6: "keyboard", 8: "phone", 12: "gamepad", 13: "pen", 14: "touchpad",
        17: "headset", 18: "speaker", 19: "headset" })

    readonly property var fromSystem: UPower.devices.values
        .filter(d => d && d.ready && d.isPresent && !d.powerSupply && !d.isLaptopBattery)
        .map(d => ({
            key: d.nativePath, name: d.model || L.t("Wireless device"), kind: hub.kinds[Number(d.type)] || "",
            percent: Math.round(d.percentage * 100),
            charging: d.state === UPowerDeviceState.Charging, full: d.state === UPowerDeviceState.FullyCharged,
            asleep: false, hoursLeft: d.timeToEmpty > 0 ? d.timeToEmpty / 3600 : null, via: ""
        }))
    property var fromReader: []

    readonly property var devices: {
        const known = hub.fromSystem.map(d => d.name.toLowerCase());
        const own = hub.fromReader.filter(d => !known.includes(d.name.toLowerCase()));
        return hub.fromSystem.concat(own).map(d => {
            const absent = d.percent < 0;
            const low = !absent && d.percent <= hub.low && !d.charging && !d.full;
            return {
                key: d.key, percent: d.percent, charging: d.charging, full: d.full, asleep: d.asleep, absent: absent,
                // The USB chip maker's name says nothing about the headset.
                label: d.name.replace(/^C-Media Electronics Inc\.?\s+/i, ""),
                value: absent ? "\u2013" : String(d.percent),
                glyph: hub.glyphs[d.kind] || "器",
                icon: hub.icons[d.kind] || "devices_other",
                via: d.via !== undefined ? d.via : L.t("2.4 GHz receiver"),
                low: low,
                hoursLeft: d.charging || d.full ? null
                    : d.hoursLeft !== undefined ? d.hoursLeft : Estimate.hoursLeft(hub.history, d.key, d.percent),
                state: absent ? L.t("No reading") : d.full ? L.t("Fully charged") : d.charging ? L.t("Charging")
                    // asleep is told by the icon (DevicesPage.qml)
                    : low ? L.t("Low battery") : d.asleep ? "" : L.t("On battery")
            };
        });
    }

    Process {
        id: reader
        command: ["python3", "-B", Qt.resolvedUrl("devices.py").toString().replace(/^file:\/\//, "")]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                try { hub.fromReader = JSON.parse(line); } catch (e) { /* keep the last reading */ }
            }
        }
        onExited: hub.fromReader = []
    }

    // The reader's record of past levels, for the time left.
    property string history: ""
    FileView {
        id: historyFile
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/miyabi/battery-history.tsv"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: hub.history = historyFile.text()
    }
    // The file may not exist yet at the first reading.
    onFromReaderChanged: if (history === "") historyFile.reload()

    // Called when the Devices sheet opens; also brings a stopped reader back.
    function refresh() {
        if (reader.running) reader.write("\n");
        else reader.running = true;
    }
}
