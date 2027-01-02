<div align="center">

<img src="docs/bia.jpg" alt="Moshi Dock with three themes: Hanoi night, Tokyo and Dragon Bridge" width="100%">

# Moshi Dock

A replacement Dock for the Mac, with 62 themes, 11 widgets and a family of virtual pets living on the dock.

[Tiếng Việt](README.md) · **English**

![macOS 26 or later](https://img.shields.io/badge/macOS-26%2B-1f2a44)
![Apple silicon](https://img.shields.io/badge/chip-Apple-1f2a44)
![Swift](https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-f05138)

</div>

This project is based on [Dock Studio](https://github.com/kiichingo/dock-studio) 1.2.1 by **kiichingo**. The moving scenes were rewritten to be lighter, many new ones were added, and the look was tuned to personal taste. The bugs fixed upstream up to 1.2.4 are fixed here too.

## Virtual pets

Seven kinds: tabby cat, calico cat, corgi, octopus, cloud sheep, buffalo calf and capybara. They hatch from eggs and grow over the days you use your Mac.

<img src="docs/thu.jpg" alt="The three pet panels: Home, Closet and Pet book" width="100%">

- **They notice what you do:** type and a pet opens its laptop beside you, play music and it puts on headphones, rain brings out an umbrella, a low battery gets you a nudge. Sit too long and it offers you tea.
- **Home, closet and coins:** three small things to do each day earn coins for 12 outfits and 6 pieces of decor. Coins exist only in the game and have nothing to do with real money.
- **Trips:** when the Mac sleeps for long, a pet travels and comes back with a postcard and a souvenir.
- **Six art styles:** sticker, paper cut, pencil, ink, riso and pixel.
- **Never in the way:** no notifications, no sound, and no pet dies of neglect. A Quiet level keeps them resting, and one button hides them all.

## Places

14 scenes follow the real time and weather of the place they show: when it is a rainy night in London, it is a rainy night on the dock. You can turn this off in Settings.

<img src="docs/dia-diem.jpg" alt="Hanoi, Sa Pa morning, Thai Binh, Hue, Da Lat, Saigon in the rain, London" width="100%">

## Vietnamese history

<img src="docs/lich-su.jpg" alt="Six scenes from Vietnamese history" width="100%">

## Games

<img src="docs/game.jpg" alt="Diablo, Path of Exile, Bit Heroes Quest, Terraria, Minecraft, Cyberpunk" width="100%">

## Prints, materials and nature

<img src="docs/tranh.jpg" alt="Dong Ho print, Riso print, Paper cut, Cement tiles, Fish tank, Christmas jumper" width="100%">

## Plain

For when you want a dock and no scene.

<img src="docs/don-gian.jpg" alt="Frost, Ink, Honed stone, Walnut, Lacquer, Filament" width="100%">

## Features

- **11 widgets:** music, calendar, clock, weather, system, focus, clipboard, voice, screenshot and recording, pets, AI limits. The calendar and clock show the Vietnamese lunar date.
- **Music and films from any app:** the dock asks macOS what is playing, so it keeps up when you change the clip, the site or the app. Hover for the large cover, click to seek, jump 10 seconds and read the lyrics.
- **Window previews:** hover an open app to see all its windows, other spaces included, then bring up or close the one you want. Pictures are taken only while hovering, stay in memory and go nowhere.
- **Hover cards:** every widget, folder and the Trash has a quick look. With no window open, a browser shows its bookmarks, terminals and Xcode show recent projects, and Finder shows the folders you use, one click away.
- **Arrange windows from the picture:** centre, left half, right half, fill, other display. Drag a picture and the window lands where you drop it, rest on one to see the real window at its real size, middle click to close.
- **Window pairs:** two windows you once put side by side come back together with one click.
- **Drop files on the right window:** drag a file to an icon, wait for the card, then drop it on the window you want. Scroll on an icon to step through its windows.
- **Gather windows:** pull every window onto one display. When a display is unplugged, windows left outside come back by themselves.
- **Quit with the last window:** apps you tick quit for good, like on Windows.
- **Spaces:** each space has its own apps and widgets, and you switch with a shortcut.
- **Light:** scenes run on Core Animation, so the app does not redraw every frame. Motion can be turned off.
- **Stays out of the way:** keep the scene above the dock, let it lower when a window is behind it, or show only the bar.
- **Two languages:** Vietnamese and English, switched in Settings.

<p align="center">
<img src="docs/giao-dien.png" alt="Settings, themes, dark" width="49%">
<img src="docs/tien-ich.png" alt="Settings, widgets, light" width="49%">
</p>

## Build it

You need a Mac with Apple silicon, macOS 26 or later, and Xcode.

```sh
git clone https://github.com/hungnm-ict/moshi-dock.git
cd moshi-dock
./build.sh
open ~/Library/Caches/moshi-dock-build/"Moshi Dock.app"
```

Moshi Dock can hide the macOS Dock while it runs and puts it back as it was when you quit. It does not update itself. Its name and settings folder are its own, so an existing copy of Dock Studio is left alone.

## Data that leaves your Mac

| Service | What is sent, and why |
| --- | --- |
| Open-Meteo | City coordinates, for the weather |
| LRCLIB | Song and artist, when you open the lyrics |
| YouTube, SoundCloud | The address of the song playing in the browser, for the channel name and cover, only when macOS cannot say what is playing |
| Spotify | Album covers are downloaded, only when macOS cannot say what is playing |

The AI limits widget asks through the `claude` and `codex` tools already on your Mac, and only when that widget is on.

## Credits and rights

- The original app is [Dock Studio](https://github.com/kiichingo/dock-studio) by kiichingo. Its repository states no licence, so rights to the original code stay with its author. This version is kept as a GitHub fork.
- The seven new pets were drawn with AI, then cut out and adjusted. Outfits, food and decor are original drawings.
- The silhouettes of pets still to come and some characters come from Microsoft's [Fluent Emoji](https://github.com/microsoft/fluentui-emoji), under the MIT licence, see [LICENSE.txt](Assets/fluent/LICENSE.txt).
- The game themes are original drawings inspired by the games and use none of their files. Game names belong to their owners, and this project is not affiliated with them.
