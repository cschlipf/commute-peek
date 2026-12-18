## Difference from approved mock

The live management list uses the inherited default font for route names and a caption for the origin summary, while showing both a leading drag handle and an always-visible up/down reorder menu beside edit/remove. Mock 15 emphasizes route names (16 pt semibold) with a compact handle and two trailing actions. In the installed default window, the rows look materially smaller and more control-heavy than the approved management design.

## Reference

[_bmad-output/design-direction-commutepeek/current-mock.md](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/current-mock.md)

Error/layout reference: [_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-errors-15.png)

Coverage/interaction reference: [_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/_bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png)

## Evidence and reproduction

Observed live with two saved routes at the installed window’s default size. Source confirms Text(route.name).fontWeight(.semibold) without an explicit name role/size and the additional reorder menu. Exact rendered point size was not measured, and the OS-native button style itself is not treated as a defect.

Reviewed source revision: `aa7e63a9956c4a1cb08402c4b09761771a2a9b08`. Installed executable SHA-256 matched the repository build executable at review time; this does not prove a running process was relaunched from that build.

- [Sources/CommutePeekApp/RoutesView.swift:22-40](https://github.com/cschlipf/commute-peek/blob/aa7e63a9956c4a1cb08402c4b09761771a2a9b08/Sources/CommutePeekApp/RoutesView.swift#L22-L40)

## Expected result / acceptance criteria

- Give route names an explicit semantic font role consistent with the approved hierarchy; preserve a secondary summary role.
- Keep equal edit/remove hit areas and neutral icon styling.
- Retain drag reordering and discoverable keyboard Move Up/Move Down alternatives without making duplicate reorder controls compete with route names.
- Check the default window, five routes, long names and keyboard operation.
- Do not require pixel-identical rendering to the static illustration.

## Triage

Suggested priority: **P3**. Logged from the December 13 UX comparison; no product code change is included. This is a mock-conformance/UX finding, not a claim that the entire MVP is unimplemented.
