# Research scope

Decision: recommend a descriptive trend algorithm for CommutePeek's short-lived ETA observations. Existing five-prior mean comparison is too insensitive to gradual changes. No app implementation or new ETA collection authorized here.

Requirements inherited from the user: simple, local, no new service dependency, noisy observations should not flicker; rising/falling arrow should capture useful recent change. Five-minute refresh target; five prior samples plus current already available. No forecast or normal-rush-hour rating.

Plan: focused technical selection. Compare short-window OLS, Theil–Sen, split means and EWMA; screen Mann–Kendall, CUSUM and Holt. Official scientific/software sources, one compact source pass and numerical counterexamples. One researcher checks slope methods, lead handles other methods and synthetic replay. Existing user request authorizes this bounded research. Sources establish method properties; project context establishes requirements only. Synthetic examples are clearly labeled original calculations, never real travel data.

Selection weights (analyst proposals): gradual-change sensitivity 30%, isolated-spike resistance 30%, simplicity/no dependencies 20%, response to new persistent change 20%. No claim of field-validated best performance. Prefer a practical shortlist to false numerical precision.
