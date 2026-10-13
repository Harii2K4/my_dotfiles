// macOS-style dock that only exists on one Hyprland workspace and lists the
// windows on it. Colors follow DMS's generated theme. Run with: qs -c ws7dock
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

ShellRoot {
    id: root

    // --- config ---
    readonly property int targetWorkspace: parseInt(Quickshell.env("WS7DOCK_WS") || "7")
    readonly property int iconSize: 48
    readonly property real magnify: 1.6 // hovered icon scale
    readonly property int magnifyRange: 150 // px from cursor where icons still grow
    readonly property int spacing: 12
    readonly property int padding: 7
    readonly property int bottomGap: 8 // space between dock and screen edge
    readonly property int radius: 20
    readonly property int animMs: 220

    readonly property int dockHeight: iconSize + padding * 2
    readonly property int headroom: Math.ceil(iconSize * (magnify - 1)) + 40 // magnified icons + label

    // --- theme from DMS ---
    property var theme: ({})
    function c(key, fallback) {
        return theme[key] ?? fallback;
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/DankMaterialShell/dms-colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.theme = d.colors?.[d.mode ?? "dark"] ?? {};
            } catch (e) {}
        }
    }

    // Window geometry in lastIpcObject only updates on refresh, and dragging a
    // floating window emits no event, so poll while the dock is in use.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const names = ["openwindow", "closewindow", "movewindowv2", "workspacev2", "activewindowv2", "changefloatingmode", "fullscreen", "focusedmonv2"];
            if (names.includes(event.name))
                Hyprland.refreshToplevels();
        }
    }
    Timer {
        interval: 500
        repeat: true
        running: Hyprland.focusedWorkspace?.id === root.targetWorkspace
        onTriggered: Hyprland.refreshToplevels()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
            readonly property bool onTarget: monitor?.activeWorkspace?.id === root.targetWorkspace

            // Hyprland windows on the target workspace, grouped by app id.
            readonly property var groups: {
                const map = new Map();
                for (const t of Hyprland.toplevels.values) {
                    if (t.workspace?.id !== root.targetWorkspace || !t.wayland)
                        continue;
                    const id = t.wayland.appId || t.lastIpcObject?.class || "unknown";
                    if (!map.has(id))
                        map.set(id, []);
                    map.get(id).push(t);
                }
                return Array.from(map, ([appId, windows]) => ({ appId, windows }));
            }

            readonly property bool overlapped: {
                const edge = modelData.height - root.dockHeight - root.bottomGap;
                for (const g of groups) {
                    for (const t of g.windows) {
                        const ipc = t.lastIpcObject;
                        if (!ipc?.at || !ipc?.size || ipc.hidden)
                            continue;
                        if (ipc.at[1] - (monitor?.y ?? 0) + ipc.size[1] > edge)
                            return true;
                    }
                }
                return false;
            }
            readonly property bool reveal: edgeHover.hovered || !overlapped

            // Cursor x relative to the dock's center, or null when not over it.
            readonly property var cursorX: zoneHover.hovered ? zoneHover.point.position.x - zone.width / 2 : null

            visible: onTarget && groups.length > 0
            anchors.bottom: true
            implicitWidth: Math.max(groups.length, 1) * (root.iconSize + root.spacing) + root.iconSize * 4 + 200
            implicitHeight: root.dockHeight + root.bottomGap + root.headroom + 30
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "ws7dock"
            WlrLayershell.layer: WlrLayer.Overlay

            // Input only where the dock is: the panel, plus the magnified icons
            // above it while hovered, or a thin edge strip while hidden.
            mask: Region {
                x: win.reveal ? zone.x : body.x
                y: !win.reveal ? win.height - 3 : zoneHover.hovered ? zone.y : body.y
                width: win.reveal ? zone.width : body.width
                height: !win.reveal ? 3 : zoneHover.hovered ? zone.height : body.height + root.bottomGap
            }

            Item {
                anchors.fill: parent

                HoverHandler {
                    id: edgeHover
                }

                // Hover/magnify area: the panel plus the headroom above it.
                Item {
                    id: zone
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: body.bottom
                    anchors.bottomMargin: -root.bottomGap
                    width: body.width
                    height: body.height + root.bottomGap + root.headroom
                    HoverHandler {
                        id: zoneHover
                    }
                }

                RectangularShadow {
                    anchors.fill: body
                    radius: body.radius
                    offset.y: 4
                    blur: 24
                    spread: 0
                    color: Qt.rgba(0, 0, 0, 0.18)
                    opacity: body.opacity
                }

                Rectangle {
                    id: body
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: win.reveal ? parent.height - height - root.bottomGap : parent.height + 16
                    Behavior on y {
                        NumberAnimation {
                            duration: root.animMs
                            easing.type: Easing.OutCubic
                        }
                    }
                    width: row.width + root.padding * 2
                    Behavior on width {
                        NumberAnimation {
                            duration: 90
                        }
                    }
                    height: root.dockHeight
                    radius: root.radius
                    color: root.c("surface_container", "#1e1f28")
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.14)

                    // Faint top highlight, like the glass edge on the macOS dock.
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: parent.radius - 1
                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: Qt.rgba(1, 1, 1, 0.07)
                            }
                            GradientStop {
                                position: 0.5
                                color: "transparent"
                            }
                        }
                    }

                    Row {
                        id: row
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.padding
                        height: root.iconSize
                        spacing: root.spacing

                        Repeater {
                            model: win.groups

                            Item {
                                id: btn
                                required property var modelData
                                required property int index
                                readonly property var windows: modelData.windows
                                readonly property bool active: windows.some(t => t.wayland?.activated)
                                readonly property var entry: DesktopEntries.heuristicLookup(modelData.appId)
                                property int cycle: 0

                                // Fisheye: scale by distance from the cursor to this icon's
                                // resting center (computed on the unmagnified layout).
                                readonly property real restCenter: (index - (win.groups.length - 1) / 2) * (root.iconSize + root.spacing)
                                readonly property real scaleFactor: {
                                    if (win.cursorX === null)
                                        return 1;
                                    const d = Math.abs(win.cursorX - restCenter);
                                    if (d >= root.magnifyRange)
                                        return 1;
                                    return 1 + (root.magnify - 1) * (Math.cos(Math.PI * d / root.magnifyRange) + 1) / 2;
                                }
                                readonly property bool hovered: win.cursorX !== null && Math.abs(win.cursorX - restCenter) < (root.iconSize + root.spacing) / 2

                                anchors.bottom: parent.bottom
                                width: root.iconSize * scaleFactor
                                height: width
                                Behavior on width {
                                    NumberAnimation {
                                        duration: 90
                                    }
                                }

                                IconImage {
                                    anchors.fill: parent
                                    source: Quickshell.iconPath(btn.entry?.icon ?? btn.modelData.appId, "application-x-executable")
                                    opacity: area.pressed ? 0.6 : 1
                                }

                                // Running dot
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.bottom
                                    anchors.topMargin: 2
                                    width: 4
                                    height: 4
                                    radius: 2
                                    color: btn.active ? root.c("primary", "#bcc2ff") : Qt.rgba(1, 1, 1, 0.75)
                                }

                                // App name label
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.top
                                    anchors.bottomMargin: 10
                                    width: label.implicitWidth + 20
                                    height: label.implicitHeight + 8
                                    radius: height / 2
                                    color: Qt.alpha(root.c("surface_container_high", "#292a33"), 0.92)
                                    border.width: 1
                                    border.color: Qt.rgba(1, 1, 1, 0.12)
                                    opacity: btn.hovered ? 1 : 0
                                    visible: opacity > 0
                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 120
                                        }
                                    }

                                    Text {
                                        id: label
                                        anchors.centerIn: parent
                                        text: btn.entry?.name || btn.modelData.appId
                                        color: root.c("on_surface", "#e3e1ec")
                                        font.pixelSize: 13
                                    }
                                }

                                MouseArea {
                                    id: area
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                    onClicked: mouse => {
                                        const ws = btn.windows;
                                        if (mouse.button === Qt.MiddleButton) {
                                            ws[ws.length - 1].wayland?.close();
                                            return;
                                        }
                                        // Several windows of one app: each click focuses the next.
                                        const i = btn.active ? (btn.cycle + 1) % ws.length : btn.cycle % ws.length;
                                        btn.cycle = i;
                                        ws[i].wayland?.activate();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
