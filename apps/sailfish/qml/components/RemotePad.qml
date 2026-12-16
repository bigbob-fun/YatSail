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

// A full page remote control with buttons, used in portrait orientation
Item {
    id: root

    property string title
    property QtObject keys
    property QtObject player
    property QtObject currentItem: player ? player.currentItem : null
    property bool touchMode: false

    // Unit the layout is based on: the design is 664 units wide and at least 1230 high
    readonly property real u: Math.min(width / 664, height / 1230)

    signal windowRequested(string name)
    signal powerClicked
    signal keyboardClicked
    signal volumeDownClicked
    signal volumeUpClicked
    signal muteClicked
    signal nowPlayingClicked

    function feedback() {
        if (settings.hapticsEnabled) {
            rumbleEffect.start(1)
        }
    }

    HapticsEffect {
        id: rumbleEffect
        intensity: 0.50
        duration: 50
    }

    Item {
        id: header
        width: parent.width
        height: 104 * root.u

        Label {
            anchors {
                left: parent.left
                leftMargin: Theme.horizontalPageMargin + 24 * root.u
                right: powerButton.left
                verticalCenter: parent.verticalCenter
            }
            text: root.title
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeLarge
            truncationMode: TruncationMode.Fade
        }

        RemoteButton {
            id: powerButton
            anchors {
                right: parent.right
                rightMargin: 13 * root.u
                verticalCenter: parent.verticalCenter
            }
            width: 90 * root.u
            height: width
            flat: true
            iconName: "power"
            iconScale: 0.5
            onPressed: root.feedback()
            onTriggered: root.powerClicked()
        }
    }

    Rectangle {
        id: windowBar
        anchors.top: header.bottom
        width: parent.width
        height: 92 * root.u
        color: Theme.rgba(Theme.primaryColor, 0.1)

        Row {
            anchors.fill: parent

            Repeater {
                model: ["home", "movies", "tvshows", "music", "pictures"]

                RemoteButton {
                    width: windowBar.width / 5
                    height: windowBar.height
                    flat: true
                    iconName: modelData
                    iconScale: 0.55
                    onPressed: root.feedback()
                    onTriggered: root.windowRequested(modelData)
                }
            }
        }
    }

    Item {
        anchors {
            top: windowBar.bottom
            bottom: pad.top
        }
        width: parent.width

        Column {
            anchors.centerIn: parent
            spacing: 34 * root.u

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 27 * root.u

                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "volume-down"
                    repeats: true
                    onPressed: root.feedback()
                    onTriggered: root.volumeDownClicked()
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "mute"
                    onPressed: root.feedback()
                    onTriggered: root.muteClicked()
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "volume-up"
                    repeats: true
                    onPressed: root.feedback()
                    onTriggered: root.volumeUpClicked()
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 27 * root.u

                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "osd"
                    onPressed: root.feedback()
                    onTriggered: root.keys.osd()
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "fullscreen"
                    onPressed: root.feedback()
                    onTriggered: root.keys.fullscreen()
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "info"
                    onPressed: root.feedback()
                    onTriggered: root.keys.info()
                    onLongPressed: {
                        root.feedback()
                        root.keys.procinfo()
                    }
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "keyboard"
                    onPressed: root.feedback()
                    onTriggered: root.keyboardClicked()
                }
                RemoteButton {
                    width: 106 * root.u
                    height: width
                    iconName: "menu"
                    onPressed: root.feedback()
                    onTriggered: root.keys.contextMenu()
                }
            }
        }
    }

    Item {
        id: pad
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: nowPlaying.top
            bottomMargin: 27 * root.u
        }
        width: 638 * root.u
        height: width

        ArrowButtons {
            anchors.fill: parent
            visible: !root.touchMode
            buttonSize: 195 * root.u
            offset: 221.5 * root.u
            onFeedback: root.feedback()
            onUpPressed: root.keys.up()
            onDownPressed: root.keys.down()
            onLeftPressed: root.keys.left()
            onRightPressed: root.keys.right()
            onOkPressed: root.keys.select()
        }

        TouchPad {
            anchors.fill: parent
            visible: root.touchMode
            onFeedback: root.feedback()
            onUpPressed: root.keys.up()
            onDownPressed: root.keys.down()
            onLeftPressed: root.keys.left()
            onRightPressed: root.keys.right()
            onOkPressed: root.keys.select()
            onLongPressed: root.keys.contextMenu()
        }

        RemoteButton {
            width: (root.touchMode ? 90 : 195) * root.u
            height: width
            opacity: root.touchMode ? 0.5 : 1
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            flat: true
            iconName: "back"
            iconScale: root.touchMode ? 0.55 : 0.34
            onPressed: root.feedback()
            onTriggered: root.keys.back()
        }

        RemoteButton {
            width: 90 * root.u
            height: width
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            flat: true
            opacity: 0.5
            iconName: root.touchMode ? "buttons" : "touch"
            iconScale: 0.55
            onPressed: root.feedback()
            onTriggered: root.touchMode = !root.touchMode
        }
    }

    // Keeps its place when nothing is playing, so that the buttons do not move
    Item {
        id: nowPlaying
        anchors.bottom: parent.bottom
        width: parent.width
        height: 100 * root.u
        opacity: root.player ? 1 : 0
        enabled: !!root.player
        Behavior on opacity {
            FadeAnimation {
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.rgba(Theme.primaryColor, 0.1)
        }

        Rectangle {
            width: parent.width
            height: 4 * root.u
            color: Theme.rgba(Theme.highlightColor, 0.3)

            Rectangle {
                width: root.player ? parent.width * Math.max(0, Math.min(100, root.player.percentage)) / 100 : 0
                height: parent.height
                color: Theme.highlightColor
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.nowPlayingClicked()
        }

        Image {
            id: thumbnail
            anchors {
                left: parent.left
                leftMargin: 13 * root.u
                verticalCenter: parent.verticalCenter
            }
            width: source == "" ? 0 : 56 * root.u
            height: 78 * root.u
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            sourceSize.height: height
            source: root.currentItem ? root.currentItem.thumbnail : ""
        }

        Column {
            anchors {
                left: thumbnail.right
                leftMargin: 13 * root.u
                right: playerButtons.left
                verticalCenter: parent.verticalCenter
            }

            Label {
                width: parent.width
                text: root.currentItem ? root.currentItem.title : ""
                font.pixelSize: Theme.fontSizeSmall
                truncationMode: TruncationMode.Fade
            }
            Label {
                width: parent.width
                visible: text.length > 0
                text: root.currentItem ? root.currentItem.tvShow || root.currentItem.artist
                                         || root.currentItem.genre : ""
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall
                truncationMode: TruncationMode.Fade
            }
        }

        Row {
            id: playerButtons
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            RemoteButton {
                width: 94 * root.u
                height: width
                flat: true
                iconName: "stop"
                iconScale: 0.45
                onPressed: root.feedback()
                onTriggered: root.player.stop()
            }
            RemoteButton {
                width: 94 * root.u
                height: width
                flat: true
                iconName: root.player && root.player.speed === 1
                          && root.player.state === "playing" ? "pause" : "play"
                iconScale: 0.45
                onPressed: root.feedback()
                onTriggered: root.player.playPause()
            }
            RemoteButton {
                width: 94 * root.u
                height: width
                flat: true
                iconName: "next"
                iconScale: 0.45
                onPressed: root.feedback()
                onTriggered: root.player.skipNext()
            }
        }
    }
}
