#!/bin/sh
# Copies the widgets into the user's own Plasma folder. "remove" takes them out again.
set -eu
cd "$(dirname "$0")"
to="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids"
mkdir -p "$to" "${XDG_CONFIG_HOME:-$HOME/.config}/litewidgets"
for w in litewidgets*; do
    rm -rf "${to:?}/$w"
    [ "${1:-}" = remove ] || cp -r "$w" "$to/"
done
