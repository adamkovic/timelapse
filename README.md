# Timelapse

<blockquote class="imgur-embed-pub" lang="en" data-id="a/9qEDGCf" data-context="false" ><a href="//imgur.com/a/9qEDGCf"></a></blockquote><script async src="//s.imgur.com/min/embed.js" charset="utf-8"></script>

A minimal, elegant webcam timelapse recorder. One HTML file, zero dependencies —
it uses the camera and video APIs already built into your browser, wrapped in a
chromeless app window so it feels native on CachyOS.

![](https://img.shields.io/badge/deps-none-30d158) ![](https://img.shields.io/badge/size-~25_KB-0a84ff)

## Features

- Live camera preview with capture flash, REC badge, and next-shot progress tick
- Shot intervals from 1 s to 5 m, playback speed of 24/30/60 fps
- Live stats: frame count, resulting video length, memory used
- Filmstrip of the most recent shots
- One-click export to WebM (VP9), rendered entirely on-device
- Settings persist between sessions; `Space` toggles capture, `E` exports
- Nothing ever leaves your machine — no network, no accounts, no telemetry

## Install (CachyOS / Arch)

```sh
./install.sh
```

That installs the app to `~/.local/share/timelapse`, a `timelapse` launcher to
`~/.local/bin`, and a desktop entry — so it appears in wofi/rofi/your app
launcher like any native app. Requirements (all in a stock CachyOS install):
`python3` and any browser. A Chromium-family browser (chromium, brave, chrome,
thorium, vivaldi) is preferred — the launcher uses `--app` mode for a clean,
titlebar-less window.

Why the tiny local server? Browsers only expose the camera on secure origins,
and `http://127.0.0.1` qualifies while `file://` may not. The launcher starts
`python3 -m http.server` bound to localhost only, and reuses it if already running.

## Hyprland

For a nice floating window, add to `~/.config/hypr/hyprland.conf`:

```ini
windowrulev2 = float, title:^(Timelapse)$
windowrulev2 = size 960 720, title:^(Timelapse)$
windowrulev2 = center, title:^(Timelapse)$
```

## Usage

1. Launch **Timelapse**; allow camera access when prompted (asked once).
2. Pick a shot interval — the hint shows how much video an hour of capture yields.
3. Hit the red record button (or `Space`). The thin red line under the preview
   shows time until the next shot.
4. When done, **Export video** renders a WebM and downloads it.

Frames are held in memory as JPEGs (~200–500 KB each at 1080p) until you export
or clear, so an all-day capture at a 30 s interval is a few hundred MB — fine on
any modern machine. Export or clear before closing the tab; the app warns you if
frames would be lost.

## Uninstall

```sh
rm -rf ~/.local/share/timelapse ~/.local/bin/timelapse \
       ~/.local/share/applications/timelapse.desktop
```
