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

Page {
    allowedOrientations: appWindow.orientationSetting

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column
            width: parent.width

            PageHeader {
                title: qsTr("Kodi on %1").arg(kodi.connectedHostName)
            }

            Repeater {
                model: [
                    { "text": qsTr("Quit"), "available": true, "action": "quit" },
                    { "text": qsTr("Suspend"), "available": kodi.canSuspend, "action": "suspend" },
                    { "text": qsTr("Hibernate"), "available": kodi.canHibernate, "action": "hibernate" },
                    { "text": qsTr("Reboot"), "available": kodi.canReboot, "action": "reboot" },
                    { "text": qsTr("Shutdown"), "available": kodi.canShutdown, "action": "shutdown" }
                ]

                ListItem {
                    id: item
                    visible: modelData.available
                    contentHeight: Theme.itemSizeMedium
                    onClicked: {
                        var action = modelData.action
                        Remorse.itemAction(item, modelData.text, function () { kodi[action]() })
                    }

                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * x
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.text
                        highlighted: item.highlighted
                    }
                }
            }
        }
    }
}
