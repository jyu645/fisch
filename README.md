# WRATH FISCH V1.0

Developer: WRATH COMPANY · Target: Wave · Status: development, unverified

The owner reported that the previous interface opened in Wave 1.6.4. This redesigned build has not been runtime-tested. The adapter is empty by design: no verified authorized Fisch interface has been supplied. Game actions are disabled, not merely hidden by an executor compatibility check.

The dashboard, animated particles and logo, icon navigation, theme cycle (Crimson, Violet, Ice and RGB), and particle visibility button are included for manual testing. Theme and particle settings are session-only. Gameplay switches, sliders and dropdowns are not implemented; unsupported rows are informational.

`WRATH_FISCH_V1.lua` is the consolidated client script; `WRATH_FISCH.lua` is an identical alternate filename. The script attempts to identify the executor if `identifyexecutor` is present, uses the local PlayerGui, and reads local character coordinates. It makes no network requests and invokes no game remotes. Review the script before executing it. Wave execution has not been tested.

The window provides category tabs, feature search, dragging, resizing, minimize and close, and an animated border. The World tab displays local coordinates when the character has a HumanoidRootPart. The Profiles tab implements one local UI profile using optional executor file APIs; runtime behavior is untested. The requested game-specific functionality appears as non-interactive unsupported rows; no game automation or inventory protections are implemented. Multiple profiles, dropdowns, toggles, real-time fishing statistics, glow and animated tab transitions remain unfinished. Styling and interaction require actual client testing.

Run the consolidated script from an authorized client environment only after review. It expects a LocalPlayer and PlayerGui. Re-execution replaces the existing named GUI, and destroying the GUI disconnects tracked event connections and cancels its animation. Close removes the interface. Background fishing tasks are not implemented.

## Distribution

`Loader.lua` points to `https://raw.githubusercontent.com/jyu645/fisch/main/WRATH_FISCH.lua`. The repository is public and anonymous access returned HTTP 200 during preparation. The loader requires Wave's documented `request` and `loadstring`; neither has been tested in Wave. A mutable branch URL can deliver changed code: review the source and use a commit URL for a fixed reviewed release.

The `src` folder and `build.ps1` are development sources. Run `./build.ps1` in this folder to regenerate both standalone filenames. See the compatibility and test reports for limits.

See `MANUAL_TESTING.md` for the runtime checklist and safe diagnostic reporting instructions.

## Decision rules

`src/Rules.lua` contains pure, independently tested target matching, conservative sale eligibility, and appraisal budget checks. These rules are bundled but are not wired to live game actions or to a real data source. They do not replace server-side validation or protect actual inventory until an authorized adapter and server enforcement are implemented and tested. `tests/rules.test.lua` exercises synthetic inputs with the standalone Luau interpreter. `tests/profile.test.lua` exercises profile validation and storage failures using mock functions; it does not test Wave filesystem behavior.

`src/Hunt.lua` provides a tested in-memory hunt state machine, including target matching, counters, elapsed time, and stop-on-match. It is not connected to any actual catches or UI controls and cannot hunt fish without an authorized event adapter.
