import QtQuick
Rectangle {
    property string icon
    property bool on: false
    property color tone: "#3a1a22"
    signal clicked()
    implicitWidth: 36; implicitHeight: 36
    radius: area.pressed ? 10 : height / 2
    color: on ? "#ff4060" : tone
    opacity: enabled ? 1 : 0.4
    Behavior on radius { NumberAnimation { duration: 350 } }
    Ico { anchors.centerIn: parent; source: parent.icon; color: parent.on ? "#14090c" : "#eee4e6" }
    MouseArea { id: area; anchors.fill: parent; onClicked: parent.clicked() }
}
