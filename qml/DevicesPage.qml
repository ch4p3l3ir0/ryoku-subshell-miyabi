pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import "Lang.js" as L

// The Devices sheet 電: one raised card per wireless device, with its icon,
// name, state, level and a hairline fill. Data comes from DeviceBatteries.qml.
Flickable {
    id: page

    required property var pal
    property real k: 1
    property var devices: []

    // Main.qml sizes the sheet with these.
    readonly property int rowH: 58
    readonly property int rowGap: 8

    function px(v) { return Math.round(v * page.k) }

    clip: true
    contentHeight: list.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height + 2

    Column {
        id: list
        width: page.width
        spacing: page.px(page.rowGap)

        Text {
            visible: page.devices.length === 0
            width: parent.width
            text: L.t("No wireless device found.")
            color: page.pal.inkMuted
            font.family: page.pal.text
            font.pixelSize: page.px(12)
        }

        Repeater {
            model: page.devices

            Style.StyleRect {
                id: card
                required property var modelData
                // Asleep or switched off: a faded outline under a moon, and the last known level.
                readonly property bool resting: modelData.asleep && !modelData.absent
                readonly property color tone: modelData.low ? page.pal.urgent : resting ? page.pal.inkMuted : page.pal.ink
                width: list.width
                height: page.px(page.rowH)
                radius: page.px(page.pal.radiusM)
                color: page.pal.raised
                border.width: 1
                border.color: page.pal.lineSoft

                Style.StyleRect {
                    id: plate
                    anchors.left: parent.left
                    anchors.leftMargin: page.px(11)
                    anchors.verticalCenter: parent.verticalCenter
                    width: page.px(36)
                    height: width
                    radius: page.px(page.pal.radiusM)
                    color: page.pal.raised
                    border.width: 1
                    border.color: page.pal.lineSoft
                    MiyabiIcon {
                        anchors.centerIn: parent
                        text: card.modelData.icon
                        fill: card.resting ? 0 : 1
                        color: card.tone
                        opacity: card.resting ? 0.6 : 1
                        font.pixelSize: page.px(21)
                    }
                    Rectangle {
                        visible: card.resting
                        anchors { right: parent.right; top: parent.top; margins: -page.px(5) }
                        width: page.px(17); height: width; radius: width / 2
                        color: page.pal.raised
                        border.width: 1
                        border.color: page.pal.lineSoft
                        MiyabiIcon {
                            anchors.centerIn: parent
                            text: "bedtime"
                            fill: 1
                            color: page.pal.seal
                            font.pixelSize: page.px(11)
                        }
                    }
                }

                MiyabiIcon {
                    visible: card.modelData.charging || card.modelData.full
                    anchors.right: figure.left
                    anchors.rightMargin: page.px(3)
                    anchors.verticalCenter: figure.verticalCenter
                    text: "bolt"
                    fill: 1
                    color: page.pal.seal
                    font.pixelSize: page.px(16)
                }
                Text {
                    id: figure
                    anchors.right: parent.right
                    anchors.rightMargin: page.px(14)
                    anchors.baseline: title.baseline
                    text: card.modelData.value + (card.modelData.percent >= 0 ? "%" : "")
                    color: card.tone
                    font.family: page.pal.text
                    font.pixelSize: page.px(15)
                    font.weight: Font.Medium
                    font.features: { "tnum": 1 }
                }

                Text {
                    id: title
                    anchors.left: plate.right
                    anchors.leftMargin: page.px(12)
                    anchors.right: figure.left
                    anchors.rightMargin: page.px(24)
                    y: page.px(8)
                    text: card.modelData.label
                    color: page.pal.ink
                    font.family: page.pal.text
                    font.pixelSize: page.px(13)
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Eyebrow {
                    id: sub
                    anchors.left: title.left
                    anchors.right: figure.right
                    anchors.top: title.bottom
                    anchors.topMargin: page.px(1)
                    pal: page.pal
                    k: page.k
                    color: card.modelData.low ? page.pal.urgent : page.pal.inkMuted
                    // the time left once it is known, else how it is connected
                    readonly property string tail: card.modelData.hoursLeft !== null
                        ? "~" + Math.max(1, Math.round(card.modelData.hoursLeft)) + " " + L.t("h left") : card.modelData.via
                    text: [card.modelData.state, tail].filter(t => t).join(" · ").toUpperCase()
                }

                Rectangle {
                    visible: card.modelData.percent >= 0
                    anchors.left: title.left
                    anchors.right: figure.right
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: page.px(8)
                    height: Math.max(2, page.px(3))
                    radius: height / 2
                    color: page.pal.hover
                    Rectangle {
                        width: Math.max(height, parent.width * Math.min(100, card.modelData.percent) / 100)
                        height: parent.height
                        radius: height / 2
                        color: card.modelData.low ? page.pal.urgent : page.pal.seal
                        opacity: card.resting ? 0.45 : 1
                        Behavior on width { enabled: page.pal.animate; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }
    }
}
