import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.private.mpris as Mpris
Card {
    title: "Media"
    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    Image { visible: source != ""; source: player ? player.artUrl : ""; Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 110; Layout.preferredHeight: 110; fillMode: Image.PreserveAspectCrop }
    Label { Layout.fillWidth: true; Layout.maximumWidth: 260; text: player && player.track ? player.track : "Nothing playing" }
    Label { Layout.fillWidth: true; Layout.maximumWidth: 260; opacity: 0.7; text: player ? player.artist : "" }
    RowLayout {
        Layout.alignment: Qt.AlignHCenter; visible: !!player
        Button { text: "⏮"; onClicked: player.Previous() }
        Button { text: "⏯"; onClicked: player.PlayPause() }
        Button { text: "⏭"; onClicked: player.Next() }
    }
}
