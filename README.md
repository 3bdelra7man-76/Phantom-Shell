# QP

A personal Quickshell date/time notch and compact Spotify widget. Music and the
calendar planner expand the same centered, frame-attached island. Open calendar
through IPC or **Mod + Alt + C** after adding the compositor binding below.
There is no calendar button in the widgets pill. Moving away leaves a panel open;
clicking outside closes it, consuming that first click.

**Violet Haze** gives the shell smoked ink-purple glass, diffuse static violet,
lavender and orchid lighting, pale edges and shallow raised calendar tiles.
The main accent is **#9665E8**; typography, geometry and the 240 ms transition
retain the existing tuning. Album artwork keeps its original colors.

## Run

Supported reference environment: **Quickshell 0.3.2 / Qt 6.12.0**, Arch Linux,
Niri on Wayland. The compositor needs the Wayland layer-shell protocol. Runtime
imports use Qt Quick (Shapes, Templates, Controls/Basic and Effects), Quickshell Widgets,
and native MPRIS/PipeWire services plus Quickshell.Io. Install matching distribution packages
yourself; this project does not install packages or change compositor/autostart
settings. A session D-Bus and the desktop Spotify client enable music features.

From this directory:

```sh
quickshell --path .
```

From anywhere, for this checkout:

```sh
quickshell --path /home/phantom/QP
```

`qs` is also the installed Quickshell command. Add `--no-duplicate` to avoid a
second instance of this configuration. QML changes reload automatically. Ctrl+C
stops a foreground instance; from another terminal use
`quickshell kill --path /home/phantom/QP` to stop only QP.

To register this checkout as a named configuration, run the following from its
root after ensuring the destination does not already exist:

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell"
ln -s "$PWD" "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/qp"
quickshell --config qp
```

Copying the complete project into that `qp` directory also works. A top-level
`quickshell/shell.qml` makes Quickshell ignore named subdirectories; use `--path`
in that case. Runtime operation needs no `playerctl`, web credentials, Python,
Node, or command polling.

## Typography

The preferred family is **Sharphy**, centralized in `Theme.fontFamily`.
Installed font metadata was checked: Sharphy is **not installed in the tested
environment**, and no font file was supplied in the project. QP uses the installed
`Noto Sans` fallback until Sharphy is available; no replacement was downloaded.
Actual Sharphy metrics and clipping therefore still need checking after install.

Install a licensed copy yourself and check its family metadata, for example:

```sh
fc-scan --format '%{family}\n' /path/to/your/font.otf
fc-list : family | sort -u
```

Set `Theme.fontFamily` to the reported family if it differs from `Sharphy`, then
restart QP. For a font kept inside the project, set `Theme.fontSource` in
`core/Theme.qml`, for example `Qt.resolvedUrl("../assets/fonts/Sharphy.otf")`.
The existing `FontLoader` loads that portable URL and uses its actual family
name. Keep any font's license with the file. An empty URL uses installed fonts.

All text goes through `components/SharedText.qml`, including artwork fallback,
clock, metadata, timeline labels, calendar entries and text button labels. Editable text uses
`SharedTextField.qml` with the same shared font preference. It uses
`Theme.effectiveFontFamily`, plain text, and tabular numerals where supported.
Icon controls use local vector paths and accessible action names; text buttons
also inherit this typography. Add future text through `SharedText`.
The compact/music header keeps the 12-pixel date and 14-pixel time. Calendar
expansion increases both by 18% with a wider gap, using actual fractional font
sizes and a fixed center. Compact measurements stay independent of the animation.
Metadata uses
16/12 pixels and timeline labels 11 pixels. Long metadata is elided on one line.

## Architecture

`shell.qml` creates `IslandWindow`; start reading there, `Island.qml`, and `Theme.qml`.

| File | Responsibility |
| --- | --- |
| `core/Config.qml` | Date/time formats, output preference, widget inset and progress refresh interval |
| `core/Theme.qml` | Shared Sharphy/fallback typography, palette, geometry and animation settings |
| `core/CalendarDates.js` | Strict local date keys, inclusive ranges, Monday grids and deterministic band packing |
| `services/CalendarStore.qml` | Goal/task validation, stable IDs, range-change guards and atomic JSON persistence |
| `services/SpotifyService.qml` | Sticky native Spotify selection, metadata, playback state and guarded commands |
| `services/SpotifyAudioMonitor.qml` | Scoped native capture of an identified Spotify playback stream |
| `services/VolumeService.qml`, `BrightnessMonitor.qml` | Native output level/mute, microphone mute and Linux backlight change events |
| `components/LevelOsd.qml`, `MicrophoneOsd.qml` | Shared volume/brightness bar and compact microphone status |
| `components/SharedText.qml`, `SharedTextField.qml` | Consistent text and editable inputs |
| `components/TextButton.qml`, `IconButton.qml`, `PlaybackIcon.qml` | Shared hand cursor, hover feedback, accessible actions and local vectors |
| `components/TaskCheckbox.qml` | Model-bound circular checkbox with a reversible fill/checkmark animation |
| `components/GlassSurface.qml`, `HazeBackdrop.qml`, `HazeCloud.qml`, `HazeScrollBar.qml` | Shared shaded material, static atmospheric light and scroll styling |
| `components/Notch.qml`, `NotchContour.qml` | One contour for the notch fill, media clipping and open outline |
| `components/ScreenFrameContour.qml` | Rounded inner desktop opening shared by black fill and frame outline |
| `components/CircularArtwork.qml`, `CircularProgress.qml`, `PlaybackTimeline.qml` | Reusable music visuals independent of Spotify |
| `modules/island/IslandWindow.qml` | Screen choice, fixed maximum canvas, animated native input mask and calendar keyboard policy |
| `modules/island/Island.qml` | Shared music/calendar geometry and active state, calendar IPC/loader, widget layout and one progress timer |
| `modules/island/OutsideClickCatcher.qml` | Temporary screen-local dismissal surface below interactive windows |
| `modules/island/ScreenFrameWindow.qml` | Passive opaque frame with rounded inner corners and an empty input mask |
| `modules/island/DateTimeHeader.qml`, `WidgetsPill.qml` | Local minute clock and ordinary extensible widget composition |
| `modules/island/ExpandedMusicPanel.qml`, `SpotifyWidget.qml`, `MusicBackdrop.qml` | Music controls, single migrating artwork and backdrop/graph |
| `modules/calendar/CalendarPanel.qml` | Month/date selection, responsive workspace and editor coordination |
| `modules/calendar/MonthGrid.qml` | Fixed 42-day grid, weekly range bands, today/selection and overflow |
| `modules/calendar/DayAgenda.qml` | Virtualized goal headers and day-task rows, ID-scoped edit drafts |
| `modules/calendar/GoalEditor.qml` | Goal draft, inclusive end preview and task-removal confirmation |
| `modules/calendar/CalendarTaskRow.qml` | Checkbox, elided title, lazy inline editor, full-title tooltip and actions |

Shared visuals do not import Spotify/MPRIS. Feature components receive explicit
state/store inputs. Quickshell generates the `qs.*` imports and singleton metadata;
there are no source `qmldir` files. The standalone checklist, its panel and task
store have been removed. Existing `tasks.json` data is left untouched and is not
read, migrated or overwritten by the calendar.

## System indicators

Changing volume, mute, or brightness brings up the matching bar in the notch.
The last change starts a fresh two-second timeout. The same bar handles both
controls and shows the measured percentage immediately as the gradient catches
up. Muting keeps the stored level and dims the fill. The fill stops at 100% even
when the output reports a higher volume.
The icon and percentage sit directly on the bar in white. Bold digits and a
smaller regular-weight percent sign share a baseline, with space reserved for
three digits. A subdued violet gradient maintains contrast as the fill passes
under either end. The OSD scales the compact shoulder contour to its own height
while preserving the track and notch widths.

Muting or unmuting the **PipeWire default input** shows a white microphone
with an animated slash and a brief lavender pulse. The microphone key and other
controls that change the default source mute use the same indication. Startup
and device selection seed the state silently.

QP observes the **PipeWire default output and input** and uses `udevadm monitor`
(udev, with coreutils `stdbuf`) for **Linux backlight device** notifications.
The shell only reads these system values. The backlight reader prefers the selected output's directly
associated DRM backlight. For an internal connector without that association,
it uses a single sysfs backlight if present. Set `Config.backlightDevice` to an
explicit device basename from `/sys/class/backlight` if needed. DDC/CI-only
displays and software dimming are outside this backlight integration.

For discrete brightness keys, replace the existing Niri brightness bindings
with the two lines below. The helper requires `brightnessctl` and `flock`
(util-linux). Use your connector name from `niri msg outputs`; if you set
`Config.backlightDevice`, pass the same basename after `up` or `down`.

```kdl
XF86MonBrightnessUp allow-when-locked=true { spawn "sh" "/home/phantom/QP/scripts/step-backlight.sh" "eDP-1" "up"; }
XF86MonBrightnessDown allow-when-locked=true { spawn "sh" "/home/phantom/QP/scripts/step-backlight.sh" "eDP-1" "down"; }
```

Each key press writes the next five-point target once. QP displays the
confirmed reading immediately and animates the fill independently. Other
brightness controls still show the measured percentage, including off-grid
values. A binding that fades the hardware level, such as iNiR's default,
continues to produce intermediate readings.

When a panel is interrupted, it keeps its state. Calendar keyboard input is
suspended, then QP restores native and editor focus on return. Opening,
closing, or switching panels explicitly takes precedence over the OSD timeout.
Use `Config.osdTimeout` for the hold time and the `osd*` tokens in `Theme.qml`
for bar geometry, colors, level thresholds, and microphone pulse timing.

## Calendar

The planner grows from the clock notch and returns to it on close. Each opening
selects today. Navigate with the arrows, choose **Today**, or click any visible
date, including an adjacent month's dates. Weeks begin Monday; six fixed rows
keep the grid steady when goals and tasks change.

The preferred calendar **body** is 75% of screen width. The complete silhouette
adds the existing expanded shoulders, then clamps to 24-pixel screen margins.
Expanded height is 50% of screen height, including the clock, bounded by the
available display. Minimum preferences remain 860 pixels for the body and 420
for overall height. At 1920×1080 the complete notch is 1592×540 with a 1440-pixel
body. Most content width belongs to the grid, with the selected-day agenda on the
right. Below the stacking breakpoint, grid and agenda stack in a scrolling
workspace. Header/navigation remain fixed. The permanent explanatory footer is
removed; saving/loading feedback is in the header and an error footer appears
only when needed. Fields and the agenda scroll; Save stays visible.

The native canvas/frame opening remain at the maximum panel extent even while
compact. Only local notch geometry and input regions animate. One interruptible
240 ms transition drives the top-attached surface, keeping its center fixed.
Calendar content uses a real rounded clip and fades during the last part of
geometry readiness. Its grid/agenda stay at final dimensions throughout expansion;
the navigation header follows the visible width to keep its full labels inside.
Controls accept input only when fully open. First creation is asynchronous and
retained for subsequent opens. Switching from music reuses the same surface and
returns the single Spotify artwork item to its compact pill.

### Calendar shortcut

QP exposes a typed `calendar.toggle` IPC command. While QP is running:

```sh
quickshell ipc --path /home/phantom/QP call calendar toggle
```

From this folder, `quickshell ipc --path . call calendar toggle` also works. The
same command closes an open calendar, including while a text field has focus;
from music it switches to calendar through `Island.activePanel`.

The active Niri configuration lives outside this project and was left unchanged.
Its `Mod` convention is Super on the desktop (Alt when nested). Paste this line
inside a `binds` block, for example in your included
`~/.config/niri/config.d/90-user-extra.kdl`:

```kdl
Mod+Alt+C repeat=false allow-inhibiting=false { spawn "quickshell" "ipc" "--path" "/home/phantom/QP" "call" "calendar" "toggle"; }
```

[docs/niri-calendar.kdl](docs/niri-calendar.kdl) is a complete example block, not
an installed configuration. Its syntax can be checked without changing Niri:

```sh
niri validate --config docs/niri-calendar.kdl
```

Adjust the checkout path if relocated, or use `--config qp` instead of `--path`
when launched as that named configuration. `repeat=false` avoids repeated flips
while holding the chord; `allow-inhibiting=false` keeps the compositor binding
available with focused clients. Do not add a second QML shortcut for the same
chord. The key binding must be installed before the physical chord can work.

**Add goal** starts with the selected date and one day. Enter a name, a valid
`YYYY-MM-DD` local date, an integer duration from 1 to 30, and a preset or `#RRGGBB`
color. The start is day one; the form previews the inclusive end date. A one-day
goal occupies only its start date. Colored, named bands span cells and continue
in subsequent week rows/months. Stable start-date/ID ordering packs lanes; each
week compacts goals that still intersect it. `+N` identifies goals beyond the
available lanes. The selected-day agenda always includes **all** active goals,
even those behind overflow. Today uses a restrained tile wash and fine lavender
edge; selection uses a stronger violet wash/edge. All numerals share the same
compact size, without a circular badge. Both states remain visible above bands.

Date tiles have stable gaps and a shallow shaded face with a fine upper rim,
darker lower edge and inexpensive contact shadow. Hover brightens, press reduces
face depth, and selection adds a violet wash with a lavender outline above goal
bands. Weekly bands remain aligned across the tiles; continuations have square
ends and true range endpoints are rounded. Theme color presets apply only to
new goals: saved colors and completion states are unchanged. The selected-day
container aligns with the first and last tile rows, excluding weekday labels;
its task list scrolls inside those bounds with bottom padding. On smaller stacked
layouts it stays a separate bounded section below the grid. Goal names can wrap
to two lines, and add-task fields have an eight-pixel gap above them.

Each active goal shows its name/color, day number and completed-task count.
Add a task beneath that goal with Enter or the plus icon. Text is trimmed and
empty tasks are rejected; new tasks are unchecked. Check/uncheck to complete or
reopen. Completed tasks have both a checkmark and muted strikethrough. Edit inline
with Enter/confirm to save; delete with the row's trash icon. Circular task
checkboxes animate their accent fill and centered checkmark over 150 ms, including
rapid reversals. A stable presentation model updates affected delegates in place.
Drafts use task IDs, including when rows are recycled. Long text elides with its
full title available on hover and in the editor.

Editing a range that excludes dates with tasks first lists **every affected task
and its date**. Confirm **Remove N tasks and save** to apply that change, or return
to editing/cancel. The store rechecks the exact reviewed tasks before deleting;
a stale confirmation cannot remove a newly added or changed task. Remaining dates
keep their tasks and IDs. Goal deletion explicitly confirms removal of that goal
and all its tasks; unrelated goals remain intact.

One Escape closes the calendar from the grid, task input/editor, goal form,
checkbox or action button. It follows the same closing action as outside dismissal.
Uncommitted drafts are discarded; committed changes keep saving in the store.
The island window requests `WlrKeyboardFocus.Exclusive` while the open calendar
is visible, so Niri sends Escape and typing to it immediately after the chord.
Dismissal releases native focus as the closing animation starts. Switching
panels or showing an OSD releases focus too. Calendar and task drafts are
committed through their save/add actions.

## Calendar storage

The dedicated file is **`Quickshell.dataDir/calendar.json`**. For this checkout
with the default XDG directory:

```text
/home/phantom/.local/share/quickshell/by-shell/a6a53cc7ffd425e04ed994998a2ce5ec/calendar.json
```

Back it up for reinstallations. The shell ID can change if the checkout is moved
or renamed; `XDG_DATA_HOME` changes the base directory. Run one QP instance for
this file. Tasks use stable IDs, a stable goal ID and a local civil date, so two
active goals or two dates never share a completion state.

```json
{
  "version": 1,
  "goals": [
    { "id": "goal-id", "name": "Practice", "startDate": "2026-11-17", "duration": 30, "color": "#9665E8" }
  ],
  "tasks": [
    { "id": "task-id", "goalId": "goal-id", "date": "2026-11-17", "text": "First session", "completed": false }
  ]
}
```

The store validates the entire file, including duplicate IDs, ranges, colors,
completion types and task/goal/date references, before publishing data. Loading
is asynchronous; edits wait for readiness. A missing file starts empty. Invalid
or unsupported data is preserved, edits are blocked and **Retry** is offered.
Back up/repair the file or move it aside before retrying; it is never silently
replaced. Dates are parsed as local civil dates, with noon-based arithmetic and
UTC day ordinals for counting across daylight-saving boundaries.

Native models are canonical; plain JavaScript snapshots feed views and JSON.
Committed changes coalesce with `Qt.callLater` and use asynchronous, atomic
`FileView` writes with at most one write in flight. Rapid changes save the latest
state in order. Identical text is handled because FileView skips its saved signal.
Save failures preserve pending data in memory and the previous file; resolve the
filesystem problem and Retry before restarting. Retry rereads the disk cache
without replacing pending data. Closing the window leaves the store/save alive.

## Appearance and input

Existing music/notch/calendar dimensions and animation settings were kept.
Violet Haze adds material, lighting, tile and shadow settings; it replaces the
old saturated purple palette. Change `core/Theme.qml`:

| Tokens | Purpose |
| --- | --- |
| `fontFamily`, `fallbackFontFamily`, `fontSource` | Sharphy preference, fallback and optional portable licensed font |
| `accentPrimary`, `accentForeground`, `accentMuted`, `orchidGlow` | Exact `#9665E8`, soft lavender, deep violet and restrained orchid |
| `deepBackground`, `inkSurface`, `textPrimary`, `textSecondary` | Dark foundation and readable foreground hierarchy |
| `panelOpacity`, `panelLowerOpacity`, `raisedSurface`, `denseSurface`, `paneSurface` | Readable translucent major surfaces and denser controls/details |
| `surfaceEdge`, `surfaceHighlight`, `surfaceTopTint`, `surfaceBottomTint`, `surfaceDepth` | Shared rim, upper lighting, lower shading and shallow relief |
| `surfaceRimLighting`, `surfaceFaceLighting`, `surfaceFaceMidpoint` | Shared gradient brushes; avoid per-tile gradient allocation |
| `surfaceShadowBlur`, `surfaceShadowExtent`, `panelShadow` | One bounded panel shadow and canvas allowance |
| `calendarVioletLight`, `calendarLavenderLight`, `calendarOrchidLight`, `calendarBlueLight` | Static calendar light intensity |
| `notch*`, `musicShoulder*`, `widgets*`, `artwork*` | Existing tuned notch, shoulders, compact pill and artwork |
| `screenFrameWidth`, `screenFrameInnerRadius`, `screenFrameFill`, `screenFrameOpacity` | Opaque deep-background frame, rounded desktop opening and lavender outline |
| `transitionDuration`, `contentRevealStart` | Unchanged 240 ms music reveal and content fade |
| `calendarWidthRatio`, `calendarHeightRatio`, `calendarMinimum*`, `calendarScreenMargin` | 0.75 body width / 0.50 overall height, minimums and bounds including shoulders |
| `notchBottomRadius`, `calendarPadding`, `calendarGap` | Shared lower contour and planner spacing |
| `calendarStackBreakpoint`, `calendarGridFraction`, `calendarGridMinimumHeight`, `calendarAgendaMinimumHeight` | Two-column/stacked layout |
| `calendarSurface`, `calendarText`, `calendarMutedText` | Dense ink controls, off-white text and muted lavender-gray |
| `calendarTileGap`, `calendarTileRadius`, `calendarTileSurface`, `calendarBandInset` | Stable raised tiles and band clearance without changing grid dimensions |
| `calendarMinimumTileHeight` | Minimum readable date/range space; smaller viewports scroll instead of hiding every range lane |
| `calendarSelectedTint`, `calendarHoverTint`, `calendarSeparator` | Selected date, hover fills and dividers |
| `calendarGoalColors`, `calendarBand*`, `calendarMaxBands` | Preset colors, range geometry/opacity and overlap capacity |
| `calendarTask*`, `calendarGoalHeaderHeight`, `calendarActionSize` | Day-agenda rows and action sizes |
| `calendarAgendaHeaderHeight`, `calendarWeekdayHeight` | Agenda date heading and weekday row heights |
| `calendarAgendaBottomPadding`, `calendarGoalInputGap` | Scroll-list clearance and the gap before add-task fields |
| `calendarHeaderFontIncrease`, `calendarDateTimeGap` | Calendar-only 18% typography growth and wider clock/date group |
| `calendarDayNumber*`, `calendarTodayTint`, `calendarTodayBorder`, `calendarTodayOutlineWidth` | Compact numerals and today's restrained tile treatment |
| `taskCheckbox*`, `taskCheckmark*` | Circular indicator, 150 ms transition and centered checkmark spacing |
| `calendarTransitionDuration` | Preserved 160 ms month change fade; island geometry uses `transitionDuration` |
| `calendarCellPadding`, `calendarDayHeaderHeight`, `calendarDateOutlineWidth` | Padded date markers, band separation and selected-cell outline |
| `calendarHeaderActionPadding`, `calendarNavigationGap` | Add goal inner padding and aligned month controls |
| `focusOutline`, `focusSurface`, `selectionSurface`, `focusOutlineWidth` | Soft lavender outline, restrained input tint, readable text selection and 1-pixel focus stroke |
| `input*` | Shared field dimensions and typography |

`Config.timeFormat` is `HH:mm`, `dateFormat` is `ddd, d MMM`; the local clock uses
minute precision. `Config.screenName` chooses an output (empty/unmatched means
the platform default). `Config.widgetsTopInset` retains its tuned value.
Only the notch is horizontally centered; widget widths never affect it. The
frame has square outer corners flush to physical edges and four rounded inner
corners in its **opaque deep-background fill**, even with the outline hidden.

`Island.activePanel` is empty, `music`, or `calendar`. Both panels share one
notch; `_lastPanel` retains closing content. Retargeted width/height/reveal
Behaviors reverse from the current geometry. Calendar readiness follows actual
surface dimensions rather than row measurements. One Spotify item migrates
between compact and music states; one 1 Hz timer refreshes both presentations.
The fixed canvas covers the larger panel. Per-frame native window resizing
previously caused 0.9–1.1 second opens on Niri and must not be reintroduced.

The interactive island uses the Overlay layer. A temporary full-screen Top-layer
catcher is below it on the same output. Its passive TapHandler waits for release:
**the first outside click is consumed**, then it unmaps as closing starts. The
next click reaches the desktop. Inside clicks and a seek drag released outside
do not dismiss. The native mask follows the animated solid body and compact
artwork, with transparent shoulder cutouts/gaps passing through. Only the catcher
intentionally covers the screen while open. Closing the calendar releases keyboard
focus immediately. The frame and unused canvas remain click-through and reserve
no desktop work area. Enabled buttons use a hand, fields an I-beam, and seeking
a horizontal drag cursor. Floating music icon backgrounds remain transparent.

Focus/selection surfaces use restrained shared purple roles and a thin lavender
focus outline. Checkbox fills and the Spotify ring use exact `#9665E8`; today's
quiet tile edge/wash leaves the numeral consistent with other dates. Hover/focus states never
change the controls' measured dimensions.

### Native blur and fallback

`Config.backgroundBlurEnabled` requests native blur through Quickshell 0.3.2's
[BackgroundEffect](https://quickshell.org/docs/v0.3.2/types/Quickshell.Wayland/BackgroundEffect/)
and `ext-background-effect-v1`. Niri 26.04 supports client-provided blur regions
without a forced layer rule; see [Niri window effects](https://niri-wm.github.io/niri/Window-Effects.html).
Only rounded regions wholly inside the live notch body and compact pill request
blur. Concave shoulders are deliberately excluded. The passive full-screen frame
and outside-click catcher request **no blur**, so their large bounds cannot blur
the desktop. No external compositor configuration was changed.

Native blur is suspended while the surface changes size, then restored at the
settled contour. The same tinted material stays visible throughout; the
compositor does not need to refilter a changing blur region on every frame.

The panel has a 94–97% dark tint, dense inputs, static vector light and sharp
foregrounds, making the same material readable if the compositor lacks the
protocol or blur is disabled. Set `backgroundBlurEnabled: false` to use this
fallback explicitly. Native blur and this disabled-blur path are checked in
isolated fixtures; screen captures alone cannot prove the compositor's blur.
The Wayland protocol trace is used to verify region bounds and requests.

## Background, graph and glow

The existing MPRIS integration exposes cover artwork but **no supported playable
Spotify video/Canvas URL**. QP uses current-track artwork; it does not interpret
Spotify track/web URIs as video, scrape media, or add a login. There is no video
player/resource to leave running after close.

An asynchronous, proportionally cropped image fills the expanded notch at
**0.40 opacity** above the ink-glass base. A dark scrim (0.12) keeps text
readable. Missing/loading/failed artwork leaves the tinted base. Track URL changes
update the background. `Notch` uses Qt 6.12 `ShapePath.fillItem` with a hidden
`ShaderEffectSource`: the fill is clipped to the exact shoulder and lower-corner
path during both transitions. The shared contour also draws the frame's local
outline. A bounded dark gradient shades the top edge and fades to transparent
just below the clock/header; the rest keeps the existing artwork opacity.
A loader unloads the backdrop and its audio monitor after collapse; capture and
graph updates stop immediately when closing begins.

The graph is **0.20 opacity**, anchored against the very bottom of the panel and
clipped by its rounded lower contour, behind the timeline and icons. When available,
`PwNodePeakMonitor` captures a native Spotify playback stream (identified by its
bound application/binary properties, with a track-name preference). The display
is a rolling **amplitude peak history**, not a frequency spectrum. It never
monitors the desktop mix or microphone. With multiple matching streams it uses
the track match, then the lowest node ID. Tracker/monitor resources are scoped
to the open panel; paused playback disables capture and leaves the graph at rest.

If a matching stream, supported channel map, or peak samples are unavailable,
a lightweight **decorative equalizer** animates while playing. Streams reporting
unknown channel positions are rejected before capture to avoid repeated native
monitor errors. Its sine-based movement is not measured
beats or frequencies. There is one modest 80 ms graph timer, distinct from the
1 Hz position timer, and neither runs continuously while closed. No Cava process
or audio-command polling is required.

A local `RectangularShadow` with circular radius makes the faint purple halo
behind the expanded artwork. It fades with the existing expansion coordinate;
padding leaves room for its blur. The crisp `#9665E8` ring, white pause glyph and
30% artwork shade remain separate from the halo.

## Spotify, timeline and commands

Discovery requires a native `org.mpris.MediaPlayer2.spotify` service name
(including instance suffixes) plus Spotify identity/desktop information. Browser
metadata cannot qualify. Selection prefers playing instances and retains the
current instance within that tier; new ties are ordered by bus name.

The service exposes title, artist, artwork, playback state, track key and
capabilities. `paused` means exactly `MprisPlaybackState.Paused`; stopped is a
different state. Paused artwork retains its image at opacity 1. A clipped black
rectangle at 0.30 opacity dims only the image/fallback, with white geometry bars
above it. The purple ring is a sibling outside the dimmed area.

Quickshell position and length are both **seconds**. Invalid or unsupported
lengths yield safe zero progress and disable seeking. One 1 Hz timer in `Island`
emits the documented `player.positionChanged()` notification only while visible,
playing and supported. It updates local extrapolation without polling D-Bus or
commands. Playback changes also refresh the final frozen position. The graph
uses its own open-panel update cadence; there are no hover dismissal timers.

The timeline freezes its local preview while dragging, then sends one seek on
release and resumes following playback. A track/player key prevents an old drag
from seeking a replacement track. Releasing outside completes the seek without dismissing the panel. Missing duration shows `--:--`; unavailable seeking dims the thumb.

The Previous, Play/Pause and Next icons call guarded service methods. Previous/next,
toggle and seeking check the player's advertised capabilities and `CanControl`.
There is no visible Stop control; the service retains its native `stop()` command
for future use. Disabled actions are guarded in the service too.

## Extending and checking

Add ordinary QML children after `spotifySlot` inside `WidgetsPill` in `Island.qml`.
Give each a sensible implicit size and availability binding. The Row owns placement;
empty content collapses without a visibility/measurement loop. Interactive additions
also need explicit hit regions in `IslandWindow`. Keep window configuration separate
from feature state, service commands separate from reusable visuals, and use shared
text/button components. New modules can import `qs.modules.calendar`.

Bootstrap the generated imports/language-server paths:

```sh
touch .qmlls.ini
quickshell --path .
```

Use matching Qt `qmlls`, `qmllint`, and `qmlformat`. Quickshell regenerates the
machine-specific, ignored `.qmlls.ini`; do not add source `qmldir` files. Checks:

```sh
scripts/check-qml.sh --format
scripts/check-qml.sh
bash -n scripts/check-qml.sh
QT_QPA_PLATFORM=offscreen QT_QPA_PLATFORMTHEME= /usr/lib/qt6/bin/qmltestrunner -input tests
```

The QML script covers `modules/*/*.qml`, including calendar. Set `QT_BIN_DIR` if Qt
utilities are elsewhere. Known installed-metadata warnings are the three
`PanelWindow` types marked uncreatable and the native MPRIS/PipeWire `values`
members; investigate any new category. `tests/tst_CalendarDates.qml` checks strict
local dates, inclusive 1/30-day ranges, leap days, DST counting, navigation, weekly
packing and overflow segments. For frame diagnosis, use temporary instrumentation
and `--log-rules 'qt.scenegraph.time.renderloop=true'`; keep frame loops out of QP.

The integration audit uses isolated calendar data and a private MPRIS player.
Normal and 125% layouts include a 31-day month, overlapping goals, long names,
empty states, scrolling/recycled edits and forms. Marker/numeral bounds, Add goal
padding/centers, shared action columns and soft input states are checked along
with screenshots of the full surface. The calendar button and its native hit
region are gone; an empty widgets pill has zero width.

The calendar refinement audit uses isolated data at normal/125% scale, including
months needing four, five and six weeks (the established grid still displays six),
overlaps, long/wrapped goals and 45 scrolling tasks. It measures today's/selected
tiles, visible grid/agenda bounds, actual 18% font growth and stable checkbox
delegate identity at intermediate/reversed animation values. Native Niri pointer
and keyboard events verify typing and one Escape from grid, add input, goal field,
inline editor, checkbox and action button, followed by keyboard-focus release.
Restart checks preserve task IDs, completion and existing custom goal colors.
Qt 6.12's Wayland text-input backend can emit enableSurface/disableSurface focus
diagnostics during this scripted cycling; entry/dismissal/focus states pass despite
those messages. No QML errors or binding loops remain in the final fixtures.

The Violet Haze audit covers blur-on/off compositor captures over a high-contrast
checkerboard, a six-row March, overlap/long-title fixtures, text entry and Escape,
outside-click dismissal, native MPRIS fixture Play/Pause/Previous/Next/seek, and
completion states read after restarting. Desktop pixels outside the material
stay sharp. The frame's opaque corner silhouettes are checked without its outline.
Existing numeric theme settings, contour geometry and service/store logic are
compared against the starting tree, rather than resetting the user's tuning.

Temporary Qt frame instrumentation measured first/warm controls becoming usable
in roughly 285–325 ms including IPC/test overhead, with the unchanged 240 ms
geometry setting. Shared gradient brushes reduce delegate creation work; warm
frame gaps in the final normal-scale run were at most 19 ms. First-use creation
can still include a roughly 50–65 ms frame on this machine. The native canvas
and horizontal center stay fixed through opening/closing and rapid reversals.
These are local fixture measurements, not a frame-rate guarantee. Keep frame
loops out of runtime code. The user confirmed the installed physical shortcut
works; automated regressions exercise IPC and Qt events, not physical key presses.
External bindings remain unchanged. Real Spotify commands and Sharphy metrics
remain separate checks; the font is unavailable.

Manual/runtime checklist:

1. Toggle calendar via IPC/Mod+Alt+C with Spotify absent/present; inspect the
   entire growing notch, frame joins, top clock, today/selection and input region.
2. Create one- and 30-day goals across weeks/months, overlap enough for `+N`, and
   click every relevant day. Compare names, day numbers, colors and task counts.
3. Add/edit/complete/reopen/delete tasks under overlapping goals and on different
   dates. Scroll a long agenda while editing; drafts must remain tied to IDs.
4. Shrink/move a goal over task-bearing days; inspect the affected-task list and
   cancel/confirm. Verify a stale confirmation cannot discard a later edit.
5. Restart after Saving clears and verify goals, dates, IDs and completion states.
   Back up data before testing invalid-file or failed-save recovery.
6. Test the installed chord from desktop/music and a focused input, Escape,
   outside clicks during opening/after editing, music switching and Spotify closing.
7. Audit all icons, labels, indicators, borders, padding and interactive states
   at normal/smaller size or another scale; fix neighboring overflow too. Inspect
   the black frame corners with the colored outline hidden.
8. Check music controls, seeking across the panel boundary, pause dim/icon, graph,
   rapid reversals and reloads. No duplicate media/progress timers should appear.

Sharphy metrics still require the actual font. Native Spotify commands, a full
reboot, output hotplug and X11 are separate session checks; isolated fixture tests
must not disturb personal playback or write real calendar data.

## Troubleshooting

- **No music widget:** desktop Spotify must expose native MPRIS on the session bus;
  browser metadata is intentionally ignored. Inspect `busctl --user list`.
- **Missing artwork:** loading/failure uses the local fallback; no API key is needed.
  This MPRIS integration has no playable Spotify video URL.
- **Disabled music action:** check native player capabilities and duration.
- **Calendar shortcut:** add the Niri binding above; QP does not modify external
  compositor configuration. Check `quickshell ipc --path /home/phantom/QP show`.
- **Calendar typing/Escape:** the shortcut gives the calendar keyboard focus.
  Save/add commits a draft. One Escape dismisses the whole calendar from any editor.
- **Calendar load/save error:** keep the data file, resolve the reported problem,
  and Retry. Pending unsaved changes remain in memory; avoid restarting first.
- **Unexpected font:** install Sharphy or configure its licensed URL/family above.
- **Unresolved `qs.*`:** bootstrap `.qmlls.ini`, launch once and restart matching `qmlls`.

Official API references: [Quickshell 0.3.2](https://quickshell.org/docs/v0.3.2/),
[PanelWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/),
[ShellScreen](https://quickshell.org/docs/v0.3.2/types/Quickshell/ShellScreen/),
[Region](https://quickshell.org/docs/v0.3.2/types/Quickshell/Region/),
[FileView](https://quickshell.org/docs/v0.3.2/types/Quickshell.Io/FileView/),
[IpcHandler](https://quickshell.org/docs/v0.3.2/types/Quickshell.Io/IpcHandler/),
[ClippingRectangle](https://quickshell.org/docs/v0.3.2/types/Quickshell.Widgets/ClippingRectangle/),
[WlrKeyboardFocus](https://quickshell.org/docs/v0.3.2/types/Quickshell.Wayland/WlrKeyboardFocus/),
[MPRIS](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Mpris/MprisPlayer/),
[Qt 6.12 ListView](https://doc.qt.io/qt-6.12/qml-qtquick-listview.html),
[HoverHandler](https://doc.qt.io/qt-6.12/qml-qtquick-hoverhandler.html),
[ShapePath](https://doc.qt.io/qt-6.12/qml-qtquick-shapes-shapepath.html).
