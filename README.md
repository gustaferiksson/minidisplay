<div align="center">

<img src="docs/images/icon.png" width="128" height="128" alt="MiniDisplay icon">

# MiniDisplay

**Any resolution for a Mac without a monitor.**

A virtual display for headless Macs, in place of an HDMI dummy plug.

[Install](#install) · [Set up with an agent](#set-up-with-an-agent) · Requires macOS 27

</div>

## What it does

Without a monitor, a Mac falls back to a small, blurry screen, and that is what you get over Screen Sharing. MiniDisplay adds a virtual display in the resolution you choose, 2560 × 1440 by default. It runs in the background and has no windows or menus.

If a monitor is connected too, the virtual display shows up as an extra one.

## Install

```sh
brew install gustaferiksson/tap/minidisplay
brew services start minidisplay
```

It starts again at every login, so turn on automatic login if the Mac has to come back by itself after a power cut.

## Choose a resolution

```sh
defaults write minidisplay resolution 3840x2160
brew services restart minidisplay
```

| Value | Result |
|---|---|
| `2560x1440` | The default |
| `1920x1200` | Any width and height from 100 to 9999 that your Mac's chip can drive |
| `2560x1440@2x` | Retina: the same space, but sharper. Four times the pixels to send over Screen Sharing |

`defaults delete minidisplay resolution` goes back to the default. To try a size without saving it, stop the service and run `minidisplay -resolution 1920x1200`. The display is gone when you press Control-C.

## Set up with an agent

Paste this into Claude Code, Codex or another agent running on the Mac, also over SSH:

```text
Set up MiniDisplay on this Mac. Don't use sudo, because it must run as the logged-in user.

1. Run: stat -f %Su /dev/console
   It must print the current user. If it doesn't, stop and ask me to log in to the desktop or turn on automatic login, because a virtual display needs a desktop session.
2. Run: brew install gustaferiksson/tap/minidisplay
3. The default is 2560x1440. Only if I asked for another size, run: defaults write minidisplay resolution WIDTHxHEIGHT
   Add @2x at the end for Retina, for example 2560x1440@2x.
4. Run: brew services restart minidisplay
5. Run: system_profiler SPDisplaysDataType
   MiniDisplay must be listed with the right resolution. If it isn't, read the log: cat "$(brew --prefix)/var/log/minidisplay.log"
6. Tell me the resolution it runs at.
```

## Uninstall

```sh
brew services stop minidisplay
brew uninstall minidisplay
defaults delete minidisplay
```

<details>
<summary><b>How it works</b></summary>

<br>

MiniDisplay creates the display with `CGVirtualDisplay`, a private class in CoreGraphics, and keeps it for as long as the process runs. `brew services` runs it as a LaunchAgent. Because the class is private, a macOS update can break it.

</details>

<details>
<summary><b>Building from source</b></summary>

<br>

You need the Xcode Command Line Tools.

```sh
swiftc -O -import-objc-header CGVirtualDisplay.h minidisplay.swift -o minidisplay
./minidisplay
```

</details>

## License

[MIT](LICENSE).
