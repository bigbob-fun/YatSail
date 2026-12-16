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

#ifndef FILESERVER_H
#define FILESERVER_H

#include <QDateTime>
#include <QFile>
#include <QHash>
#include <QHostAddress>
#include <QList>
#include <QObject>
#include <QStringList>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTimer>
#include <QVariantMap>

// Sends one of the shared files to one HTTP client. It handles a single GET or
// HEAD request, with an optional byte range, which Kodi needs to seek.
class FileTransfer : public QObject
{
    Q_OBJECT
public:
    FileTransfer(QTcpSocket *socket, const QHash<QByteArray, QString> &files, QObject *parent = 0);

signals:
    // Kodi has asked for the file or received a part of it
    void activity();

private slots:
    void readRequest();
    void sendData();
    void requestTimeout();

private:
    void handleRequest();
    void sendHeader(const QByteArray &status, const QList<QByteArray> &headers = QList<QByteArray>());

    QTcpSocket *m_socket;
    QFile m_file;
    QHash<QByteArray, QString> m_files;
    QByteArray m_request;
    QTimer m_requestTimer;
    qint64 m_remaining;
    bool m_requestHandled;
};

// Plays files of this device on Kodi, by making them available over HTTP.
//
// The addresses contain a random part, only these files can be read, and the
// server only runs until Kodi stops playing them.
class FileServer : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    Q_PROPERTY(QStringList nameFilters READ nameFilters CONSTANT)
public:
    static FileServer *instance();

    bool active() const;

    // Video, audio and picture files, for a file selection dialog
    QStringList nameFilters() const;

    // Takes paths or file:// addresses. Replaces the files that were shared
    // before. When not connected yet, they are played once connected.
    Q_INVOKABLE void play(const QStringList &files);

public slots:
    void stop();

signals:
    void activeChanged();
    void failed();

private slots:
    void connectedChanged(bool connected);
    void newConnection();
    void transferActivity();
    void receivedAnnouncement(const QVariantMap &map);
    void checkPlaying();
    void activePlayersReceived(const QVariantMap &rsp);
    void itemReceived(const QVariantMap &rsp);

private:
    explicit FileServer(QObject *parent = 0);
    bool start(const QStringList &files);
    void playing(bool isPlaying);

    static FileServer *s_instance;

    QTcpServer *m_server;
    QStringList m_waiting;
    QStringList m_urls;
    QHash<QByteArray, QString> m_files;
    QByteArray m_token;

    QTimer m_checkTimer;
    QDateTime m_lastActivity;
    bool m_seenPlaying;
    int m_misses;
    int m_pendingItems;
};

#endif // FILESERVER_H
