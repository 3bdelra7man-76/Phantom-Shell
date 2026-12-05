pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.core
import "../../core/CalendarDates.js" as Dates

Item {
    id: root

    required property string monthDate
    required property string selectedDate
    required property string todayDate
    required property var goals
    signal dateSelected(string date)
    readonly property string firstDate: Dates.gridStart(monthDate)
    readonly property int weekCount: 6
    readonly property real weekHeight: (height - Theme.calendarWeekdayHeight) / weekCount
    readonly property real tileAreaTop: Theme.calendarWeekdayHeight + Theme.calendarTileGap / 2
    readonly property real tileAreaHeight: Math.max(0, height - Theme.calendarWeekdayHeight
                                                    - Theme.calendarTileGap)
    readonly property real dayWidth: width / 7
    readonly property int visibleLanes: Math.max(0, Math.min(Theme.calendarMaxBands, Math.floor((weekHeight
                                                                                                 - Theme.calendarDayHeaderHeight
                                                                                                 - Theme.calendarTileGap
                                                                                                 - Theme.calendarBandBottomInset
                                                                                                 + Theme.calendarBandGap)
                                                                                                / (Theme.calendarBandHeight
                                                                                                   + Theme.calendarBandGap))))
    property real _monthOpacity: 1
    // Keep at least one range lane readable; small viewports scroll the grid
    // rather than squeezing every band out of a six-row month.
    implicitHeight: Math.max(Theme.calendarGridMinimumHeight, Theme.calendarWeekdayHeight
                             + Theme.calendarMinimumTileHeight * weekCount)
    opacity: _monthOpacity
    onMonthDateChanged: monthFade.restart()
    NumberAnimation {
        id: monthFade
        target: root
        property: "_monthOpacity"
        from: 0.65
        to: 1
        duration: Theme.calendarTransitionDuration
    }

    Row {
        Repeater {
            model: 7
            SharedText {
                required property int index
                width: root.dayWidth
                height: Theme.calendarWeekdayHeight
                horizontalAlignment: Text.AlignLeft
                leftPadding: Theme.calendarCellPadding + Theme.calendarTileGap / 2
                color: Theme.calendarMutedText
                text: Qt.formatDate(Dates.parse(Dates.addDays("2024-01-01", index)), "ddd")
            }
        }
    }
    Column {
        y: Theme.calendarWeekdayHeight
        Repeater {
            model: root.weekCount
            Item {
                id: week
                required property int index
                readonly property string startDate: Dates.addDays(root.firstDate, index * 7)
                readonly property var assignedGoals: Dates.weekLayout(root.goals, startDate)
                width: root.width
                height: root.weekHeight
                Repeater {
                    model: 7
                    TextButton {
                        id: day
                        required property int index
                        readonly property string dateKey: Dates.addDays(week.startDate, index)
                        readonly property bool today: dateKey === root.todayDate
                        readonly property int hiddenGoals: week.assignedGoals.filter(g => g.lane
                                                                                          >= root.visibleLanes
                                                                                          && Dates.contains(
                                                                                              g.startDate,
                                                                                              g.duration,
                                                                                              dateKey)).length
                        x: index * root.dayWidth + Theme.calendarTileGap / 2
                        y: Theme.calendarTileGap / 2
                        width: root.dayWidth - Theme.calendarTileGap
                        height: week.height - Theme.calendarTileGap
                        padding: 0
                        Accessible.name: Qt.formatDate(Dates.parse(dateKey), "dddd, d MMMM yyyy") + (
                                             hiddenGoals ? ", " + hiddenGoals + " more goals" : "")
                        onClicked: root.dateSelected(dateKey)
                        background: GlassSurface {
                            radius: Theme.calendarTileRadius
                            fillColor: day.today ? Qt.tint(Theme.calendarTileSurface,
                                                           Theme.calendarTodayTint) :
                                                   Theme.calendarTileSurface
                            hovered: day.hovered
                            pressed: day.down
                            selected: day.dateKey === root.selectedDate
                        }
                        contentItem: Item {
                            SharedText {
                                x: Theme.calendarCellPadding
                                y: Theme.calendarCellPadding
                                width: Math.max(implicitWidth, Theme.calendarDayNumberHeight)
                                height: Theme.calendarDayNumberHeight
                                text: Number(day.dateKey.slice(-2))
                                color: day.dateKey.slice(0, 7) === root.monthDate.slice(0, 7)
                                       ? Theme.calendarText : Theme.calendarMutedText
                                font.pixelSize: Theme.calendarDayNumberFontSize
                            }
                            SharedText {
                                anchors.right: parent.right
                                anchors.rightMargin: Theme.calendarCellPadding
                                height: Theme.calendarDayHeaderHeight
                                visible: day.hiddenGoals > 0
                                text: "+" + day.hiddenGoals
                                color: Theme.accentForeground
                                font.pixelSize: Theme.timelineFontSize
                            }
                        }
                    }
                }
                // One segment per goal/week, spanning cells without daily gaps.
                Repeater {
                    model: Dates.weekBands(week.assignedGoals, week.startDate, root.visibleLanes)
                    Rectangle {
                        id: band
                        required property var modelData
                        x: modelData.column * root.dayWidth + Theme.calendarTileGap / 2
                           + Theme.calendarBandInset

                        y: Theme.calendarTileGap / 2 + Theme.calendarDayHeaderHeight
                           + modelData.lane * (Theme.calendarBandHeight + Theme.calendarBandGap)
                        width: modelData.span * root.dayWidth - Theme.calendarTileGap
                               - Theme.calendarBandInset * 2
                        height: Theme.calendarBandHeight
                        radius: Theme.calendarBandRadius
                        topLeftRadius: modelData.continuesBefore ? 0 : radius
                        bottomLeftRadius: topLeftRadius
                        topRightRadius: modelData.continuesAfter ? 0 : radius
                        bottomRightRadius: topRightRadius
                        color: Qt.alpha(modelData.color, Theme.calendarBandOpacity)
                        SharedText {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.calendarBandGap
                            anchors.rightMargin: Theme.calendarCellPadding
                            text: band.modelData.name
                            color: Theme.calendarText
                            font.pixelSize: Theme.calendarBandFontSize
                            elide: Text.ElideRight
                        }
                    }
                }
                // Today has a quiet edge/wash; selection has the stronger edge.
                Repeater {
                    model: 7
                    Rectangle {
                        required property int index
                        x: index * root.dayWidth + Theme.calendarTileGap / 2
                           + Theme.calendarDateOutlineWidth / 2
                        y: Theme.calendarTileGap / 2 + Theme.calendarDateOutlineWidth / 2
                        width: root.dayWidth - Theme.calendarTileGap
                               - Theme.calendarDateOutlineWidth
                        height: week.height - Theme.calendarTileGap - Theme.surfaceDepth
                                - Theme.calendarDateOutlineWidth
                        radius: Theme.calendarTileRadius
                        color: "transparent"
                        border.width: Dates.addDays(week.startDate, index) === root.selectedDate
                                      ? Theme.calendarDateOutlineWidth :
                                        Theme.calendarTodayOutlineWidth
                        border.color: Dates.addDays(week.startDate, index) === root.selectedDate
                                      ? Theme.accentForeground : Dates.addDays(week.startDate,
                                                                               index)
                                        === root.todayDate ? Theme.calendarTodayBorder :
                                                             "transparent"
                        Behavior on border.color {
                            ColorAnimation {
                                duration: Theme.hoverFeedbackDuration
                            }
                        }
                    }
                }
            }
        }
    }
}
