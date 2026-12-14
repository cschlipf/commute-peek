---
title: CommutePeek — descriptive travel-time trends
type: technical
status: complete
created: 2026-12-14
updated: 2026-12-14
decision: Recommend a short-window trend method without changing the app
verified_claims: 1
unverified_claims: 3
sources:
  - digests/methods.md
  - comparison.json
---

# CommutePeek — descriptive travel-time trends

## Recommendation

**Trial a six-observation rolling Theil–Sen slope against ordinary least squares (OLS), with Theil–Sen as the preferred starting point.** It estimates the direction across the recent window while resisting a single anomalous value. This fits the user's earlier request to avoid arrows reacting to minor fluctuations. The estimator is established; its superiority for CommutePeek has not been validated. [1] [2] [3]

Do not implement forecasting, a historical normal-traffic baseline or a new dependency. Both slope formulas are small enough to implement locally in Swift. The research comparison uses standard-library Python only; it is not production code.

The main trade-off is important: **a single genuine jump and a single bad estimate look identical at first.** In the flat-window jump example below, Theil–Sen remains flat while OLS rises; response depends on the full window and threshold. OLS is the runner-up if immediate response to every new large value is more important. No algorithm can resolve this ambiguity from one observation alone.

## What is being measured?

The arrow should mean “estimates have been increasing/decreasing across the recent observation window.” It does not mean “future traffic will improve” or “the route is worse than usual.”

The current app instead compares the newest value with the mean of five prior values and applies max(2 minutes, 5% of that mean). On a linear sequence rising 0.5 minutes per refresh, the current-minus-mean difference is only 1.5 minutes. Over the six-observation window, the fitted increase is 2.5 minutes. These are different quantities; changing only the threshold does not fix that semantic distinction. This conclusion is an original calculation, reproduced in [compare.py](compare.py), not an external empirical claim.

## Methods assessed

| Method | What it estimates | Suitability judgment |
|---|---|---|
| Current versus prior mean | Deviation of latest value from a recent level | Simple, but misses gradual change; baseline drifts with the observations. Keep as reference. |
| OLS slope | Best-fitting linear direction through all observations | Simple and responsive; a single large observation can pull it strongly. Good runner-up. [2] [3] |
| Theil–Sen slope | Median slope between pairs of observations | Preferred balance for a quiet trend arrow; flat on the isolated-jump fixtures below. [1] |
| Split-window means | Later-half average minus earlier-half average | Easy to explain, but averaging alone does not remove outlier sensitivity. Difference measures a shorter effective interval than full-window slope change. Original comparison. |
| EWMA / fast–slow EWMA | Recursively smoothed level; a difference between two smoothers can indicate direction | Credible alternative, but needs smoothing/time-decay choices and state/reset semantics. Plain EWMA alone is a level, not a directional rule. [4] |
| CUSUM | Accumulated deviations against a reference level | Better aligned with change alarms than a current trend arrow; baseline and reset tuning add work. [5] |
| Mann–Kendall | Evidence for monotonic association | Avoid using a significance test as the arrow gate. Few dependent ETA observations do not establish its inferential assumptions. Hydrology research highlights dependence issues; it does not validate ETA use. [6] |
| Holt trend smoothing | Smoothed level plus trend for forecasting | More tuning/state than this descriptive requirement needs. Screened out, not benchmarked. [7] |

These are applicability judgments grounded in method definitions, not published rankings for six Apple ETA observations. No p-value or confidence interval should be marketed as validated confidence for this app.

## Reproducible small comparison

Six values spaced five minutes apart. Slope methods fit **all six, including current**, using actual timestamps and express effect as slope × observed time span. Current rule retains its exact existing threshold. Other methods use an illustrative common tolerance max(2 minutes, 5% of the six-value median); the median baseline is a proposal, not an accepted requirement.

| Synthetic duration sequence, minutes | Current | OLS | Theil–Sen |
|---|---|---|---|
| 40, 41, 40, 41, 40, 41 | → | → | → |
| 40, 40.5, 41, 41.5, 42, 42.5 | → | ↑ | ↑ |
| 42.5, 42, 41.5, 41, 40.5, 40 | → | ↓ | ↓ |
| 40, 40, 40, 40, 40, 50 | ↑ | ↑ | → |
| 40, 50, 40, 40, 40, 40 | → | ↓ | → |
| 40, 40, 40, 45, 45, 45 | ↑ | ↑ | ↑ |
| 40, 45, 45, 45, 45, 45 | → | ↑ | → |
| 40, 42, 44, 44, 42, 40 | ↓ | → | → |

The last row exposes a limitation of whole-window summaries: an increase followed by a decrease can cancel. For the last-point jump, ten of fifteen pair slopes are zero, so the median slope is zero; interpreting that as awaiting confirmation is a product choice. Neither is a bug in the calculation. Define whether users want the whole recent window or the newest direction before adding special rules.

The script also checks irregular timestamps on a known linear series and a slow rise on a 100-minute journey. The latter remains flat under the illustrative percentage threshold. Thus **method choice and sensitivity threshold are separate decisions**. These ten handcrafted examples are demonstrations, not accuracy/false-positive measurements, production tests or observed app traffic.

## Proposed trial specification

1. Retain the five prior valid samples plus current: six total. Never fill gaps with synthetic repeated values.
2. Use elapsed timestamps as x and unrounded duration as y. With six distinct timestamps, compute 15 pair slopes and take their median. They are 15 calculations, not independent samples. [1]
3. Express fitted change across the actual observed span. This summarizes the past; do not extend the line into the future.
4. Start evaluation with the same practical magnitude concept: max(2 minutes, 5% of median window duration). The formula/baseline is proposed and should be tested on long as well as short journeys.
5. Preserve existing stale-data, journey/basis-change, origin-movement and long-gap resets. Require adequate elapsed span as well as sample count; proposed minimum 20 minutes for a nominal 25-minute window, not six rapid manual refreshes. Do not silently relax the current retention limits.
6. First trial the estimator without extra smoothing. If representative sequences still flicker at the boundary, test hysteresis: a stronger threshold to enter an arrow than to return to flat. Thresholds must be chosen explicitly. Requiring two confirmations is another option but adds at least one refresh of delay.
7. Describe the tooltip as “Trend over the last [actual interval]”; optional supporting magnitude “about +3 min across 25 min.” Avoid false precision and avoid implying that a flat arrow means identical observations.

The choices above are design proposals, not changes to the agreed brief or implemented app. No app behavior changed during research.

## Product caveats and selection rationale

Selection priorities (analyst weights, not new user-approved requirements): gradual-change sensitivity 30%, isolated-spike resistance 30%, simplicity/no dependency 20%, response to a new persistent change 20%. Both methods detect the demonstrated gradual changes; Theil–Sen additionally rejects the demonstrated isolated spikes, while OLS reacts to the first jump. Numeric aggregate scores would imply field precision that this evidence does not provide.

For public transport, keep the already agreed origin-departure-to-arrival duration. Different services can have different durations with no change in traffic. An arrow summarizes the offered journey estimates; it does not establish increasing delays. A statistical method cannot fix mixed duration definitions or changes in connection selection.

Strongest argument against the recommendation: users may care more about the first real rise than about outlier rejection. A direct large change is still visible in the displayed duration while the robust arrow waits. If that distinction is confusing, OLS or a separately labeled “changed since last update” cue is preferable to silently combining incompatible signals.

Cheapest reversible next step: replay OLS and Theil–Sen on the same fixtures, then examine a short, explicitly authorized in-memory sequence from the user's usual routes. Count arrow transitions, missed sustained changes and response delay against user-labeled examples. Do not claim a new history-retention permission. Keep the estimator replaceable behind the existing trend interface.

## Open questions

- Should the arrow summarize the whole recent window, or react promptly to the latest direction after a reversal?
- Is waiting for confirmation of a single abrupt change acceptable?
- Does the 5% component suppress changes the user cares about on long journeys?
- Which actual ETA fluctuations and route/service changes occur? No app observations were captured here.
- Should a flat arrow be labeled “No clear trend” rather than “stable”? This would better express thresholding but needs a UX decision.

## Sources and freshness

All retrieved on 2026-12-14. Undated documentation is not assigned a fabricated publication date. Algorithm definitions are mature; software-version/API compatibility is not a selection dependency here. Reassess the app-specific recommendation after observed-route validation and if the sampling/window rules change.

| Ref | Source | Publisher / date | Support |
|---|---|---|---|
| [1] | [theilslopes](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.theilslopes.html) | SciPy community, undated current docs | Robust regression; median pair slopes; explicit x values |
| [2] | [linregress](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.linregress.html) | SciPy community, undated current docs | Least-squares slope and inference assumptions |
| [3] | [Linear least-squares regression](https://www.itl.nist.gov/div898/handbook/pmd/section1/pmd141.htm) | NIST/SEMATECH, undated | Squared errors and unusual-observation sensitivity |
| [4] | [EWMA charts](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc324.htm) | NIST/SEMATECH, undated | Decaying weights and control-chart assumptions |
| [5] | [CUSUM charts](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc323.htm) | NIST/SEMATECH, undated | Detecting reference-level shifts |
| [6] | [Nonparametric trend test with serial dependence](https://www.usgs.gov/publications/a-nonparametric-trend-test-seasonal-data-serial-dependence) | Hirsch and Slack / USGS, 1984 | Dependence caveats in rank-trend inference |
| [7] | [Exponential smoothing](https://otexts.com/fpp3/exponential-smoothing.html) | Hyndman and Athanasopoulos / OTexts, third edition, live chapter | Level/trend smoothing and forecasting context |

The cited documentation defines the methods; it does not validate this app-specific recommendation. App suitability and numeric policies remain proposals; no retrieved study validates this exact six-ETA setting. Local calculation evidence is in [comparison.json](comparison.json), generated by [compare.py](compare.py).
