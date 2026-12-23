pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import shell.services as Shell
import shell.barkit as BarKit

/*
 * App tray 駐: the arrow that reveals the apps running in the background.
 *
 * The shell daemon owns StatusNotifier registration and removal (as it does
 * for Ricelin, Obi and Nacre), so this renders the daemon's current frame
 * (Shell.Tray.items) instead of Quickshell's own SystemTray, which never hears
 * about a closed app and kept its icon. A closed service disappears from the
 * frame, and a restarted app can come back. Right-click menus are the native
 * BarKit.TrayMenu, which closes itself on any click outside it.
 *
 * One component serves both renderers. BarSurface lays it out as a row and
 * RailSurface as a column (`vertical`); nothing is rotated except the arrow
 * glyph, so the icons and their hit targets stay upright.
 *
 * Collapsed, only the arrow shows. Clicking it slides the StatusNotifier icons
 * out of it (the arrow keeps its colours either way). Per icon: left and right
 * click open the app's own menu, the middle button activates the app, and the
 * wheel scrolls (volume-style tray apps).
 *
 * The module has nothing to show while no application owns a tray icon, so it
 * hides itself (`shown`) and takes no room in its lane.
 */
Item {
    id: tray

    // Miyabi palette (MiyabiPalette.qml) and the surface's scale factor.
    property var pal: null
    property real unit: 1
    property real innerCorner: 6
    property bool live: true
    // Rail mode: arrow and icons stack top to bottom.
    property bool vertical: false
    // "top" | "bottom" | "left" | "right": decides which way menus open (inward).
    property string edge: "top"
    // Miyabi: the tray is always open and has no arrow.
    readonly property bool expanded: true
    readonly property bool hasArrow: false

    function px(v) { return Math.round(v * tray.unit) }

    readonly property int count: ordered.length
    readonly property bool shown: count > 0

    readonly property int cell: px(26)
    readonly property int iconPx: px(18)
    readonly property int spacing: px(2)

    // Miyabi: an app that publishes only a bitmap (Discord, Whatsie...)
    // gets it cached by the shell daemon under ~/.cache/ryoku/tray/. That
    // bitmap carries the app's live state (unread counter, muted, deafened), so
    // it must stay, but the daemon decodes semi-transparent pixels wrongly (it
    // un-premultiplies straight ARGB and the channels wrap past 255), which
    // garbles the colours. For those items the same bitmap is taken from
    // Quickshell's own StatusNotifier host, which decodes it correctly, and
    // drawn at the size the app made it for. The daemon still decides which
    // items exist, so a closed app still disappears.
    // Bitmaps are decoded at the 24 px the app made them for, then drawn at
    // the tray size with mipmapped smoothing (clean now that colours are right).
    readonly property int bitmapSrc: 24

    function isBitmap(item) {
        return !!(item && item.iconPath && item.iconPath.indexOf("/ryoku/tray/") !== -1);
    }

    function qsIcon(item) {
        if (!item || !item.id) return "";
        const list = SystemTray.items.values;
        for (let i = 0; i < list.length; ++i)
            if (list[i] && list[i].id === item.id && list[i].icon)
                return list[i].icon;
        return "";
    }

    function itemSource(item) {
        if (!item || tray.isBattery(item)) return "";
        if (tray.isBitmap(item)) {
            const own = tray.qsIcon(item);
            if (own) return own;
        }
        if (item.iconPath)
            return item.iconPath.indexOf("/") === 0 ? "file://" + item.iconPath : item.iconPath;
        return Quickshell.iconPath(item.iconName || "application-x-executable-symbolic", true);
    }

    // Miyabi: one more item, which no app owns, holds the wireless devices'
    // readings (DeviceBatteries.qml); a click opens Miyabi's Devices sheet.
    property var batteries: null
    signal devicesRequested()
    // The daemon lists items in the order their apps started; the batteries
    // always come last, right of the app icons, whatever opens or closes.
    readonly property var ordered: {
        const battery = tray.hasBatteries ? [tray.batteryItem] : [];
        if (Shell.Toggles.gameMode) return battery;
        // BatteryHub, if someone runs it too, would only repeat the readings.
        return Shell.Tray.items.filter(it => it && it.id !== "wireless-battery").concat(battery);
    }
    readonly property bool hasBatteries: !!tray.batteries && tray.batteries.devices.length > 0
    readonly property var batteryItem: ({ id: "miyabi-batteries", title: "\u96FB" })
    function isBattery(item) { return !!item && item.id === tray.batteryItem.id }

    // The drawer is as long as its icons while open, and zero while closed.
    readonly property real drawerFull: vertical ? strip.implicitHeight : strip.implicitWidth
    property real drawerSize: expanded ? drawerFull : 0
    Behavior on drawerSize {
        enabled: tray.live
        NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
    }

    readonly property real arrowSize: hasArrow ? cell + spacing : 0
    implicitWidth: vertical ? cell : arrowSize + drawerSize
    implicitHeight: vertical ? arrowSize + drawerSize : cell

    // ------------------------------------------------------------ the arrow
    Rectangle {
        id: arrow
        visible: tray.hasArrow
        // On a rail the column is centred in whatever width the lane gives it.
        x: tray.vertical ? Math.round((tray.width - width) / 2) : 0
        y: 0
        width: tray.cell
        height: tray.cell
        radius: Math.min(tray.innerCorner, width / 2)
        antialiasing: true
        // The button keeps its colours whether the tray is open or closed. Hover
        // only adds the palette's soft hover fill, never the solid inversion.
        color: arrowHover.hovered ? tray.pal.hover : "transparent"
        border.width: 1.5
        border.color: arrowHover.hovered ? tray.pal.lineStrong : tray.pal.line
        Behavior on color { enabled: tray.live; ColorAnimation { duration: 140 } }
        Behavior on border.color { enabled: tray.live; ColorAnimation { duration: 140 } }

        Text {
            anchors.centerIn: parent
            // Points the way the icons will slide out; turns back when open.
            text: "\u203A"
            color: tray.pal.inkMuted
            font.family: tray.pal.mono
            font.weight: Font.Medium
            font.pixelSize: tray.px(15)
            rotation: tray.vertical ? (tray.expanded ? 270 : 90) : (tray.expanded ? 180 : 0)
            Behavior on rotation { enabled: tray.live; NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
        }

        HoverHandler { id: arrowHover }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            enabled: tray.hasArrow
        }
    }

    // ------------------------------------------------------------ the drawer
    Item {
        id: drawer
        x: tray.vertical ? Math.round((tray.width - width) / 2) : tray.arrowSize
        y: tray.vertical ? tray.arrowSize : 0
        width: tray.vertical ? tray.cell : tray.drawerSize
        height: tray.vertical ? tray.drawerSize : tray.cell
        clip: true
        visible: tray.drawerSize > 0.5
        opacity: tray.drawerFull > 0 ? Math.min(1, tray.drawerSize / tray.drawerFull * 1.4) : 0

        Grid {
            id: strip
            columns: tray.vertical ? 1 : Math.max(1, tray.count)
            rows: tray.vertical ? Math.max(1, tray.count) : 1
            spacing: tray.spacing

            Repeater {
                model: tray.ordered

                delegate: Item {
                    id: slot
                    required property var modelData
                    readonly property var readings: !tray.vertical && tray.isBattery(modelData) ? tray.batteries.devices : []
                    readonly property bool figures: readings.length > 0
                    width: figures ? figureRow.implicitWidth + tray.px(12) : tray.cell
                    height: tray.cell

                    Row {
                        id: figureRow
                        visible: slot.figures
                        anchors.centerIn: parent
                        spacing: tray.px(16)
                        Repeater {
                            model: slot.readings
                            Row {
                                id: device
                                required property var modelData
                                readonly property color tint: modelData.low ? tray.pal.urgent : tray.pal.ink
                                spacing: tray.px(6)
                                // asleep: the figure is the last known one
                                opacity: modelData.asleep ? 0.55 : 1
                                // Same voice as the Status readings: muted kanji, then the figure.
                                Text {
                                    anchors.baseline: level.baseline
                                    text: device.modelData.glyph
                                    color: device.modelData.low ? tray.pal.urgent
                                        : (slotHover.hovered ? tray.pal.ink : tray.pal.inkMuted)
                                    font.family: tray.pal.jp
                                    font.pixelSize: Math.max(9, Math.round(tray.px(12) * tray.pal.textScale))
                                    Behavior on color { enabled: tray.live; ColorAnimation { duration: 200 } }
                                }
                                Text {
                                    id: level
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: device.modelData.value + (device.modelData.percent >= 0 ? "%" : "")
                                    color: device.tint
                                    font.family: tray.pal.text
                                    font.pixelSize: Math.max(9, Math.round(tray.px(13) * tray.pal.textScale))
                                    font.weight: Font.Medium
                                    font.variableAxes: tray.pal.valueAxes
                                    font.features: { "tnum": 1 }
                                }
                                Text {
                                    visible: device.modelData.charging || device.modelData.full
                                    anchors.baseline: level.baseline
                                    text: "充"
                                    color: tray.pal.seal
                                    font.family: tray.pal.jp
                                    font.pixelSize: Math.max(8, Math.round(tray.px(10) * tray.pal.textScale))
                                }
                            }
                        }
                    }

                    readonly property string label: modelData ? String(modelData.title || (modelData.tooltip && modelData.tooltip.title) || modelData.id || "") : ""

                    Rectangle {
                        anchors.fill: parent
                        radius: Math.min(tray.innerCorner, width / 2)
                        color: tray.pal.lineSoft
                        opacity: slotHover.hovered ? 1 : 0
                        Behavior on opacity { enabled: tray.live; NumberAnimation { duration: 120 } }
                    }

                    // App bitmaps are drawn at the size they were made for
                    // (24 px) on whole pixels; theme icons are decoded at twice
                    // the drawn size and smoothed down, like the workspace icons.
                    Image {
                        id: glyph
                        readonly property bool bitmap: tray.isBitmap(slot.modelData)
                        readonly property int size: tray.iconPx
                        x: Math.round((slot.width - width) / 2)
                        y: Math.round((slot.height - height) / 2)
                        width: size
                        height: size
                        source: tray.itemSource(slot.modelData)
                        sourceSize: bitmap ? Qt.size(tray.bitmapSrc, tray.bitmapSrc) : Qt.size(size * 2, size * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        cache: false
                        visible: !slot.figures && status === Image.Ready
                    }

                    // Apps whose icon cannot be resolved still get a mark.
                    Text {
                        anchors.centerIn: parent
                        visible: !slot.figures && !glyph.visible
                        text: slot.label.length > 0 ? slot.label.charAt(0).toUpperCase() : "\u30FB"
                        color: tray.pal.inkMuted
                        font.family: tray.isBattery(slot.modelData) ? tray.pal.jp : tray.pal.text
                        font.pixelSize: tray.px(12)
                    }

                    HoverHandler { id: slotHover }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        // Miyabi: left and right click both open the app's options. The
                        // middle button does what left used to: it activates the app. An app
                        // with no menu keeps the usual left = activate, right = its own menu.
                        onClicked: mouse => {
                            const it = slot.modelData;
                            if (!it) return;
                            if (tray.isBattery(it)) { tray.devicesRequested(); return; }
                            const pt = slot.mapToGlobal(0, slot.height);
                            const gx = Math.round(pt.x);
                            const gy = Math.round(pt.y);
                            if (mouse.button === Qt.MiddleButton) Shell.Tray.activate(it.service, gx, gy);
                            else if (it.menu) trayMenu.openFor(it, slot);
                            else if (mouse.button === Qt.RightButton || it.itemIsMenu) Shell.Tray.contextMenu(it.service, gx, gy);
                            else Shell.Tray.activate(it.service, gx, gy);
                        }
                        onWheel: wheel => {
                            if (slot.modelData && !tray.isBattery(slot.modelData))
                                Shell.Tray.scroll(slot.modelData.service, wheel.angleDelta.y, "vertical");
                        }
                    }
                }
            }
        }
    }

    // The app's own menu, drawn by the shell. One per tray; it dismisses
    // itself when anything outside it is clicked.
    BarKit.TrayMenu {
        id: trayMenu
        edge: tray.edge
    }
}
