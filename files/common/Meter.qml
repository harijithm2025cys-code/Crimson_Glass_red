import QtQuick
import QtQuick.Layouts
ColumnLayout {
    property string name
    property real value: 0
    property string extra: ""
    spacing: 3; Layout.fillWidth: true
    RowLayout {
        Label { text: name; Layout.fillWidth: true }
        Label { text: Math.round(value || 0) + "%" + (extra ? "  " + extra : "") }
    }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 8; radius: 4; color: "#44ffffff"
        Rectangle { width: parent.width * Math.max(0, Math.min(100, value || 0)) / 100; height: 8; radius: 4; color: "#dc143c"
            Behavior on width { NumberAnimation { duration: 700 } } }
    }
}
