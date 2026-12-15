# Neon Monitor

A neon HUD-style system monitor for KDE Plasma 6: CPU, memory, temperatures, GPU, network, disk activity and storage, with history graphs and alert colors.

<p align="center">
  <a href="https://store.kde.org/p/2383520"><img src="https://img.shields.io/badge/KDE%20Store-Neon%20Monitor-1d99f3?logo=kde&logoColor=white" alt="Neon Monitor on the KDE Store"></a>
</p>

![Neon Monitor in Panel and Holo styles: default view with graphs, two columns, GPU rows, and the compact dense and tiny views](../screenshots/monitor.png)

## What it can show

Pick what you want on the Sensors page. Out of the box you get CPU usage with a history graph, RAM, CPU temperature, network download and upload, and disk space.

- **CPU:** usage with your CPU's model name, clock speed (average of all cores or the fastest one), and temperature (average or hottest core).
- **Memory:** RAM used out of total, and swap.
- **GPU:** usage, temperature, power draw, clock speed and VRAM. With more than one GPU, pick which one to watch.
- **Network:** download and upload speed with the total transferred, in bytes (MiB/s) or bits (Mbps) per second.
- **Disk:** read and write speed with the peak so far, and space used for each mount point you list (just `/` by default).

Most rows can have a history graph. Drag rows into any order on the Order page; the panel follows the same order.

## Alerts

CPU usage, CPU and GPU temperature, RAM, VRAM and disk space each have a warning and a critical level. When a value crosses one, it changes to the warning or critical color. You can set the levels and both colors yourself.

## Missing sensors

Every machine is different, so a sensor that isn't there shows a clear message instead of a blank or a stuck number: `NO GPU SENSOR`, `NO TEMP SENSOR`, `NO CLOCK SENSOR`, `NO SWAP`, or `NOT FOUND` for a mount point that doesn't exist.

The readings come from Plasma's `ksystemstats` service. If it isn't running, the widget says `SENSORS OFFLINE`. Install `ksystemstats` with your package manager, then log out and back in. Disk space keeps working either way.

## Sizes and the panel

The widget picks the best view for its size without dropping anything you've chosen: full rows with graphs, rows without graphs, one compact line per metric, or just the values. Wide widgets split into up to three columns.

In a panel it shows CPU, RAM, CPU temperature, GPU temperature and disk space, whichever of those you've turned on, in the alert colors. Click it to open the full monitor.

Readings update every second by default, anywhere from 0.25 to 10 seconds.

## Appearance

- Two styles: **Panel**, a solid HUD box, and **Holo**, which blends into your wallpaper.
- Six color presets (Neon Night, Chrome, Synthwave, Toxic, Ember and Redline), or pick your own colors.
- Bars in four styles: segmented, solid, thin line or gradient.
- Neon glow with adjustable strength, scanlines and a moving scan band.
- Turn the border and header on or off, set the background opacity, and choose any font.

## Requirements

KDE Plasma 6 with the `ksystemstats` service, which nearly every Plasma install has. Disk space and the CPU name come from the standard `df` and `lscpu` tools.
