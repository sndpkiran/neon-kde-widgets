# Neon Player

A neon HUD-style "now playing" widget for KDE Plasma 6. It works with any media player that supports MPRIS, which is nearly all of them: Spotify, VLC, Elisa, mpv (with the mpv-mpris plugin), and videos playing in your browser.

<p align="center">
  <a href="https://store.kde.org/p/2383131"><img src="https://img.shields.io/badge/KDE%20Store-Neon%20Player-1d99f3?logo=kde&logoColor=white" alt="Neon Player on the KDE Store"></a>
</p>

![Neon Player in Panel and Holo styles with segmented, solid, gradient and thin-line bars, wide and small layouts, and neon-tinted album art](../screenshots/player.png)

## Controls

- **Scroll** over the widget to change the volume.
- **Middle-click** to play or pause.
- **Click the album art** to bring the player's window to the front.
- **Click or drag along the progress bar** to seek. Hovering or dragging shows the time at that point.
- **Click the track length** to switch to the time left.
- **Click the player name** in the header to switch players when several are open. `[AUTO]` follows whatever is playing; `[LOCK]` sticks to the one you picked.

## Choosing a player

By default it shows whichever player is active. If you have several open, the settings let you narrow it down:

- **Ignore web browsers**, so a YouTube tab doesn't take over.
- **Ignore players by name**, e.g. `vlc, elisa`.
- **Prefer a player**, e.g. `spotify`. It's shown whenever it's playing, or when nothing else is.

The settings page lists the players open right now, so you know what names to type.

## Sizes and the panel

The layout adapts to the size you give it: a compact version with just the title, artist, progress and buttons, the full player, a tall version with big album art on top, or a wide single row.

In a panel it shows whether something is playing and the current track (just the icon in a vertical panel). Click it to open the full player; middle-click and scrolling work there too.

## Appearance

- Two styles: **Panel**, a solid HUD box, and **Holo**, which blends into your wallpaper.
- Six color presets (Neon Night, Chrome, Synthwave, Toxic, Ember and Redline), or pick your own colors.
- Take the accent color from the album art, and show a blurred copy of the art behind the widget.
- Progress and volume bars in four styles: segmented, solid, thin line or gradient.
- Neon glow with adjustable strength, scanlines, a moving scan band, and a glitch effect when the track changes.
- Turn the border and header on or off, set the background opacity, and choose any font.

## Requirements

KDE Plasma 6. Neon Player depends on Plasma's internal media player (MPRIS) support. If a Plasma update ever removes it, the widget won't work and will show an error message.
