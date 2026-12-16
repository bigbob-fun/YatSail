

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

// Receives links and files from the Sailfish OS share menu, see the "X-Share Method play"
// section in harbour-yatsail.desktop.
//
// This implements the D-Bus interface directly instead of using ShareProvider
// from Sailfish.Share. The browser shares a link as "linkTitle" and "status",
// and ShareProvider (sailfishshare-components 1.1.14) rejects a resource that
// has no "name" or "data".
DBusAdaptor {
    id: shareTarget

    signal linkShared(string link)
    signal filesShared(var files)

    service: "harbour-yatsail.harbour-yatsail"
    path: "/share/play"
    iface: "org.sailfishos.share"
    xml: '<interface name="org.sailfishos.share">\n' +
         '  <method name="share">\n' +
         '    <arg name="configuration" type="a{sv}" direction="in"/>\n' +
         '  </method>\n' +
         '</interface>\n'

    function share(configuration) {
        var resources = configuration.resources || []
        var link = ""
        var files = []
        for (var i = 0; i < resources.length; ++i) {
            // A file is a path or an address, either directly or in "filePath"
            var resource = resources[i]
            var text = typeof resource === "string" ? resource
                                                    : resource.filePath || resource.data || resource.status || ""
            if (/^(\/|file:\/\/)/.test(text)) {
                files.push(text)
            } else if (!link) {
                // Shared text may contain more than the link, e.g. a title
                var match = /https?:\/\/\S+/i.exec(text)
                link = match ? match[0] : ""
            }
        }

        if (files.length > 0) {
            shareTarget.filesShared(files)
        } else if (link) {
            shareTarget.linkShared(link)
        } else {
            console.warn("No link or file found in the shared data")
        }
    }
}
