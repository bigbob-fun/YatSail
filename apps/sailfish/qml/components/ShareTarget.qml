

/*****************************************************************************
 * Copyright: 2011-2013 Michael Zanetti <michael_zanetti@gmx.net>            *
 *            2014      Robert Meijers <robert.meijers@gmail.com>            *
 *                                                                           *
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
import Nemo.DBus 2.0

// Receives links from the Sailfish OS share menu, see the "X-Share Method play"
// section in harbour-kodimote.desktop.
//
// This implements the D-Bus interface directly instead of using ShareProvider
// from Sailfish.Share. The browser shares a link as "linkTitle" and "status",
// and ShareProvider (sailfishshare-components 1.1.14) rejects a resource that
// has no "name" or "data".
DBusAdaptor {
    id: shareTarget

    signal linkShared(string link)

    service: "harbour-kodimote.harbour-kodimote"
    path: "/share/play"
    iface: "org.sailfishos.share"
    xml: '<interface name="org.sailfishos.share">\n' +
         '  <method name="share">\n' +
         '    <arg name="configuration" type="a{sv}" direction="in"/>\n' +
         '  </method>\n' +
         '</interface>\n'

    function share(configuration) {
        var resources = configuration.resources || []
        for (var i = 0; i < resources.length; ++i) {
            // Shared text may contain more than the link, e.g. a title
            var text = resources[i].data || resources[i].status || ""
            var match = /https?:\/\/\S+/i.exec(text)
            if (match) {
                shareTarget.linkShared(match[0])
                return
            }
        }
        console.warn("No link found in the shared data")
    }
}
