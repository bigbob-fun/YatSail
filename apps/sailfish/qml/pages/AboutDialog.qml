

/*****************************************************************************
 * Copyright: 2011-2013 Michael Zanetti <michael_zanetti@gmx.net>            *
 *            2014      Robert Meijers <robert.meijers@gmail.com>            *
 *                                                                           *
 * This file is part of Kodimote                                           *
 *                                                                           *
 * Kodimote is free software: you can redistribute it and/or modify        *
 * it under the terms of the GNU General Public License as published by      *
 * the Free Software Foundation, either version 3 of the License, or         *
 * (at your option) any later version.                                       *
 *                                                                           *
 * Kodimote is distributed in the hope that it will be useful,             *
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

Dialog {

    property bool largeScreen: Screen.width > 540
    allowedOrientations: appWindow.orientationSetting

    SilicaFlickable {
        anchors.fill: parent
        contentWidth: parent.width
        contentHeight: col.height

        VerticalScrollDecorator {
        }

        Column {
            id: col
            spacing: Theme.paddingMedium
            width: parent.width
            PageHeader {
                title: qsTr("About")
            }

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                source: isLandscape ? (largeScreen ? "/usr/share/icons/hicolor/256x256/apps/harbour-yatsail.png" : "/usr/share/icons/hicolor/86x86/apps/harbour-yatsail.png") : (largeScreen ? "/usr/share/icons/hicolor/256x256/apps/harbour-yatsail.png" : "/usr/share/icons/hicolor/128x128/apps/harbour-yatsail.png")
            }
            Label {
                text: "YatSail " + version
                font.pixelSize: Theme.fontSizeExtraLarge
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Label {
                width: parent.width - 2 * x
                x: Theme.horizontalPageMargin
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                text: qsTr("Remote control for Kodi") + "\n\n"
                      + qsTr("Based on Kodimote by %1").arg(
                          "Michael Zanetti, Robert Meijers, Sander van Grieken, Arno Dekker")
            }

            Label {
                id: gplLabel
                width: parent.width - Theme.paddingSmall
                wrapMode: Text.WordWrap
                x: Theme.paddingSmall
                font.pixelSize: Theme.fontSizeSmall * 0.75
                color: Theme.secondaryColor
                text: "This program is free software: you can redistribute it and/or modify "
                      + "it under the terms of the GNU General Public License as published by "
                      + "the Free Software Foundation, either version 3 of the License, or "
                      + "(at your option) any later version.\n\n" +
                      "This program is distributed in the hope that it will be useful, "
                      + "but WITHOUT ANY WARRANTY; without even the implied warranty of "
                      + "MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the "
                      + "GNU General Public License for more details.\n\n" +
                      "You should have received a copy of the GNU General Public License "
                      + "along with this program.  If not, see http://www.gnu.org/licenses/."
            }

            ButtonLayout {
                Button {
                    text: qsTr("Source code")
                    onClicked: Qt.openUrlExternally("https://github.com/bigbob-fun/YatSail")
                }
                Button {
                    text: "Kodimote"
                    onClicked: Qt.openUrlExternally("https://github.com/a-dekker/kodimote")
                }
            }

            Label {
                width: parent.width - 2 * x
                x: Theme.horizontalPageMargin
                wrapMode: Text.WordWrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                text: qsTr("YatSail is not affiliated with Kodimote, Yatse, Team Kodi or the XBMC Foundation.")
            }
        }
    }
}
