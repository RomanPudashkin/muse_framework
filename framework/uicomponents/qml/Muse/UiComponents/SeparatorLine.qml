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
import QtQuick.Layouts

import Muse.Ui

Rectangle {
    id: root

    property int orientation: prv.parentIsHorizontal ? Qt.Vertical : Qt.Horizontal
    property int thickness: 1

    implicitWidth: prv.isHorizontal ? 0 : root.thickness
    implicitHeight: prv.isHorizontal ? root.thickness : 0

    anchors.left: prv.anchorToParent && prv.isHorizontal ? root.parent.left : undefined
    anchors.right: prv.anchorToParent && prv.isHorizontal ? root.parent.right : undefined
    anchors.top: prv.anchorToParent && !prv.isHorizontal ? root.parent.top : undefined
    anchors.bottom: prv.anchorToParent && !prv.isHorizontal ? root.parent.bottom : undefined

    Layout.fillWidth: prv.isHorizontal
    Layout.fillHeight: !prv.isHorizontal

    color: ui.theme.strokeColor

    QtObject {
        id: prv

        readonly property bool isHorizontal: root.orientation === Qt.Horizontal
        readonly property bool parentIsHorizontal: root.parent instanceof Row || root.parent instanceof RowLayout
        readonly property bool parentIsLayout: root.parent instanceof ColumnLayout || root.parent instanceof RowLayout || root.parent instanceof GridLayout
        readonly property bool anchorToParent: Boolean(root.parent) && !prv.parentIsLayout && !(root.parent instanceof Loader)
    }
}
