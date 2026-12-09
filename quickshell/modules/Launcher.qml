import Quickshell
import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland

Scope{
	id: root
	property bool showLauncher: false

	Variants {
		model: Quickshell.screens
		PanelWindow {
			WlrLayershell.namespace: "qsLauncher"

			required property var modelData
			screen: modelData
			visible: root.showLauncher && Hyprland.focusedMonitor?.name === modelData.name

			color: "transparent"
			height: launcherWindow.height
			width: launcherWindow.width

			Rectangle {
				id: launcherWindow

				anchors.centerIn: parent
				width: 600
				height: 400
				radius: 4

				color: "#991e1e2e"

				Row {
					id: searchBox

					anchors {
						top: parent.top;
						left: parent.left;
						leftMargin: 8;
					}

					Text {
						text: "> "; color: "white"; font.bold: true; font.pointSize: 14
					}

					TextInput {
						id: searchInput

						width: 500
						color: "white"
						font.pointSize: 14

						focus: true
					}
				}
			}
		}
	}
}
