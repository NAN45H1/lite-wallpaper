#!/usr/bin/env python3
"""Writes the metadata.json of every widget; they all use the code in litewidgets/."""
import json, pathlib

HERE = pathlib.Path(__file__).parent
WIDGETS = {
    "dayclock": ("Lite Day Clock", "The day, date and time in large letters", "clock"),
    "calendar": ("Lite Calendar", "One month at a time", "view-calendar-month"),
    "weather": ("Lite Weather", "The weather now and the next days, from Open-Meteo", "weather-few-clouds"),
    "music": ("Lite Music", "The cover of the playing song, with buttons", "media-album-cover"),
    "lyrics": ("Lite Lyrics", "The words of the playing song, from LRCLIB", "view-media-lyrics"),
    "rings": ("Lite System Rings", "Processor, memory, heat, graphics and disk", "cpu"),
}

def write(folder, name, text, icon, **extra):
    plugin = {"Id": folder, "Name": name, "Description": text, "Icon": icon, "Category": "Lite Wallpaper", "Version": "0.1", **extra}
    meta = {"KPackageStructure": "Plasma/Applet", "KPlugin": plugin, "X-Plasma-API-Minimum-Version": "6.0"}
    if folder != "litewidgets": meta["X-Plasma-RootPath"] = "litewidgets"
    (HERE / folder).mkdir(exist_ok=True)
    (HERE / folder / "metadata.json").write_text(json.dumps(meta, indent=4) + "\n")

write("litewidgets", "Lite Widgets", "Shared code of the Lite widgets", "preferences-desktop-plasma", Hidden=True)
for key, (name, text, icon) in WIDGETS.items(): write("litewidgets." + key, name, text, icon)
