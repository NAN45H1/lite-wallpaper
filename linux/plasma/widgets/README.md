# Lite widgets for KDE Plasma 6

Desktop widgets in the look of Lite Wallpaper's Windows widgets, written from scratch as Plasma widgets. Needs Lite Wallpaper's QML plugin, which knows the wallpaper to blur.

- `./install.sh` copies them to `~/.local/share/plasma/plasmoids`, `./install.sh remove` takes them out. Add them with Plasma's *Add or Manage Widgets*. After an update, log out and back in.
- `litewidgets/` holds all the code; `main.qml` picks the widget by its id. The other folders only have a `metadata.json`, written by `make-metadata.py`.
- `node test.cjs` checks `lib.js`.
- The look of all widgets is in `~/.config/litewidgets/look.ini`; every widget follows that file.
- With the "Touch grass" look the widgets follow `~/.config/touch-grass.json` (`"active": "day"` or `"night"`), if there is one.
- Web requests: the weather and town search ask Open-Meteo (only after a town is typed), lyrics ask LRCLIB with the song's title, artist and length.
- Graphics use needs `sudo setcap cap_perfmon=+ep /usr/lib/x86_64-linux-gnu/libexec/ksystemstats_intel_helper` on Intel, or KDE reports 0%.
