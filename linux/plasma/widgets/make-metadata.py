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
    "graph": ("Lite Graph", "Processor, memory, graphics or heat over the last two minutes", "office-chart-line"),
    "net": ("Lite Network", "How fast you download and upload", "network-wireless"),
    "cores": ("Lite Processor Cores", "How busy each core is", "cpu"),
    "drives": ("Lite Drives", "The space left on your drives", "drive-harddisk"),
    "specs": ("Lite About This Computer", "The system, processor, memory and screen", "computer"),
    "top": ("Lite Busiest Programs", "The programs that use the processor most", "view-process-system"),
    "power": ("Lite Batteries", "The battery of the laptop, mouse and headphones", "battery"),
    "mixer": ("Lite Volume Mixer", "How loud each program is", "audio-volume-high"),
    "outputs": ("Lite Sound Output", "Speakers or headphones, and how loud", "audio-speakers-symbolic"),
    "wave": ("Lite Sound Wave", "Bars that move with the music", "audio-wave"),
    "scape": ("Lite Soundscape", "Rain, wind, waves or a meadow at night", "weather-showers"),
    "tasks": ("Lite To-do List", "Things to do, ticked off with a click", "view-task"),
    "note": ("Lite Note", "A note written straight on the desktop", "knotes"),
    "focus": ("Lite Focus Timer", "Time to work, then a break", "chronometer"),
    "countdown": ("Lite Countdown", "The days until something you look forward to", "view-calendar-upcoming-events"),
    "habits": ("Lite Habits", "What you do every day, and for how many days in a row", "checkmark"),
    "world": ("Lite World Clocks", "The time in other places", "globe"),
    "progress": ("Lite Year Progress", "How much of the day, month and year is over", "view-calendar-timeline"),
    "sun": ("Lite Sun and Moon", "Sunrise, sunset and the moon", "weather-clear-night"),
    "quote": ("Lite Quote", "Another quote every day, or your own", "format-text-blockquote"),
}

def write(folder, name, text, icon, **extra):
    plugin = {"Id": folder, "Name": name, "Description": text, "Icon": icon, "Category": "Lite Wallpaper", "Version": "0.1", **extra}
    meta = {"KPackageStructure": "Plasma/Applet", "KPlugin": plugin, "X-Plasma-API-Minimum-Version": "6.0"}
    if folder != "litewidgets": meta["X-Plasma-RootPath"] = "litewidgets"
    (HERE / folder).mkdir(exist_ok=True)
    (HERE / folder / "metadata.json").write_text(json.dumps(meta, indent=4) + "\n")

write("litewidgets", "Lite Widgets", "Shared code of the Lite widgets", "preferences-desktop-plasma", Hidden=True)
for key, (name, text, icon) in WIDGETS.items(): write("litewidgets." + key, name, text, icon)
