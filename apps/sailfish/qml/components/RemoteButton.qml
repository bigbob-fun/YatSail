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

// A button of the remote control: acts when pressed, can repeat while it is held
MouseArea {
    id: root

    property string iconName
    property bool accent: false
    property bool flat: false
    property bool round: false
    property bool repeats: false
    property real iconScale: 0.6

    signal triggered
    signal longPressed

    property bool _down: pressed && containsMouse

    preventStealing: true

    // Repeating buttons act at once, the others on release so that a long press can be told apart
    onPressed: {
        if (repeats) {
            triggered()
            repeatTimer.interval = 500
            repeatTimer.restart()
        }
    }
    onReleased: repeatTimer.stop()
    onCanceled: repeatTimer.stop()
    onClicked: if (!repeats) triggered()
    onPressAndHold: if (!repeats) longPressed()

    Timer {
        id: repeatTimer
        repeat: true
        onTriggered: {
            interval = 150
            root.triggered()
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.flat || root._down
        radius: root.round ? width / 2 : Math.min(width * 0.2, Theme.paddingLarge)
        color: root._down ? Theme.rgba(Theme.highlightBackgroundColor, 0.5)
                          : root.round ? Theme.rgba(Theme.primaryColor, 0.2)
                                       : Theme.rgba(Theme.primaryColor, 0.1)
    }

    HighlightImage {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * root.iconScale
        height: width
        sourceSize.width: 192
        sourceSize.height: 192
        smooth: true
        source: root.iconName.length > 0 ? "../icons/remote-" + root.iconName + ".png" : ""
        color: root.accent ? Theme.highlightColor : Theme.primaryColor
        highlighted: root._down
    }
}
