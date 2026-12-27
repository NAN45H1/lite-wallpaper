#!/bin/sh
# Copies the island into the user's own folders and starts it. "remove" takes it out again; its settings stay.
set -eu
cd "$(dirname "$0")"
conf="${XDG_CONFIG_HOME:-$HOME/.config}" apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
to="$conf/quickshell/lite-island" unit="$conf/systemd/user/lite-island.service"
if [ -e "$unit" ]; then systemctl --user disable --now lite-island.service; fi
rm -rf "$to" "$unit" "$apps/lite-island.desktop"
if [ "${1:-}" != remove ]; then
    mkdir -p "$to" "$conf/systemd/user" "$apps"
    cp lite-island/*.qml lite-island/lib.js "$to/"
    cp lite-island.service "$unit"
    cp lite-island.desktop "$apps/"
fi
systemctl --user daemon-reload
[ "${1:-}" = remove ] || systemctl --user enable --now lite-island.service
