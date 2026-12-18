# CommutePeek UX comparison — December 13, 2026

Compared the current installed app and source at `aa7e63a9956c4a1cb08402c4b09761771a2a9b08` with the approved [Mock 15 reference](../design-direction-commutepeek/current-mock.md), [main/error sheet](../design-direction-commutepeek/commutepeek-errors-15.png), and [coverage sheet](../design-direction-commutepeek/commutepeek-coverage-15.png).

## Scope and evidence

- Native CUA inspection succeeded for the installed Routes window, existing-route editor, replacement-destination search state, and removal confirmation. The removal was canceled and the editor was canceled without saving. No routes, permissions, network settings or menu selection were changed.
- The installed executable and repository build executable have the same SHA-256 (`e1d0f08bf3f0aeeb738a37ada4df36614d09e3b0f53709193648f5c20879d984`). This does not independently establish a running-process build identity.
- Popover and populated widgets were **not** visually verified. The Finder surface did not expose a populated widget, WidgetKit Simulator showed an unpopulated document, and app menu navigation did not expose the status-item popover. Do not treat source findings as captured native screenshots.
- Source inspection covers popover, route editor/management, menu bar, small/medium widget and shared presentation strings. Read the current working brief without modifying it; its existing uncommitted changes were preserved.
- No production outages, permission changes, additional live route queries or synthetic result injection were used. Existing normal producer behavior may continue while the app runs.
- No UI screenshots containing private route endpoints were uploaded to GitHub. All public examples use generic route names.

## Logged differences

| Issue | Suggested priority | Difference | Evidence |
|---|---|---|---|
| [#1](https://github.com/cschlipf/commute-peek/issues/1) | P2 | Protect the last-success timestamp from small-widget error truncation | Source inspection; native state still to reproduce |
| [#2](https://github.com/cschlipf/commute-peek/issues/2) | P2 | Keep widget origin and transit departure on one line | Source inspection; native state still to reproduce |
| [#3](https://github.com/cschlipf/commute-peek/issues/3) | P2 | Retain the transport icon when the menu bar shows an error | Source inspection; native state still to reproduce |
| [#4](https://github.com/cschlipf/commute-peek/issues/4) | P2 | Distinguish a deleted small-widget selection from first-time setup | Source inspection; native state still to reproduce |
| [#5](https://github.com/cschlipf/commute-peek/issues/5) | P2 | Explain the menu bar fallback before removing the selected route | Observed native UI + source |
| [#6](https://github.com/cschlipf/commute-peek/issues/6) | P3 | Restore route-name hierarchy and reduce duplicate reorder chrome | Observed native UI + source |
| [#7](https://github.com/cschlipf/commute-peek/issues/7) | P2 | Expose trend meaning and comparison basis in help and accessibility | Source inspection; native state still to reproduce |

All seven issue creations were verified by reading the open GitHub issue list. Each includes revision-pinned source links, a mock reference, the evidence limit, and acceptance criteria. No pre-existing issues were found before creation.

## Conforming behavior and intentional differences

The installed editor has a single mutually exclusive Current location / Fixed starting point group, a two-option Driving / Transit control, icon edit/remove actions, a confirmation before removal, US-English copy and CommutePeek naming. The source preserves selected-route stars as separate actions, per-route previous estimates, common hour/minute formatting, and trend suppression on failures. These were not incorrectly filed as missing features.

Native macOS window chrome, standard buttons and system scaling do not need to be pixel-identical to the illustrative AppKit boards. The appearance issue concerns hierarchy and competing reorder controls, not differences caused merely by native rendering.

## Remaining verification, not asserted defects

- Actual small/medium widgets with mixed current/error/expired results, long errors and next-day departure labels.
- Actual menu bar/popover route switching; five real displayed routes without modifying personal configuration for this review.
- VoiceOver speech, keyboard focus across row controls, real drag reordering, dark appearance and system tint. The route-list AX snapshot grouped action descriptions into rows, and a single Tab attempt did not move focus; that alone is insufficient to claim a VoiceOver failure.
- The mock includes Settings… but no agreed settings scope is specified. The current app has no general Settings scene. Treat this as a product/design scope question, not an automatically required implementation ticket.

## Repository changes

Only this review folder was added. No product implementation or approved mock was changed. No unit tests were run because this was a review without code changes; native observations and static evidence are explicitly distinguished above.
