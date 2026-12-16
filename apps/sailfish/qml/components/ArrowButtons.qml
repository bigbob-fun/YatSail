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

// Up/down/left/right and OK buttons, an alternative to swiping on the GesturePad
Item {
    id: root

    property real buttonSize: height * 0.29
    property real offset: height * 0.33

    signal upPressed
    signal downPressed
    signal leftPressed
    signal rightPressed
    signal okPressed
    signal feedback

    RemoteButton {
        width: root.buttonSize
        height: width
        anchors.centerIn: parent
        iconScale: 0.48
        anchors.verticalCenterOffset: -root.offset
        iconName: "up"
        accent: true
        repeats: true
        onPressed: root.feedback()
        onTriggered: root.upPressed()
    }
    RemoteButton {
        width: root.buttonSize
        height: width
        anchors.centerIn: parent
        iconScale: 0.48
        anchors.verticalCenterOffset: root.offset
        iconName: "down"
        accent: true
        repeats: true
        onPressed: root.feedback()
        onTriggered: root.downPressed()
    }
    RemoteButton {
        width: root.buttonSize
        height: width
        anchors.centerIn: parent
        iconScale: 0.48
        anchors.horizontalCenterOffset: -root.offset
        iconName: "left"
        accent: true
        repeats: true
        onPressed: root.feedback()
        onTriggered: root.leftPressed()
    }
    RemoteButton {
        width: root.buttonSize
        height: width
        anchors.centerIn: parent
        iconScale: 0.48
        anchors.horizontalCenterOffset: root.offset
        iconName: "right"
        accent: true
        repeats: true
        onPressed: root.feedback()
        onTriggered: root.rightPressed()
    }
    RemoteButton {
        width: root.buttonSize
        height: width
        anchors.centerIn: parent
        iconScale: 0.48
        iconName: "ok"
        onPressed: root.feedback()
        onTriggered: root.okPressed()
    }
}
