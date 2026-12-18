---
title: Widget actions and retained results after reordering
type: bugfix
created: 2026-12-14
status: built
baseline_revision: 793d04eb7e840f74ca915c5be732ab7b6fe93f0b
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context: []
---

<frozen-after-approval reason="user authorized these fixes without routine approvals">

## Intent

Retain the visible estimate and Maps handoff when routes are reordered. An out-of-date display tick must not delete a newer shared snapshot. Keep genuine expiry, session and semantic revision validation.

Expose Edit Routes and Refresh Routes from the widget. The user clarified that they mean the system right-click menu and approved compact controls if that menu cannot be extended. WidgetKit documents Button/AppIntent interaction; no public extension point was found for adding entries to its system size/remove menu. Use compact, accessible buttons in each widget family. Only explicit Edit opens management; route clicks remain Maps-only, Refresh requests host refresh without opening the editor. Do not reintroduce route selectors or favorites.

For actionable transit departures show “Leave from <location> at <time>”, preserving departure/date space, help and accessibility. Other modes and unavailable/stale departures retain honest origin/status wording.

Success is a regression test that reorders, republishes after the preceding display tick, reads through the controller, and retains success in the shared file and widget projection; explicit action routing tests; native control checks where accessible.

</frozen-after-approval>

## Implementation Notes

Estimated small direct implementation. Changes span shared text, host read/routing and widget controls as one requested widget correction. Standing user approval covers proceeding with the existing unrelated dirty brief/review artifacts excluded. App Intent actions run in the host via openAppWhenRun; never start a second producer in the extension.

The new reorder test failed against the original controller with four assertions: unavailable duration, missing Maps link, deleted file success and unavailable widget row. Controller now separates wall-clock cleanup time from a preceding display tick, and projects at least the current read time. Genuine session/revision/expiry checks remain intact.

Edit/Refresh App Intents compile into host and extension; host notifications call the existing controller. Small/Medium have compact footer controls, Large includes them in its header. Transit actionable origins use Leave from; missing/stale departure origins retain From. Existing user routes were three at native verification, reflecting user changes since the prior run.

## Plan Change Log

## Review Triage Log

Quick independent review reported no findings after checking surrounding code and both target memberships. Thorough/adversarial lenses skipped for the narrow correction. Native execution followed static review.

## Verification

- Regression test first against the old controller, then `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`.
- Synthetic actual-content renders for all sizes, including long origins and five-error Large.
- Signed build 7, staged install, signature verification; native action and Maps checks if CUA surfaces allow, recording actual limitations.

## Results

- Regression failed before the fix and passed afterward. Full tests passed, including explicit intent routing and transit wording checks. Signed build 7, staged installation, strict/deep installed signature and diff whitespace check passed.
- All 40 synthetic renders passed. Visually inspected Small/Medium long errors with controls and Large five-error dark: timestamps and controls remain visible, protected departure dates remain separate from truncated origin text. Synthetic renders do not prove WidgetKit geometry for five real routes or spoken VoiceOver.
- Native Large exposed accessible Edit Routes and Refresh Routes buttons. Edit opened Routes — CommutePeek. Refresh was clicked with timestamps subsequently advancing from 16:29 to 16:30; no editor appeared until explicit Edit.
- Native moved OpenText up using the editor's reorder control. The widget subsequently showed OpenText first with its 25-minute estimate, K15t (car) second with 58 minutes, and K15t (Public) third with 1 hr 12 min. None became unavailable. Restored the original order, confirmed all three estimates and closed the editor. No route endpoints, modes or widget sizes were changed.
- Native transit row visibly and accessibly showed Leave from Pirolweg 4 at 16:44. Earlier independent-transit result without a departure correctly used From Pirolweg 4 · Departure unavailable.
- Native cold-launch intent behavior, Small/Medium intent execution and spoken VoiceOver were not separately exercised; shared controls and intent dispatch are covered by build/tests, native Large proves the warm execution path. No global cache/permission changes.

## User correction — December 14, 2026

The user rejected always-visible Edit/Refresh controls and reiterated the right-click menu requirement. Removed the toolbar and its now-unused intents, notification plumbing and action-only test. Retained the independently requested reorder timing fix, its failing-before/passing-after regression and transit Leave from wording. Build 8 packages the correction.

Historical source at the parent of the ordered-route change shows RouteIntent: WidgetConfigurationIntent with First Route/Second Route parameters and AppIntentConfiguration. This explains the previously observed system Edit “CommutePeek”… entry, which opened widget route configuration. It was not a custom Edit Routes action opening the management window. Do not restore that unwanted selector merely to recover a menu label. A supported way to inject custom management/refresh actions into the WidgetKit system menu has not been established; the requested context-menu actions remain unresolved, not delivered by this removal.

The user subsequently authorized hover-only controls as fallback while preferring the context menu. A temporary signed native build 9 tested SwiftUI contextMenu with Edit/Refresh links and a State/onHover-controlled overlay on WidgetView. Actual native right-click still exposed only Size, Small, Medium, Large, Remove Widget and Edit Widgets…; no custom entries appeared. With the pointer visibly inside the widget, including after clicking its header, no hover controls appeared in screenshot or accessibility. These standard SwiftUI mechanisms did not work in this WidgetKit host; this is not proof about every possible OS API. Removed the experimental code and packaged clean content in final build 10. Neither context-menu nor hover-only actions are claimed delivered. Existing menu-bar Edit Routes/Refresh Routes remain available. Native build 8 had already confirmed visible controls removed and three current estimates still readable.

The user next requested removing the Large header route count and placing hover-only buttons there. Removed the count in build 12. Checked the installed macOS SDK's SwiftUI/SwiftUICore public interfaces: both closure-based and standard hoverEffect overloads and hover groups are explicitly unavailable on macOS. Together with the native onHover probe above, this leaves hover-only widget actions unresolved. No hidden nonfunctional controls or permanently visible replacement were shipped. The header has only the app name; Edit/Refresh remain in the menu-bar menu.

Finalization: signed build 12 and installation passed. Native accessibility inspection confirmed the Large header reads only CommutePeek, with all three current route estimates and transit Leave from wording present. Installed build 12 signature reverified during finalization. Committed the header/count change and its evidence separately from unrelated brief/UX artifacts. Hover-only actions remain an explicitly undelivered requirement; finalization does not convert the failed platform probes into acceptance.
