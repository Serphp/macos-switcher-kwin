/*
 * macOS-inspired window switcher for KWin (KDE Plasma 6).
 * Based on Big Icons from KDE's kdeplasma-addons.
 *
 * SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
 * SPDX-License-Identifier: GPL-2.0-or-later
 *
 * Changes documented 2026-12-26: horizontal list, window title styling,
 * rounded selection, animated icons, and custom input handling.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kwin as KWin

KWin.TabBoxSwitcher {
    id: tabBox

    currentIndex: (instantiator.object as MacOsDialog)?.currentIndex ?? currentIndex

    Instantiator {
        id: instantiator
        active: tabBox.visible
        delegate: MacOsDialog { }
    }

    component MacOsDialog: PlasmaCore.Dialog {
        id: dialogWindow
        property alias currentIndex: listView.currentIndex

        location: PlasmaCore.Types.Floating
        visible: tabBox.visible
        flags: Qt.Popup | Qt.X11BypassWindowManagerHint

        x: tabBox.screenGeometry.x + Math.round((tabBox.screenGeometry.width - dialogMainItem.width) * 0.5)
        y: tabBox.screenGeometry.y + Math.round((tabBox.screenGeometry.height - dialogMainItem.height) * 0.5)

        mainItem: ColumnLayout {
            id: dialogMainItem
            spacing: 12

            readonly property int cardWidth: 88
            readonly property int cardHeight: 88
            readonly property int cardSpacing: 8
            readonly property int itemCount: tabBox.model ? tabBox.model.rowCount() : 0
            readonly property int totalListWidth: itemCount > 0 ? (itemCount * cardWidth + (itemCount - 1) * cardSpacing) : 260
            readonly property int maxAllowedWidth: Math.floor(tabBox.screenGeometry.width * 0.85)
            readonly property int contentWidth: Math.max(260, Math.min(totalListWidth, maxAllowedWidth))

            width: contentWidth
            height: cardHeight + captionLabel.implicitHeight + 16

            Item {
                Layout.preferredWidth: dialogMainItem.contentWidth
                Layout.preferredHeight: dialogMainItem.cardHeight
                Layout.alignment: Qt.AlignHCenter

                ListView {
                    id: listView
                    anchors.fill: parent
                    orientation: ListView.Horizontal
                    spacing: dialogMainItem.cardSpacing
                    clip: true
                    focus: true

                    model: tabBox.model
                    currentIndex: tabBox.currentIndex
                    keyNavigationWraps: true
                    boundsBehavior: Flickable.StopAtBounds

                    highlightMoveDuration: 130
                    highlightResizeDuration: 130

                    highlight: Rectangle {
                        id: highlightBox
                        width: dialogMainItem.cardWidth
                        height: dialogMainItem.cardHeight
                        radius: 18
                        color: Qt.rgba(1.0, 1.0, 1.0, 0.22)
                        border.width: 1
                        border.color: Qt.rgba(1.0, 1.0, 1.0, 0.38)
                        z: 0
                    }

                    delegate: Item {
                        id: delegateItem
                        width: dialogMainItem.cardWidth
                        height: dialogMainItem.cardHeight

                        property string captionText: model.caption || ""
                        property bool isMinimized: model.minimized ?? false

                        opacity: isMinimized ? 0.70 : 1.0

                        Rectangle {
                            anchors.fill: parent
                            radius: 18
                            color: Qt.rgba(1.0, 1.0, 1.0, 0.08)
                            visible: mouseArea.containsMouse && index !== listView.currentIndex
                        }

                        Kirigami.Icon {
                            id: appIcon
                            anchors.centerIn: parent
                            width: 64
                            height: 64
                            source: model.icon

                            scale: (index === listView.currentIndex) ? 1.06 : 1.0
                            Behavior on scale {
                                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                            }
                        }

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                listView.currentIndex = index;
                                tabBox.model.activate(index);
                            }
                        }
                    }

                    Kirigami.PlaceholderMessage {
                        anchors.centerIn: parent
                        width: parent.width - 24
                        icon.source: "edit-none"
                        text: i18ndc("kwin", "@info:placeholder no entries in the task switcher", "No open windows")
                        visible: listView.count === 0
                    }
                }
            }

            PlasmaComponents3.Label {
                id: captionLabel
                text: {
                    if (!listView.currentItem) return "";
                    var cap = listView.currentItem.captionText || "";
                    if (listView.currentItem.isMinimized) {
                        return "(" + cap + ")";
                    }
                    return cap;
                }
                textFormat: Text.PlainText
                color: "#F5F5F7"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideMiddle
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
            }

            Connections {
                target: tabBox
                function onCurrentIndexChanged() {
                    if (listView.currentIndex !== tabBox.currentIndex) {
                        listView.currentIndex = tabBox.currentIndex;
                    }
                }
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab || event.key === Qt.Key_Down) {
                    if (listView.currentIndex >= listView.count - 1) {
                        listView.currentIndex = 0;
                    } else {
                        listView.incrementCurrentIndex();
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab || event.key === Qt.Key_Up || event.key === Qt.Key_QuoteLeft) {
                    if (listView.currentIndex <= 0) {
                        listView.currentIndex = listView.count - 1;
                    } else {
                        listView.decrementCurrentIndex();
                    }
                    event.accepted = true;
                }
            }
        }

        onSceneGraphError: () => {
            // Intentionally left blank for graphics reset handling
        }
    }
}
