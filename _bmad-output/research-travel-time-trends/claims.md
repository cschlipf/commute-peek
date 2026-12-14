---
topic: Travel time trend algorithms
type: technical
decision: Choose a short-window descriptive trend indicator
preset: quick
created: 2026-12-14T18:05
---

- (claim) ref=[1] status=verified class=method pub=unknown — Theil-Sen is median pair slopes; SciPy definition and independent USGS technical treatment support it; synthetic replay verifies our formula, not field suitability.
- (claim) ref=[2] status=verified class=method pub=unknown — OLS minimizes squared residuals and can be sensitive to unusual values; SciPy and NIST support this.
- (claim) ref=[4] status=unverified class=method pub=unknown — EWMA is a decaying-weight level smoother; NIST primary source, directional use is our proposed extension.
- (claim) ref=[8] status=unverified class=application pub=2026-12 — Preferred Theil-Sen trial is an inference from definitions and synthetic examples; no field validation.
- (claim) ref=[1] status=unverified class=method pub=unknown — Correction: pair-slope definition directly retrieved from SciPy; no independently retrieved second publisher explicitly confirming that definition within this run. Definition is primary-source supported, field preference remains unvalidated.
- (decision) User requested algorithm research after diagnosis of flat indicators. Technical selection, short-lived six-point descriptive windows, no forecasts, no app changes. Quick focused run with one bounded method researcher and local synthetic replay. Requirements and proposed selection weights in brief.md.
- (source) Read SciPy OLS/Theil-Sen documentation, NIST OLS/EWMA/CUSUM, USGS original Hirsch-Slack research summary and OTexts exponential smoothing. Sources/dates/limits recorded in digests/methods.md and report; synthetic outputs in comparison.json.
- (event) Completed source and semantic/editorial check. Corrected comparative claims: both slopes detect gradual fixture changes; robust median is not an explicit confirmation rule. Synthetic replay passes, citation check has no dangling references. No application source or product contract changed; field efficacy remains open.
