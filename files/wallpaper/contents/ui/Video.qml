import QtQuick
import QtMultimedia

Item {
    property alias source: player.source
    MediaPlayer {
        id: player
        videoOutput: screen; loops: MediaPlayer.Infinite
        onMediaStatusChanged: if (mediaStatus === MediaPlayer.LoadedMedia) play()
    }
    VideoOutput { id: screen; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }
}
