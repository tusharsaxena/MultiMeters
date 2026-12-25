# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing visible. The four moved majors are shipped in the
payload but not used by MultiMeters.

**Class B:** none. Each new setting (call-out `alpha`, `tagScale`, `fade`; waypoint arrow
`alpha`; toast `alpha` and `channel`; feed `layout.alpha`) needs a host that already draws that
surface (CHANGELOG v1.142.0, "What a consumer owes" under each section). MultiMeters draws none
of them.

**Class C (whole-module):** Callout, WaypointArrow, Toast and Feed stay unadopted. A damage meter
has no call-out, waypoint, alert toast or toast feed today. If a later feature adopts one of them,
its opacity, sound and tag-size settings belong to the addon's next settings coverage pass
(`/dev-copilot:wow-settings-coverage`). **Deferred to that pass; no GitHub issue filed**, by the
run's brief.
