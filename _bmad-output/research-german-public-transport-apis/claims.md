---
topic: German public transport APIs
type: technical
decision: Select a simple transit API for Stuttgart with expansion across Germany
preset: quick
created: 2026-12-11T21:52
---

- (decision) Existing user authorization covers a focused official-source comparison; straightforward quick run, sequential acquisition, no signup. Criteria in brief.md.
- (source) Official sources read 2026-12-11: NVBW dataset/factsheet/terms, daten-bw, GovData license, VRS, HERE overview/pricing, Google transit/REST, Transitous policy. URLs and dates in report source table and digests/provider-screen.md.
- (claim) ref=[1] status=unverified class=compatibility pub=2026-10 — BW TRIAS supports journey queries and conditional live data; primary documentation, no authenticated test or independent corroboration.
- (claim) ref=[2] status=unverified class=compatibility pub=2026-05 — Factsheet supports coordinates and estimated/timetable controls; actual cancellation/replanning behavior untested.
- (claim) ref=[3] status=unverified class=pricing pub=2026-09 — NVBW terms provide free access until further notice and prohibit sharing assigned requestor keys.
- (claim) ref=[11] status=unverified class=policy pub=unknown — Transitous public service requires non-commercial open-source use and coordination for automated requests.
- (event) Completed official-source comparison. Separate reviewer confirmed semantic support of core citations and provided structure/prose edits; applied. Citation validator passed. Four load-bearing claims remain unverified under independent-publisher/live-test standard. No signup or provider contact.
