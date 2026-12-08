# Scrolling investigation and app review

## Detail-page scrolling

Compared `feature/vndb-discovery` at `4d07be6` with `main` at `0850924`.
The remote default branch is `main`; there is no remote `master` branch.

The reported case is repeated short scroll reversals on an iPhone 15 Pro in
release mode, including Clannad. The phone was unavailable for the initial
review, then connected for the physical-device comparison below. The physical
tests point to touch-driven frame scheduling: continuous animation frames
improved perceived scrolling despite low UI/raster work. The exact engine or
display-presentation mechanism has not been isolated.

The branch had already removed per-scroll cover rebuilds and the cover shader
mask. Its existing tests passed before these changes. I found additional work
that can occur while moving through the page:

- Screenshot and related-work carousels were disposed outside the scroll cache.
  Returning to them rebuilt their widgets and image subscriptions. They now stay
  mounted after their first visit, for the lifetime of the detail route. Initial
  loading remains lazy. Tests verify retained carousel state and horizontal
  position, deferred lower-section requests, and cover stretching.
- Poster thumbnails used the full 720-pixel disk-cached image in memory, even
  when displayed much smaller. Poster, screenshot, and portrait decode widths
  now follow display width and device pixel ratio, capped at the existing image
  cache limit. A 130-point poster on a 3x display requests 390 pixels.
- Synopses laid out separate collapsed and expanded paragraphs. They now use one
  paragraph and animate its size. Short multiline text is no longer silently
  limited to four lines, and story spoiler markup uses the existing reveal UI.

These are verified lifecycle/layout improvements, not a measured iPhone FPS fix.
Retaining visited carousels trades a small number of live, lazily built cards
for less reconstruction during scroll reversals.

## App review

Reviewed app setup, navigation, detail and discovery screens, gallery gestures,
Home/Search/Library feeds, filters, settings, authentication, API models and
queries, caches, theme use, and native platform configuration.

Fixes from both review passes:

- Gallery zoom now locks horizontal paging and vertical dismissal while allowing
  image panning. Leaving a page resets its zoom and position. Image pages and
  controls are separate widgets; dismissal no longer recreates the image tree
  or calculates a new theme on each drag update. Replacing the gallery source
  resets the cached pages and selected index together.
- Unblurred gallery images can use the original cached file for zooming instead
  of the poster-size disk variant. Full-size images use more memory while open;
  visited gallery pages are no longer all kept alive.
- Share sheets receive a screen rectangle, which iPad requires. Invalid empty
  galleries and out-of-range initial page indices are rejected by navigation.
- Tag/developer feed providers are disposed when their routes are gone. Late
  requests do not update disposed providers. Pagination errors stop automatic
  retry loops and expose an explicit retry without losing the loaded results.
- Release queries follow all pages instead of silently stopping at 100 results.
- VN list/search requests no longer ask the server to calculate unused totals.
  They use `more` to paginate. Single-item safe-novel batches now send a valid
  ID predicate instead of an `or` group with only one operand, as required by
  the [Kana query contract](https://api.vndb.org/kana#filters).
- Home pagination failures show an explicit retry of the failed page while
  retaining loaded novels. Failed tag-cache loading also has a retry control.
- Selected tag summaries follow changes to content visibility. Filter selectors
  check widget lifetime before passing asynchronous results back to the form.
- The short-lived token-validation client is closed on success and failure.
- Search input decoration rebuilds only when its clear-button visibility changes,
  rather than on every cursor or text update.
- Release date controls grow with text size, vote-sheet headings can wrap, and
  label checkboxes are disabled until the user's current labels finish loading.
- Spoiler text follows accessibility text scaling and resets revealed fragments
  when its source text changes. Regex matches are collected once per build.

## App review follow-up, 8 December 2026

Rechecked app setup and navigation, shared UI and media, Home/Search/Library,
detail and discovery pages, filters/settings/authentication, provider lifetimes,
request/caching paths, models, and native configuration. This pass focused on
concrete behavior and regressions rather than broad formatting changes.

- Replaced snackbar call sites with shared top-center notifications using
  [Toastification](https://pub.dev/packages/toastification) 3.2.2. Floating bottom
  navigation is outside the toast area. New notices replace old notices; the
  close control has a label, screen readers receive a live-region message, and
  accessible-navigation mode keeps the notice open until it is dismissed.
  The root host owns connection notices and cleans up toasts on disposal.
- `shareText` requests one light haptic response before opening the native
  share sheet, retaining the popover rectangle needed by iPad.
- Empty quotes, staff credits, releases, catalog results/profiles, Home results,
  and label views use centered icons with secondary message text. Shared empty
  content supports short viewports and large text.
- Quote rows now build lazily instead of creating every widget on a page. A
  reused quote view resets pagination when its novel changes.
- Catalog requests watch only relevant content settings. Changing image blur
  does not refetch character directories or staff profiles; tag/trait visibility
  still updates, and character spoiler settings still refresh their results.
- Tag downloads reject duplicate starts and stop processing after provider
  disposal. Repeated login presses cannot start concurrent token validation.
- A regression test reproduced the catalog pager extending 34 logical pixels
  into the floating search input. The pager now distinguishes space reserved
  below it from the height of a neighboring Back to VN button. Tests cover Search
  with and without the keyboard and preserve the existing return-button alignment.
- Profile-card button icons and loading indicators use their matching theme
  foreground colors.

No device installation or physical-device performance measurement was performed.
The earlier iPhone scroll-scheduling workaround remains pending device validation.

Validation for this follow-up:

- `flutter analyze` reported no issues, and all 132 tests passed with coverage.
- Code generation completed without model changes. Formatting and
  `git diff --check` passed.
- The unsigned iOS release build and Android debug APK build passed without
  installation. The existing obsolete-generator-option and CocoaPods-integration
  notices remain; neither blocked validation.

## Validation

- Baseline: analyzer clean; 88 tests passed.
- After the initial review fixes: 99 tests passed with coverage, including
  scrolling, gallery panning/zoom locks, provider disposal and retry, release pagination, synopsis
  expansion/spoilers, and large-text/loading-state UI cases.
- Analyzer and formatting checks passed; `git diff --check` is clean.
- Code generation completed. The installed generator warns that
  `--delete-conflicting-outputs` is obsolete and ignores that option. No model
  or generated-code changes are needed.
- iOS simulator debug build passed. The updated app launched successfully;
  Clannad's cover, synopsis, cast, and related works rendered during a manual
  scroll check. Gallery gesture checks were automated widget tests.
- Physical iPhone profiling is recorded below. Simulator debug frame times are
  not evidence of release-mode performance on the phone.
- After the shared iOS scroll policy and second review: all 112 tests passed
  with coverage. Tests cover both axes, nested concurrent drags, scrollable
  sheets, page views, app inactivity, route muting/disposal, idle frames, and the
  additional API/UI fixes. Android does not activate the extra scheduler.
- Final Android debug APK and unsigned iOS release builds passed without
  installation. Signing and release installation remain unverified.
- Final iOS simulator debug build passed without installation. Flutter reports
  pre-existing CocoaPods integration alongside Swift Packages; removing that
  integration is a separate build-tool migration, not needed for this fix.

## Physical-device comparison, 6 December 2026

Device: iPhone 15 Pro, iOS 27.2.1. Both versions used Flutter 3.50.0
(`ab2912035e`, engine `371f77202a`), profile mode, and Impeller/Metal. The baseline
was built from a separate temporary export of `main`; the working branch and
local changes were preserved.

The user reproduced the jitter in the current branch with the review fixes,
then reported **about the same jitter on the newly built main baseline**.
The original smoother comparison was an App Store/TestFlight build, whose
exact SDK and build configuration have not been verified. This comparison
does not establish a regression caused by the branch.

Manual repeated short scrolls on Clannad produced these Flutter frame timings:

| Profile build | Frames | UI p95 | Raster p95 | UI/raster frames over 8.33 ms |
| --- | ---: | ---: | ---: | ---: |
| Current branch with review fixes | 3,488 | 0.67 ms | 1.51 ms | 0 |
| Main baseline | 3,006 | 1.27 ms | 1.83 ms | 0 |

The current sample uses the final 44 seconds of its capture to exclude
historical `Flutter.Frame` events replayed by the debugging service. The
baseline capture filters by the VM clock at recording start and spans about
45 seconds. These were human gestures, not identical automated workloads;
the table shows rendering headroom, not a measured percentage improvement.
The engine trace reports 8.33 ms display periods. Frame counts divided by
wall time would include pauses/reversals and are not an FPS measurement.

Neither sample shows sustained UI or raster overload. Input timing or display
presentation remains a hypothesis, not a confirmed cause; Flutter frame timings
alone do not measure when the pixels actually reach the display.

A temporary diagnostic entry point also enabled Flutter touch resampling with
a -8 ms sampling offset. The user reported the same jitter. Resampling was
disabled again; no input-timing override was added to production code.
Instruments `Animation Hitches` could not attach to the confirmed app PID,
including after the phone was unlocked, so actual presentation intervals were
not measured. A frame-clock clamping warning appeared once during relaunch;
that startup message is not sufficient to explain the scrolling symptom.

The user then found that vertical scrolling becomes smooth while the horizontal
character list is still moving, and becomes jittery again when that list stops.
A separate diagnostic build enabled an empty frame ticker without changing
page content. The user confirmed smoother vertical scrolling with the
character list stationary. The immediate off check could not run because the
phone auto-locked and disconnected the profiler.

## Flutter-native options and shared implementation

The app already enables `CADisableMinimumFrameDurationOnPhone`. Changing scroll
physics would change drag/bounce behavior and does not provide a frame cadence
control. Flutter's public [touch resampling setting](https://api.flutter.dev/flutter/gestures/GestureBinding/resamplingEnabled.html)
was tested on the phone and did not improve this case. No documented Flutter
switch or matching fix in the [3.50.1/3.50.2 patch notes](https://github.com/flutter/flutter/blob/master/CHANGELOG.md)
was found. The SDK was
kept unchanged; no experimental engine patch or private iOS API was introduced.

The implementation uses public Flutter APIs:
[ScrollBehavior](https://api.flutter.dev/flutter/widgets/ScrollBehavior-class.html)
installs a wrapper for each scrollable through `buildOverscrollIndicator`, and
[Ticker](https://api.flutter.dev/flutter/scheduler/Ticker-class.html) requests
frames while a user-initiated scroll is active. This is still an application
workaround, not a built-in engine fix. The callback does not rebuild or repaint
widgets, and it does not force a refresh rate.

`AppScrollBehavior` is registered once on `MaterialApp.router`. Native iOS
content lists, grids, single-child scroll views, horizontal carousels, page
views, selectors, and scrollable sheets inherit it. `ScrollFrameScheduler`
starts on a drag start/update, stops at scroll end or app inactivity, respects
`TickerMode`, and disposes with its scrollable. Nested notifications are ignored
by the parent scheduler so one carousel cannot stop another active scroll.
Normal physics, overscroll decorations, and notification propagation remain.
Web and other native platforms receive Flutter's normal Material behavior.

The tradeoff is extra scheduled frames while the finger remains down, including
short pauses. There is no permanent idle ticker. Framework text-editing internals
that explicitly disable overscroll decoration bypass the wrapper; this is not
an override of all pointer input. New local scroll behavior overrides must be
checked for the same bypass.

The user verified the temporary continuous ticker on the phone. The final,
scroll-scoped app-wide implementation has automated lifecycle coverage but has
not been checked visually on that device. The earlier scoped release build
compiled, but installation failed because the embedded `Flutter.framework`
signature was invalid (its `Info.plist` differed from the sealed resource).
After the phone was disconnected, no further installation was attempted.

Remove the workaround when a stock Flutter build passes the same physical
short-reversal test without it. Compare idle scheduling and battery behavior as
well as visible motion; do not retain the ticker solely because UI/raster
numbers look better. The exact presentation-level cause remains unconfirmed.

## Sheet layout and drag follow-up, 7 December 2026

The user reported the same jitter while dragging voting and label sheets and
said the smoother release may have used Flutter 3.44.0. That SDK version remains
unverified. Both locally compared branches used Flutter 3.50.0, so that comparison
does not rule out an SDK regression.

Flutter 3.50 includes an [iOS touch/frame scheduling rewrite](https://github.com/flutter/flutter/pull/191444),
also present in the installed SDK history (`f47d7bb0f72`). It removes the former
touch-rate correction display link. The [upstream investigation](https://github.com/flutter/flutter/issues/191199)
describes the relationship between active main-thread animation and ProMotion
touch delivery. This is a relevant candidate given the user's ticker result,
not proof that this change causes the observed jitter. A version comparison
requires the actual older release or a compatible historical checkout; current
dependencies require Dart 3.14 and cannot simply run on Flutter 3.44.

The [known modal-sheet animation listener leak](https://github.com/flutter/flutter/issues/193944)
is already fixed in installed `material_ui` 1.12.0. Its source disposes replaced
drag-end curves, and the [package changelog](https://pub.dev/packages/material_ui/changelog)
records the fix in 1.11.0. No dependency patch or SDK downgrade was applied.

The app's scroll scheduler covered a sheet's list, but not the sheet's own drag
gesture. `showAppBottomSheet` now installs an iOS-only `SheetFrameScheduler`
that listens to the public `ModalRoute.animation` status. It requests frames
while the route is between its open and dismissed endpoints, including manual
drags and the short settling transition. It stops at either endpoint, during
app inactivity, or at disposal, and respects `TickerMode`. It does not own the
route controller, intercept gestures, change physics, or request widget rebuilds.
All modal sheets in the app use this helper. This extends the existing
workaround; its visual effect on sheet dragging still needs physical validation.

Layout corrections preserve the normal-size appearance from `main`: the vote
heading and current vote use their natural widths, and the label list keeps the
original bottom-safe-area gap above Save. The vote heading stacks when it cannot
fit, and the form remains scrollable at large text sizes. Search-category row
text now aligns with the title, and selection icons align with Close, in both
text directions. Header close buttons retain a 48-point target.

Validation for this follow-up: all 120 tests passed with coverage, static analysis
reported no issues, formatting and `git diff --check` passed, and the unsigned
iOS release build passed. The new tests cover repeated whole-sheet drags on iOS
and Android, cancellation/dismissal, lifecycle and `TickerMode`, route disposal,
idle scheduling, heading width, label spacing, and category alignment/selection.
No device installation or physical-device performance measurement was performed.

## Physical-device follow-up

1. Use the same Flutter SDK, phone settings, app theme, and content settings for
   the baseline and this branch. Use separate clean checkouts so local changes
   are preserved.
2. Run each with `flutter run --profile -d <physical-device-id>`.
3. Open Clannad, wait for visible images and data to finish loading, then record
   repeated 100-pixel reversals at the cover, text, screenshots, cast, and related
   works. Record the first traversal separately from warmed-up scrolling.
4. Repeat short drags on the voting and label sheets, including their headers
   and scrollable contents. Check return-to-open and swipe-to-dismiss separately.
5. Compare DevTools UI and raster frame times and missed frames at the observed
   display refresh rate. Also verify the release builds on that phone.

Flutter recommends [physical-device profiling](https://docs.flutter.dev/perf/ui-performance)
for this comparison. The follow-up above is deferred until the phone is available
and device work is requested again.
