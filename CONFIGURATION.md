# Configuration

The Profiles tab can save and load a single JSON profile containing window size and feature search, if the executor exposes working `writefile` and `readfile` functions. It validates the data on load, clamps dimensions, and reports errors. The file is `WRATH_FISCH_profile.json` in the executor workspace. The implementation is untested in Wave. Window position, waypoints and game settings are not saved. No DataStore calls are used.

The `src/Adapter.lua` capability table is empty by design. Adding a capability does not activate a feature: each row is deliberately disabled until a dedicated integration, interface, server validation and tests are implemented. Server-authoritative protection and spending rules must be enforced by the experience, not trusted to this client.

Rebuild the single-file artifact with `./build.ps1` after source edits.
