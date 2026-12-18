## Difference from approved mock

The installed removal confirmation says only “This route will be removed from your saved routes.” The approved confirmation explains the consequence for the menu bar: the next available saved route becomes selected. The deletion behavior is implemented, but its user-facing confirmation omits that side effect.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Observed live in the installed app on December 13, 2026: opened a route’s removal confirmation, read its accessibility text, then selected Cancel. No route was removed. Source confirms the generic message. Public example names are synthetic; private endpoints are intentionally excluded.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekApp/RoutesView.swift:59-63](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekApp/RoutesView.swift#L59-L63)

## Expected result / acceptance criteria

- If the removed route is the selected menu bar route, explain that the next saved route will appear there (prefer its display name).
- If it is the last route, explain the return to an empty state/app icon.
- Do not imply a menu bar change when removing a nonselected route.
- Keep explicit Cancel and destructive Remove actions.
- Verify selection/wrap behavior and message agree without deleting real personal data during tests.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
