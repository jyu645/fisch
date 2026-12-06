# Research notes — 5 December 2026

## Wave and execution model

[Wave's API reference](https://getwave.gg/documentation) documents `request`, `loadstring`, `getgenv`, `identifyexecutor`, and workspace filesystem functions such as `readfile` and `writefile`. These are vendor documentation claims, not evidence that any installed Wave version provides or correctly implements them. Probe optional APIs and report errors; do not assume a function's presence establishes compatibility.

An executor script commonly obtains a source string over HTTP, compiles it with `loadstring`, checks compilation errors, then calls the returned function. Fluent's [README](https://github.com/dawid-scripts/Fluent) shows this structure, while its [source](https://github.com/dawid-scripts/Fluent/blob/master/src/init.lua) uses Roblox services, modules and a ScreenGui. The runtime distribution and modular repository source are different forms. HTTP availability, response status, compilation and execution are separate failure points. Remote source is executable code, and a mutable branch allows its contents to change; review it and use a commit-pinned URL when repeatability matters. No third-party scripts were executed.

## GitHub distribution

GitHub's [raw file view](https://docs.github.com/en/repositories/working-with-files/using-files/viewing-and-understanding-files) serves the file content rather than the rendered page. A public raw URL generally follows `https://raw.githubusercontent.com/OWNER/REPO/REF/PATH`; a branch ref can change, while a commit ref identifies a specific revision. Private repositories require authenticated access; do not embed credentials in a client loader. The repository and owner are not yet known and no actual URL is asserted.

## UI library assessment

[Fluent](https://github.com/dawid-scripts/Fluent) is publicly available under its [MIT license](https://github.com/dawid-scripts/Fluent/blob/master/LICENSE), which requires preserving the notice when copying substantial portions. Its [SaveManager source](https://github.com/dawid-scripts/Fluent/blob/master/Addons/SaveManager.lua) was inspected as an example of separate configuration handling; the library was not executed or incorporated. Its executor-specific assumptions and dependencies would require a separate compatibility audit. The current interface is original project code and does not depend on Fluent.

## Lifecycle and configuration

Use one task per enabled feature, with a cancellation token and bounded wait; disabling or closing must invalidate the token. Track connections and disconnect them on teardown; Roblox documents [connection disconnection](https://create.roblox.com/docs/reference/engine/datatypes/RBXScriptConnection). Never persist enabled automation by default. Validate stored JSON, use safe filenames, handle missing APIs and filesystem errors, and never store secrets. The current build has no gameplay loops or toggles; its only profile holds UI size and search. Real game automation requires verified, owner-authorized interfaces and server-side validation.

## Evidence boundaries

No game-dependent interfaces were discovered or tested. Research into public executor APIs does not establish that a Fisch action is supported, authorized, or safe to call. Wave and the live Roblox client were unavailable.

## Additional review

[Roblox-Fish-Game](https://github.com/ezrafrost/Roblox-Fish-Game) describes a separate game with server-side fish rolls and inventory. It is an architectural reference, not a Fisch API; its license and relevant implementation have not been fully audited for reuse. A [public Fisch script](https://github.com/tgfgrrf/Fisch/blob/main/Fisch.lua) loads an external library dynamically; that makes the remote dependency and its future changes part of its trust boundary. Its full behavior, authorization and license were not verified. Neither project was executed or copied. Fluent's MIT license was reviewed previously; its source has not received a complete security audit and has not been integrated. No third-party code was incorporated, so no third-party code notices are required in the build.

## Freshness review — 5 December 2026

- The community-run [Fisch Wiki](https://fisch.wiki/) is unofficial. Its [fishing](https://fisch.wiki/wiki/fishing/) and [appraiser](https://fisch.wiki/wiki/appraiser/) pages report updates on 25 September 2026, outside the requested 7–30 day window. They describe cast, shake and reel mechanics, and appraisal fees that vary with the fish. The appraiser page says appraisal can alter weight and replace ordinary mutations while Shiny and Sparkling persist. Do not assume prices or results remain current; obtain authoritative current data per transaction.
- Its [mutations](https://fisch.wiki/wiki/mutations/) and [rod](https://fisch.wiki/wiki/fishing-rods/) lists were consulted, but a recent edit date was not established and no stable machine-readable game API was documented. No mutation, rod, inventory, or location catalog is hard-coded from these pages.
- [Wave's environment reference](https://getwave.gg/documentation) documents `request`, `loadstring`, `readfile`, `writefile` and `identifyexecutor`; it does not identify a verifiable release date for the installed executor. A current documentation page is not a compatibility test. No Wave runtime was available.
- [Fluent](https://github.com/dawid-scripts/Fluent) is MIT-licensed, but GitHub's commit API reported latest master commit `78ba067d6f927fe45557c79da05853331b89480e` on 16 September 2023; this is outside the freshness window. Its entry point and loader pattern were inspected previously, not a complete security audit. No library was downloaded or integrated. No newer authorized Fisch adapter with verified provenance and licensing was established.

## Fisch source review — 5 December 2026

- [Alive-Debug/Fisch](https://github.com/Alive-Debug/Fisch/blob/main/fisch.lua), latest repository commit `fd67fff4fbbb4237d1add7ef0396d2aac6609854` dated 24 December 2024, has no recognized license in GitHub metadata. Source inspection found a GUI-child listener for shake buttons, synthetic mouse input, and three remote `loadstring` dependencies. The dependencies were not audited or executed; the code assumes specific game UI names and does not establish a supported Fisch API. Do not reuse without licensing and current authorized integration verification.
- [Levi4Chan/Rblx-Scripts](https://github.com/Levi4Chan/Rblx-Scripts), latest repository commit `ad2180f50a7129e4c76eac7bad7848d475d16b5d` dated 18 September 2025, has no recognized license in GitHub metadata. An indexed script lists automation and historic fishing locations; current source availability, rights and behavior could not be established. No code was imported.
- [Fluent source](https://github.com/dawid-scripts/Fluent/blob/master/src/init.lua) is MIT-licensed but its latest repository commit is from 2023; it relies on module children and GUI parent assumptions. It was not integrated or security-certified. No reviewed implementation proves current Wave or Fisch support, and no third-party code was executed or incorporated.

The adapter contract now expects methods to return `(boolean, result)`, preserving explicit rejection rather than reporting every non-throwing call as successful. All gameplay capabilities remain disabled until an authorized adapter exists and is validated.
