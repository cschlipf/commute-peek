# Native Stage B feasibility spike

Disposable macOS 26+ SwiftUI menu bar/window host and embedded WidgetKit extension. Native frameworks only; the hand-written Xcode project needs no external generator. Stage A CLI and compile fixture remain separate. No comparison history, coordinates, route geometry, address settings, or login item are written. Only the latest estimate snapshot, including optional trend/departure, is shared on disk. Enter independent optional car/transit fixed origins and the shared K15t destination at runtime. Blank origins use current location. Both entries still represent that single destination.

From the repository root:

```sh
spikes/commutepeek-feasibility/native/build.sh
spikes/commutepeek-feasibility/native/check.sh
```

The build script executes this exact command with a process-local Xcode selection:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project spikes/commutepeek-feasibility/native/CommutePeekSpike.xcodeproj -scheme CommutePeekSpike -configuration Debug -derivedDataPath /tmp/commutepeek-stage-b build
```

The current project uses the user-authorized Personal Team with automatic Apple Development signing. The user explicitly approved certificate/profile setup and confirmed the keychain prompts. The macOS team-prefixed App Group used below does not require a separate App Group provisioning profile. On another Mac/team, select your own team and update the group identifier consistently in Shared.swift and both entitlement files. To verify source and bundle assembly independently:

```sh
spikes/commutepeek-feasibility/native/build.sh CODE_SIGNING_ALLOWED=NO
```

Artifact: `/tmp/commutepeek-stage-b/Build/Products/Debug/CommutePeekSpike.app`, containing `Contents/PlugIns/CommutePeekWidget.appex`.

The self-check script compiles Shared.swift and SelfCheck.swift using `xcrun swiftc -module-cache-path /tmp/commutepeek-stage-b-module-cache ... -o /tmp/commutepeek-stage-b-self-check`, then executes it. All data is labelled SYNTHETIC; the injected temporary directory is deleted. This directory injection exists only in the check, never as an app fallback. It checks five identities/modes, expiry, failure, latest-file replacement, nil-container error, and both Maps modes/endpoints. The final live container probe is separate from those fixture assertions.

With the configured signing account, a bounded signed-host diagnostic is:

```sh
/tmp/commutepeek-stage-b/Build/Products/Debug/CommutePeekSpike.app/Contents/MacOS/CommutePeekSpike --diagnose-group
```

This only establishes container URL resolution; the actual shared write/read was separately observed through the host and WidgetKit Simulator. Do not replace the working development signature with an ad-hoc signature.

`HFK5RUX923.commuter.spike` is the current macOS-only group, using the verified signing Team ID. Both targets and Shared.swift use this identifier. The former `group.local.commuter.spike` was not authorized by the Personal Team profiles and failed at runtime; it is no longer used. A returned container URL alone is insufficient proof of cross-process sharing. No substitute directory is used if access fails. Apple's [App Group container documentation](https://developer.apple.com/documentation/xcode/accessing-app-group-containers) distinguishes provisioned `group.` identifiers and macOS team-prefixed identifiers; this spike uses the actual user-configured team and does not invent an identifier or enroll a paid account.

Host owns all geocoding/ETA calls, sequentially, with one refresh in flight. Timer requests refresh every 300 seconds while awake and configured; no sleep wake timing guarantee. It stops further requests on MapKit throttling from geocoding or ETA requests until relaunch. Entries use request-to-arrival duration, including initial transit waiting; `travelSeconds` retains the separate returned travel duration. Estimates expire after ten minutes (spike assumption, not approved cache policy). Failures display unavailable; timestamps and age remain visible. Quit ends the producer. The host captures both endpoint strings before its first suspension and retains them only in memory alongside the result. Editing fields during or after refresh cannot change that result’s Maps links. A snapshot loaded from disk has no known endpoints and exposes no Maps link until a new refresh. Fixed-origin Maps links preserve origin, destination and mode; the widget opens the companion where those links are available. Runtime addresses are not shared, so the widget never invents a current-location Maps origin. Current-location support is implemented as described below; live permission behavior remains unverified.

Widget reads the same latest snapshot and never calls MapKit. It requests a five-minute timeline reload, supplies future expiry entries at request time + 601 seconds, and displays availability plus age. System scheduling can delay both refresh and stale-state rendering. URL handoff opens the registered companion; no auto-refresh is triggered by opening a URL.

Observed now: the signed host starts, writes real car/transit estimates, and the extension displays the same data in WidgetKit Simulator. One five-minute host refresh was observed; simulator Reload then read the updated snapshot. Actual Maps handoff preserved both endpoints and car/transit modes. No paid membership was purchased. Desktop placement, autonomous widget refresh timing and long-run reliability remain unverified.

Further manual runtime checks: launch the app; inspect the menu bar and diagnostics window; enter the two fixed endpoints, refresh, compare both surfaces; add the widget through macOS; measure snapshot timestamp versus widget update; open Maps in each mode and verify endpoints; test offline failure, ten-minute expiry, sleep/wake, and quit. The observed WidgetKit Simulator result is distinct from a permanently placed desktop widget.

Legal/display/cache uncertainty remains deferred by explicit user instruction. This spike is not a legal determination or production configuration.

## Bounded desktop verification

The user added the actual desktop widget. Normal refresh from the running Xcode-built host automatically propagated genuine estimates, an actual invalid-address geocoding error, and recovery to genuine estimates. User-supplied screenshots also confirm explicitly labelled stale-fixture rendering. Host test processes were quit afterward; the desktop widget remains with the latest snapshot. See [desktop verification](../../../_bmad-output/prototype-plan-commutepeek-feasibility/desktop-verification.md).

Diagnostic modes in Host.swift: `--fixture-stale`, `--fixture-unavailable`, `--fixture-five`, and read-only `--diagnose-snapshot`. Writers explicitly label synthetic data, overwrite only this app's latest snapshot, request WidgetKit reload, and wait up to ten seconds for a configuration query callback. That callback is not a render-completion acknowledgement. Restore real data with the normal host refresh after writing a fixture. No network settings are changed by these modes.

Two registered test app copies (Xcode DerivedData and /tmp) were observed. Use the same physical host/build as the installed widget for later timing tests. The early CLI-triggered unavailable fixture did not visibly replace the desktop's old data; the independent normal-host error and recovery paths did propagate. Do not equate this with a proven platform refresh limit or claim a root cause was isolated. Relative-age text can update while entry-based status remains unchanged until another timeline entry/render.

## Automatic expiry experiment

`--fixture-aging` writes labelled synthetic 30-minute estimates aged eight minutes, leaving two minutes until the existing ten-minute stale threshold. It makes no route requests and exits after the configuration acknowledgement. The timed actual-desktop test with the host stopped observed the stale label only after age 12:00 and by 13:21. Genuine host and desktop values were restored afterward, and the host was quit. See [expiry-transition verification](../../../_bmad-output/prototype-plan-commutepeek-feasibility/expiry-transition-verification.md).

The corrected timeline includes sorted, unique future expiry entries. In one repeat using a freshly loaded extension, the actual desktop showed valid values at age 9:51 and stale values at 10:06 without a manual refresh. Genuine values were then restored and the host quit. This is a sampled observation, not an exact timing guarantee; macOS display scheduling can still vary.


## Autonomous SC-7 / SC-8 additions (disposable spike)

The host compares unrounded arrival-minus-request duration with the arithmetic mean of five preceding valid comparable durations, excluding the current result. The tolerance is max(120 seconds, 5% of the mean), inclusive for stable. Only five prior samples per route stay in host memory; relaunch starts warmup again. Exact fixed endpoint strings plus mode identify a route. Endpoint edits and invalid results reset comparison; a consecutive gap greater than ten minutes resets it, and samples older than 35 minutes are excluded. These gap/age rules are provisional spike assumptions. Moving origins use the provisional policy below; legal retention review remains deferred. The latest snapshot stores only the resulting optional arrow, never the history or endpoints. Both surfaces use the shared freshness-aware presentation and suppress arrows on stale/unavailable results.

Transit departure is captured from `expectedDepartureDate` on the same MapKit ETAResponse as `expectedArrivalDate`; no station departure substitution or separate query is used. Fresh transit results show “Leave at” only for a valid origin departure between the request and arrival, and not in the past; otherwise they show “Leave at unavailable”. Car entries omit it. Optional fields preserve older snapshot decoding. Widget timelines additionally reevaluate one second after valid departure, as well as request age + 601 seconds. Scheduling remains controlled by macOS, so these dates are requested transitions, not display timing guarantees.

`--fixture-five` writes five explicitly SYNTHETIC identities/modes across Destination A and Destination B, with increasing/decreasing/stable, missing departure and failure cases. The medium widget deliberately shows only the first two entries and “+3 more in companion”; the host shows all five. This is capacity/presentation evidence only, not support evidence for five real routes or different destinations. Restore genuine results with normal host refresh after any fixture and quit the host after runtime tests. Synthetic failures do not prove real offline behavior.

Verification for these additions: `check.sh` covers threshold equality and directions, current exclusion, warmup, stale/error/reset, route/mode changes, gap/TTL, five-sample bounds, legacy decoding, departure validity/expiry and five-entry round trip. Signed build uses the existing desktop DerivedData path `/Users/cschlipf/Library/Developer/Xcode/DerivedData/CommuterSpike-fpqthyefcmhpxbaiaponbnmhqsjk`. Runtime transit semantics, rendered capacity and departure expiry require separate observed tests; compilation and synthetic checks alone do not establish them.


Observed follow-up: actual desktop rendered the five-entry subset/count and synthetic arrows/departure; elapsed departure automatically became unavailable with host stopped. Genuine departure and estimates then matched host/desktop and the host was quit. See [autonomous verification](../../../_bmad-output/prototype-plan-commutepeek-feasibility/autonomous-feasibility-verification.md) for measured observations and untested cases. Real offline testing and real multi-destination configuration remain absent.


## Current-location feasibility (implemented, live trial pending)

Each mode has an independent optional fixed origin. Explicit Refresh starts the configured session. Fixed origins bypass CoreLocation completely. If either origin is blank, the host requests at most one one-shot fix for that refresh, shared by blank entries. Only a foreground Refresh may request unknown WhenInUse permission; the five-minute timer never prompts for unknown permission and does not start configuration on launch. Denied/restricted/disabled/timeout/invalid location shows “Set an origin or enable location access” for blank-origin entries; fixed-origin entries remain eligible for routing. Refresh after a permission decision retries without restart.

The host-only CoreLocation delegate has a 20-second timeout, cancellation cleanup and single completion guard. It stops manager work and clears its delegate after completion; no continuous/background tracking is configured. Acceptable fixes have valid finite coordinates, nonnegative horizontal accuracy no worse than 1000m, age at most 120 seconds and future skew at most five seconds. These are provisional spike thresholds. Coordinates remain in memory only, and are neither logged nor included in the shared snapshot. The widget has no location entitlement, usage strings or location requests.

Current-origin routes use coordinates directly in MapKit. Each displayed result has its captured origin, destination and mode bound to its Maps handoff in memory; opening an old result never substitutes the location at click time. Loaded snapshots have no link until a refresh supplies bindings. Each mode independently warms up five preceding estimates. Current-origin comparison uses an in-memory anchor; moving more than 250m from that anchor resets warmup. The 250m threshold is provisional. Fixed/current switches, destination changes, failed entries and edits during suspended requests reset or suppress affected comparison arrows. Snapshot fields are unchanged and contain neither anchors nor history.

`check.sh` now also checks invalid/stale/future/inaccurate fixes, all-fixed bypass, mixed failure independence, one fix shared by blank origins, explicit/automatic permission selection, captured Maps origin, completion claimed once, movement and fixed/current resets. These injected checks do not request actual permissions or establish actual location quality. Signed build and runtime findings are recorded separately by the supervising verification task.

Manual trial: first enter both fixed origins, Refresh and confirm both real routes plus desktop updates without a location prompt. Then blank one origin and explicitly Refresh while available to handle the macOS permission prompt. Verify denied/unavailable behavior affects only that entry, grant only through macOS if desired, and Refresh again to verify recovery and Maps binding. Do not reset system permissions. Quit the host after the trial. Permission prompt/decision callbacks, real location quality, mixed live routing, movement and quit cleanup remain unverified until observed.

## Naming and compatibility

Project, target, type, and display names now use CommutePeek. The original bundle identifiers, App Group, URL scheme, and WidgetKit kind remain unchanged to preserve the existing development installation and shared data. Earlier verification records and screenshots describe the working-title build; they are historical evidence, not verification of the renamed build.
