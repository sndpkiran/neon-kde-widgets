# Neon Calendar

A neon HUD-style month calendar for KDE Plasma 6, with week numbers, weekends in the accent color and a count of days from today.

<p align="center">
  <a href="https://store.kde.org/p/2383129"><img src="https://img.shields.io/badge/KDE%20Store-Neon%20Calendar-1d99f3?logo=kde&logoColor=white" alt="Neon Calendar on the KDE Store"></a>
</p>

![Neon Calendar in Panel and Holo styles with several color presets: month view with week numbers, Monday start, without week numbers, and the today-only card side by side and stacked](../screenshots/calendar.png)

## What's on it

- **Header:** `SYS.CALENDAR` with today's week and day of the year, e.g. `WK07 // D045`.
- **Month grid** with today highlighted. Week numbers (ISO) and days from the previous and next month can be turned off.
- **Weekends** in the accent color. Which days count as the weekend comes from your system's locale.
- **First day of the week** follows your system settings, or pick one yourself.
- **Date line** at the bottom: the day you picked and how far it is from today, e.g. `T+12D`, or `TODAY`.

## Controls

- **Click a day** to see its date and how many days away it is. Click it again to go back to today.
- **Scroll over the days** or use the arrow buttons to change the month. A short glitch plays on each change, which you can turn off.
- **Click the month name** to jump back to the current month.

Scrolling only works while the month name and buttons are shown.

## Sizes and the panel

When the widget is small, it switches to a card with just today: the day number, weekday, month and week. It's side by side when wide and stacked when narrow.

In a panel it shows the day and month (just the day in a vertical panel). Click it to open the full calendar, and hover for the full date with the week and day of the year.

## Appearance

- Two styles: **Panel**, a solid HUD box, and **Holo**, which blends into your wallpaper.
- Six color presets (Neon Night, Chrome, Synthwave, Toxic, Ember and Redline), or pick your own colors.
- Neon glow with adjustable strength, scanlines and a moving scan band.
- Turn the border and header on or off, set the background opacity, and choose any font.

## Requirements

KDE Plasma 6.
