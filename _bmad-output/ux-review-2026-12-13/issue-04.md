## Difference from approved mock

When glance is nil, the small widget shows the same generic message: “Choose a route in Edit Widget. Open CommutePeek to add routes.” It does not distinguish an absent selection from a configured route that was deleted. Mock 15 specifies a clear “Choose a route” replacement state, preserving intentional selection semantics rather than suggesting the user needs to add routes even when alternatives exist.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Source-confirmed shared nil branch. The deleted-selection small widget was not reproduced live; existing personal routes were not deleted. The medium widget already has more specific slot guidance and should retain valid slots.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekWidget/CommutePeekWidget.swift:35-54](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekWidget/CommutePeekWidget.swift#L35-L54)
- [Sources/CommutePeekModel/GlancePresentation.swift:79-90](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekModel/GlancePresentation.swift#L79-L90)

## Expected result / acceptance criteria

- Distinguish no configured selection, missing/deleted configured route, no saved routes, and shared-storage failure.
- For a deleted selected route with other saved routes, show replacement guidance through Edit Widget, not add-route guidance.
- Never silently choose another route.
- In a medium widget, keep an unaffected slot working and request replacement only for the affected slot.
- Exercise these states with synthetic configuration/session data.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
