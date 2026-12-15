# Neon Clock

A neon HUD-style digital clock for KDE Plasma 6, with the date, week number and as many time zones as you like.

<p align="center">
  <a href="https://store.kde.org/p/2383128"><img src="https://img.shields.io/badge/KDE%20Store-Neon%20Clock-1d99f3?logo=kde&logoColor=white" alt="Neon Clock on the KDE Store"></a>
</p>

![Neon Clock in Panel and Holo styles with several color presets, with glow, without seconds, and without border or header](../screenshots/clock.png)

## What's on it

- **Time:** 24-hour or 12-hour with AM/PM, with or without seconds.
- **Header:** any mix of the `SYS.CHRONO` title, the city, the time zone and a hex timestamp (the current Unix time in hexadecimal, for the look).
- **Footer:** any mix of the date, the time zone and the week and day of the year, e.g. `WK07 // D045`.
- **Time zone format:** a UTC offset like `UTC+09:00`, or an abbreviation like `JST`. Zones without an abbreviation show the offset.

If the widget is too small for everything you've turned on, it drops the header and footer items that don't fit. The settings page marks them "Hidden: not enough space".

## Time zones

Add time zones by clicking the world map or searching, then pick which one the clock shows. Your system time zone is always in the list.

Turn on **Switch time zone by scrolling over the clock** to flip through your zones with the mouse wheel, with a short glitch on each switch if you like.

## In a panel

It shows the hours and minutes. Click it to open the full clock, and hover for the full time and date. Scrolling switches time zones there too, if you've turned that on.

## Appearance

- Two styles: **Panel**, a solid HUD box, and **Holo**, which blends into your wallpaper.
- Six color presets (Neon Night, Chrome, Synthwave, Toxic, Ember and Redline), or pick your own colors.
- Neon glow with adjustable strength, scanlines, a moving scan band, and random glitch bursts every few seconds.
- Turn the border and header on or off, set the background opacity, and choose any font.

## Requirements

KDE Plasma 6. Time zones use Plasma's built-in time zone support. On a Plasma version without it, the clock shows your system time zone only.
