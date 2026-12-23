import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Shell
import "Lang.js" as L
import "BatteryEstimate.js" as Estimate

/*
 * Wireless device batteries (Miyabi), with BatteryHub (wireless-battery)
 * as the data source only: none of its own windows are opened.
 *
 * Its tray item's tooltip has one "name: 71%, charging" line per device and is
 * republished on every change, so nothing is polled. Device kinds are not in
 * the tooltip; `--json` is asked for them once when the set of devices changes.
 * The bar (MiyabiTray) and the sheet (DevicesPage) both read `devices`.
 */
Item {
    id: hub
    visible: false

    readonly property string itemId: "wireless-battery"
    readonly property int low: 20

    readonly property var glyphs: ({ mouse: "鼠", keyboard: "鍵", headset: "耳", gamepad: "遊",
        phone: "携", microphone: "声", speaker: "響", touchpad: "触" })
    // The same kinds as icons, for the Devices sheet.
    readonly property var icons: ({ mouse: "mouse", keyboard: "keyboard", headset: "headset_mic", gamepad: "sports_esports",
        phone: "smartphone", microphone: "mic", speaker: "speaker", touchpad: "trackpad_input" })

    readonly property string report: {
        for (const it of Shell.Tray.items)
            if (it && it.id === hub.itemId && it.tooltip)
                return String(it.tooltip.description || "");
        return "";
    }
    property var info: ({})

    function parse(report) {
        const out = [];
        for (const line of report.split("\n")) {
            const m = line.match(/^(.+?):\s+(.+)$/);
            if (!m) continue;
            // "71%, charging", "50% (last known), asleep", or for devices that
            // report no figure a word such as "High" or "unknown".
            const pct = m[2].match(/^(\d+)\s*%/);
            const word = m[2].split(/[,(]/)[0].trim();
            const absent = word === "unknown" || word.indexOf("off /") === 0;
            out.push({
                name: m[1].trim(),
                percent: pct ? Number(pct[1]) : -1,
                value: pct ? pct[1] : (absent ? "\u2013" : L.t(word)),
                full: /, fully charged/.test(m[2]),
                charging: /, charging/.test(m[2]),
                asleep: /, asleep/.test(m[2]) || /last known/.test(m[2]),
                absent: absent
            });
        }
        return out;
    }

    readonly property var parsed: parse(report)
    readonly property var devices: parsed.map(d => {
        const extra = hub.info[d.name] || {};
        const low = d.percent >= 0 && d.percent <= hub.low && !d.charging && !d.full;
        const state = d.full ? L.t("Fully charged") : d.charging ? L.t("Charging") : d.absent ? L.t("No reading")
            : d.asleep ? L.t("Asleep, last known level") : low ? L.t("Low battery") : L.t("On battery");
        return Object.assign({}, d, {
            // The USB chip maker's name says nothing about the headset.
            label: d.name.replace(/^C-Media Electronics Inc\.?\s+/i, ""),
            glyph: hub.glyphs[extra.kind] || "器",
            icon: hub.icons[extra.kind] || "devices_other",
            via: L.t(extra.via || ""),
            low: low,
            hoursLeft: d.charging || d.full ? null : Estimate.hoursLeft(hub.history, extra.key, d.percent),
            state: state
        });
    })

    readonly property string names: parsed.map(d => d.name).join("\n")
    onNamesChanged: if (names.length > 0) probe.running = true
    Process {
        id: probe
        command: [Quickshell.env("HOME") + "/.local/bin/wireless-battery", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const next = {};
                    for (const d of JSON.parse(text)) next[d.name] = { key: d.key, kind: d.kind, via: d.via };
                    hub.info = next;
                } catch (e) { /* devices keep the generic glyph */ }
            }
        }
    }

    // The app's own record of past readings, for the time left.
    property string history: ""
    FileView {
        id: historyFile
        path: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/wireless-battery/battery_history.tsv"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: hub.history = historyFile.text()
    }

    // Asks the running app for fresh readings; the tooltip then updates.
    function refresh() {
        Quickshell.execDetached(["busctl", "--user", "call", "com.github.krisgfx9.WirelessBattery",
            "/com/github/krisgfx9/WirelessBattery", "org.gtk.Actions", "Activate", "sava{sv}", "refresh", "0", "0"]);
    }
}
