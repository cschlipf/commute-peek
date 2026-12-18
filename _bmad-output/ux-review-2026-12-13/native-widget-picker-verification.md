# Native widget picker verification

Native picker verification on December 13, 2026: **FAILED**.

Opened the real macOS widget gallery via Notification Center’s existing widget context menu → Edit Widgets…, then selected the CommutePeek category.

The accessibility tree contained exactly one CommutePeek preview:

```
container Description: Small
ID: de.cschlipf.CommutePeek::de.cschlipf.CommutePeek.widget:CommutePeekSmall:systemSmall
text CommutePeek Route, One saved route, using the app’s latest estimate.
heading CommutePeek
```

No Medium preview was present in that category. It is still showing the old display name/description rather than the updated unified entry.

The installed extension and build both contain only the updated RouteIntent metadata (route + optional secondRoute, conditional on family). Source exports one kind supporting systemSmall and systemMedium. PluginKit lists installed and build copies; that alone does not establish a conflict. The exact reason for the old gallery presentation remains unknown; stale metadata/running extension is a possibility, not a confirmed cause.

The gallery was closed afterward. No widget added/removed, no configuration changed, and no global cache/registration resets performed. Keep this issue open; code/build verification is not native acceptance.
