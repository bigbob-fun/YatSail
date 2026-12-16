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

    Component {
        id: buttonComponent

        MouseArea {
            id: button

            width: root.buttonSize
            height: width
            preventStealing: true

            onPressed: {
                root.feedback()
                action()
                if (repeats) {
                    repeatTimer.interval = 500
                    repeatTimer.restart()
                }
            }
            onReleased: repeatTimer.stop()
            onCanceled: repeatTimer.stop()

            Timer {
                id: repeatTimer
                repeat: true
                onTriggered: {
                    interval = 150
                    button.action()
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.paddingMedium
                color: Theme.rgba(button.pressed && button.containsMouse
                                  ? Theme.highlightBackgroundColor : Theme.primaryColor,
                                  button.pressed && button.containsMouse ? 0.5 : 0.12)
            }

            Icon {
                anchors.centerIn: parent
                visible: iconName.length > 0
                source: iconName.length > 0 ? "image://theme/" + iconName : ""
                highlighted: button.pressed
            }

            Label {
                anchors.centerIn: parent
                visible: iconName.length === 0
                text: "OK"
                font.pixelSize: Theme.fontSizeLarge
                highlighted: button.pressed
            }

            function action() {
                switch (direction) {
                case "up": root.upPressed(); break
                case "down": root.downPressed(); break
                case "left": root.leftPressed(); break
                case "right": root.rightPressed(); break
                default: root.okPressed()
                }
            }
        }
    }

    Loader {
        property string direction: "up"
        property string iconName: "icon-m-up"
        property bool repeats: true
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -root.offset
        sourceComponent: buttonComponent
    }
    Loader {
        property string direction: "down"
        property string iconName: "icon-m-down"
        property bool repeats: true
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.offset
        sourceComponent: buttonComponent
    }
    Loader {
        property string direction: "left"
        property string iconName: "icon-m-left"
        property bool repeats: true
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -root.offset
        sourceComponent: buttonComponent
    }
    Loader {
        property string direction: "right"
        property string iconName: "icon-m-right"
        property bool repeats: true
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.offset
        sourceComponent: buttonComponent
    }
    Loader {
        property string direction: "ok"
        property string iconName: ""
        property bool repeats: false
        anchors.centerIn: parent
        sourceComponent: buttonComponent
    }
}
