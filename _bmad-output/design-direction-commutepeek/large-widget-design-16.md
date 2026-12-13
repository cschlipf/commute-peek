# CommutePeek — Large route widget, Design 16

December 13, 2026. **Static design proposal**, requested by the user. US English. [Visual board](commutepeek-large-16.png) · [reproducible AppKit source](render-large-16.swift).

Extends the approved Small/Medium design with five compact, full-width rows. Preserves the latest Maps-only widget interaction correction; does not reintroduce editor/favorite actions into widgets. No app implementation changed.

## Content and behavior

| Element | Proposed behavior |
|---|---|
| Gallery | Third size of the same CommutePeek entry: Small / Medium / Large; not a separate widget entry. |
| Routes | Automatically show every saved route, up to five, in persisted route order. No five-slot configuration. |
| Header | Small CommutePeek title and actual saved-route count. |
| Row | Mode icon, route name, right-aligned duration and optional trend; combined origin/departure beneath; per-route successful timestamp or status beneath that. |
| Duration | Minutes below 60; hours and minutes from 60, including exact hours. Transit duration starts at origin departure, including access/transfer walks and transfers; initial waiting is excluded. |
| Trend | Driving increasing orange / decreasing green / stable neutral; transit neutral. No arrow without sufficient valid comparison, on error or stale data. |
| Click | One Maps-only link per route with a currently valid handoff. Invalid/unavailable rows remain readable but have no fallback management link. All handoffs retain existing session/revision/captured-origin fences. |
| Updates | Independent per-route timestamp. No misleading global timestamp for mixed states. No refresh button; system scheduling controls display. |
| Fewer than five routes | Render only the saved routes, retaining row hierarchy. Do not invent blank selectable slots. |
| Empty state | “No saved routes” and “Add routes in CommutePeek.” No widget click that opens management. |
| Removing/reordering | Large intentionally follows the saved route collection and order; this differs from Small/Medium's explicitly selected slots. A new route appears automatically. |

## Error handling

A comparable last success remains “Last: 28 min”, with “Update failed · Last success 4:20 PM · Not current”. No trend or previous transit departure remains. If no comparable prior success exists, show Unavailable with the appropriate error and no invented successful timestamp. One route’s failure does not alter healthy rows. Missing transit departure is explicit in the origin line while retaining an independently valid duration. First calculation shows Calculating… with no trend.

Respect the current product 10-minute freshness / 30-minute retention rules and session reset behavior. This design does not change policy. Upon expiry, remove the old duration/time rather than extending it to fill the design.

## Layout

Illustrative large canvas: 358 × 382 pt, 16 pt insets; 33 pt header zone and five 62 pt rows. Native WidgetKit dimensions/margins remain authoritative; these are drawing coordinates, not a production size guarantee. Title 13, route names 16 semibold, durations 16–18 semibold, origin/departure 11, status 10 in this drawing. Verify legibility on the actual Mac before treating this type scale as implementation-ready.

Route names truncate before displacing durations/trends. Origin truncates independently; complete departure time stays on the same line. Next-day dates need explicit space. Errors use short summaries; successful timestamp and non-current status cannot be lost to error-message truncation. Full names, duration, mode, comparison meaning and error/timestamp available in VoiceOver/help. Each row has its own meaningful accessible Maps link only when valid. No scrolling, nested cards, stars, edit/remove actions, or decorative map.

## Examples and limits

The board shows Light / Dark / Mixed states, all with five routes. Example routes and estimates are synthetic. Mixed states include previous success + failure, current transit, location unavailable without success, missing transit departure and initial loading.

System tint/vibrancy must preserve shape/text meaning without relying on color. Native light/dark/vibrant rendering, mixed five-error cases, full date strings, keyboard/VoiceOver, longer localized strings and actual per-row handoff still need validation. The separate native picker issue #8 remains unresolved; a design for Large is not proof of picker discovery.

Apple reference: [Widgets HIG](https://developer.apple.com/design/human-interface-guidelines/widgets), especially multiple useful sizes, balanced information density and focus on the widget’s purpose. The five-row expansion uses additional space for more routes rather than enlarging the two-route layout.
