/*****************************************************************************
 * Copyright: 2026      COLIN Stephane <bigbob.fun@gmail.com>                *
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

#include "fileserver.h"
#include "kodebug.h"
#include "kodi.h"
#include "kodiconnection.h"

#include <QFileInfo>
#include <QMimeDatabase>
#include <QRegularExpression>
#include <QUrl>

// Fixed numbers in the JSON-RPC API of Kodi
static const int AUDIO_PLAYLIST = 0;
static const int VIDEO_PLAYLIST = 1;
static const int PICTURE_PLAYLIST = 2;

static const int CHUNK_SIZE = 64 * 1024;
static const int BUFFER_SIZE = 8 * CHUNK_SIZE;
static const int MAX_REQUEST_SIZE = 16 * 1024;
static const int MAX_TRANSFERS = 16;
static const int REQUEST_TIMEOUT = 15 * 1000;
static const int CHECK_INTERVAL = 30 * 1000;
static const int RECHECK_DELAY = 4 * 1000;
// Give up when Kodi never plays the file and has not read it for this long
static const int UNUSED_TIMEOUT = 120;

FileTransfer::FileTransfer(QTcpSocket *socket, const QHash<QByteArray, QString> &files, QObject *parent) :
    QObject(parent),
    m_socket(socket),
    m_files(files),
    m_remaining(0),
    m_requestHandled(false)
{
    m_socket->setParent(this);
    connect(m_socket, SIGNAL(readyRead()), SLOT(readRequest()));
    connect(m_socket, SIGNAL(bytesWritten(qint64)), SLOT(sendData()));
    connect(m_socket, SIGNAL(disconnected()), SLOT(deleteLater()));

    m_requestTimer.setSingleShot(true);
    connect(&m_requestTimer, SIGNAL(timeout()), SLOT(requestTimeout()));
    m_requestTimer.start(REQUEST_TIMEOUT);

    // The request may already be there
    QTimer::singleShot(0, this, SLOT(readRequest()));
}

void FileTransfer::requestTimeout()
{
    m_socket->abort();
    deleteLater();
}

void FileTransfer::readRequest()
{
    if (m_requestHandled) {
        m_socket->readAll();
        return;
    }

    m_request += m_socket->read(MAX_REQUEST_SIZE + 1 - m_request.size());
    if (m_request.contains("\r\n\r\n")) {
        m_requestHandled = true;
        m_requestTimer.stop();
        handleRequest();
    } else if (m_request.size() > MAX_REQUEST_SIZE) {
        m_requestHandled = true;
        m_requestTimer.stop();
        sendHeader("431 Request Header Fields Too Large");
        m_socket->disconnectFromHost();
    }
}

void FileTransfer::handleRequest()
{
    const QList<QByteArray> lines = m_request.left(m_request.indexOf("\r\n\r\n")).split('\n');
    const QList<QByteArray> requestLine = lines.first().trimmed().split(' ');

    if (requestLine.count() != 3 || !m_files.contains(requestLine.at(1))) {
        sendHeader("404 Not Found");
        m_socket->disconnectFromHost();
        return;
    }

    const bool head = requestLine.at(0) == "HEAD";
    if (!head && requestLine.at(0) != "GET") {
        sendHeader("405 Method Not Allowed", QList<QByteArray>() << "Allow: GET, HEAD");
        m_socket->disconnectFromHost();
        return;
    }

    m_file.setFileName(m_files.value(requestLine.at(1)));
    if (!m_file.open(QIODevice::ReadOnly)) {
        koDebug(XDAREA_GENERAL) << "cannot open shared file:" << m_file.errorString();
        sendHeader("404 Not Found");
        m_socket->disconnectFromHost();
        return;
    }

    emit activity();

    QByteArray range;
    for (int i = 1; i < lines.count(); ++i) {
        const int colon = lines.at(i).indexOf(':');
        if (lines.at(i).left(colon).trimmed().toLower() == "range") {
            range = lines.at(i).mid(colon + 1).trimmed().toLower();
        }
    }

    const qint64 size = m_file.size();
    qint64 first = 0;
    qint64 last = size - 1;
    bool partial = false;
    bool satisfiable = true;

    // A range that is not understood is ignored, as HTTP asks for
    if (range.startsWith("bytes=") && !range.contains(',')) {
        const QByteArray spec = range.mid(6);
        const int dash = spec.indexOf('-');
        const QByteArray from = spec.left(dash).trimmed();
        const QByteArray to = spec.mid(dash + 1).trimmed();
        bool fromOk = false;
        bool toOk = false;
        const qint64 fromValue = from.toLongLong(&fromOk);
        const qint64 toValue = to.toLongLong(&toOk);

        if (dash == 0 && toOk && toValue >= 0) {
            // The last n bytes
            partial = true;
            satisfiable = toValue > 0 && size > 0;
            first = qMax(Q_INT64_C(0), size - toValue);
        } else if (dash > 0 && fromOk && (to.isEmpty() || (toOk && toValue >= fromValue))) {
            partial = true;
            satisfiable = fromValue < size;
            first = fromValue;
            if (toOk) {
                last = qMin(last, toValue);
            }
        }
    }

    QList<QByteArray> headers;
    headers << "Accept-Ranges: bytes";
    if (partial && !satisfiable) {
        headers << "Content-Range: bytes */" + QByteArray::number(size);
        sendHeader("416 Range Not Satisfiable", headers);
        m_socket->disconnectFromHost();
        return;
    }

    m_remaining = last - first + 1;
    headers << "Content-Type: " + QMimeDatabase().mimeTypeForFile(m_file.fileName()).name().toLatin1();
    headers << "Content-Length: " + QByteArray::number(m_remaining);
    if (partial) {
        headers << "Content-Range: bytes " + QByteArray::number(first) + "-" + QByteArray::number(last) + "/" + QByteArray::number(size);
    }
    sendHeader(partial ? "206 Partial Content" : "200 OK", headers);

    if (head || !m_file.seek(first)) {
        m_remaining = 0;
        m_socket->disconnectFromHost();
        return;
    }
    sendData();
}

void FileTransfer::sendHeader(const QByteArray &status, const QList<QByteArray> &headers)
{
    QByteArray header = "HTTP/1.1 " + status + "\r\nConnection: close\r\n";
    foreach (const QByteArray &line, headers) {
        header += line + "\r\n";
    }
    if (!status.startsWith('2')) {
        header += "Content-Length: 0\r\n";
    }
    m_socket->write(header + "\r\n");
}

void FileTransfer::sendData()
{
    if (!m_file.isOpen() || m_socket->state() != QAbstractSocket::ConnectedState) {
        return;
    }

    if (m_remaining > 0) {
        emit activity();
    }

    while (m_remaining > 0 && m_socket->bytesToWrite() < BUFFER_SIZE) {
        const QByteArray data = m_file.read(qMin<qint64>(CHUNK_SIZE, m_remaining));
        if (data.isEmpty()) {
            // The file got shorter, the announced length can no longer be sent
            m_socket->abort();
            return;
        }
        m_socket->write(data);
        m_remaining -= data.size();
    }

    if (m_remaining == 0) {
        m_socket->disconnectFromHost();
    }
}

FileServer *FileServer::s_instance = 0;

FileServer *FileServer::instance()
{
    if (!s_instance) {
        s_instance = new FileServer();
    }
    return s_instance;
}

FileServer::FileServer(QObject *parent) :
    QObject(parent),
    m_server(0),
    m_seenPlaying(false),
    m_misses(0),
    m_pendingItems(0)
{
    m_checkTimer.setInterval(CHECK_INTERVAL);
    connect(&m_checkTimer, SIGNAL(timeout()), SLOT(checkPlaying()));
    connect(Kodi::instance(), SIGNAL(connectedChanged(bool)), SLOT(connectedChanged(bool)));
    connect(KodiConnection::notifier(), SIGNAL(receivedAnnouncement(QVariantMap)), SLOT(receivedAnnouncement(QVariantMap)));
}

bool FileServer::active() const
{
    return m_server != 0;
}

QStringList FileServer::nameFilters() const
{
    QStringList filters;
    foreach (const QMimeType &type, QMimeDatabase().allMimeTypes()) {
        if (type.name().startsWith("video/") || type.name().startsWith("audio/") || type.name().startsWith("image/")) {
            filters << type.globPatterns();
        }
    }
    filters.removeDuplicates();
    return filters;
}

void FileServer::play(const QStringList &files)
{
    if (!KodiConnection::connected()) {
        m_waiting = files;
        return;
    }
    m_waiting.clear();

    if (!start(files)) {
        emit failed();
        return;
    }

    // Kodi has a playlist for each type. The one for pictures is a slideshow.
    int playlistId = VIDEO_PLAYLIST;
    QMimeDatabase mimeDatabase;
    bool allAudio = true;
    bool allPictures = true;
    foreach (const QString &file, m_files) {
        const QString type = mimeDatabase.mimeTypeForFile(file).name();
        allAudio = allAudio && type.startsWith("audio/");
        allPictures = allPictures && type.startsWith("image/");
    }
    if (allAudio) {
        playlistId = AUDIO_PLAYLIST;
    } else if (allPictures) {
        playlistId = PICTURE_PLAYLIST;
    }

    QVariantMap clearParams;
    clearParams.insert("playlistid", playlistId);
    KodiConnection::sendCommand("Playlist.Clear", clearParams);

    QVariantList items;
    foreach (const QString &url, m_urls) {
        QVariantMap item;
        item.insert("file", url);
        items << item;
    }
    QVariantMap addParams;
    addParams.insert("playlistid", playlistId);
    addParams.insert("item", items);
    KodiConnection::sendCommand("Playlist.Add", addParams);

    QVariantMap playlist;
    playlist.insert("playlistid", playlistId);
    if (playlistId != PICTURE_PLAYLIST) {
        playlist.insert("position", 0);
    }
    QVariantMap openParams;
    openParams.insert("item", playlist);
    KodiConnection::sendCommand("Player.Open", openParams);
}

void FileServer::connectedChanged(bool connected)
{
    if (connected && !m_waiting.isEmpty()) {
        // A copy, play() clears the list
        const QStringList files = m_waiting;
        play(files);
    }
}

// The name is only there for Kodi, which shows it and uses the extension. Kodi
// does not decode it and does not accept other characters, so "Été #1.mp4"
// becomes "Ete_1.mp4".
static QByteArray urlName(const QFileInfo &info)
{
    QString name = info.completeBaseName().normalized(QString::NormalizationForm_D);
    name.remove(QRegularExpression("\\p{Mn}", QRegularExpression::UseUnicodePropertiesOption));
    name.replace(QRegularExpression("[^A-Za-z0-9().-]+"), "_");
    name.remove(QRegularExpression("^_+|_+$"));
    if (!name.contains(QRegularExpression("[A-Za-z0-9]"))) {
        // Nothing readable is left, e.g. in Cyrillic
        name = info.completeBaseName();
    }
    const QString suffix = info.suffix().isEmpty() ? QString() : "." + info.suffix();
    return QUrl::toPercentEncoding(name + suffix, "()");
}

bool FileServer::start(const QStringList &files)
{
    // This device's address on the network Kodi is on
    const QHostAddress address = KodiConnection::localAddress();

    QFile random("/dev/urandom");
    QByteArray token;
    if (random.open(QIODevice::ReadOnly | QIODevice::Unbuffered)) {
        token = random.read(16).toHex();
    }
    if (address.isNull() || token.size() != 32) {
        return false;
    }

    QTcpServer *server = new QTcpServer(this);
    if (!server->listen(address)) {
        koDebug(XDAREA_GENERAL) << "cannot start the file server:" << server->errorString();
        delete server;
        return false;
    }

    QString host = address.toString();
    if (address.protocol() == QAbstractSocket::IPv6Protocol) {
        host = "[" + host + "]";
    }
    const QString base = QString("http://%1:%2").arg(host).arg(server->serverPort());

    QHash<QByteArray, QString> served;
    QStringList urls;
    foreach (const QString &file, files) {
        QFileInfo info(file.startsWith("file:") ? QUrl(file).toLocalFile() : file);
        if (!info.exists() && file.startsWith("file://")) {
            // Not every application encodes the address
            info.setFile(file.mid(7));
        }
        if (!info.isFile() || !info.isReadable()) {
            koDebug(XDAREA_GENERAL) << "cannot read a shared file";
            continue;
        }
        const QByteArray path = "/" + token + "/" + QByteArray::number(urls.count()) + "/"
                + urlName(info);
        served.insert(path, info.absoluteFilePath());
        urls << base + QString::fromLatin1(path);
    }
    if (urls.isEmpty()) {
        delete server;
        return false;
    }

    stop();

    connect(server, SIGNAL(newConnection()), SLOT(newConnection()));
    m_server = server;
    m_files = served;
    m_urls = urls;
    m_token = token;
    m_lastActivity = QDateTime::currentDateTimeUtc();
    m_seenPlaying = false;
    m_misses = 0;
    m_pendingItems = 0;
    m_checkTimer.start();
    emit activeChanged();
    return true;
}

void FileServer::stop()
{
    if (!m_server) {
        return;
    }
    m_checkTimer.stop();
    // Also ends the transfers, they are its children
    m_server->close();
    m_server->deleteLater();
    m_server = 0;
    m_files.clear();
    m_urls.clear();
    m_token.clear();
    emit activeChanged();
}

void FileServer::newConnection()
{
    while (m_server && m_server->hasPendingConnections()) {
        QTcpSocket *socket = m_server->nextPendingConnection();
        if (m_server->findChildren<FileTransfer*>().count() >= MAX_TRANSFERS) {
            socket->abort();
            socket->deleteLater();
            continue;
        }
        FileTransfer *transfer = new FileTransfer(socket, m_files, m_server);
        connect(transfer, SIGNAL(activity()), SLOT(transferActivity()));
    }
}

void FileServer::transferActivity()
{
    m_lastActivity = QDateTime::currentDateTimeUtc();
}

void FileServer::receivedAnnouncement(const QVariantMap &map)
{
    if (!m_server) {
        return;
    }
    const QString method = map.value("method").toString();
    if (method == "Player.OnStop" || method == "Player.OnPlay" || method == "Player.OnAVStart") {
        QTimer::singleShot(1000, this, SLOT(checkPlaying()));
    }
}

void FileServer::checkPlaying()
{
    if (m_server && KodiConnection::connected()) {
        KodiConnection::sendCommand("Player.GetActivePlayers", QVariant(), this, "activePlayersReceived");
    }
}

void FileServer::activePlayersReceived(const QVariantMap &rsp)
{
    if (!m_server || !rsp.contains("result")) {
        return;
    }

    const QVariantList players = rsp.value("result").toList();
    m_pendingItems = players.count();
    if (players.isEmpty()) {
        playing(false);
        return;
    }

    foreach (const QVariant &player, players) {
        QVariantMap params;
        params.insert("playerid", player.toMap().value("playerid"));
        params.insert("properties", QVariantList() << "file");
        KodiConnection::sendCommand("Player.GetItem", params, this, "itemReceived");
    }
}

void FileServer::itemReceived(const QVariantMap &rsp)
{
    if (!m_server || m_pendingItems == 0) {
        return;
    }

    const QString file = rsp.value("result").toMap().value("item").toMap().value("file").toString();
    if (file.contains(QString::fromLatin1(m_token))) {
        m_pendingItems = 0;
        playing(true);
    } else if (--m_pendingItems == 0) {
        playing(false);
    }
}

void FileServer::playing(bool isPlaying)
{
    if (isPlaying) {
        m_seenPlaying = true;
        m_misses = 0;
        return;
    }

    if (!m_seenPlaying) {
        // Kodi may still be opening the file
        if (m_lastActivity.secsTo(QDateTime::currentDateTimeUtc()) > UNUSED_TIMEOUT) {
            stop();
        }
        return;
    }

    // Check twice, playback may be restarting
    if (++m_misses < 2) {
        QTimer::singleShot(RECHECK_DELAY, this, SLOT(checkPlaying()));
    } else {
        stop();
    }
}
