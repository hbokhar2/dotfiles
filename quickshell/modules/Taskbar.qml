import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

import ".."

Scope {
	id: root

	property bool showPowerMenu: false
	property bool showControlCenter: false

	Variants {
		model: Quickshell.screens

		PanelWindow {
			id: window
			WlrLayershell.namespace: "qsTaskbar"

			required property var modelData
			screen: modelData

			color: "transparent"
			anchors {
				top: true;
				left: true;
				right: true;
			}
			margins {
				bottom: -4
			}

			height: 35

			Rectangle {
				id: windowRectangle

				color: "#991e1e2e"
				anchors.fill: parent

				Rectangle {
					id: clockBox
					anchors.centerIn: parent
					implicitWidth: clockText.width + 30
					height: parent.height
					radius: 3
					color: Colors.color4

					Text {
						id: clockText

						anchors.centerIn: parent

						text: Qt.formatDateTime(clock.date, "hh:mm:ss AP")
						color: Colors.background
						font.family: "JetBrains Mono"
						font.bold: true
						font.pointSize: 14
					}
					SystemClock {
						id: clock
						precision: SystemClock.Seconds
					}
				}	

				Row {
					id: leftRow

					anchors{
						left: parent.left;
						verticalCenter: parent.verticalCenter;
						leftMargin: 14
					}
					spacing: 14

					Image {
						id: powerIcon

						anchors {
							verticalCenter: leftRow.verticalCenter 
							verticalCenterOffset: -1
						}

						source: "../icons/nixos.png"
						sourceSize {
							width: 22
							height: 22
						}

						fillMode: Image.PreserveAspectFit

						MouseArea {
							anchors.fill: powerIcon
							onClicked: root.showPowerMenu = !root.showPowerMenu
						}
					}

					Item {
						id: powerMenuContainer
						width: root.showPowerMenu ? powerMenuRow.implicitWidth : 0
						height: parent.height
						clip: true
						Behavior on width {
							NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
						}

						Row {
							id: powerMenuRow
							anchors.verticalCenter: parent.verticalCenter
							spacing: 8

							Text {
								anchors.verticalCenter: parent.verticalCenter
								text: "Shutdown"; color: Colors.color3
								font.bold: false
								font.pointSize: 8
								MouseArea {
									anchors.fill: parent
									onClicked: { shutdownProc.running = true; root.showPowerMenu = false }
								}

								Process { id: shutdownProc; command: ["systemctl", "poweroff"] }
							}

							Text {
								anchors.verticalCenter: parent.verticalCenter
								text: "Reboot"; color: Colors.color3
								font.bold: false
								font.pointSize: 8
								MouseArea {
									anchors.fill: parent
									onClicked: { rebootProc.running = true; root.showPowerMenu = false }
								}

								Process { id: rebootProc; command: ["systemctl", "reboot"] }
							}

							Text {
								anchors.verticalCenter: parent.verticalCenter
								text: "Logout"; color: Colors.color3
								font.bold: false
								font.pointSize: 8
								MouseArea {
									anchors.fill: parent
									onClicked: { rebootProc.running = true; root.showPowerMenu = false }
								}

								Process { id: logoutProc; command: ["hyprctl", "dispatch", "exit"] }
							}
						}
					}

					Rectangle {
						id: workspaceRectangle

						radius: 3
						color: Colors.color4
						height: windowRectangle.height
						implicitWidth: hyprlandWorkspaceRow.implicitWidth + 25

						readonly property var wsByMonitor: ({
							"DP-4": [1, 2, 3],
							"DP-3": [4, 5, 6]
						})

						property var wsIds: wsByMonitor[window.screen.name] ?? [1, 2, 3]

						Row {
							id: hyprlandWorkspaceRow

							anchors.centerIn: workspaceRectangle
							spacing: 12

							Repeater {
								model: workspaceRectangle.wsIds
								Text {
									required property int modelData 
									property int wsId: modelData
									property var ws: Hyprland.workspaces.values.find(w => w.id === wsId)
									text: {
										const map = {1:"I",2:" II",3:"III",4:"IV",5:"V",6:"VI"}
										return map[wsId] ?? wsId
									}
									font.family: "JetBrains Mono"
									font.pointSize: 12
									font.bold: ws?.active ?? false
									color: {
										if (!ws) return "#cccccc"
										if (ws.active) return "black"
										if ((ws.lastIpcObject?.windows ?? 0) > 0) return "#666666"
										return "#bbbbbb"
									}
									MouseArea {
										anchors.fill: parent
										onClicked: Hyprland.dispatch(`workspace ${wsId}`)
									}
								}
							}
						}
					}
				}

				Row {
					id: rightRow

					anchors{
						right: parent.right
						verticalCenter: parent.verticalCenter

						rightMargin: 14
					}
					spacing: 8

					Text {
						text: "🖧"; color: Colors.color1; font.pointSize: 18; font.bold: true;

						Process {
							id: nmtuiProc
							command: ["kitty", "-e", "nmtui"]
						}

						MouseArea {
							anchors.fill: parent
							onClicked: nmtuiProc.running = true
						}
					}

					Text {
						text: "≡"; color: Colors.color1; font.pointSize: 18; font.bold: true;

						anchors.verticalCenter: parent.verticalCenter
						anchors.verticalCenterOffset: -2

						MouseArea {
							anchors.fill: parent
						}
					}
				}
			}
		}
	}
}
