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

Flickable {
    id: root

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    maximumFlickVelocity: ui.theme.flickableMaxVelocity

    ScrollBar.vertical: StyledScrollBar {}

    readonly property bool needsHorizontalScrollBar: root.contentWidth > root.width

    onNeedsHorizontalScrollBarChanged: {
        prv.ensureHorizontalScrollBar()
    }

    Component.onCompleted: {
        prv.completed = true
        prv.ensureHorizontalScrollBar()
    }

    QtObject {
        id: prv

        property bool completed: false

        function ensureHorizontalScrollBar() {
            if (prv.completed && root.needsHorizontalScrollBar && !root.ScrollBar.horizontal) {
                root.ScrollBar.horizontal = horizontalScrollBarComp.createObject(root)
            }
        }
    }

    Component {
        id: horizontalScrollBarComp

        StyledScrollBar {}
    }
}
