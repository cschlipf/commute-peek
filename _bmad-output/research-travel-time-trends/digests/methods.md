# Source digest — accessed 2026-12-14

- SciPy theilslopes, undated current documentation: median of pair slopes, explicit x supported, robust regression. https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.theilslopes.html
- SciPy linregress, undated current documentation: linear least-squares slope; inferential assumptions for standard errors/p-values. https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.linregress.html
- NIST linear least squares, undated: minimizes squared residuals; can be skewed by one or two unusual points. Independent documentation supporting OLS caveat. https://www.itl.nist.gov/div898/handbook/pmd/section1/pmd141.htm
- NIST EWMA, undated: recursive exponentially weighted level; weighting controls memory. Control-chart thresholds require representative historical mean/variation and assumptions; this is not automatically a directional arrow. https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc324.htm
- NIST CUSUM, undated: detects shifts against a reference level, requires baseline and tuned detection parameters. https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc323.htm
- USGS Hirsch/Slack (1984), original research: serial dependence complicates rank-based trend inference; application is seasonal hydrology, not short ETA windows. https://www.usgs.gov/publications/a-nonparametric-trend-test-seasonal-data-serial-dependence
- Hyndman/Athanasopoulos, Forecasting Principles and Practice, third edition, live chapter: exponential smoothing weights recent observations more; methods with trend introduce level/trend smoothing parameters. https://otexts.com/fpp3/exponential-smoothing.html

Researcher independently retrieved SciPy slope definitions and NIST OLS caveats. Its applicability judgment: six points yield 15 pair slopes, not 15 independent observations; Theil–Sen suppresses a single new step as well as an outlier. Neither source supplies product-specific thresholds. These are method-derived observations, not field evidence.

Local comparison.py reproduces definitions with synthetic sequences only. No raw Apple histories or live observations were captured. Algorithm preference, window, practical thresholds and display hysteresis remain proposals. No API cost/version claims made; historical mathematical definitions do not expire like software compatibility claims.
