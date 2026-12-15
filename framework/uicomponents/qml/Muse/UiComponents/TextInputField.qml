/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2021 MuseScore Limited and others
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import Muse.Ui
import Muse.UiComponents

FocusScope {
    id: root

    property bool isIndeterminate: false
    property string indeterminateText: "--"
    property var currentText: ""
    property alias validator: valueInput.validator
    property alias maximumLength: valueInput.maximumLength
    property string measureUnitsSymbol: ""

    property alias hint: valueInput.placeholderText
    property int hintIcon: IconCode.NONE
    property bool clearTextButtonVisible: false

    property alias textHorizontalAlignment: valueInput.horizontalAlignment
    property alias textVerticalAlignment: valueInput.verticalAlignment
    property bool hasText: valueInput.text.length > 0
    property alias readOnly: valueInput.readOnly

    property real textSidePadding: 12
    property real accessoriesPadding: 4

    readonly property alias inputField: valueInput
    readonly property alias background: background

    readonly property alias mouseArea: clickableArea
    property bool containsMouse: clickableArea.containsMouse

    readonly property alias navigation: navCtrl
    readonly property alias accessible: navCtrl.accessible

    readonly property alias clearTextButton: clearTextButtonLoader.item

    signal textChanged(var newTextValue)
    signal textEdited(var newTextValue)
    signal textCleared()
    signal textEditingFinished(var newTextValue)
    signal accepted()
    signal escaped()

    function selectAll() {
        valueInput.selectAll()
    }

    function clear() {
        valueInput.text = ""
        currentText = ""
        textCleared()
    }

    function ensureActiveFocus() {
        if (Window.window && Window.window.objectName.includes("_WindowView_QQuickView")) {
            // See also WindowView::eventFilter
            Window.window.flags &= ~Qt.WindowDoesNotAcceptFocus
            Window.window.requestActivate()
        }

        if (!root.activeFocus) {
            root.forceActiveFocus()
        }
    }

    onActiveFocusChanged: {
        if (activeFocus) {
            valueInput.forceActiveFocus()
        }
    }

    implicitHeight: 30
    implicitWidth: parent.width

    opacity: root.enabled ? 1.0 : ui.theme.itemOpacityDisabled

    FocusListener {
        item: root
    }

    NavigationControl {
        id: navCtrl
        name: root.objectName !== "" ? root.objectName : "TextInputField"
        enabled: root.enabled && root.visible

        accessible.role: MUAccessible.EditableText
        accessible.name: Boolean(valueInput.text) ? valueInput.text + (root.measureUnitsSymbol !== "" ? " " + root.measureUnitsSymbol : "")
                                                  : valueInput.placeholderText
        accessible.visualItem: root
        accessible.text: valueInput.text
        accessible.selectedText: valueInput.selectedText
        accessible.selectionStart: valueInput.selectionStart
        accessible.selectionEnd: valueInput.selectionEnd
        accessible.cursorPosition: valueInput.cursorPosition

        onActiveChanged: {
            if (navCtrl.active) {
                root.ensureActiveFocus()
            }
        }

        // Focus the text input field with Enter/Space when it is the navigation-active control.
        onTriggered: root.ensureActiveFocus()
    }

    Rectangle {
        id: background
        anchors.fill: parent

        NavigationFocusBorder { navigationCtrl: navCtrl }

        color: ui.theme.textFieldColor
        border.color: ui.theme.strokeColor
        border.width: Math.max(ui.theme.borderWidth, 1)
        radius: 3
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: hintIconLoader.active ? 0 : root.textSidePadding
        anchors.rightMargin: clearTextButtonLoader.visible ? 0 : root.textSidePadding

        spacing: 0

        Loader {
            id: hintIconLoader

            Layout.fillHeight: true
            Layout.preferredWidth: height
            Layout.margins: root.accessoriesPadding

            active: root.hintIcon !== IconCode.NONE
            visible: hintIconLoader.active

            sourceComponent: StyledIconLabel {
                iconCode: root.hintIcon
            }
        }

        TextField {
            id: valueInput

            objectName: "TextField"

            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: !measureUnitsLoader.active
            padding: 0

            color: ui.theme.fontPrimaryColor
            font: ui.theme.bodyFont

            background: Item {}

            focus: false
            activeFocusOnPress: false
            selectByMouse: true
            selectionColor: Utils.colorWithAlpha(ui.theme.accentColor, ui.theme.accentOpacityNormal)
            selectedTextColor: ui.theme.fontPrimaryColor
            placeholderTextColor: Utils.colorWithAlpha(ui.theme.fontPrimaryColor, 0.3)
            visible: !root.isIndeterminate || activeFocus

            text: root.currentText === undefined ? "" : root.currentText

            property ShortcutOverrideModel shortcutOverrideModel: null

            Component {
                id: shortcutOverrideModelComp

                ShortcutOverrideModel {
                    // Left/right should not trigger navigation - override them...
                    directionKeysForOverride: ShortcutOverrideModel.LeftRight
                }
            }

            Keys.onShortcutOverride: function(event) {
                if (readOnly) {
                    return
                }

                if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return
                        || event.key === Qt.Key_Escape) {
                    event.accepted = true
                    return
                }

                // Pass the UP/DOWN arrow keys on without defocusing the text input field
                // to allow the containing control (e.g. IncrementalPropertyControl) to react to them.
                if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                    return;
                }

                if (!valueInput.shortcutOverrideModel) {
                    valueInput.shortcutOverrideModel = shortcutOverrideModelComp.createObject(valueInput)
                    valueInput.shortcutOverrideModel.init()
                }

                if (valueInput.shortcutOverrideModel.isShortcutOverrideAllowed(event.key, event.modifiers)) {
                    event.accepted = true
                } else {
                    event.accepted = false

                    root.focus = false
                }
            }

            Keys.onPressed: function(event) {
                var isAcceptKey = event.key === Qt.Key_Enter || event.key === Qt.Key_Return
                var isEscapeKey = event.key === Qt.Key_Escape

                if (isAcceptKey) {
                    root.accepted()
                }

                if (isEscapeKey) {
                    root.escaped()
                }

                if (isAcceptKey || isEscapeKey) {
                    root.focus = false
                }
            }

            onActiveFocusChanged: {
                if (activeFocus) {
                    navCtrl.requestActive()
                    selectAll()
                } else {
                    deselect()
                }
            }

            onTextChanged: {
                if (!acceptableInput) {
                    return
                }

                root.textChanged(text)
            }

            onTextEdited: {
                if (!acceptableInput) {
                    return
                }

                root.textEdited(text)
            }

            onEditingFinished: {
                root.textEditingFinished(valueInput.text)
            }
        }

        Loader {
            id: measureUnitsLoader

            Layout.alignment: Qt.AlignVCenter

            active: !root.isIndeterminate && root.measureUnitsSymbol !== ""
            visible: measureUnitsLoader.active

            sourceComponent: StyledTextLabel {
                text: root.measureUnitsSymbol
                color: ui.theme.fontPrimaryColor
            }
        }

        Loader {
            id: clearTextButtonLoader

            Layout.fillHeight: true
            Layout.preferredWidth: height
            Layout.margins: root.accessoriesPadding

            active: root.clearTextButtonVisible
            visible: root.clearTextButtonVisible

            sourceComponent: FlatButton {
                toolTipTitle: qsTrc("global", "Clear")
                icon: IconCode.CLOSE_X_ROUNDED

                transparent: true
                accentButton: true

                navigation.panel: navCtrl.panel
                navigation.order: navCtrl.order + 1

                onClicked: {
                    root.clear()
                    navCtrl.requestActive()
                }
            }
        }

        Item {
            Layout.fillWidth: measureUnitsLoader.active
        }
    }

    Loader {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 12

        active: root.isIndeterminate && valueInput.activeFocus === false

        sourceComponent: StyledTextLabel {
            text: root.indeterminateText
            color: ui.theme.fontPrimaryColor
        }
    }

    states: [
        State {
            name: "HOVERED"
            when: root.containsMouse && !valueInput.activeFocus
            PropertyChanges { target: background; border.color: Utils.colorWithAlpha(ui.theme.accentColor, 0.6) }
        },

        State {
            name: "FOCUSED"
            when: valueInput.activeFocus
            PropertyChanges { target: background; border.color: ui.theme.accentColor }
        }
    ]

    MouseArea {
        id: clickableArea

        anchors.top: parent.top
        anchors.left: parent.left

        height: parent.height
        width: clearTextButtonLoader.visible ? parent.width - clearTextButtonLoader.width : parent.width

        enabled: root.enabled
        propagateComposedEvents: true
        hoverEnabled: true
        cursorShape: root.readOnly ? Qt.ArrowCursor : Qt.IBeamCursor

        onPressed: function(mouse) {
            root.ensureActiveFocus()
            navCtrl.requestActiveByInteraction()
            mouse.accepted = false
        }
    }
}
