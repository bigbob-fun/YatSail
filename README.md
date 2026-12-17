# YatSail

A remote control for [Kodi](https://kodi.tv) on Sailfish OS, based on [Kodimote](https://github.com/a-dekker/kodimote).

YatSail keeps everything Kodimote does and adds new screens, inspired by the layout of Yatse on Android.

## Screenshots

| Remote with buttons | Touch pad | Now playing |
|:---:|:---:|:---:|
| <img src="doc/screenshots/remote.png" width="250" alt="Remote with buttons"> | <img src="doc/screenshots/touch-pad.png" width="250" alt="Touch pad"> | <img src="doc/screenshots/now-playing.png" width="250" alt="Now playing screen"> |

| Main menu | Files of the phone |
|:---:|:---:|
| <img src="doc/screenshots/main-menu.png" width="250" alt="Main menu with the This phone entry"> | <img src="doc/screenshots/this-phone.png" width="250" alt="Folder of the phone with two selected videos"> |

## Added to Kodimote 2.2.4

- **Remote with buttons**: arrows, OK, back, volume, mute, menu, full screen, info, text input, and shortcuts to movies, TV shows, music and pictures.
- **Touch pad**: swipe for the arrows, hold after a swipe to repeat, tap for OK, press and hold for the context menu. The icon at the bottom right switches between the buttons and the touch pad.
- **Now playing screen**: full page artwork, position, repeat, shuffle, audio track, subtitles and aspect ratio.
- **Play files from the phone**: choose "This phone" in the main menu, browse the folders and select one or more videos, songs or pictures. Kodi reads them directly from the phone over the local network.
- **Share menu**: "Play on Kodi" in the Sailfish OS share menu, for files from Gallery or the file manager and for links from the browser. It handles direct video links, YouTube links (with the YouTube or the [SendToKodi](https://github.com/firsttris/plugin.video.sendtokodi) add-on in Kodi) and links from the other websites supported by SendToKodi.
- **Fixes**: finding some Kodi hosts on the network, seeking with Kodi 19 and later, and the password is now masked.
- **French**: complete translation.

While Kodi plays files from the phone, keep YatSail open and the phone on the same network. Only the files you selected can be read, at a random address, until playback stops. The idea comes from [idok](https://github.com/metal3d/idok), which does this from the command line.

The new screens are used in portrait. In landscape, YatSail shows the Kodimote screens. You can go back to the Kodimote remote in the settings.

## From Kodimote

- Browse the audio and video libraries, files, pictures, TV channels and add-ons
- Create and edit playlists
- Wake up the Kodi host with Wake on LAN
- Lower the volume or pause during phone calls

## Install

YatSail installs next to Kodimote and has its own settings. Install the RPM, then enable these options in the Services settings of Kodi:

- Allow remote control via HTTP
- Allow remote control from applications on other systems
- Announce services to other systems (to find Kodi automatically)

Developed and tested on a Jolla Phone (2026) with Sailfish OS 5.2 (aarch64) and Kodi 22 RC2.

## Build

With the Sailfish SDK:

```
sfdk config target=SailfishOS-5.2.0.22-aarch64
sfdk build
```

Only the Sailfish OS application is maintained here. The other applications in `apps/` come from Kodimote and are unchanged.

## Credits and license

Kodimote was written by Michael Zanetti, Robert Meijers, Sander van Grieken, Arno Dekker and its other contributors. The full history is kept in this repository.

The icons of the new screens and the YatSail icon were drawn for this project.

YatSail is free software under the GNU General Public License, version 3 or later. See [COPYING](COPYING).

YatSail is not affiliated with Kodimote, Yatse, Team Kodi or the XBMC Foundation.

*(Written with help from Claude Code; tested and checked by me.)*
