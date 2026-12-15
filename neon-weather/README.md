# Neon Weather

A neon HUD-style weather widget for KDE Plasma 6: current conditions, the next 24 hours and a daily forecast for a city you choose.

<p align="center">
  <a href="https://store.kde.org/p/2383141"><img src="https://img.shields.io/badge/KDE%20Store-Neon%20Weather-1d99f3?logo=kde&logoColor=white" alt="Neon Weather on the KDE Store"></a>
</p>

![Neon Weather showing London weather: full view with graph and forecast, wide layout, small view, and without border or header](../screenshots/weather.png)

## What's on it

- **Now:** a weather icon, the temperature and the conditions, with the city name above.
- **Details:** feels-like temperature, humidity, wind speed and direction, air pressure, and today's sunrise and sunset.
- **Next 24 hours:** a temperature graph with bars for the chance of rain.
- **Daily forecast** for 3 to 7 days: high, low and chance of rain for each day.
- **Thunderstorms** show in the critical color, so they stand out.

The city name, details, graph and forecast can each be turned off.

## Setting it up

Open the settings, search for your city and pick it from the results. Until you do, the widget shows `NO LOCATION SET`.

- **Units:** temperature in °C or °F, and wind in km/h, m/s, mph or knots. By default both follow your system's locale.
- **Updates:** every 15 minutes by default, anywhere from 10 to 180. The header shows the time of the last update.
- **Offline:** if an update fails, the widget keeps showing the last weather it got, the header says `LINK LOST`, and it tries again a minute later.

## Sizes and the panel

The layout adapts to the size you give it: a small version with just the icon, temperature and conditions, the full widget, or a wide one with everything side by side. Everything you've turned on shrinks to fit. Only if the text would get too small to read does a section step aside, starting with the graph.

In a panel it shows the weather icon and the temperature. Click it to open the full widget, and hover for the city, temperature and conditions.

## Appearance

- Two styles: **Panel**, a solid HUD box, and **Holo**, which blends into your wallpaper.
- Six color presets (Neon Night, Chrome, Synthwave, Toxic, Ember and Redline), or pick your own colors, including the critical color.
- Neon glow with adjustable strength, scanlines and a moving scan band.
- Turn the border and header on or off, set the background opacity, and choose any font.

## Privacy

Weather comes from [Open-Meteo](https://open-meteo.com/), a free online service. Each update sends your location's coordinates, rounded to about 1 km. Searching for a city sends the name you typed. Nothing is sent until you've set a location.

## Requirements

KDE Plasma 6 and an internet connection.
