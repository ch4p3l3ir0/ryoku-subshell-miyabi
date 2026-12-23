import shell.barkit as Style
import QtQuick
import shell.services as Shell

// "On air", beside the time: a red plate with the light and how long it has
// been. A click ends the recording, a right click pauses it. Red whatever the
// theme: this one has to be seen.
Style.StyleRect {
    id: root

    required property var pal
    property real k: 1
    property real textPx: 12
    readonly property bool paused: Shell.Recorder.paused
    signal used(string how)

    function px(v) { return Math.round(v * root.k) }

    width: line.implicitWidth + px(14)
    height: textPx + px(8)
    radius: px(pal.radiusS)
    color: area.pressed ? "#b3261e" : (area.containsMouse ? "#ef4b41" : "#e0352b")
    opacity: Shell.Recorder.stopping ? 0.5 : 1

    Row {
        id: line
        anchors.centerIn: parent
        spacing: root.px(5)
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.px(9); height: width
            Rectangle {
                id: light
                anchors.centerIn: parent
                visible: !root.paused || area.containsMouse
                // under the pointer it is the stop sign
                width: root.px(area.containsMouse ? 8 : 7); height: width
                radius: area.containsMouse ? 1 : width / 2
                color: "white"
                SequentialAnimation on opacity {
                    running: root.visible && root.pal.animate && !root.paused && !area.containsMouse
                    loops: Animation.Infinite
                    onStopped: light.opacity = 1
                    NumberAnimation { to: 0.25; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
            }
            Row {
                anchors.centerIn: parent
                visible: root.paused && !area.containsMouse
                spacing: root.px(2)
                Repeater { model: 2; Rectangle { width: root.px(2.5); height: root.px(8); color: "white" } }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Shell.Recorder.elapsedText
            color: "white"
            font.family: root.pal.mono
            font.pixelSize: root.textPx
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => root.used(mouse.button === Qt.RightButton ? "right" : "click")
    }
}
