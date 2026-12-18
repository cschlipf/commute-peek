## Difference from approved mock

After a refresh fails with a retained estimate, the small widget renders error text, the last-success timestamp, and “Not current” as one combined string, limited to three lines. Long permission/recovery messages consume that budget before the timestamp. The approved error mock gives the previous estimate and successful timestamp dedicated space; SC-9 requires both to remain available.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Source-confirmed truncation path; not reproduced on a populated desktop widget in this session. Use a synthetic retained success and the existing “Location access is denied…” message at the real small-widget size. Do not induce a real outage or change permission merely to reproduce.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekWidget/CommutePeekWidget.swift:43-48](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekWidget/CommutePeekWidget.swift#L43-L48)
- [Sources/CommutePeekModel/GlancePresentation.swift:49-55](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekModel/GlancePresentation.swift#L49-L55)
- [Sources/CommutePeekApp/CurrentLocationProvider.swift:31-38](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekApp/CurrentLocationProvider.swift#L31-L38)

## Expected result / acceptance criteria

- Give the successful timestamp and non-current state a dedicated, visible allocation.
- Shorten/limit the error summary separately; keep full details accessible through the app.
- Verify generic update failure, permission-denied and throttled messages with a previous success at native small-widget size.
- Error with no previous success must not invent a timestamp or duration.
- Preserve the existing suppression of trend and stale departure.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
