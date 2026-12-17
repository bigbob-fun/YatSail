/*****************************************************************************
 * Copyright: 2011-2015 Michael Zanetti <michael_zanetti@gmx.net>            *
 *            2014-2015 Robert Meijers <robert.meijers@gmail.com>            *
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

#include "protocolmanager.h"
#include "kodebug.h"
#include "kodi.h"

#include "kodiconnection.h"
#include "settings.h"

#include <QFileInfo>
#include <QRegExp>
#include <QUrlQuery>

#include "sendtokodiprotocolhandler.h"
#include "youtubeprotocolhandler.h"
#include "nativeprotocolhandler.h"

namespace {

const char *YOUTUBE_ADDON = "plugin.video.youtube";
const char *SENDTOKODI_ADDON = "plugin.video.sendtokodi";

// Kodi plays these files without an add-on
bool isMediaFile(const QUrl &url)
{
    static const QStringList suffixes = QStringList()
            << "mp4" << "m4v" << "mkv" << "webm" << "avi" << "mov" << "ts" << "m2ts" << "mpg" << "mpeg"
            << "wmv" << "flv" << "ogv" << "3gp" << "m3u" << "m3u8" << "mpd" << "pls"
            << "mp3" << "m4a" << "aac" << "ogg" << "oga" << "opus" << "flac" << "wav" << "wma"
            << "jpg" << "jpeg" << "png" << "gif" << "webp" << "bmp";
    return suffixes.contains(QFileInfo(url.path()).suffix().toLower());
}

}

ProtocolManager::ProtocolManager(QObject *parent) :
    QObject(parent),
    m_youtube(false),
    m_addonRequestId(-1)
{
    NativeProtocolHandler::registerAll(this);
    registerProtocol(new YoutubeProtocolHandler(this));
    registerProtocol(new SendToKodiProtocolHandler(this));

    connect(Kodi::instance(), SIGNAL(connectedChanged(bool)), this, SLOT(connectedChanged(bool)));
}

void ProtocolManager::registerProtocol(ProtocolHandler *handler)
{
    m_handlers.insert(handler->scheme(), handler);
}

QList<ProtocolHandler*> ProtocolManager::list() const
{
    return m_handlers.values();
}

ProtocolHandler *ProtocolManager::get(const QString &scheme) const
{
    if (!m_handlers.contains(scheme)) {
        return NULL;
    }

    return m_handlers[scheme];
}

void ProtocolManager::execute(const QUrl &url)
{
    if (!m_handlers.contains(url.scheme())) {
        return;
    }

    if (!Kodi::instance()->connected()) {
        m_cache = url; // We only store one uri, in case the user keeps on sending things without realizing he needs to connect.
        return;
    }

    m_addonRequestId = -1; // Forget a previous link that still waits for an answer

    const bool webLink = url.scheme() == "http" || url.scheme() == "https";
    const QString host = url.host();
    const bool youtube = webLink && (host == "youtu.be" || host.contains("youtube"));
    if (!webLink || (!youtube && isMediaFile(url))) {
        m_handlers[url.scheme()]->execute(url, QUrlQuery(url).hasQueryItem("queue"));
        return;
    }

    m_link = url;
    m_youtube = youtube;
    m_videoId.clear();
    m_addons = QStringList() << SENDTOKODI_ADDON;
    if (youtube) {
        // https://www.youtube.com/watch?v=<id>
        QString videoId = QUrlQuery(url.query()).queryItemValue("v");
        if (videoId.isEmpty()) {
            // https://youtu.be/<id>, https://www.youtube.com/shorts/<id>, /live/<id>
            videoId = url.path().section('/', -1, -1, QString::SectionSkipEmpty);
        }
        // Playlists and channels have no video id, only SendToKodi can open them
        if (QRegExp("[A-Za-z0-9_-]{11}").exactMatch(videoId)) {
            m_videoId = videoId;
            if (Settings().youtubeWithSendToKodi()) {
                m_addons.append(YOUTUBE_ADDON);
            } else {
                m_addons.prepend(YOUTUBE_ADDON);
            }
        }
    }
    requestAddon();
}

void ProtocolManager::requestAddon()
{
    QVariantMap params;
    params.insert("addonid", m_addons.first());
    params.insert("properties", QStringList() << "enabled");
    m_addonRequestId = KodiConnection::sendCommand("Addons.GetAddonDetails", params, this, "addonReceived");
}

void ProtocolManager::addonReceived(const QVariantMap &rsp)
{
    if (rsp.value("id").toInt() != m_addonRequestId) {
        return; // Another link was sent meanwhile
    }
    m_addonRequestId = -1;

    // Kodi answers with an error when the add-on is not installed
    const QString addon = m_addons.takeFirst();
    if (rsp.value("result").toMap().value("addon").toMap().value("enabled").toBool()) {
        if (addon == YOUTUBE_ADDON) {
            m_handlers["youtube"]->execute(QUrl("youtube:///video/" + m_videoId));
        } else {
            m_handlers["sendtokodi"]->execute(m_link);
        }
        return;
    }

    if (!m_addons.isEmpty()) {
        requestAddon();
        return;
    }

    if (!m_youtube) {
        // It may still be a stream, for instance a web radio
        m_handlers[m_link.scheme()]->execute(m_link);
    }
    emit addonMissing(!m_videoId.isEmpty());
}

void ProtocolManager::connectedChanged(bool connected)
{
    if (connected && !m_cache.isEmpty()) {
        const QUrl url = m_cache;
        m_cache.clear();
        execute(url);
    }
}
