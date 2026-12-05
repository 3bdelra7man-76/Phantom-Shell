pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import qs.components
import qs.core
import qs.services
import "../../core/CalendarDates.js" as Dates

FocusScope {
    id: root

    required property CalendarStore store
    property real viewportWidth: width
    property string todayDate: Dates.key(new Date())
    property string selectedDate: todayDate
    readonly property string monthDate: Dates.monthStart(selectedDate)
    property bool formOpen: false
    property string editingGoalId: ""
    property bool deletingGoal: false
    readonly property bool stacked: width < Theme.calendarStackBreakpoint
    readonly property alias agenda: agendaView
    readonly property alias goalEditor: editor.item
    readonly property alias grid: monthGrid
    readonly property real workspaceOffset: {
        const view = contentScroll.contentItem as Flickable;
        return view ? Math.max(0, Math.min(view.contentY, workspace.height - contentScroll.availableHeight)) :
                      0;
    }
    // Align to the portion of the tile area actually visible in the viewport.
    // A small display scrolls the grid; its details/Save action remain in view.
    readonly property real visibleTilesTop: Math.max(monthGrid.tileAreaTop, workspaceOffset)
    readonly property real visibleTilesHeight: Math.max(0, Math.min(monthGrid.tileAreaTop
                                                                    + monthGrid.tileAreaHeight,
                                                                    workspaceOffset
                                                                    + contentScroll.availableHeight
                                                                    - Theme.calendarTileGap / 2)
                                                        - visibleTilesTop)
    signal dismissRequested

    function resetToToday(): void {
        todayDate = Dates.key(new Date());
        selectDate(todayDate);
        formOpen = false;
        agendaView.resetDrafts();
        scrollWorkspace(false);
        forceActiveFocus();
    }
    function scrollWorkspace(toDetails: bool): void {
        // Scroll position is interaction state. On a stacked layout, a header
        // action should reveal its editor rather than open it below the fold.
        const view = contentScroll.contentItem as Flickable;
        if (view)
            view.contentY = toDetails && stacked ? Math.max(0, Math.min(details.y, view.contentHeight
                                                                        - view.height)) : 0;
    }
    function selectDate(date: string): void {
        if (!Dates.parse(date))
            return;
        selectedDate = date;
        agendaView.cancelEdit();
        formOpen = false;
    }
    function moveMonth(delta: int): void {
        const next = Dates.moveMonth(monthDate, delta);
        if (next)
            selectDate(next);
        scrollWorkspace(false);
    }
    function editGoal(id: string, deleting: bool): void {
        // Recreate only the editor so each draft is initialized for its goal.
        formOpen = false;
        editingGoalId = id;
        deletingGoal = deleting;
        agendaView.cancelEdit();
        formOpen = true;
        scrollWorkspace(true);
    }
    function handleEscape(): void {
        dismissRequested();
    }
    function releaseEditors(): void {
        formOpen = false;
        agendaView.resetDrafts();
        focus = false;
    }
    Keys.onEscapePressed: event => {
        if (!event.isAutoRepeat)
            root.handleEscape();
        event.accepted = true;
    }

    Item {
        id: header
        x: (parent.width - Math.min(parent.width, root.viewportWidth)) / 2 + Theme.calendarPadding
        y: Theme.calendarPadding
        width: Math.max(0, Math.min(parent.width, root.viewportWidth) - Theme.calendarPadding * 2)
        height: Theme.calendarHeaderHeight
        SharedText {
            id: monthLabel
            width: Math.min(implicitWidth, Math.max(0, navigation.x - Theme.calendarGap))
            height: parent.height
            text: Qt.formatDate(Dates.parse(root.monthDate), "MMMM yyyy")
            font.pixelSize: Theme.calendarTitleFontSize
            color: Theme.calendarText
            elide: Text.ElideRight
        }
        SharedText {
            x: monthLabel.width + Theme.calendarGap
            width: Math.max(0, navigation.x - x - Theme.calendarGap)
            height: parent.height
            text: root.store.error ? "" : !root.store.ready ? "Loading…" : root.store.saving
                                                              ? "Saving…" : ""
            color: Theme.calendarMutedText
            font.pixelSize: Theme.timelineFontSize
            elide: Text.ElideRight
        }
        Row {
            id: navigation
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.calendarNavigationGap
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "left"
                actionName: "Previous month"
                onClicked: root.moveMonth(-1)
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "right"
                actionName: "Next month"
                onClicked: root.moveMonth(1)
            }
            TextButton {
                anchors.verticalCenter: parent.verticalCenter
                text: "Today"
                onClicked: root.resetToToday()
            }
            TextButton {
                id: addGoal
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: Theme.calendarHeaderActionPadding
                rightPadding: leftPadding
                implicitWidth: Math.max(Theme.calendarHeaderActionWidth,
                                        addGoalContents.implicitWidth + leftPadding + rightPadding)
                text: "Add goal"
                enabled: root.store.ready
                onClicked: root.editGoal("", false)
                contentItem: Item {
                    Row {
                        id: addGoalContents
                        anchors.centerIn: parent
                        spacing: Theme.controlGap
                        PlaybackIcon {
                            icon: "add"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        SharedText {
                            text: addGoal.text
                            font: addGoal.font
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.alignWhenCentered: false
                        }
                    }
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "close"
                actionName: "Close calendar"
                onClicked: root.dismissRequested()
            }
        }
    }
    Controls.ScrollView {
        id: contentScroll
        x: Theme.calendarPadding
        y: header.y + header.height + Theme.calendarGap
        width: parent.width - x * 2
        height: Math.max(0, parent.height - y - Theme.calendarPadding - (status.visible
                                                                         ? status.height
                                                                           + Theme.calendarGap : 0))
        contentWidth: Math.max(0, contentScroll.width - contentScroll.leftPadding
                               - contentScroll.rightPadding - Theme.scrollBarGutter)
        contentHeight: workspace.height
        Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
        Controls.ScrollBar.vertical: HazeScrollBar {
            x: contentScroll.width - width
            y: contentScroll.topPadding
            height: contentScroll.availableHeight
        }
        clip: true
        Item {
            id: workspace
            width: contentScroll.contentWidth
            height: root.stacked ? monthGrid.implicitHeight + Theme.calendarAgendaMinimumHeight
                                   + Theme.calendarGap : Math.max(monthGrid.implicitHeight,
                                                                  contentScroll.availableHeight)

            MonthGrid {
                id: monthGrid
                width: root.stacked ? parent.width : (parent.width - Theme.calendarGap)
                                      * Theme.calendarGridFraction
                height: root.stacked ? implicitHeight : Math.max(implicitHeight, parent.height)
                monthDate: root.monthDate
                selectedDate: root.selectedDate
                todayDate: root.todayDate
                goals: root.store.goalData
                onDateSelected: date => root.selectDate(date)
            }
            Item {
                id: details
                x: root.stacked ? 0 : monthGrid.width + Theme.calendarGap
                y: root.stacked ? monthGrid.height + Theme.calendarGap : root.visibleTilesTop
                width: root.stacked ? parent.width : parent.width - x
                height: root.stacked ? Theme.calendarAgendaMinimumHeight : root.visibleTilesHeight
                enabled: root.store.ready
                GlassSurface {
                    x: -Theme.paneBleed
                    y: 0
                    width: parent.width + Theme.paneBleed * 2
                    height: parent.height
                    radius: Theme.calendarSurfaceRadius
                    fillColor: Theme.paneSurface
                    raised: false
                }
                DayAgenda {
                    id: agendaView
                    anchors.fill: parent
                    visible: !root.formOpen
                    enabled: visible
                    store: root.store
                    selectedDate: root.selectedDate
                    onEditGoalRequested: id => root.editGoal(id, false)
                    onDeleteGoalRequested: id => root.editGoal(id, true)
                }
                Loader {
                    id: editor
                    anchors.fill: parent
                    active: root.formOpen
                    sourceComponent: GoalEditor {
                        store: root.store
                        initialDate: root.selectedDate
                        goalId: root.editingGoalId
                        deleting: root.deletingGoal
                        onFinished: root.formOpen = false
                        onCancelRequested: root.formOpen = false
                    }
                }
            }
        }
    }
    Item {
        id: status
        x: Theme.calendarPadding
        y: parent.height - Theme.calendarPadding - height
        width: parent.width - x * 2
        height: Theme.calendarFeedbackHeight
        visible: root.store.error.length > 0
        SharedText {
            width: parent.width - (retry.visible ? retry.width + Theme.calendarGap : 0)
            height: parent.height
            text: root.store.error
            color: Theme.accentForeground
            font.pixelSize: Theme.timelineFontSize
            elide: Text.ElideRight
        }
        TextButton {
            id: retry
            anchors.right: parent.right
            height: parent.height
            text: "Retry"
            visible: root.store.error.length > 0
            enabled: visible
            onClicked: root.store.retry()
        }
    }
}
