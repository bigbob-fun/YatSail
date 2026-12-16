/*****************************************************************************
 * This file is part of Kodimote                                             *
 *                                                                           *
 * Kodimote is free software: you can redistribute it and/or modify          *
 * it under the terms of the GNU General Public License as published by      *
 * the Free Software Foundation, either version 3 of the License, or         *
 * (at your option) any later version.                                       *
 *                                                                           *
 * Kodimote is distributed in the hope that it will be useful,               *
 * but WITHOUT ANY WARRANTY; without even the implied warranty of            *
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the             *
 * GNU General Public License for more details.                              *
 *                                                                           *
 * You should have received a copy of the GNU General Public License         *
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.     *
 *                                                                           *
 ****************************************************************************/
import QtQuick 2.2
import Sailfish.Silica 1.0
import QtFeedback 5.0

// A full page view of the playing item with the player controls, used in portrait orientation
Item {
    id: root

    property QtObject player
    property QtObject currentItem: player ? player.currentItem : null
    property bool isAudio: false
    property bool repeatOne: false
    property bool repeatActive: false
    property bool detailsVisible: false

    readonly property real u: Math.min(width / 664, height / 1230)

    signal playlistClicked
    signal audioTrackClicked
    signal subtitleClicked
    signal repeatClicked
    signal aspectRatioClicked

    function feedback() {
        if (settings.hapticsEnabled) {
            rumbleEffect.start(1)
        }
    }

    // "loading" is returned until the image is in the cache, and the cache folder without an image
    function image(file) {
        return file && file !== "loading" && file.charAt(file.length - 1) !== "/" ? file : ""
    }

    onCurrentItemChanged: if (!currentItem) detailsVisible = false

    HapticsEffect {
        id: rumbleEffect
        intensity: 0.50
        duration: 50
    }

    // Backdrop for covers, which are shown whole
    Image {
        anchors.fill: parent
        visible: root.isAudio
        fillMode: Image.PreserveAspectCrop
        clip: true
        asynchronous: true
        opacity: 0.25
        source: visible && root.currentItem ? image(root.currentItem.thumbnail) : ""
    }

    Image {
        anchors {
            fill: parent
            topMargin: root.isAudio ? header.height : 0
            bottomMargin: root.isAudio ? controls.height : 0
        }
        fillMode: root.isAudio ? Image.PreserveAspectFit : Image.PreserveAspectCrop
        clip: true
        asynchronous: true
        opacity: root.detailsVisible ? 0.15 : 1
        Behavior on opacity {
            FadeAnimation {
            }
        }
        source: root.currentItem ? image(root.currentItem.thumbnail) || image(root.currentItem.fanart) : ""
    }

    Rectangle {
        anchors.fill: header
        visible: !!root.player
        color: Theme.rgba(Theme.overlayBackgroundColor, 0.7)
    }

    Rectangle {
        anchors {
            top: controls.top
            topMargin: -60 * root.u
            bottom: controls.top
            bottomMargin: -optionRow.height
        }
        width: parent.width
        visible: !!root.player
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Theme.rgba(Theme.overlayBackgroundColor, 0.7) }
        }
    }

    Rectangle {
        anchors {
            top: controls.top
            topMargin: optionRow.height
            bottom: parent.bottom
        }
        width: parent.width
        visible: !!root.player
        color: Theme.rgba(Theme.overlayBackgroundColor, 0.7)
    }

    Item {
        id: header
        width: parent.width
        height: 130 * root.u

        Column {
            anchors {
                left: parent.left
                leftMargin: Theme.horizontalPageMargin + 24 * root.u
                right: headerButtons.left
                verticalCenter: parent.verticalCenter
            }

            Label {
                width: parent.width
                text: root.currentItem ? root.currentItem.title : ""
                color: Theme.highlightColor
                font.pixelSize: Theme.fontSizeLarge
                truncationMode: TruncationMode.Fade
            }
            Label {
                width: parent.width
                visible: text.length > 0
                text: {
                    var item = root.currentItem
                    if (!item) {
                        return ""
                    }
                    if (item.tvShow) {
                        return item.tvShow + (item.season > -1 && item.episode > -1
                                              ? " " + item.season + "x" + item.episode : "")
                    }
                    if (item.artist) {
                        return item.artist + (item.album ? " - " + item.album : "")
                    }
                    return item.genre
                }
                font.pixelSize: Theme.fontSizeSmall
                truncationMode: TruncationMode.Fade
            }
        }

        Row {
            id: headerButtons
            anchors {
                right: parent.right
                rightMargin: 13 * root.u
                verticalCenter: parent.verticalCenter
            }
            visible: !!root.player

            RemoteButton {
                width: 86 * root.u
                height: width
                flat: true
                iconName: "info"
                iconScale: 0.55
                accent: root.detailsVisible
                onPressed: root.feedback()
                onTriggered: root.detailsVisible = !root.detailsVisible
            }
            RemoteButton {
                width: 86 * root.u
                height: width
                flat: true
                iconName: "playlist"
                iconScale: 0.55
                onPressed: root.feedback()
                onTriggered: root.playlistClicked()
            }
        }
    }

    SilicaFlickable {
        anchors {
            top: header.bottom
            bottom: controls.top
        }
        width: parent.width
        visible: root.detailsVisible
        clip: true
        contentHeight: details.height

        Loader {
            id: details
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * x
            active: root.detailsVisible && !!root.currentItem
            source: active ? "NowPlayingDetails.qml" : ""
        }

        VerticalScrollDecorator {
        }
    }

    Label {
        anchors.centerIn: parent
        visible: !root.player
        text: qsTr("Nothing is playing")
        color: Theme.secondaryHighlightColor
        font.pixelSize: Theme.fontSizeExtraLarge
    }

    Column {
        id: controls
        anchors {
            bottom: parent.bottom
            bottomMargin: 40 * root.u
        }
        width: parent.width
        spacing: 10 * root.u
        visible: !!root.player

        Row {
            id: optionRow
            anchors.horizontalCenter: parent.horizontalCenter

            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                iconName: root.repeatOne ? "repeat-one" : "repeat"
                iconScale: 0.5
                accent: root.repeatActive
                onPressed: root.feedback()
                onTriggered: root.repeatClicked()
            }
            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                enabled: !root.isAudio && !!root.player && root.player.audiostreams.length > 0
                opacity: enabled ? 1 : 0.3
                iconName: "audio-track"
                iconScale: 0.5
                onPressed: root.feedback()
                onTriggered: root.audioTrackClicked()
            }
            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                iconName: "stop"
                iconScale: 0.5
                onPressed: root.feedback()
                onTriggered: root.player.stop()
            }
            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                enabled: !root.isAudio && !!root.player && root.player.subtitles.length > 0
                opacity: enabled ? 1 : 0.3
                iconName: "subtitles"
                iconScale: 0.5
                accent: enabled && root.player.currentSubtitle >= 0
                onPressed: root.feedback()
                onTriggered: root.subtitleClicked()
            }
            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                enabled: !root.isAudio
                opacity: enabled ? 1 : 0.3
                iconName: "zoom"
                iconScale: 0.5
                onPressed: root.feedback()
                onTriggered: root.aspectRatioClicked()
            }
            RemoteButton {
                width: 110 * root.u
                height: 100 * root.u
                flat: true
                iconName: "shuffle"
                iconScale: 0.5
                accent: !!root.player && root.player.shuffle
                onPressed: root.feedback()
                onTriggered: root.player.shuffle = !root.player.shuffle
            }
        }

        Slider {
            id: slider
            width: parent.width
            leftMargin: 40 * root.u
            rightMargin: 40 * root.u
            minimumValue: 0
            maximumValue: 100
            handleVisible: true
            onReleased: root.player.seek(value)

            Binding {
                target: slider
                property: "value"
                value: root.player ? root.player.percentage : 0
                when: !slider.down
            }
        }

        Item {
            width: parent.width
            height: timeLabel.height

            Label {
                id: timeLabel
                x: 40 * root.u
                text: !root.player ? "" : slider.down ? root.player.calculateTimeString(slider.value)
                                                      : root.player.timeString
                font.pixelSize: Theme.fontSizeSmall
                color: slider.down ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !!root.player && (root.player.speed > 1 || root.player.speed < 0)
                text: root.player ? root.player.speed + "x" : ""
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: 40 * root.u
                text: {
                    if (!root.player) {
                        return ""
                    }
                    // The end time has no change signal for seeks and pauses, follow the position
                    root.player.timeString
                    return root.player.totalTimeString + " [" + root.player.endTimeString + "]"
                }
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14 * root.u

            RemoteButton {
                width: 104 * root.u
                height: 130 * root.u
                flat: true
                iconName: "previous"
                onPressed: root.feedback()
                onTriggered: root.player.skipPrevious()
            }
            RemoteButton {
                width: 104 * root.u
                height: 130 * root.u
                flat: true
                iconName: "rewind"
                accent: !!root.player && root.player.speed < 0
                onPressed: root.feedback()
                onTriggered: root.player.seekBackward()
            }
            RemoteButton {
                width: 130 * root.u
                height: width
                round: true
                iconName: root.player && root.player.speed === 1
                          && root.player.state === "playing" ? "pause" : "play"
                iconScale: 0.5
                onPressed: root.feedback()
                onTriggered: root.player.playPause()
            }
            RemoteButton {
                width: 104 * root.u
                height: 130 * root.u
                flat: true
                iconName: "forward"
                accent: !!root.player && root.player.speed > 1
                onPressed: root.feedback()
                onTriggered: root.player.seekForward()
            }
            RemoteButton {
                width: 104 * root.u
                height: 130 * root.u
                flat: true
                iconName: "next"
                onPressed: root.feedback()
                onTriggered: root.player.skipNext()
            }
        }
    }
}
