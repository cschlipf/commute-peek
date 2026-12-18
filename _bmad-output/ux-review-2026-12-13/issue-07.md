## Difference from approved mock

The approved design explains each trend as travel time increasing/decreasing/steady relative to five preceding comparable estimates. The popover’s explicit accessible value contains duration, origin, and status but no trend meaning; its help says only “Open Maps…”. The medium widget uses the same explicit value without trend meaning. Arrow glyphs alone do not communicate this comparison or distinguish a travel-time change from a forecast/traffic rating.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Source-confirmed omission in the explicitly authored accessibility/help strings. VoiceOver speech was not tested; this issue does not claim that a particular macOS version necessarily hides every child image.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekApp/GlanceViews.swift:60-79](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekApp/GlanceViews.swift#L60-L79)
- [Sources/CommutePeekWidget/CommutePeekWidget.swift:123-144](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekWidget/CommutePeekWidget.swift#L123-L144)
- [Sources/CommutePeekModel/GlancePresentation.swift:31-33](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekModel/GlancePresentation.swift#L31-L33)

## Expected result / acceptance criteria

- Add localized semantic descriptions: travel time increased/decreased/about the same compared with the five preceding comparable estimates.
- Include this meaning in explicit accessible values for popover and widget links; do not rely on arrow image names or color alone.
- Provide discoverable help explaining the comparison basis without adding another action target that conflicts with Maps or the star.
- Keep transit trends neutral and driving color supplementary.
- Verify VoiceOver, keyboard discovery and no-indicator/loading/error states; do not announce a missing trend as steady.

## Triage

Suggested priority: **P2**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
