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

// A plain touch area: swipe for the arrows, hold after a swipe to repeat,
// tap to select and press and hold for the context menu
Rectangle {
    id: root

    signal feedback
    signal upPressed
    signal downPressed
    signal leftPressed
    signal rightPressed
    signal okPressed
    signal longPressed

    radius: Theme.paddingLarge
    color: Theme.rgba(Theme.primaryColor, 0.1)

    // Shows where the finger is
    Rectangle {
        x: Math.max(0, Math.min(root.width - width, touchArea.mouseX - width / 2))
        y: Math.max(0, Math.min(root.height - height, touchArea.mouseY - height / 2))
        width: Theme.itemSizeMedium
        height: width
        radius: width / 2
        color: Theme.rgba(Theme.highlightColor, 0.3)
        opacity: touchArea.pressed ? 1 : 0
        Behavior on opacity {
            FadeAnimation {
            }
        }
    }

    MouseArea {
        id: touchArea
        anchors.fill: parent
        // Otherwise a swipe would change the page
        preventStealing: true

        property real startX
        property real startY
        property bool swiped: false
        property bool held: false
        readonly property real threshold: Theme.itemSizeSmall * 0.6

        function move() {
            var dx = mouseX - startX
            var dy = mouseY - startY
            if (Math.abs(dx) > Math.abs(dy)) {
                if (dx > 0) root.rightPressed(); else root.leftPressed()
            } else {
                if (dy > 0) root.downPressed(); else root.upPressed()
            }
        }

        onPressed: {
            startX = mouse.x
            startY = mouse.y
            swiped = false
            held = false
            holdTimer.restart()
        }
        onPositionChanged: {
            if (swiped || held) {
                return
            }
            if (Math.max(Math.abs(mouse.x - startX), Math.abs(mouse.y - startY)) >= threshold) {
                swiped = true
                holdTimer.stop()
                root.feedback()
                move()
                repeatTimer.first = true
                repeatTimer.start()
            }
        }
        onReleased: {
            holdTimer.stop()
            repeatTimer.stop()
            if (!swiped && !held) {
                root.feedback()
                root.okPressed()
            }
        }
        onCanceled: {
            holdTimer.stop()
            repeatTimer.stop()
        }

        Timer {
            id: holdTimer
            interval: 800
            onTriggered: {
                touchArea.held = true
                root.feedback()
                root.longPressed()
            }
        }

        // The further the finger is from where it started, the faster it repeats
        Timer {
            id: repeatTimer
            property bool first: true
            readonly property real distance: Math.max(Math.abs(touchArea.mouseX - touchArea.startX),
                                                      Math.abs(touchArea.mouseY - touchArea.startY))
            repeat: true
            interval: first ? 500 : distance > root.width * 0.5 ? 80 : distance > root.width * 0.3 ? 150 : 250
            onTriggered: {
                first = false
                touchArea.move()
            }
        }
    }
}
