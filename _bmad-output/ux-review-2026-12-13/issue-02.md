## Difference from approved mock

WidgetOrigin explicitly falls back from an HStack to a VStack when the origin/departure combination does not fit. This reintroduces the separate departure line that the user rejected. The approved design truncates only the origin, preserving the departure time on the same line.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Source-confirmed layout branch; native wrapping threshold not visually measured in this session. Reproduce using a long fixed-origin name and a valid transit departure in small and medium widgets.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekWidget/CommutePeekWidget.swift:168-183](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekWidget/CommutePeekWidget.swift#L168-L183)

## Expected result / acceptance criteria

- Use one combined origin/departure row in both widget sizes.
- Reserve width for the complete departure (and date when needed), truncating the origin independently.
- Keep full origin and departure in accessibility text/help.
- Verify short/long origins, current location, missing departure and next-day departure at native sizes.
- Do not solve overflow by adding another departure line.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
