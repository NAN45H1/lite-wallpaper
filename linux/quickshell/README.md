# Dynamic Island for KDE Plasma 6

The island of Lite Wallpaper's Windows version, written from scratch for [Quickshell](https://quickshell.org) 0.3: Notch, Dynamic, Twin, Orb, Edge and Menu Bar shapes, five surfaces, three faces, glow colours, and pages for music, controls, a file shelf, a focus timer and the system.

- `./install.sh` copies it to `~/.config/quickshell/lite-island` and starts it at every login (`lite-island.service`). `./install.sh remove` takes it out.
- Settings: the app *Dynamic Island*, or the button in the open island. They are kept in `~/.config/lite-island.json`.
- From a shortcut: `qs -c lite-island ipc call island toggle` (also `open music`, `close`, `focus 25`, `settings`).
- `node lite-island/test.cjs` checks `lib.js`.
- It shows no notifications, because only one program on the desktop can receive them, and it has no graphics load.
- Its only web request is the cover of the song, from the address the music player gives.
