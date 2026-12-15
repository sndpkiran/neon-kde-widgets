# Neon KDE Widgets

Neon HUD-style widgets for the KDE Plasma desktop: glowing accents, scanlines and glitch effects, with color presets and a translucent Holo style that blends into your wallpaper. Every widget has a settings page to choose what it shows.

**Requires KDE Plasma 6.** Plasma 5 is not supported.

## Widgets

| Widget | What it shows | Get it |
|---|---|---|
| **[Neon Clock](neon-clock/)** | Digital clock and date with optional glitch effect | [![KDE Store](https://img.shields.io/badge/KDE%20Store-Neon%20Clock-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383128) |
| **[Neon Calendar](neon-calendar/)** | Month calendar with week numbers, weekends in the accent color and a count of days from today | [![KDE Store](https://img.shields.io/badge/KDE%20Store-Neon%20Calendar-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383129) |
| **[Neon Monitor](neon-monitor/)** | CPU, RAM, swap, temperatures, GPU, network, disk activity and storage, with history graphs and alert colors | [![KDE Store](https://img.shields.io/badge/KDE%20Store-Neon%20Monitor-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383520) |
| **[Neon Weather](neon-weather/)** | Current weather, 24-hour graph and daily forecast for a city you choose | [![KDE Store](https://img.shields.io/badge/KDE%20Store-Neon%20Weather-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383141) |
| **[Neon Player](neon-player/)** | Now playing from any media player (Spotify, browsers, VLC, mpv…), with album art and playback controls | [![KDE Store](https://img.shields.io/badge/KDE%20Store-Neon%20Player-1d99f3?logo=kde&logoColor=white)](https://store.kde.org/p/2383131) |

## Screenshots

![Neon Clock in Panel and Holo styles with several color presets, with glow, without seconds, and without border or header](screenshots/clock.png)

![Neon Calendar in Panel and Holo styles with several color presets: month view with week numbers, Monday start, without week numbers, and the today-only card side by side and stacked](screenshots/calendar.png)

![Neon Monitor in Panel and Holo styles: default view with graphs, two columns, GPU rows, and the compact dense and tiny views](screenshots/monitor.png)

![Neon Weather showing London weather: full view with graph and forecast, wide layout, small view, and without border or header](screenshots/weather.png)

![Neon Player in Panel and Holo styles with segmented, solid, gradient and thin-line bars, wide and small layouts, and neon-tinted album art](screenshots/player.png)

## Installation

Widgets install for your user only. No root access is needed.

### Install script

Get the files, either way:

- **Download:** on this repository's GitHub page, click **Code** → **Download ZIP**, extract the archive, and open a terminal in the extracted folder.
- **Git:** `git clone https://github.com/sndpkiran/neon-kde-widgets.git && cd neon-kde-widgets`

Then run:

```sh
./install.sh
```

If you get "Permission denied", run `bash install.sh` instead.

Type the numbers of the widgets you want (or `a` for all), press Enter, and answer `y` to restart the desktop. Then right-click the desktop → **Add Widgets…** and drag the widget onto your desktop or a panel.

The script also takes arguments:

| Command | Does |
|---|---|
| `./install.sh all` | Install all widgets, or update them if already installed |
| `./install.sh clock player` | Only these (`clock`, `calendar`, `monitor`, `weather`, `player`) |
| `./install.sh -r weather` | Uninstall |
| `./install.sh -l` | Show which are installed |
| `./install.sh all -s` | Restart the desktop afterwards without asking |

To update later, download the files again (or `git pull`) and run `./install.sh all`.

### Manually with `kpackagetool6`

```sh
kpackagetool6 -t Plasma/Applet -i ./neon-clock                       # install
kpackagetool6 -t Plasma/Applet -u ./neon-clock                       # update
kpackagetool6 -t Plasma/Applet -r io.github.sndpkiran.neonclock      # uninstall
systemctl --user restart plasma-plasmashell
```

`-r` takes the plugin ID, not the folder:

| Folder | Plugin ID |
|---|---|
| `neon-clock/` | `io.github.sndpkiran.neonclock` |
| `neon-calendar/` | `io.github.sndpkiran.neoncalendar` |
| `neon-monitor/` | `io.github.sndpkiran.neonmonitor` |
| `neon-weather/` | `io.github.sndpkiran.neonweather` |
| `neon-player/` | `io.github.sndpkiran.neonplayer` |

## Troubleshooting

**Widget not showing up, or changes not appearing after an update?** Plasma loads widget code when it starts, so restart it:

```sh
systemctl --user restart plasma-plasmashell
```

Your open apps aren't affected. On systems without systemd, use `kquitapp6 plasmashell && kstart plasmashell` instead. If that doesn't help, log out and back in.

## Privacy and notes

- **Neon Weather** gets weather from [Open-Meteo](https://open-meteo.com/). It sends the chosen location's coordinates, rounded to about 1 km, on every refresh, and the city name when you search for one in its settings. Nothing is sent until a location is set.
- **Neon Player** depends on Plasma's internal media player (MPRIS) support. If a Plasma update ever removes it, the widget won't work and will show an error message.
- **Neon Monitor** reads sensors from ksystemstats and storage from `df`. Available sensors depend on your hardware; missing ones show a message such as `NO GPU SENSOR` instead of a reading. It needs the `ksystemstats` service (and its `libksysguard` library), which very minimal Plasma installs can leave out: if the widget says `SENSORS OFFLINE`, install `ksystemstats` with your package manager and log out and back in. Storage keeps working either way.

## License

[GPL-3.0-or-later](LICENSE)
