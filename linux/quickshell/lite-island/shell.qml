//@ pragma UseQApplication
//@ pragma AppId lite-island
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    // qs -c lite-island ipc call island open music
    IpcHandler {
        target: "island"
        function open(page: string): void { const i = all.instances[0]; if (i) { i.show(page); i.pinned = true; } }
        function close(): void { for (const i of all.instances) i.close(); }
        function toggle(): void { const i = all.instances[0]; if (i) i.open ? i.close() : i.show(""); }
        function settings(): void { Now.settings(""); }
        function set(key: string, value: string): void { Now.cfg[key] = JSON.parse(value); }
        function focus(minutes: int): void { Now.focus(minutes); }
        function state(): string { return JSON.stringify(all.instances.map(i => i.report())); }
    }
    // A closed window cannot be shown again and an open one may be behind others, so a new one is made every time
    Connections { target: Now; function onSettings(part) { window.active = false; window.active = true; window.item.go(part); } }
    LazyLoader { id: window; Settings {} }
    Variants {
        id: all
        model: !Now.cfg.on ? [] : Now.cfg.allScreens ? Quickshell.screens : Quickshell.screens.slice(0, 1)
        Island {}
    }
}
