---
title: Align route setup and loading with mock 15
type: bugfix
ticket: ''
created: 2026-12-13
status: built
baseline_revision: 'a466d1e9d285a5e4972eb4e0965604f8c14d833f'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/design-direction-commutepeek/DESIGN.md
---

<frozen-after-approval reason="user requested fixes and authorized autonomous implementation">

## Intent

The new-route state reads as an error before a request starts; the travel-mode picker adds a bogus third option; the form and popover diverge visibly from approved mock 15. Restore the approved setup and glance hierarchy while retaining native controls and truthful state handling. Success means a new queued/in-flight route reads Loading..., mode offers exactly Driving and Transit with neither selected initially, and setup/popover follow mock 15's structure.

## Boundaries & Constraints

Always preserve explicit mode validation, saved identities, independent selections, comparison/session fences, existing error/previous-success semantics, current/fixed isolation and US English. Keep accessible labels, visible keyboard focus, 32pt icon targets and protected duration/departure space. User has authorized proceeding without routine approvals. Preserve the existing unrelated brief edit; do not stage it.

Never modify personal saved routes or manufacture ETA data. Do not add a Settings feature merely because the static mock depicts a menu entry. Do not label absent, expired, failed, or inaccessible snapshots as indefinitely loading. Do not change provider/cache policy or permissions. Native visual checks use CUA only; unavailable windows must be reported honestly.

## I/O & Edge-Case Matrix

| Scenario | Input / State | Expected behavior | Error handling |
|---|---|---|---|
| New queued route | Matching fresh snapshot row, no completed attempt or success | Loading..., no warning/trend/departure | Bounds loading by existing snapshot freshness |
| First attempt | Matching pending attempt without duration | Loading... | On failure show Unavailable and concrete error |
| Missing/expired state | No snapshot, obsolete session, expired pending row, or expired prior success | Existing unavailable/open-app guidance, never fake activity | Keep warning/recovery |
| Refresh existing result | Pending with retained success or previous failure | Preserve duration and successful timestamp/error semantics | Never hide real failure behind Loading... |
| New mode | Blank route draft | Exactly Driving and Transit, neither selected; Save disabled until explicit choice | No Choose a mode segment |
| Edit mode | Saved Driving/Transit | Existing choice visibly selected, switching stays exclusive | Cancel preserves stored data |
| Setup flow | Destination not yet selected / selected | Search first; after concrete selection show display-name, mode and starting-point review | Independent fixed-origin search and Cancel remain usable |
| Popover layout | Up to five mixed rows, long names | Header with refresh; route icon/name/origin left, duration/trend right, separate star at far right; per-route status below | Time/duration protected; full names accessible |

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekModel/GlancePresentation.swift`: common presentation. Currently no-duration returns Updating… only for isLoading; fresh queued no-attempt rows are unavailable. Use validated snapshot row/freshness to identify only initial queued state, no schema migration. Keep missing snapshot unavailable.
- `Sources/CommutePeekModel/ResultSnapshot.swift`: presentation preserves latestAttemptAt, success, error; validated clears old loading. Reuse these facts; avoid storage changes.
- `Sources/CommutePeekApp/RouteEditor.swift`: optional RouteDraft.mode already enforces explicit selection; segmented Picker currently includes nil tag as Choose a mode. Replace with native two-choice control that reliably supports no initial selection (AppKit NSSegmentedControl wrapper acceptable), icons and accessible labels. Search/detail review currently all shown at once; gate review on destination selection, add explicit field/group labels and consistent spacing, prominent Save.
- `Sources/CommutePeekApp/GlanceViews.swift`: current rows stack title/duration vertically and put star first. Match mock's horizontal compact rows and trailing star; add CommutePeek/header refresh; Edit Routes… footer. Keep actual error recovery and route-specific timestamps, no invented global time. Use plain row/icon actions instead of default bordered buttons.
- `Sources/CommutePeekApp/RoutesView.swift`: align title and prominent Add Route action with mock; retain accessible reordering and confirmation behavior.
- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: consumes shared duration state automatically; leave independent intent/session behavior intact. Existing medium stacked layout is intentional.
- `Tests/CommutePeekModelTests/GlancePresentationTests.swift`, `Tests/CommutePeekAppTests/RouteDraftTests.swift`: add meaningful pending/error/expiry and mode validation regression coverage.

## Tasks & Acceptance

- [x] Correct bounded initial/pending loading presentation and test transitions including actual failure, absent/expired snapshot and previous-success refresh.
- [x] Restore two-option unselected travel mode and search-then-review editor hierarchy; preserve edit selection and draft validation.
- [x] Align popover header, horizontal rows, trailing star and footer plus primary route management action with mock 15.
- [x] Run model/app tests and signed build; independently review diff and attempt native visual verification; install signed result if checks pass.

WHEN a fresh initial route is queued or first loading, the UI shall show Loading... without error styling. WHEN that route fails, the UI shall show the concrete failure. WHEN a new editor opens, it shall expose only Driving and Transit and require explicit choice. WHEN a saved route is edited, its stored mode shall remain selected. WHEN route rows render, their hierarchy shall match the approved horizontal layout with a separate trailing star.

## Implementation Notes

Risk medium: shared state copy spans widget and host, and changing native mode controls can affect keyboard/AX. Full route estimated over 100 changed lines. Existing dirty brief is explicitly outside this work and preserved under prior user authorization.

## Plan Change Log

## Review Triage Log

| Finding | Verdict | Route | Evidence/action |
|---|---|---|---|
| Expired success can look like initial loading after republication | medium | patch | Verified expireSuccess clears successful latestAttempt too. Added an internal never-issued signal projected into the existing snapshot loading flag; no schema change. Loading now requires the explicit flag. Replaced artificial expiry setup with real producer expiry/republication regression. |

## Verification

- `swift test` — all tests pass, including new presentation and mode regressions.
- `scripts/build-app.sh` — signed app and widget compile successfully.
- Inspect against mock 15 image/render source, then attempt real native editor/popover checks through CUA. No visual pass without observation.
- `scripts/install-app.sh` after verification — signed installed app updated without modifying saved configuration.

### Implementation verification — December 13, 2026

- Implemented matching fresh queued/first-pending `Loading...`, without warning, trend or departure. Previous errors and retained/expired success cannot become initial loading. Added regression tests for freshness/session/comparison fences, first failure/retry and retained-success refresh.
- Replaced placeholder mode segment with native AppKit Driving/Transit segments supporting no selection, and gated review details on concrete destination selection. Added explicit labels and prominent Save/Add Route actions.
- Restored header refresh, horizontal route hierarchy, protected duration/departure text, separate trailing star, per-route status and Edit Routes… footer. Current success uses Updated; retained success uses Last success and Not current.
- Compared the implementation against the mock 15 image and render source; inspected the full diff for state/identity/selection regressions. No provider, cache schema, permission, or personal route changes.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`: passed, 34 model XCTest + 6 app XCTest + 11 Swift Testing tests, zero failures. Default Command Line Tools cannot resolve XCTest; full Xcode is required on this machine.
- `scripts/build-app.sh`: passed. `codesign --verify --deep --strict build/CommutePeek.app`: passed; Apple Development signature present.
- Native CUA verification and installation are being handled by the coordinating agent; not yet claimed as passing here. No server or watcher was started; all test/build processes finished.

### Native verification — December 13, 2026

- Updated signed app installed and launched. New Add Route initially shows only destination search, Cancel and disabled Save. Native public Library search returned a concrete place and address; selecting it revealed review fields. No route was saved.
- Native AX and screenshot show exactly Driving and Transit, both value 0 initially. After entering an unsaved name, Driving selection enabled Save; Transit switched exclusively (Driving 0, Transit 1). Cancel discarded the draft; route count stayed two.
- Opened saved K15t editor: Transit selected, fixed Pirolweg 4 origin retained. Cancel returned to the unchanged two-route list. User's current saved routes are K15t (Transit) and K15t (car) (Driving); old fixture cleanup assumptions are obsolete.
- Native screenshot confirms persistent Display name/Travel mode/Starting point labels, icon-bearing two-choice segment, prominent Save and Add Route, compact Routes heading. No personal configuration was changed.
- Native popover could not be opened through the available status-bar surfaces (SystemUIServer lookup timed out; desktop screenshot excludes menu bar). Its layout was checked against source/mock only. No full pixel-fidelity, widget-render or VoiceOver acceptance is claimed.

### Final verification

- Review follow-up confirmed the expiry finding resolved by inspection, with no new concrete bug found.
- After the patch, full `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` passed: 34 model XCTest, 6 app XCTest, 11 Swift Testing tests (51 total), zero failures. Signed `scripts/build-app.sh` passed. Final `scripts/install-app.sh` verified both source and installed signatures; native launch observed both existing routes unchanged.
- Matrix audit: initial queue/pending/freshness/session/failure cases are covered by `testInitialQueuedAndPendingLoadingIsBoundedAndFenced`; actual expiry, retained refresh and retry by `testProducerExpiryAndFreshRepublicationDoNotBecomeInitialLoading`; mode validation/edit identity by RouteDraft tests plus native observations above. Search/review and Cancel were observed natively. Popover geometry remains source-reviewed, not visually accepted; long-name/widget/VoiceOver verification remains open under daily-use acceptance.
- No push; unrelated brief edit remains unstaged.
