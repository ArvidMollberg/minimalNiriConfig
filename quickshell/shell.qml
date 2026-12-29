import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland

ShellRoot {
    id: root
    property bool inOverview: false
    property bool hasActiveWindow: false

    // Live-reloading Iris cache file
    FileView {
        id: colors
        path: Quickshell.env("HOME") + "/.cache/iris/colors.json"
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: theme
            property color bg: "#1a1a28"
            property color surface: "#28283d"
            property color fg: "#d1c6dd"
            property color dim: "#565672"
            property color accent: "#8e71aa"
            property color red: "#bb61b4"
            property color green: "#5494b6"
            property color yellow: "#bb61b4"
        }
    }

    // Listen to Niri's JSON event stream
    Process {
        id: niriEvents
        command: ["niri", "msg", "--json", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                try {
                    const event = JSON.parse(data);
                    if (event.OverviewOpenedOrClosed !== undefined) {
                        root.inOverview = event.OverviewOpenedOrClosed.is_open;
                    }
                    if (event.WindowsChanged !== undefined) {
                        root.hasActiveWindow = event.WindowsChanged.windows.some(w => w.is_focused);
                    }
                    if (event.WindowFocusChanged !== undefined) {
                        root.hasActiveWindow = event.WindowFocusChanged.id !== null;
                    }
                } catch (e) {}
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PanelWindow {
        id: bar
        visible: root.inOverview || !root.hasActiveWindow
        color: "transparent"

        anchors {
            top: true
            right: false
        }
        margins {
            top: 10
            right: 0
        }

        implicitWidth: pill.implicitWidth
        implicitHeight: pill.implicitHeight
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-overview-bar"

        Rectangle {
            id: pill
            color: Qt.alpha(theme.bg, 0.85)
            radius: 14
            border.color: theme.dim
            border.width: 1

            implicitWidth: row.implicitWidth + 32
            implicitHeight: row.implicitHeight + 16

            RowLayout {
                id: row
                anchors.centerIn: parent
                spacing: 16

                // Battery Indicator (turns green when charging, red when <= 20%)
                Text {
                    visible: UPower.displayDevice.isLaptopBattery
                    text: {
                        const pct = Math.round(UPower.displayDevice.percentage * 100);
                        const charging = UPower.displayDevice.state === UPowerDeviceState.Charging;
                        return (charging ? "󱟡 " : pct <= 20? "󱃍 " : pct == 100? "󰂎 " : "󱟟 ") + pct + "%";
                    }
                    color: {
                        const pct = Math.round(UPower.displayDevice.percentage * 100);
                        const charging = UPower.displayDevice.state === UPowerDeviceState.Charging;
                        if (charging) return theme.green;
                        if (pct <= 20) return theme.red;
                        return theme.fg;
                    }
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 35
                    font.bold: false
                }

                // Divider
                Rectangle {
                    visible: UPower.displayDevice.isLaptopBattery
                    width: 2
                    height: 25
                    color: theme.dim
                }

                // Clock
                Text {
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    color: theme.fg;
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 35
                    font.bold: false
                }
            }
        }
    }
}
