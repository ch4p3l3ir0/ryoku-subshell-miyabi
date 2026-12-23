pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Lang.js" as L

// Picks a colour off a still of the screen: an eyedropper for a pointer, and a
// loupe with the pixels around it. Click or Enter copies, the wheel zooms, the
// arrows move one pixel, Escape or a right click leaves.
Item {
    id: root

    required property var pal
    property bool open: false
    property int cells: 15
    property string stamp: ""
    readonly property string dir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    function still(name) { return root.dir + "/miyabi-pick-" + root.stamp + "-" + name + ".ppm" }

    function start() {
        if (root.open || shoot.running) return;
        root.stamp = String(Date.now());
        // screen, file, screen, file... The pictures are the user's screen: only they may read them.
        const args = [];
        for (const s of Quickshell.screens) args.push(s.name, root.still(s.name));
        shoot.command = ["sh", "-c", "umask 077; while [ $# -gt 1 ]; do grim -t ppm -o \"$1\" \"$2\" || exit 1; shift 2; done", "sh"].concat(args);
        shoot.running = true;
    }
    function close() {
        if (!root.open) return;
        root.open = false;
        root.sweep();
    }
    function sweep() {
        Quickshell.execDetached(["rm", "-f", "--"].concat(Quickshell.screens.map(s => root.still(s.name))));
    }
    function take(hex) {
        root.close();
        if (hex === "") return;
        Quickshell.execDetached(["wl-copy", "--", hex]);
        Quickshell.execDetached(["notify-send", "-a", "Miyabi", "-i", "material:colorize", "--", hex, L.t("Copied")]);
    }
    Component.onDestruction: root.close()

    Process {
        id: shoot
        onExited: code => {
            if (code === 0) { root.open = true; return; }
            root.sweep();
            Quickshell.execDetached(["notify-send", "-a", "Miyabi", "-i", "material:colorize", "--", L.t("Colour picker"), L.t("The screen could not be read.")]);
        }
    }

    Variants {
        model: root.open ? Quickshell.screens : []
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "miyabi-colour"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            // The pixel under the tip, in the picture's own pixels (they are not
            // the window's on a scaled screen).
            readonly property real dpr: picture.implicitWidth > 0 && width > 0 ? picture.implicitWidth / width : 1
            property int px: 0
            property int py: 0
            property bool aimed: false
            property string hex: ""
            function aim(x, y) {
                if (picture.status !== Image.Ready) return;
                win.px = Math.max(0, Math.min(picture.implicitWidth - 1, x));
                win.py = Math.max(0, Math.min(picture.implicitHeight - 1, y));
                win.aimed = true;
                probe.requestPaint();
            }
            function follow() { win.aim(Math.floor(area.mouseX * win.dpr), Math.floor(area.mouseY * win.dpr)) }

            Image {
                id: picture
                anchors.fill: parent
                source: "file://" + root.still(win.modelData.name)
                cache: false
                smooth: false
                onStatusChanged: if (status === Image.Ready && area.containsMouse) win.follow()
            }

            // One pixel, drawn only to be read.
            Canvas {
                id: probe
                width: 1; height: 1
                opacity: 0.01
                renderStrategy: Canvas.Immediate
                Component.onCompleted: loadImage(picture.source)
                onImageLoaded: requestPaint()
                onPaint: {
                    if (!isImageLoaded(picture.source) || !win.aimed) return;
                    const c = getContext("2d");
                    c.drawImage(picture.source, win.px, win.py, 1, 1, 0, 0, 1, 1);
                    const d = c.getImageData(0, 0, 1, 1).data;
                    win.hex = "#" + [d[0], d[1], d[2]].map(v => (v < 16 ? "0" : "") + v.toString(16)).join("");
                }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.BlankCursor
                onEntered: win.follow()
                onPositionChanged: win.follow()
                onExited: win.aimed = false
                onClicked: mouse => mouse.button === Qt.RightButton ? root.close() : root.take(win.hex)
                onWheel: wheel => root.cells = Math.max(7, Math.min(31, root.cells + (wheel.angleDelta.y > 0 ? -2 : 2)))
            }
            Item {
                focus: true
                Keys.onPressed: event => {
                    const k = event.key;
                    if (k === Qt.Key_Escape) root.close();
                    else if (k === Qt.Key_Return || k === Qt.Key_Enter) root.take(win.hex);
                    else if (k === Qt.Key_Left) win.aim(win.px - 1, win.py);
                    else if (k === Qt.Key_Right) win.aim(win.px + 1, win.py);
                    else if (k === Qt.Key_Up) win.aim(win.px, win.py - 1);
                    else if (k === Qt.Key_Down) win.aim(win.px, win.py + 1);
                    else return;
                    event.accepted = true;
                }
            }

            readonly property real tipX: (px + 0.5) / dpr
            readonly property real tipY: (py + 0.5) / dpr

            // The eyedropper, its tip on the pixel. Two inks, to show on anything.
            Repeater {
                model: [[-1, 0], [1, 0], [0, -1], [0, 1], [0, 0]]
                MiyabiIcon {
                    required property var modelData
                    required property int index
                    visible: win.aimed
                    x: win.tipX - width * 0.13 + modelData[0]
                    y: win.tipY - height * 0.87 + modelData[1]
                    text: "colorize"
                    color: index === 4 ? "white" : "black"
                    font.pixelSize: 26
                }
            }

            Style.StyleRect {
                id: loupe
                visible: win.aimed
                readonly property real side: 165
                readonly property real gap: 26
                width: side + 12
                height: side + 12 + 34
                x: win.tipX + gap + width > win.width ? win.tipX - gap - width : win.tipX + gap
                y: Math.max(8, Math.min(win.height - height - 8, win.tipY - gap - height < 8 ? win.tipY + gap : win.tipY - gap - height))
                radius: root.pal.radiusL
                color: root.pal.paper
                border.width: 1
                border.color: root.pal.lineStrong

                Item {
                    id: glass
                    x: 6; y: 6
                    width: loupe.side; height: loupe.side
                    clip: true
                    readonly property real cell: width / root.cells
                    Rectangle { anchors.fill: parent; color: "black" }
                    Image {
                        source: picture.source
                        cache: false
                        smooth: false
                        width: implicitWidth * glass.cell
                        height: implicitHeight * glass.cell
                        x: (Math.floor(root.cells / 2) - win.px) * glass.cell
                        y: (Math.floor(root.cells / 2) - win.py) * glass.cell
                    }
                    // where one pixel ends and the next begins
                    Repeater {
                        model: root.cells <= 21 ? (root.cells - 1) * 2 : 0
                        Rectangle {
                            required property int index
                            readonly property bool down: index % 2 === 0
                            readonly property real at: (Math.floor(index / 2) + 1) * glass.cell
                            x: down ? at : 0; y: down ? 0 : at
                            width: down ? 1 : glass.width; height: down ? glass.height : 1
                            color: "#808080"; opacity: 0.22
                        }
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: glass.cell + 4; height: width
                        color: "transparent"; border.width: 1; border.color: "black"
                        Rectangle { anchors.fill: parent; anchors.margins: 1; color: "transparent"; border.width: 1; border.color: "white" }
                    }
                }
                Row {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 }
                    spacing: 8
                    Rectangle {
                        width: 18; height: 18; radius: root.pal.radiusS - 2
                        color: win.hex || "transparent"
                        border.width: 1; border.color: root.pal.line
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.hex
                        color: root.pal.ink
                        font.family: root.pal.mono
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
