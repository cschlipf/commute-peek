## Difference from approved mock

The menu bar label chooses either exclamationmark.triangle or the route’s transport symbol. An error therefore replaces the car/transit icon. The approved error mock retains the transport icon and adds a warning next to “Last: …”. Losing the mode makes independently selected routes less identifiable.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Source-confirmed conditional rendering. The actual error popover/menu bar was not visually inspected; no production result fixture or outage was injected.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekApp/CommutePeekApp.swift:22-30](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekApp/CommutePeekApp.swift#L22-L30)

## Expected result / acceptance criteria

- Keep the selected route’s car/transit icon when warning state is shown.
- Add a distinct warning alongside the clearly marked previous duration, or Unavailable when no previous success exists.
- Suppress trend on failed/outdated results as already required.
- Keep full route, error and successful timestamp in help/popover.
- Verify both travel modes and long hour/minute durations without crowding adjacent menu bar items.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
