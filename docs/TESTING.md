# Validation

Run tests with the current game and Content Editor, and record the mod commit, package SHA-256, game build, active mod and tuning pack, game mode, map, seed, speed, civilisation and team assignments, and the result. Use a single build per comparison. See [build and installation](BUILDING.md).

## Automated checks

From the repository root, run the descriptor test in PowerShell and the game-data check in Node.js. The game-data check reads the installed SGA indexes and uses Fengari to compile the SCAR sources and run the mocked match logic.

```powershell
$game = 'D:\SteamLibrary\steamapps\common\Age of Empires IV'
npm.cmd install --prefix cache/validation --ignore-scripts fengari@0.1.5
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tests\Test-Project.ps1
node scripts/release-version.js check
node tests/check-game.js --source-only cache/validation/node_modules/fengari
node tests/check-game.js $game cache/validation/node_modules/fengari
```

The descriptor check covers GUIDs, RDO references, locales, options, defaults, and mode entry points. The game-data check covers shipped and local imports and verifies the playable roster, working blueprint identifiers, unique keys, wonder coverage, research lists and age items against the installed archives. The Lua fixture uses all 25 faction profiles. It exercises starting stockpiles, harvest precedence, deposit re-entry and restore, age bounds, Conquest classification, and a simulated 2v2 with a 600 maximum, directed treaty relationships and AI-slot handicaps. Ordinary Lua 5.3 can run `tests/gameplay.lua` independently. The Content Editor build, client launch, and live match are separate checks.

To regenerate the checked-in profile for this release, fetch `buildings/all.json`, `technologies/all.json` and `upgrades/all.json` from the [pinned AoE4 World revision](https://github.com/aoe4world/data/tree/4152ba70724e8561c919032e6f0d3c5fbbd26c59). Save them as `aoe4world-buildings.json`, `aoe4world-technologies.json` and `aoe4world-upgrades.json` in `cache`. Run `node tests/generate-civilisation-data.js $game cache` and save its stdout as UTF-8 in `assets/scar/helpers/ags_civilisation_data.scar`. Update the roster and check the age groups if a newer patch adds a race or changes its progression.

## Latest verified build

On Windows Steam `17.1.12465`, the Editor packaged and installed `1.0.2`. The 2,154,528-byte archive has SHA-256 `28560dd31dd9678c48c2ae88d2a5324f9d7f54bbbe2ed7597ddca90a6ad869aa`. All six compiled summaries match the localisation sources. The rebuilt package includes the revised Czech tribute description (localisation ID 105). The archive retains its UUID, cover, 99 SCAR scripts, and five Game Mode descriptors. The SCAR version constant is the only script change from `1.0.1`. Source and archive checks covered 103 imports, all 25 wonders, 1,900 research assignments and 189 age progression items. The mocked regression suite passed.

| Check | Result |
| --- | --- |
| Clean packaging and install | The verified `1.0.2` archive replaced the previous local package. The installed copy is the only local package and its checksum matches the build. |
| Client registration and publishing preview | The earlier `1.0.0` candidate loaded the same release UUID and all five descriptors. Mod Manager and Mod Publisher both displayed **Game Mode**. The Publisher preview showed the new cover and the versioned description. |
| Skirmish | The `1.0.0` candidate with the Sacred Site fix started on Mongolian Heights (seed `1384593990`) with one human, two AI, Religious victory, a 30-minute treaty, and 100× deposits. The log shows about 3 minutes 10 seconds of play without a SCAR fatal before the player left. Treaty expiry and the 10× deposit check remain pending. |
| Multiplayer | The consolidated live 2v2 remains pending. The [historical incident report](MULTIPLAYER-INCIDENTS.md) records the two original fatal startup paths and their exact source locations. |
| Save and restore | The mocked restore check passed. In-game save and restore remains pending. |

Actionlint 1.7.12 passed both workflows locally. The GitHub-hosted workflows can run after the branch or release tag is pushed.

The earlier 10× startup failure is documented in [compatibility](COMPATIBILITY.md#resource-deposit-evidence).

## Consolidated compatibility test

1. Install the byte-identical `1.0.2` archive on both PCs and restart both clients on `17.1.12465`. If the preview build is also installed, identify the new build by the version at the end of its summary and its cover. In a private custom lobby use **Advanced Settings** (Standard), **Dry Arabia**, **Initial Teams**, and **Tuning Pack None**. If the game blocks selection or joining with the local package, record that as the result. [Official local mod testing guide](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod)
2. Put the two humans on one team as **Scots** and **Vikings** and the two opposing AIs as **Jin Dynasty** and **Golden Horde**, where available in the picker. Use **Settled** and the default villager count. Set **600** maximum and **0** minimum population, a **3-minute treaty**, **10× deposits**, **1× gathering**, **1× starting resources**, and **Feudal Technology Age**. Turn on **Enforce Colors** to exercise the historical failure path. Select **Economic** handicaps. Give the AI slots **120%** and **150%** and leave the human slots **Disabled**.
3. On both clients, verify terrain, starting units and villager movement. Check the same unworked mine on both clients. A 4,000 base gold deposit should show `40000/4000` on the stock selection card. Check one nearby tree or berry bush as well. Build a Scots Tower House and a Viking Longhouse and confirm that usable housing rises. Record the 600 maximum from the lobby and log. Actual population above 200 is a separate observation if reached in the match.
4. Watch the AIs build, gather and train through the treaty. Try an ordinary attack order during the treaty and again at expiry. Confirm that both clients see the timer expire, teammates remain allied, opponents become hostile again, and combat proceeds. If practical, finish in the same match and record the victory outcome.
5. Record the civs, slot assignments, map seed, smoothness on both peers and any differences in deposit amounts. On failure, collect both clients' first SCAR error, `[Advanced Settings]` startup and settings messages, `warnings.log`, the matching `scarlog.txt`, and any `DataCRC*.txt`. Record the approximate match time and last successful action.

## Regression reference

Use a targeted follow-up from this matrix if the consolidated test points to a specific problem.

| Area | Procedure and expected result |
| --- | --- |
| Lobby and defaults | For every configurable game mode, cycle all three new dropdowns and start at least one game per option value. Verify each value reaches the module, labels render, and all 1× settings match the upstream baseline under the same seed and presets. Check English, Simplified and Traditional Chinese, Czech, French, and the Russian locale policy. |
| Starting resources | Compare the first settled simulation frame and the completed Nomad trickle at 1× through 20×. Use Normal with civs that start with different balances, and verify None, at least one fixed preset, and Maximum. Record actual cap behaviour for values above 100,000. Check AI and human balances and verify that 1× keeps the original Tournament Nomad grants. |
| Deposit quantity | In matching 1× and non-default games, inspect trees and other wood sources, small and large gold, stone, berries, sheep, deer, boar, shoreline fish, deep-water fish, and special deposits. Compare the first number on each selection card against its own 1× value. A 4,000-gold deposit should display `40000/4000` at 10× and `400000/4000` at 100× if the engine can represent that value. Mine a deposit past its initial size and confirm villagers continue to collect from it. Check that the harvest rate matches 1× when the other settings are at 1×. |
| Spawn, replacement and regeneration | Test sheep produced after the start, unique cattle or other harvestable livestock where applicable, and resources that activate after spawning. Transfer sheep, kill huntables, and test depleted and reseeded fish. Check that an entity is scaled only once and that infinite or regenerative mechanics follow the verified behaviour. |
| Mongol and Golden Horde | Compare raw stone, unclaimed stone near an Ovoo, and Ovoo construction, income tick rate, remaining pool, depletion and exhaustion with the baseline. Check Golden Horde-specific source mechanics independently. Record any unavoidable change in lifespan before accepting the deposit implementation. |
| Gathering and Game Rates | Measure collection before drop-off for food, wood, gold and stone, with no tech differences and fixed game speed. Test land villagers, shore fishing and boat fishing. Use Game Rates alone, Gathering alone and both (for example Game Rates 1.5×, Gathering 5×). Active gathering uses a 5× modifier with both selected. Separately measure carrying, trade, passive generation, military and economic production, construction, research, repair, movement, attack rate, and costs with only Gathering set. Verify economic handicap stacking and that military handicaps still behave as before. |
| Combined setup | Combine non-default starting, deposit and gathering multipliers in a two-player game. Expect the starting balance, per-deposit quantity and measured harvest rate to follow their respective settings. Repeat with a representative optional tuning pack. |
| Population and civilisations | Verify default cap and housing, an increased minimum and a 600 maximum. Include housing-free Mongols, Golden Horde houses, Scots Tower Houses, and Vikings' population-affecting landmarks. Remove a house and check the cap. Exercise starts, upgrades and optional settings that use civilisation blueprints. |
| Treaty and diplomacy | Use a 2v2 match with human and AI players. Confirm the AI can build, train, gather and advance during the treaty. Test manual attack commands and diplomacy controls, then verify pre-treaty pairwise relations, vision policy, and ordinary combat at expiry. Check 90- and 120-minute objective timers and run each to expiry on the same game build. |
| Sacred Sites during a treaty | Start Advanced Settings on Mongolian Heights with Religious victory enabled. The original crash occurred with 30 minutes, 100× deposits and three players. A short treaty also checks that capture stays disabled during peace and site progress resumes afterwards. Check the same transition in City States. |
| Save and restore | Where the client supports saves, save after partial depletion and before treaty expiry. Reload twice, then spawn a fresh resource entity. Check remaining quantities, player stockpiles, capped population, active modifiers and the treaty timer before and after. Confirm old nodes retain their remaining amounts and new nodes scale once. |
| Large map and synchronisation | Run two-player multiplayer and an eight-slot match with land, naval and hybrid cases. Include a large map, active spawns, a 600 maximum, and high deposit and gathering multipliers. Give each client the same supported mod package and verify equal visible quantities, match progress, treaty restoration and no desync on either client. Compare stalls and log volume against baseline. |
| AGS regressions | Check victory objectives, Nomad and Scattered starts, Tournament Nomad, City States, starting and ending ages, player handicaps, diplomacy, AI takeover, and end-of-match cleanup. Verify that the published AGS and the newly identified fork can be selected independently in the same client. |

## Logs

Keep `burn.log` from the build directory. For runtime evidence, use `warnings.log` and relevant files under `LogFiles` in the active `My Games\Age of Empires IV` profile. Locate the folder under Windows Documents or OneDrive Documents. Copy the matching logs promptly after each reproduction and include its match time, selected lobby settings, expected result and observed result. For a desync, capture logs and the package checksum from each participating client.
