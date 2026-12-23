import shell.barkit as Style
import QtQuick

// Seal badge, title and eyebrow, with an optional button: close, or an action.
Item {
    id: root

    required property var pal
    property real k: 1
    property string glyph: ""
    // A Material Symbols name, drawn instead of the kanji when set.
    property string icon: ""
    property string title: ""
    property string eyebrow: ""
    property bool closable: true

    // A Material Symbols name: the button at the end does this instead of closing.
    property string actionIcon: ""

    signal closeClicked()
    signal actionClicked()

    function px(v) { return Math.round(v * root.k) }

    width: parent ? parent.width : px(300)
    implicitHeight: px(38)
    height: implicitHeight

    Style.StyleRect {
        id: badge
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: root.px(36)
        height: width
        radius: root.px(root.pal.radiusM)
        color: root.pal.seal
        Text {
            anchors.centerIn: parent
            visible: root.icon.length === 0
            text: root.glyph
            color: root.pal.onSeal
            font.family: root.pal.jp
            font.pixelSize: root.px(19)
        }
        MiyabiIcon {
            anchors.centerIn: parent
            visible: root.icon.length > 0
            text: root.icon
            fill: 1
            color: root.pal.onSeal
            font.pixelSize: root.px(22)
        }
    }

    Column {
        anchors.left: badge.right
        anchors.leftMargin: root.px(12)
        anchors.right: closeBtn.visible ? closeBtn.left : parent.right
        anchors.rightMargin: root.px(8)
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.px(1)
        Text {
            width: parent.width
            text: root.title
            color: root.pal.ink
            font.family: root.pal.display
            font.pixelSize: root.px(18)
            elide: Text.ElideRight
        }
        Eyebrow { width: parent.width; pal: root.pal; k: root.k; text: root.eyebrow }
    }

    Style.StyleRect {
        id: closeBtn
        visible: root.closable || root.actionIcon.length > 0
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.px(root.actionIcon.length > 0 ? 36 : 30)
        height: width
        radius: root.px(root.pal.radiusM)
        color: closeArea.pressed ? root.pal.press : (closeArea.containsMouse ? root.pal.hover : "transparent")
        border.width: 1
        border.color: closeArea.containsMouse ? root.pal.line : root.pal.lineSoft
        Behavior on color { enabled: root.pal.animate; ColorAnimation { duration: 110 } }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1
            visible: root.actionIcon.length === 0
            text: "×"
            color: closeArea.containsMouse ? root.pal.ink : root.pal.inkMuted
            font.family: root.pal.mono
            font.pixelSize: root.px(17)
        }
        MiyabiIcon {
            anchors.centerIn: parent
            visible: root.actionIcon.length > 0
            text: root.actionIcon
            color: closeArea.containsMouse ? root.pal.ink : root.pal.inkMuted
            font.pixelSize: root.px(20)
        }
        MouseArea {
            id: closeArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.actionIcon.length > 0 ? root.actionClicked() : root.closeClicked()
        }
    }
}
