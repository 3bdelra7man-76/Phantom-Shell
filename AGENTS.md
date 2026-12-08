# QP conventions

- Violet Haze is the shared identity: deep background #080B12, ink surface
  #171127, deep violet #372064, accent #9665E8, lavender #C0A5EF, orchid
  #B65AA6, occasional icy #A9CCF5/warm #E9D7AE, text #F2EDF9/#B8AFC9.
  Use semantic Theme roles rather than literal colors in feature components.
  HazeBackdrop/HazeCloud provide static vector lighting, GlassSurface provides
  shallow shaded faces/rims/contact shadows, and HazeScrollBar styles scrolling.
  Share Theme.surfaceRimLighting/surfaceFaceLighting brushes across tile faces;
  avoid rebuilding per-delegate gradients or adding shader layers to delegates.
  Keep dense surfaces readable without native blur. No per-row/tile blur or
  animated ambient lighting. Text/icons stay sharp and album colors stay intact.
- Target Quickshell 0.3.2 / Qt 6.12. Consult matching official docs and installed
  `.qmltypes` before adding unfamiliar APIs. Read README for setup and behavior.
- Keep `shell.qml` minimal. Screen/window/input regions belong in `IslandWindow`;
  interaction state, geometry and service wiring belong in `Island`.
- Shared preferences and appearance live in Config/Theme. Use `pragma Singleton`
  plus Quickshell `Singleton`. Use `qs.core`, `qs.components`, `qs.services`, and
  `qs.modules.island`; Quickshell generates import/singleton metadata. Do not add
  source `qmldir` files or commit generated `.qmlls.ini` paths.
- Use PascalCase filenames, descriptive camelCase properties and `id: root` where
  useful. Prefer explicit types, required inputs, readonly derived state, bindings,
  and intentional aliases. Do not overwrite derived bindings imperatively.
- SpotifyService owns selection, metadata, playback/capability state and guarded
  native commands. `_selectedPlayer` is deliberate mutable state for sticky
  selection. Never select the first arbitrary MPRIS player or use browser metadata.
- Keep the minute clock local to DateTimeHeader. This replaces DateTimeNotch so
  one independent Notch surface can grow around header and music. Shared visuals
  (artwork, ring, timeline, buttons/text) must not import Spotify or MPRIS.
- DateTimeHeader grows its real font metrics by calendarHeaderFontIncrease only
  for calendarReveal. Compact TextMetrics stay independent of that animation so
  the notch never chases a shrinking header width on close. Keep fractional
  centering and uniform font proportions; do not stretch the header with a transform.
- ExpandedMusicPanel receives explicit data/capabilities and emits action signals.
  Island routes commands to SpotifyService. The panel has exactly three controls:
  Previous, Play/Pause, Next. The service retains native stop() without a button.
  Recheck capabilities in service methods even when the button is disabled.
  Controls use IconButton/PlaybackIcon local vectors with accessible action names;
  glyphs represent the action, including white pause. IconButton overrides the
  TextButton surface with a transparent Item in every state; animate glyph opacity
  for feedback. Use a centered Row of three equally spaced buttons; no old Stop
  slot/spacer. Play/Pause stays on the panel centerline; preserve 38px hit areas.
- Use SharedText and Theme.effectiveFontFamily for all text. Sharphy is the
  configured preference, with Noto Sans fallback and optional Theme.fontSource
  loaded by FontLoader. Editable text uses SharedTextField with the same font.
  Do not download substitute fonts. Confirm font metadata
  and report when Sharphy is absent. TextButton also uses the shared typography.
- Notch owns vector geometry/content space. NotchContour is the single contour
  definition for fill/media clipping and the open outline. Include shoulders in
  bounds; separate spread/depth and interpolate compact/expanded geometry with
  reveal. Keep smooth cubic tangents and the curve renderer. The minimum is 42px:
  the old height was reduced once by 2px, without also subtracting from padding.
- Keep the window at y=0 and center ONLY the notch on the selected screen. Widget
  widths must never affect its center. Preserve independent notch/widgets sizing
  and Config.widgetsTopInset. Do not use a visual scale transform for sizing.
- Keep IslandWindow's transparent canvas at the FINAL expanded height. Per-frame
  Wayland surface resizing caused measured 0.9–1.1s opens on Niri. Animate only
  local visuals/input regions; unused canvas remains click-through. The passive
  ScreenFrameWindow is static, with an empty mask. Its outer path joins Notch's
  local open contour at fixed endpoints; no top line crosses the notch. Inset
  centerlines by half the stroke width to keep the full frame visible. Never bind
  the outer frame/opening span to reveal. Compact pill gap is measured from the
  body, excluding shoulder tips; check its rounded upper edge for overlap.
  ScreenFrameContour shares the rounded desktop opening between the opaque dark
  fill and colored outline. Outer corners stay square/flush; screenFrameInnerRadius
  rounds the inner opening. Offset the stroke into the black fill with matching
  corner centers/inner edges. Check all four opaque silhouettes with the outline
  hidden; tinted corner strokes alone do not round the opaque fill.
- Island.activePanel (empty/music/calendar) is the interaction source of truth.
  Both panels grow from ONE top-attached, independently centered Notch. Keep the
  shared clock visible. There is no separate CalendarWindow or calendar pill
  button. IpcHandler target calendar exposes toggle(); route every request through
  Island.toggleCalendar, including compositor shortcuts while an editor has focus.
  _lastPanel retains content only for closing. Behaviors retarget local width,
  height and reveal from their current values; do not add timer choreography.
  Keep geometry Behaviors enabled: a guard bound to expanded/reveal can update
  after the first target assignment and skip the opening size animation. Verify
  intermediate width/height samples as well as completion time.
  Preserve the single migrating SpotifyWidget and its single progress timer.
- Volume, brightness and microphone OSDs are temporary Island presentations over
  activePanel. Keep one restartable dismissal timer, a shared LevelOsd for bars
  and one MicrophoneOsd for mute status. Never toggle activePanel
  to suspend it. Keep the planner loaded with its date, scroll and draft intact.
  Suspend native keyboard focus while the bar is shown and restore the saved
  QML focus item when calendar controls are ready. Explicit panel actions stop
  the timer and discard pending restoration. No new native window for the OSD.
- VolumeService observes the PipeWire default output and input, seeds each
  device silently and keeps both mute states independent of output level.
  BrightnessMonitor listens for Linux backlight uevents
  and reads a snapshot of the selected device's sysfs range. Seed quietly on
  startup/device change. Emit only real value changes, with no command polling
  or brightness writes from the shell. The opt-in Niri key helper writes a
  single five-point target; display the confirmed sample immediately and
  animate only the fill. Keep percentages from external controls unquantized.
- Keep the native canvas and static frame opening at the maximum music/calendar
  extent, independent of activePanel. Calendar width is a preferred body width
  (75% of screen); clamp the complete silhouette including shoulders to margins.
  Height is 50% including the clock, clamped to the display. Keep music tuning.
  Incubate CalendarPanel asynchronously on first request and retain it for warm
  opens. Its layout uses final calendar dimensions, never animated row/grid sizes.
  Only the navigation header tracks the current viewport width, keeping its
  labels/actions inside the growing surface without relaying out the grid.
  ClippingRectangle matches the live solid body's lower corners; geometry readiness
  drives content opacity and hidden/transitioning controls stay disabled.
- CalendarPanel owns selected date/month navigation and editor coordination.
  At small sizes stack grid/details with scrolling; keep navigation fixed. Remove
  permanent explanatory footers; transient save status belongs in the header and
  errors can use a dedicated footer. Layout dimensions have one owner. Never
  measure parent height from children whose height refers back to that parent.
  Side-by-side details intersect MonthGrid.tileAreaTop/tileAreaHeight with the
  scroll viewport, excluding weekday headings and matching visible tile bounds.
  Keep Save in that visible area even when the grid itself scrolls. Keep the six-week grid baseline.
  A stacked layout keeps its own bounded agenda below the grid.
- CalendarStore owns native goal/task models, stable IDs, strict validation and
  versioned calendar.json under Quickshell.dataDir. Tasks belong to goal ID + local
  YYYY-MM-DD date. Gate edits on ready. Use plain JS snapshots for JSON; direct
  QML list<var> serialization previously caused a 4.6s stall with 1,000 tasks.
  Defer/coalesce writes with Qt.callLater; serialize async atomic FileView writes
  with at most one in flight. Handle identical text (no saved signal), and reread
  FileView's disk cache before retrying saves without replacing pending data.
  Never overwrite invalid/unsupported files; show errors and explicit Retry.
  The legacy tasks.json file is left untouched; there is no implicit migration.
- CalendarDates.js owns strict civil-date parsing, noon-based local day arithmetic,
  UTC ordinals and inclusive 1–30 day ranges. Never parse ISO keys as UTC timestamps
  or advance by 24-hour milliseconds. MonthGrid always has 42 Monday-first cells.
  Pack weekly bands deterministically by start/ID; compact lanes between weeks.
  Today/selection remain distinct above colored bands. Overflow must never hide
  goals from the selected-day agenda.
- GoalEditor holds a mutable draft, shows inclusive end-date preview and lists
  excluded tasks/dates before destructive range edits. CalendarStore requires the
  exact reviewed task signature, rejecting stale confirmations. Keep Save visible
  outside scrolling fields. Goal deletion explicitly includes all that goal's tasks.
- DayAgenda uses a bounded reusable ListView with lightweight heterogeneous rows;
  editing/add drafts use goal/task IDs, never view indexes. Pooling releases row
  editors; scrolling must never attach a draft to another task. CalendarTaskRow
  uses a lazy editor/full-title tooltip, fixed checkbox/action columns and flexible
  elided text. Completed text is gray/struck through with a purple checkmark.
  DayAgenda reconciles a local presentation ListModel by task/goal IDs; toggling
  must update an existing delegate so its checkbox animation can reverse. The
  store remains the only completion/persistence owner. Clear presentation rows
  on date changes, not on ordinary edits. Goal names may wrap to two lines;
  derive header height from text and keep calendarGoalInputGap above add fields.
- TaskCheckbox is a circular presentation over TextButton: model-bound completed,
  a stable hit area, and one reversible 150 ms fill/checkmark transition. A freshly
  loaded/recycled row shows its committed state immediately, without stale animation.
- A single Escape dismisses the calendar, including active editors. Use the
  Island window Shortcut plus CalendarPanel Keys fallback/shared dismiss signal;
  child editors must not consume Escape to cancel only a draft. Drafts are discarded
  after closing, while committed asynchronous saves continue in CalendarStore.
- Every enabled button inherits a nonblocking pointing-hand HoverHandler from
  TextButton, including IconButton. Custom triggers must set the same cursor.
  SharedTextField keeps an I-beam; PlaybackTimeline keeps its horizontal drag
  cursor. Hover handlers must not steal clicks, selection or drag grabs.
- IslandWindow requests WlrKeyboardFocus.Exclusive only for the visible,
  open calendar so the Niri shortcut works from any focused app. Use None
  as soon as dismissal, switching or an OSD starts. Keep cleanup of calendar
  drafts tied to the presentation lifetime. QML forceActiveFocus selects the
  planner or restores its parked editor after the OSD.
- Keep one periodic 1Hz progress Timer in Island for both presentation states,
  stopped when hidden/paused/unsupported. Quickshell position/length are seconds.
  Emit documented positionChanged() for local extrapolation; no command/D-Bus
  polling. The scoped 80ms graph timer is separate; never add hover exit timers.
- Click opens; hover never dismisses. OutsideClickCatcher is a temporary transparent
  Top-layer window below the Overlay-layer interactive panel, on the same screen.
  Consume the first complete outside click, then unmap immediately on closing.
  Wait for release so the compositor's pointer grab ends before unmapping.
  Use a passive TapHandler (DragThreshold) in the catcher: exclusive MouseArea
  grabs can lose the first outside click during a keyboard-focus change.
  Inside controls do not dismiss. A timeline pointer grab owns release outside,
  so it completes the seek without closing. Guard commits by player/track key.
- Use implicit sizes and Row for content placement; do not mix competing anchors
  with layout ownership. Avoid parent/child measurement loops. Empty WidgetsPill
  collapses to zero width; binding its visibility to row size creates feedback.
  Ordinary children after spotifySlot extend it and remain present on expansion.
- Window input regions follow the animated visible interaction geometry: compact
  artwork circle or expanded rounded solid body. Keep transparent gaps, shoulder
  cutouts and the unused strip click-through. Add corresponding regions for new
  interactive widgets. The only intentional full-screen input surface is the
  catcher while open. Preserve the keyboard policy above and no work reservation.
  New custom triggers need explicit ancestor-coordinate dependencies: a plain
  mapToItem() call does not track animated geometry for native input masks.
- Native glass uses documented BackgroundEffect.blurRegion on IslandWindow only,
  guarded by Config.backgroundBlurEnabled. Blur conservative rounded body/pill
  regions, never shoulder cutouts, transparent canvas, frame, or dismissal window.
  ScreenFrameWindow deliberately has no BackgroundEffect. No compositor-wide
  forced blur rules. Suspend blur during geometry motion via surfaceSettled;
  the fallback tint stays identical and native frost returns when stationary.
  Keep the canvas fixed with surfaceShadowExtent for bounded
  panel shadow; this is not a change to tuned notch dimensions.
- Calendar tiles retain fixed cell metrics and use calendarTileGap/Radius with
  GlassSurface. Press changes only face depth. Date marker and overflow stay in
  the header; weekly bands overlay the gaps in aligned lanes, with square ends
  for week/month continuation and rounded real endpoints. Saved goal colors are
  data; new calendarGoalColors defaults must never recolor existing goals.
- Preserve true circular clipping via ClippingRectangle, async image loading and
  a stable decoded image size during movement. A normal rounded Rectangle with
  clip:true does not clip circularly. Rings handle zero, one and invalid values.
- Notch fills its contour with the layered backdrop texture via ShapePath
  fillItem; share the geometry with the low-opacity frame. Background Image opacity
  is 0.40, graph opacity 0.20. No unclipped rectangular media behind the silhouette.
  MPRIS exposes artwork, not a playable Spotify video; do not scrape or guess URLs.
- MusicBackdrop composes media/scrim/graph. SpotifyAudioMonitor tracks only bound
  Spotify playback streams (Quickshell marks them isSink), never a mic/desktop mix.
  Reject unknown/empty channel maps before capture to avoid native monitor errors.
  Prefer real native peaks, otherwise explicitly label the equalizer decorative.
  Capture/graph updates stop on close/pause; the backdrop loader unloads at collapse.
  Keep the faint halo local and behind the artwork/ring, with room for its blur.
  Keep the dark top gradient bounded to the header. Anchor the graph baseline to
  the panel bottom; the shared silhouette clips it to the lower rounded corners.
- Pause is exactly MprisPlaybackState.Paused, never !playing. Artwork gets the
  clipped black 0.30 overlay; its ready image stays at opacity 1. Pause bars are
  white #FFFFFF, the ring remains outside dimming, and accentPrimary is exactly
  #9665E8. Other foregrounds use semantic Violet Haze roles; surfaces stay dark and
  song art retains its colors. No icon fonts or emoji dependencies.
- For every UI change, inspect the full affected surface, including icons,
  labels, indicators, borders, padding and interactive states. Fix neighboring
  alignment/overflow issues found by the audit. Verify normal size and a smaller
  available size or different display scale; do not check only the named control.
- Use Theme.focusOutline/focusSurface/selectionSurface for restrained focus and
  selection styling. Preserve the exact accentPrimary #9665E8 for accent roles.
- The Niri config lives outside QP. docs/niri-calendar.kdl and
  docs/niri-brightness.kdl are opt-in examples. Validate them and provide the
  exact bindings, never change the external config
  without authorization. Distinguish IPC/Qt fixture tests from physical key presses;
  the user confirmed the installed chord works before the Violet Haze restyle.
- Keep visual/animation tokens in Theme and preferences in Config. Keep new code
  proportional to the project; avoid widget registries or speculative frameworks.
- Bootstrap with `touch .qmlls.ini` and `quickshell --path .`. Validate QML edits
  with `scripts/check-qml.sh --format`, `scripts/check-qml.sh`, and
  `bash -n scripts/check-qml.sh`. Run pure date tests with
  `QT_QPA_PLATFORM=offscreen QT_QPA_PLATFORMTHEME= /usr/lib/qt6/bin/qmltestrunner -input tests`. Existing Qt metadata warning categories are documented
  in README; investigate new ones and pair static checks with runtime loading.
- Runtime: `quickshell --path . --no-duplicate --no-color`. Follow README's pointer,
  geometry, font, playback, drag, mask and reload checklist. Use isolated MPRIS
  fixtures to avoid disturbing the user's playback. Distinguish Qt event/fixture
  results from physical compositor routing and native Spotify checks.
