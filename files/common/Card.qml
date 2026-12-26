import QtQuick
import QtQuick.Layouts
Rectangle {
    default property alias content: col.data
    property string title: ""
    color: "#99180c10"; radius: 22; border.width: 1; border.color: "#66dc143c"
    implicitWidth: col.implicitWidth + 28; implicitHeight: col.implicitHeight + 28
    ColumnLayout {
        id: col
        anchors.fill: parent; anchors.margins: 14; spacing: 8
        Text { visible: text !== ""; text: title; color: "#ff4060"; font.bold: true; font.pixelSize: 14 }
    }
}
