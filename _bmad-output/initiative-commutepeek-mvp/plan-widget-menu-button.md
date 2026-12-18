---
title: Large widget actions menu button
type: feature
created: 2026-12-18
status: built
baseline_revision: 88ab169602ef62b438cd9574208e3e4796a6891c
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context: []
---

<frozen-after-approval reason="user requested implementation without routine approvals">

## Intent

Add one compact, always-visible menu button in the Large widget's top-right header, in place of the removed count. Clicking it opens a menu with Edit Routes… and Refresh Routes. Edit opens the existing Routes editor; Refresh requests the existing producer refresh. Opening or dismissing the menu does neither. Route rows keep their Maps-only behavior. No route selectors, hover effects or individual persistent action buttons.

Use a widget App Intent to request a native host NSMenu at the pointer position. AppKit explicitly supports a popup menu disconnected from a window. This avoids WidgetKit's ignored SwiftUI Menu/contextMenu behavior. Verify both running-host and cold-launch behavior and record any limitations honestly. Preserve user route order, modes and widget placement.

Success means a native click on the header button exposes both commands, each command performs only its intended action, and a route row still opens Maps.

</frozen-after-approval>

## Implementation Notes

Small direct implementation: shared WidgetMenuIntent source in host/extension, notification handler and menu factory in ProducerController, single header button in LargeWidgetContent, target membership/render harness and regression test. Medium risk because it crosses a widget-to-host execution boundary and popup menu tracking must not block intent completion. Use a next-main-loop presentation and retain no data in the intent. Standing authorization permits continuing with unrelated dirty brief/UX artifacts excluded.

The user additionally requested widget screenshots in the main README after implementation. Added three sample-data previews rendered from the real Small/Medium/Large SwiftUI views, plus reproducible fixtures in scripts/widget-render-check.swift. README explicitly identifies them as content renders rather than native WidgetKit captures; no personal route data enters the images.

## Plan Change Log

## Review Triage Log

Quick independent review found no concrete code issues after checking target membership, intent routing, menu commands and surrounding code. Thorough/adversarial lenses skipped for this narrow implementation. Review explicitly did not claim native visibility or cold-launch coverage.

## Verification

- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --filter MenuSelectionTests` — menu structure/targets, explicit action isolation and Maps regression.
- `scripts/check-widget-renders.sh /tmp/commutepeek-menu-renders` — inspect Large header, dense errors and long origin render.
- Signed build 13, staged install and strict signature check. Native click, cancel, Edit, Refresh, cold-launch menu and route Maps handoff via CUA where accessible.

## Verification results

- Six MenuSelectionTests passed, including menu titles/targets, no action on menu creation, Edit-only management callback, Refresh-only producer request, empty-route Refresh disabled, existing Maps isolation and reorder regression. No shared production data used by tests.
- All 43 actual-content renders succeeded. Inspected dense five-error Large and all three README previews for geometry and protected departure labels. Build 13 and staged install passed; installed strict/deep signature and git diff whitespace checks passed.
- Native WidgetKit exposes the top-right Route actions button, with three live rows readable. Unified logging confirms its App Intent performs in the installed host. CUA did not expose the standalone popup in the selected host/widget window; the user explicitly confirmed “Yes, the menu appears” when clicking the new button. This is user-observed native acceptance of popup visibility, not an automated menu screenshot.
- The user was actively replacing/reordering routes and had an unsaved Add Route form during part of verification. No route changes were made by this run, and the form was left untouched. Did not terminate the active host for a cold-launch test. Actual native command selection/dismissal, cold-launch placement and a new route-row Maps click were not independently exercised in this run; command dispatch/Maps separation pass controlled tests and earlier native Maps evidence remains separate.
- Saved README images live at docs/screenshots/widget-small.png, widget-medium.png and widget-large.png. User confirmed the menu, and the controlled command checks passed; no further code changes were needed. Unrelated brief/UX artifacts are excluded.
