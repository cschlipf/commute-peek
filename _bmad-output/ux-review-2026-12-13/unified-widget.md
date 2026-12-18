# Unified widget entry — December 13, 2026

User request: Small and Medium as size choices of the same widget, rather than separate entries.

## Implementation

- One WidgetBundle member, CommutePeekWidget, display name CommutePeek, supports systemSmall/systemMedium.
- Retain the former small kind (CommutePeekSmall), RouteIntent and route parameter identity; add an optional secondRoute.
- App Intents parameterSummary switches on system.widgetFamily. Compiled extract.actionsdata confirms Medium exposes route + secondRoute, default/Small only route; no MediumRouteIntent is extracted.
- Shared provider supplies both IDs. WidgetView selects one or two slots according to widgetFamily and reuses the established small/medium content renderers and selection validation.
- Resize preserves the first configured route; the second is absent until explicitly selected. Small ignores a retained second selection without deleting it.
- Producer reloads the one shared kind.

## Compatibility

Existing small-widget identities remain intact; actual OS retention/resizing is not yet demonstrated. Old standalone CommutePeekMedium is no longer exported. If previously added, it needs replacement using the unified Medium entry and explicit reselection. No automatic migration across kinds is claimed. No user widgets were removed and no system-wide caches reset.

## Verification

- Signed Xcode app/embedded extension build passed.
- Existing Swift model/controller tests passed.
- Synthetic render script passed for 22 images across small/medium success/error/recovery cases. This verifies shared content rendering, not the native picker.
- Extracted App Intents metadata inspected: correct family-specific parameters and preserved route identity.
- Signed app installed via scripts/install-app.sh; signature verification passed.
- Native picker visibility, actual resize, small-selection retention, and legacy-medium replacement remain unverified. Issue #8 stays open for this native acceptance check.

Apple references: [widget families](https://developer.apple.com/documentation/widgetkit/widgetfamily/), [family-specific parameter summaries](https://developer.apple.com/documentation/appintents/parametersummaryswitchcondition/init(_:_:)-4vxvs), [adding optional configuration parameters](https://developer.apple.com/videos/play/wwdc2023/10103/).

## Native picker follow-up: failed
Direct inspection of the CommutePeek category showed only Small and the old “CommutePeek Route” display name/description. Medium did not appear. Installed metadata is updated, but this does not prove that the gallery is using it. Root cause remains unconfirmed. See [native observation](native-widget-picker-verification.md). Issue #8 remains open. No user widgets or system caches were changed.
