# Validation

Run tests with the current game and Content Editor, and record the mod commit, package SHA-256, game build, active mod and tuning pack, game mode, map, seed, speed, civilisation and team assignments, and the result. Use a single build per comparison. See [build and installation](BUILD.md).

## Automated checks

From the repository root, run the descriptor test in PowerShell and the gameplay fixture in Lua 5.3 or Fengari.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tests\Test-Project.ps1
lua tests/gameplay.lua
```

The descriptor check reads the project GUID, structural RDO references, declared locales, option values, defaults, and mode script paths. The mocked SCAR fixture checks parsing, starting resources, harvest rate precedence, treaty duration settings, and exactly-once deposit writes with simulated events. The official Content Editor build and a clean client launch are separate checks.

## Latest verified build

On Windows Steam `17.1.12465`, the editor packaged and installed `0.1.1-dev`. All 98 SCAR files parsed, the project check passed for five modes and six locales, and the mocked regression checks passed. Installed archive SHA-256 `534F0303D287EAA4A1CAC93CA328C1A1A2200D395611480B9860881E34973ABA`.

The previous build loaded all five game-mode descriptors and appeared as a separate entry in My Mods. Its first 10× match stopped during deposit event registration. A match with the corrected package is still needed.

## Consolidated compatibility test

Restart the clients so they load the new local archive. Use the same game build and byte-identical package on both PCs. The official guide covers local skirmishes and distribution of published mods. Verify local package selection on both peers before starting the private lobby. [Testing a Mod](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod) · [Publishing and Using Mods](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)

Run one private Standard match with two human teammates against two AI opponents. Choose a stock map such as Dry Arabia, normal settlement, default starting villagers, maximum population 600, a three-minute treaty, 10× deposits, and the default gathering and starting-resource multipliers. This uses the new deposit code directly on current blueprints. If the game excludes unpublished modes from multiplayer, record that lobby behaviour and run the same settings as a local skirmish for gameplay evidence.

1. Note the selected civilisations and confirm that both human players see terrain and starting units and can move a villager.
2. Hover a known 4,000 gold deposit and check that it reports 40,000. Verify its peers see the same quantity. Check a nearby tree or berry bush at the same time.
3. Let both opposing AIs gather, build and train units. Check that combat is blocked during the treaty, the timer expires cleanly, teams are restored, and normal combat becomes possible. Record each player's usable cap and the 600 lobby maximum. Reaching 600 units can be tested independently if the game ends first.
4. If the match fails, record its approximate time and capture each client’s first fatal SCAR stack, the `[Advanced Settings]` stage messages, and any later sync error. Collect `warnings.log`, the matching timestamped `LogFiles` folder including `scarlog.txt` if present, and that match’s `DataCRC*.txt` if generated.

## Baseline smoke test

1. Use the local package from the untouched `f86413b` checkout. Disable the published AGS for this run so the identical GUID cannot obscure which version is loaded. In **Mods → My Mods**, confirm the local orange wrench. Choose **Single Player → Skirmish Game → Game Setup → Change → Advanced Game Settings**.
2. Choose a stock land map such as Dry Arabia. Add a standard AI opponent, keep all options at their defaults, and start as English. Expect normal starting stockpiles and units, housing, active AI, and usable victory objectives. Note any SCAR error. Repeat with a current variant and a current new civilisation. Try Nomad, Scattered, or a nondefault villager count to exercise the known blueprint table risk.
3. Set maximum population to 600 and leave minimum population at zero. Use a high existing resource preset to speed up construction. Confirm houses increase usable capacity, then train past 200 toward the chosen maximum. Repeat with an AI opponent and a Mongol, Golden Horde, Vikings, or Scots player. Count an AI cap test only when the AI actually attempts to exceed the relevant threshold.
4. Play a 3-minute treaty with teams, at least one AI on an opposing team and a human if available. Attempt to attack enemy players during the treaty. Watch the AI build and train units, then check that both opponents and teammates have the expected relationships at expiry and fighting resumes.
5. Finish a match normally, and open each of the five AGS variants from the lobby. Check the corresponding RDO presets and confirm a basic match starts for each mode.

## Expansion acceptance matrix

Use the following in-game checks for coverage beyond the automated tests.

| Area | Procedure and expected result |
| --- | --- |
| Lobby and defaults | For every configurable game mode, cycle all three new dropdowns and start at least one game per option value. Verify each value reaches the module, labels render, and all 1× settings match the upstream baseline under the same seed and presets. Check English, Simplified and Traditional Chinese, Czech, French, and the Russian locale policy. |
| Starting resources | Compare the first settled simulation frame and the completed Nomad trickle at 1× through 20×. Use Normal with civs that start with different balances, and verify None, at least one fixed preset, and Maximum. Record actual cap behaviour for values above 100,000. Check AI and human balances and verify that 1× keeps the original Tournament Nomad grants. |
| Deposit quantity | In matching 1× and non-default games, inspect trees and other wood sources, small and large gold, stone, berries, sheep, deer, boar, shoreline fish, deep-water fish, and special deposits. Compare each against its own 1× value. A 4,000-gold deposit should read 40,000 at 10× and 400,000 at 100× if the engine can represent that value. Confirm unchanged harvest rates with the other settings at 1×. |
| Spawn, replacement and regeneration | Test sheep produced after the start, unique cattle or other harvestable livestock where applicable, and resources that activate after spawning. Transfer sheep, kill huntables, and test depleted and reseeded fish. Check that an entity is scaled only once and that infinite or regenerative mechanics follow the verified behaviour. |
| Mongol and Golden Horde | Compare raw stone, unclaimed stone near an Ovoo, and Ovoo construction, income tick rate, remaining pool, depletion and exhaustion with the baseline. Check Golden Horde-specific source mechanics independently. Record any unavoidable change in lifespan before accepting the deposit implementation. |
| Gathering and Game Rates | Measure collection before drop-off for food, wood, gold and stone, with no tech differences and fixed game speed. Test land villagers, shore fishing and boat fishing. Use Game Rates alone, Gathering alone and both (for example Game Rates 1.5×, Gathering 5×). Active gathering uses a 5× modifier with both selected. Separately measure carrying, trade, passive generation, military and economic production, construction, research, repair, movement, attack rate, and costs with only Gathering set. Verify economic handicap stacking and that military handicaps still behave as before. |
| Combined setup | Combine non-default starting, deposit and gathering multipliers in a two-player game. Expect the starting balance, per-deposit quantity and measured harvest rate to follow their respective settings. Repeat with a representative optional tuning pack. |
| Population and civilisations | Exercise every current playable civ as a human and as AI. Verify default cap and housing, an increased minimum and a 600 maximum. Include Mongols and Golden Horde without normal housing where applicable, Scots Tower Houses, and Vikings' population-affecting landmarks. Remove a house and check the cap. Exercise starts, upgrades and optional settings that use civilisation blueprints. |
| Treaty and diplomacy | Use a 2v2 match with human and AI players. Confirm the AI can build, train, gather and advance during the treaty. Test manual attack commands and diplomacy controls, then verify pre-treaty pairwise relations, vision policy, and ordinary combat at expiry. Check 90- and 120-minute objective timers and run each to expiry on the same game build. |
| Save and restore | Where the client supports saves, save after partial depletion and before treaty expiry. Reload twice, then spawn a fresh resource entity. Check remaining quantities, player stockpiles, capped population, active modifiers and the treaty timer before and after. Confirm old nodes retain their remaining amounts and new nodes scale once. |
| Large map and synchronisation | Run two-player multiplayer and an eight-slot match with land, naval and hybrid cases. Include a large map, active spawns, a 600 maximum, and high deposit and gathering multipliers. Give each client the same supported mod package and verify equal visible quantities, match progress, treaty restoration and no desync on either client. Compare stalls and log volume against baseline. |
| AGS regressions | Check victory objectives, Nomad and Scattered starts, Tournament Nomad, City States, starting and ending ages, player handicaps, diplomacy, AI takeover, and end-of-match cleanup. Verify that the published AGS and the newly identified fork can be selected independently in the same client. |

## Logs

Keep `burn.log` from the build directory. For runtime evidence, use `warnings.log` and relevant files under `LogFiles` in the active `My Games\Age of Empires IV` profile. Locate the folder under Windows Documents or OneDrive Documents. Copy the matching logs promptly after each reproduction and include its match time, selected lobby settings, expected result and observed result. For a desync, capture logs and the package checksum from each participating client.
