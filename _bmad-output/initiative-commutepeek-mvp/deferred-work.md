
- source_plan: `tickets/epic-saved-routes/tickets/story-save-and-manage-usual-routes-plan.md`
  summary: Complete native saved-route acceptance checks when desktop window access is available.
  evidence: Computer Use returned cgWindowNotFound for CommutePeek, Finder and Xcode; live place selection, native restart/capacity/confirmation, keyboard focus, drag and accessibility remain unverified. Deterministic tests and release packaging pass.

- source_plan: `tickets/epic-glance-surfaces/tickets/story-inspect-one-real-route-in-the-menu-bar-and-small-widget-plan.md`
  summary: Complete first-glance native acceptance with a real route on both surfaces when native desktop access is available.
  evidence: CUA timed out/cgWindowNotFound; actual widget registration/rendering and extension reads, matching real-route display, Maps launch, native failure/recovery/absent-host expiry, keyboard/VoiceOver/tint checks remain unverified. Forty automated tests and signed host/extension builds pass; owning-process empty shared storage was verified, which does not establish native delivery.
