# Changelog

## 1.0 — in development

- Prepared a consolidated client script targeting an executor-hosted Roblox client.
- Added optional executor identification and local character coordinate display.
- Made unsupported gameplay rows non-interactive. No fishing, appraisal, inventory, hunting or teleport actions are implemented.
- Wave and Fisch runtime compatibility remain unverified.
- Added an experimental local UI profile, source research, version metadata and an unconfigured distribution loader.
- Added pure target matching, sale eligibility and appraisal budget rules with synthetic-data tests. These do not perform game operations.
- Updated the coordinate display without rebuilding the World tab every second.
- Extracted and tested profile validation and storage error handling, including invalid versions and non-finite dimensions.
- Added a synthetic-data-tested Smart Hunt state machine. Live catch events, controls and notifications remain unavailable.
- Configured the loader URL for `jyu645/fisch`; private-repository access is not included.
- Added independently tested catch statistics and bounded history aggregation; no live game events are connected.
- Hardened sale eligibility against case and whitespace differences in protected mutation names and rejected blank mutation data.
- Added a diagnostics tab, initialization and tracked-callback console reporting, and a manual testing checklist.
- Clean up a partially created interface if initialization fails; update public distribution documentation.
- Added dashboard cards, animated logo and particles, icon navigation, tab motion, RGB and selectable accent themes, and a particle visibility control. This redesign has not been runtime-tested.
- Fixed adapter result handling so a rejected action is not reported as successful; added standalone tests and source review.
