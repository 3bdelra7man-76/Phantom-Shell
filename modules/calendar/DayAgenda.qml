pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQml.Models
import qs.components
import qs.core
import qs.services
import "../../core/CalendarDates.js" as Dates

FocusScope {
    id: root

    required property CalendarStore store
    required property string selectedDate
    property string editingTaskId: ""
    property string draft: ""
    property var addDrafts: ({})
    property string _addFocusGoalId: ""
    readonly property var entries: {
        return store.agenda(selectedDate);
    }
    signal editGoalRequested(string goalId)
    signal deleteGoalRequested(string goalId)
    readonly property alias taskList: list
    property list<string> _entryKeys: []
    onEntriesChanged: Qt.callLater(syncEntries)
    Component.onCompleted: syncEntries()
    ListModel {
        id: agendaModel
    }

    function syncEntries(): void {
        // Stable delegates let a model change animate its checkbox in place.
        const keys = _entryKeys.slice();
        const wanted = new Set(entries.map(e => e.kind + ":" + (e.kind === "task" ? e.id :
                                                                                    e.goalId)));
        // Remove missing IDs first so deleting one task doesn't move every row
        // that follows it. Ordinary completion updates only set changed roles.
        for (let i = keys.length - 1; i >= 0; --i) {
            if (!wanted.has(keys[i])) {
                agendaModel.remove(i);
                keys.splice(i, 1);
            }
        }
        for (let i = 0; i < entries.length; ++i) {
            const e = entries[i];
            const key = e.kind + ":" + (e.kind === "task" ? e.id : e.goalId);
            const row = {
                entryKey: key,
                kind: e.kind,
                goalId: e.goalId,
                id: e.id || "",
                name: e.name || "",
                color: e.color || "",
                day: e.day || 0,
                duration: e.duration || 0,
                done: e.done || 0,
                total: e.total || 0,
                text: e.text || "",
                completed: e.completed === true
            };
            const previous = keys.indexOf(key, i);
            if (previous < 0) {
                agendaModel.insert(i, row);
                keys.splice(i, 0, key);
            } else {
                if (previous !== i) {
                    agendaModel.move(previous, i, 1);
                    keys.splice(i, 0, keys.splice(previous, 1)[0]);
                }
                agendaModel.set(i, row);
            }
        }
        if (agendaModel.count > entries.length)
            agendaModel.remove(entries.length, agendaModel.count - entries.length);
        _entryKeys = keys.slice(0, entries.length);
    }
    onSelectedDateChanged: {
        resetDrafts();
        agendaModel.clear();
        _entryKeys = [];
        Qt.callLater(syncEntries);
        list.positionViewAtBeginning();
    }
    function resetDrafts(): void {
        cancelEdit();
        addDrafts = ({});
        _addFocusGoalId = "";
    }
    function cancelEdit(): void {
        editingTaskId = "";
        draft = "";
    }
    function saveEdit(): void {
        if (store.renameTask(editingTaskId, draft))
            cancelEdit();
    }
    function setAddDraft(goalId: string, text: string): void {
        const next = Object.assign({}, addDrafts);
        next[goalId] = text;
        addDrafts = next;
    }
    function addTask(goalId: string): void {
        if (store.addTask(goalId, selectedDate, addDrafts[goalId] || "")) {
            setAddDraft(goalId, "");
            _addFocusGoalId = goalId;
            Qt.callLater(restoreAddFocus);
        }
    }
    function restoreAddFocus(): void {
        if (!_addFocusGoalId || !visible || !enabled)
            return;
        syncEntries();
        const index = entries.findIndex(e => e.kind === "add" && e.goalId === _addFocusGoalId);
        if (index < 0)
            return;
        // The flattened view may replace its add row after a commit. Restore
        // focus to that goal's new row, keeping quick entry and scrolling usable.
        list.positionViewAtIndex(index, ListView.Contain);
        list.forceLayout();
        const entry = list.itemAtIndex(index) as Loader;
        if (entry && entry.item) {
            const scope = entry.item as Item;
            scope.forceActiveFocus();
        }
    }

    SharedText {
        id: heading
        width: parent.width
        height: Theme.calendarAgendaHeaderHeight
        text: Qt.formatDate(Dates.parse(root.selectedDate), "dddd, d MMMM")
        color: Theme.calendarText
        font.pixelSize: Theme.titleFontSize
        elide: Text.ElideRight
    }
    ListView {
        id: list
        anchors.top: heading.bottom
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.calendarAgendaBottomPadding
        width: parent.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: agendaModel
        cacheBuffer: Theme.calendarTaskHeight * 2
        reuseItems: true
        Controls.ScrollBar.vertical: HazeScrollBar {}
        delegate: Loader {
            id: entry
            required property var model
            readonly property var modelData: model
            property bool pooled: false
            active: !pooled
            ListView.onPooled: pooled = true
            ListView.onReused: pooled = false
            onLoaded: {
                if (modelData.kind === "add" && root._addFocusGoalId === modelData.goalId)
                    Qt.callLater(root.restoreAddFocus);
            }
            width: ListView.view.width
            height: {
                if (modelData.kind === "goal") {
                    const card = item as Item;
                    return card ? card.implicitHeight : Theme.calendarGoalHeaderHeight;
                }
                return modelData.kind === "add" ? Theme.calendarTaskAddHeight
                                                  + Theme.calendarGoalInputGap :
                                                  Theme.calendarTaskHeight;
            }
            sourceComponent: modelData.kind === "goal" ? goalHeader : modelData.kind === "add"
                                                         ? taskInput : taskRow

            Component {
                id: goalHeader
                Item {
                    implicitHeight: Math.max(Theme.calendarGoalHeaderHeight, summary.y
                                             + summary.implicitHeight + Theme.calendarRowPadding)
                    GlassSurface {
                        anchors.fill: parent
                        radius: Theme.calendarSurfaceRadius
                        fillColor: Theme.raisedSurface
                        raised: false
                    }
                    Rectangle {
                        x: Theme.calendarRowPadding
                        y: Theme.calendarRowPadding + (Theme.calendarActionSize - width) / 2
                        width: Theme.calendarColorDotSize
                        height: width
                        radius: width / 2
                        color: entry.modelData.color
                    }
                    SharedText {
                        id: goalName
                        x: Theme.calendarRowPadding * 2 + Theme.calendarColorDotSize
                        y: Theme.calendarRowPadding
                        height: Math.max(Theme.calendarActionSize, implicitHeight)
                        width: Math.max(0, edit.x - x - Theme.calendarGap)
                        text: entry.modelData.name
                        color: Theme.calendarText
                        font.pixelSize: Theme.calendarFontSize
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    SharedText {
                        id: summary
                        x: Theme.calendarRowPadding * 2 + Theme.calendarColorDotSize
                        y: goalName.y + goalName.height
                        width: parent.width - x - Theme.calendarRowPadding
                        font.pixelSize: Theme.timelineFontSize
                        color: Theme.calendarMutedText
                        text: "Day " + entry.modelData.day + " of " + entry.modelData.duration
                              + " · " + entry.modelData.done + " of " + entry.modelData.total
                              + " done"
                    }
                    IconButton {
                        id: edit
                        x: parent.width - width * 2 - Theme.calendarRowPadding - Theme.controlGap
                        y: Theme.calendarRowPadding
                        width: Theme.calendarActionSize
                        height: width
                        glyph: "edit"
                        actionName: "Edit goal " + entry.modelData.name
                        onClicked: root.editGoalRequested(entry.modelData.goalId)
                    }
                    IconButton {
                        anchors.right: parent.right
                        anchors.rightMargin: Theme.calendarRowPadding
                        y: Theme.calendarRowPadding
                        width: Theme.calendarActionSize
                        height: width
                        glyph: "delete"
                        actionName: "Delete goal " + entry.modelData.name
                        onClicked: root.deleteGoalRequested(entry.modelData.goalId)
                    }
                }
            }
            Component {
                id: taskRow
                CalendarTaskRow {
                    taskId: entry.modelData.id
                    taskText: entry.modelData.text
                    completed: entry.modelData.completed
                    editing: root.editingTaskId === taskId
                    draft: editing ? root.draft : ""
                    onDraftEdited: text => root.draft = text
                    onEditRequested: {
                        root._addFocusGoalId = "";
                        root.draft = taskText;
                        root.editingTaskId = taskId;
                    }
                    onSaveRequested: root.saveEdit()
                    onToggleRequested: {
                        root.cancelEdit();
                        root.store.toggleTask(taskId);
                    }
                    onDeleteRequested: {
                        root.cancelEdit();
                        root.store.deleteTask(taskId);
                    }
                }
            }
            Component {
                id: taskInput
                FocusScope {
                    SharedTextField {
                        id: input
                        y: Theme.calendarGoalInputGap
                        x: Theme.calendarRowPadding
                        width: parent.width - x - Theme.calendarRowPadding
                        rightPadding: Theme.calendarActionSize + Theme.inputPadding
                        text: root.addDrafts[entry.modelData.goalId] || ""
                        placeholderText: "Add a task to this day…"
                        Accessible.name: "New task for goal"
                        focus: true
                        onActiveFocusChanged: {
                            if (activeFocus)
                                root._addFocusGoalId = entry.modelData.goalId;
                        }
                        onTextEdited: root.setAddDraft(entry.modelData.goalId, text)
                        onAccepted: root.addTask(entry.modelData.goalId)
                    }
                    IconButton {
                        y: input.y
                        anchors.right: input.right
                        width: Theme.calendarActionSize
                        height: Theme.inputHeight
                        glyph: "add"
                        actionName: "Add task"
                        enabled: (root.addDrafts[entry.modelData.goalId] || "").trim().length > 0
                        onClicked: root.addTask(entry.modelData.goalId)
                    }
                }
            }
        }
        SharedText {
            anchors.centerIn: parent
            width: parent.width - Theme.calendarGap * 2
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 4
            color: Theme.calendarMutedText
            visible: root.entries.length === 0
            text: "This day is open.\nAdd a goal to start planning."
        }
    }
}
