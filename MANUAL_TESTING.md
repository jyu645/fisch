# WRATH FISCH V1.0 — manual testing

This is a development build, not a working Fisch automation release. Run only in an environment you are authorized to test. The repository is public and the Raw URL returned HTTP 200 during preparation. You may also use the downloadable `WRATH_FISCH.lua` file directly. Wave compatibility has not been verified.

## Before testing

Record your Wave version, Roblox platform, screen resolution, and test environment. Open the executor console. Do not share account tokens, cookies, private repository credentials, or personal information in logs or screenshots.

## Checklist

- [ ] Execute `WRATH_FISCH.lua`; record any `[WRATH FISCH] Initialization failed` message and whether the interface appears.
- [ ] Confirm black/crimson branding and border animation; check that the window remains readable at your screen size.
- [ ] Select Fishing, Appraisal, Inventory, World, Smart Hunt, Profiles and Diagnostics. Search for a feature, clear the search, and scroll.
- [ ] Drag and resize the window; minimize and restore it. Close it and confirm it disappears.
- [ ] Run the script twice; check that only one interface remains. Close it and watch for subsequent errors.
- [ ] On World, check that the local coordinate readout changes as your character moves and handles respawn.
- [ ] On Diagnostics, record the executor identification and whether profile APIs are reported present. Presence does not establish that they work.
- [ ] On Profiles, change the window size and search text, save, change them again, and load. Confirm restoration or record the reported failure. The file contains only size and search text.
- [ ] Check that all fishing, appraisal, selling, target, protection, location and hunt feature rows are marked unsupported and cannot trigger game actions.

## Report format

Provide the build commit, executor version, test step, expected and observed behavior, reproduction steps, and the exact `[WRATH FISCH]` console message. A screenshot of the interface or console can help. Initialization and tracked UI callback errors are reported to the console; Roblox or executor errors outside those paths may appear separately. Do not interpret missing messages as proof that a feature works.

## Feature status

UI, diagnostics, coordinate readout and single local UI profile: implemented, awaiting runtime testing. Target matching, appraisal budget checks, sale eligibility, Smart Hunt state and statistics: tested only with synthetic inputs; no live adapter or interactive game controls. Instant catch, auto fishing/cast/shake/reel, appraisal, mutations, selling, inventory protection, island selection and live statistics: unsupported and disabled. No current runtime fishing or inventory action is performed.
