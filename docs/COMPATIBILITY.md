# Compatibility

Advanced Settings `1.0.0` built and installed on Windows Steam build `17.1.12465`, the December 8, 2026 hotfix. The client loaded the release UUID and all five Game Mode descriptors. The current package has passed automated checks and awaits a live 2v2. Older game versions, console builds, and save or replay behaviour require individual validation. [Official patch notes](https://www.ageofempires.com/news/age-of-empires-iv-17-1-12388/) · [Publisher category preflight](PUBLISHING.md#verify-the-game-mode-category)

The [civilisation matrix](CIVILISATIONS.md) covers all 25 playable factions and the [game patch review](GAME-PATCHES.md) records the external and installed evidence. House of Lancaster, Knights Templar, Golden Horde, Macedonian Dynasty, Sengoku Daimyo, Tughlaq Dynasty, Jin Dynasty, Scots and Vikings all have current starting profiles, age items, research presets and verified wonder blueprints. A game-mode age ceiling uses verified landmark and upgrade IDs and the native maximum-age state. Unknown factions can use the stock type resolver where it has data. Optional research grants and explicit ceilings beyond the built-in state need a verified profile.

Slot colour maintenance now uses `Game_SetPlayerColour`, the replacement for both deprecated setters in the installed SCAR reference. Multiplayer slot colour presentation still needs verification. The treaty and diplomacy path already reads relationships through `Player_ObserveRelationship`.

## Resource deposit evidence

The shipped scripts use the remaining-deposit getter and setter for gold, berries, and other deposits. They use `World_GetAllEntities` in Standard and `GE_EntitySpawn` in scripted modes. The retail client on `17.1.12465` passed `nil` for `GE_ResourceEnabled` despite listing it in the installed reference. Registration stopped `OnPlay` before the initial deposit scan. The engine retried the partially completed startup and Annihilation then reported duplicate event registrations. The deposit module now registers only spawn and animal death events and can still scale existing resources in its initial scan.

Representative game blueprints for trees, gold, stone, berries, sheep, deer, reindeer, boar, fish and meteorites carry `resource_deposit_ext`. The mod scales eligible `resource` and `animal_gatherable` entities once per ID and excludes farms, Scots Fishponds, Jin tributary fish, Ovoos, and pickups. Highland Cattle grazing uses its own gatherer mechanics. Rescan, restore and event re-entry are covered by mocks. Creature event timing, seasonal reseeding, storage limits at 100×, and tuning-pack interactions need live evidence.

The stock PC selection card binds its two numbers to the deposit’s remaining and initial amounts. The **Advanced Settings** lobby multiplier uses `Entity_SetRemainingResourceDepositAmount` on spawned entities, so a deposit with an initial amount of 1,200 can display `120000/1200` at 100×. The selection card confirms the amount displayed. Mining past the initial amount remains a separate live check.

The installed **600 Pop 100K Resource Limit** mod is a tuning pack. Its gold and stone blueprint overrides set `resource_deposit_ext.initial_amount` to 100,000. A fresh node therefore shows `100000/100000`, as confirmed in the local match screenshot. The official Attribute Editor exposes this field with a schema maximum of 100,000. This is a fixed blueprint setting, while the Game Mode option scales the remaining quantity at runtime. The installed SCAR reference documents no setter for the initial amount. The shipped `resource_contained_amount_*` entity modifiers are registered for the resource types, but the shipped examples do not establish that they update the selection card’s initial amount. [Official Attribute Editor guide](https://support.ageofempires.com/hc/en-us/articles/7363714186516-Attribute-Editor-Guide)

The locally installed **Res x100** tuning pack contains 88 RGD overrides, including replacements for gold, stone, berries, sheep, deer, and shoreline and deep-water fish deposit blueprints. Community reports describe similar tuning packs, including More Resources 2.0 and Bigger Resources. A tuning pack can override selected deposit blueprints and may compete with other attribute overrides. A crafted map applies only to its own placed resources. Advanced Settings uses the game-mode SCAR APIs, so these alternatives remain available if a specific resource proves incompatible. [Community examples](https://www.reddit.com/r/aoe4/comments/z2nw3g) · [Official Attribute Editor guide](https://support.ageofempires.com/hc/en-us/articles/7363714186516-Attribute-Editor-Guide) · [AOEMods.Essence archive and RGD tools](https://github.com/aoemods/AOEMods.Essence)

## Sacred Sites during a treaty

On Windows Steam `17.1.12465`, the original local `1.0.0` candidate paused a Mongolian Heights skirmish (seed `444236708`, one human and two AI, Religious enabled, 30-minute treaty, 100× deposits). The first fatal in `warnings.log` was at 22:19:58 on December 26, 2026, about 1.3 seconds after mission start. Resuming immediately produced the same error.

> Player_GetStrategicPointCaptureProgress called with an entity that is not a strategic point

The stack points to `AGS_Religious_UpdateSacredSiteObjectives` at line 217 of the original candidate's `ags_religious.scar`, called by `AGS_Religious_OnTimerTick` at line 124. The treaty starts before the Religious module's `OnPlay` delegate. That delegate disables site capture, but the scheduled objective update still asks the engine for progress. The stack identifies a Sacred Site query. The log does not identify which entity the engine rejected or establish that deposits scaled correctly.

The Religious and City States victory modules now suspend site updates and capture events during the treaty, filter their initial site lists to strategic points, and validate the live entity before querying capture progress. The mock regression checks treaty startup, expiry, and missing or changed entity handles. In the local Mongolian Heights retest (seed `1384593990`), the patched candidate ran for about 3 minutes 10 seconds with Religious victory, a 30-minute treaty, and 100× deposits before the player left. The log contains no SCAR fatal during that match. Live treaty expiry and the later capture path remain pending.

## Limits to verify in a match

- **Deposits.** An Ovoo building is excluded from direct scaling. A raw stone pool linked by an Ovoo can last longer after scaling. The multiplier writes the amount once and leaves regeneration rules to the game. If the game later resets a pool to its base amount, the module does not reapply the multiplier to that entity. A restored match resumes event handling only when its deposit history is available. This protects previously scaled nodes if a restore lacks that history.
- **Gathering.** A value above 1× supplies the active harvest factor when Game Rates is also enabled. Existing economic handicaps can add their own modifiers. Fixed carry capacity and travel time can limit delivery rates. Test fishing and unique gatherers, and measure trade and passive income independently.
- **Starting balances.** Normal reads civilisation stockpiles at `PrepareStart`. AGS presets write their usual amounts before scaling. Awards issued by the game after that phase depend on the originating mechanic. High starting amounts need runtime verification against engine limits.
- **Tuning packs.** The deposit multiplier reads the amount present at initialisation or spawn. A tuning pack that increases that amount may therefore produce a combined increase. Verify engine limits and effect stacking before using both at high values.
- **Treaty and scale.** Standard and King of the Hill expose the two longer timers, using the existing relationship backup and restoration path. AI development, actual combat at expiry, large maps, two- and eight-player synchronisation, and civilisations across the full roster remain in the [test matrix](TESTING.md).

## Community integration

The Woprok and Joshua source histories diverge after `f86413b`, already in this repository. The following changes were reviewed against the current working tree and the installed game archives.

| Source | Integration |
| --- | --- |
| [Woprok PR 123](https://github.com/Woprok/AOE4-AdvancedGameSettings/pull/123) | The merge and its earlier civilisation mappings are already in the local history. |
| [Joshua `6e592719`](https://github.com/joshuasachtleben/AOE4-AdvancedGameSettings/commit/6e592719), [`c8e5babf`](https://github.com/joshuasachtleben/AOE4-AdvancedGameSettings/commit/c8e5babf), [`b604d462`](https://github.com/joshuasachtleben/AOE4-AdvancedGameSettings/commit/b604d462) | Incorporated verified starting blueprint names and selected City States themes. The local roster uses the installed Jin race key `jin_dynasty` and adds the subsequent Raiders of the North factions. Verified faction-specific research replaces the reference's shared table and empty profiles. The local colour setter already guards missing slots and uses the current API. |
| [Woprok PR 132](https://github.com/Woprok/AOE4-AdvancedGameSettings/pull/132), [Joshua PR 4](https://github.com/joshuasachtleben/AOE4-AdvancedGameSettings/pull/4) | Adopted the objective popup arity fix. The installed game calls `Obj_CreatePopup` with an empty template override to keep the original template. The community patch uses a state string in that position. Treaty expiration restores relations before presentation, and team vision refreshes after the relationship restore. |

The settled-start player loop defines `player_civ` and passes it to static and packed Town Center and squad spawns. Standard keeps prefab units at the default count. These fixes predate `0.1.2-dev` and are retained.

[Issue 130](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/130) captures the popup stack during treaty expiry and victory. [Issues 115](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/115) and [124](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/124) associate failed starts or rendering with DLC civilisations and Regicide. [Issues 133](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/133), [131](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/131), [120](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/120) and [101](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/101) describe similar symptoms without a conclusive startup stack. [Issue 103](https://github.com/Woprok/AOE4-AdvancedGameSettings/issues/103) was attributed to an older house population implementation. The current code now uses one world entity ID for tracking and removing house modifiers.

The ddietz89 fork independently uses the `jin_dynasty` table key and retains the local-only AI assignment guard. Its Jin constant still uses `jin`, and its objective helper uses the same state-string override as PR 132. The installed game’s race data and popup examples informed the choices here. [ddietz89 fork](https://github.com/ddietz89/AOE4-AdvancedGameSettings-main)

## Multiplayer investigation

The earlier local 10× crash is confirmed and the failing `GE_ResourceEnabled` registration is gone. The later Annihilation errors followed the interrupted startup. The historical 2v2 logs for the original mod show a Jin Dynasty squad lookup crash and a separate colour-enforcement crash during `OnInit`. The colour crash occurred with and without Res x100, and interrupted startup before prefab and normal presentation setup. The older package also fails reflection checks on this client. The local `1.0.0` package loaded in the menus. Both original SCAR defects are covered by the current automated checks. [Historical logs and source analysis](MULTIPLAYER-INCIDENTS.md)

The current code snapshots all directed treaty relationships before changing any, restores them before running expiry UI, and keeps team membership separate. Sacred-site capture honours a treaty already active at match start. Match outcomes no longer depend on a local player record existing to display an objective. World entities and simulation players drive deposits and neutral terrain queries. Existing custom starts use the game's `World_GetRand`. AI homebase reassignment remains limited to local matches because `AIPlayer_GetLocalFromPlayer` addresses the local AI instance. Team handicap settings target configured slots. Assign values only to AI slots when the desired effect is AI-only.

Optional AI choices remain governed by the game's AI. A 600 maximum modifier applies to both humans and AI. AI attempts to train past 200, combat restrictions for particular special abilities, new religious and wonder endgame paths, and housing after tech, transfer, packing, or restore still require engine validation. Multiplayer distribution of a local unsigned package is also unverified. [Single 2v2 test](TESTING.md#consolidated-compatibility-test)

The Content Editor CLI can package the game mode. It does not exercise live SCAR event registration or simulate a multiplayer session. The official live debugging workflow uses the `-dev` client and SCAR console. [Script Debugging](https://support.ageofempires.com/hc/en-us/articles/55101334665236-Script-Debugging)

## Changed source areas

| Source | Purpose |
| --- | --- |
| `helpers/ags_civilisation_data.scar`, `helpers/ags_blueprints.scar` | Centralise playable data, repair explicit overrides, and guard optional lookups. |
| `gameplay/ags_technology_age.scar`, `ags_starting_age.scar`, `ags_ending_age.scar`, `ags_town_center_restrictions.scar` | Use faction-specific research and real age-gate blueprints. Keep lobby age and TC restrictions independent. |
| `gameplay/ags_population_capacity.scar`, `ags_house_modifier.scar`, `ags_team_balance.scar`, `ags_wonder_scale_cost.scar` | Use engine cap and cost values, recognise Scots housing, preserve housing-free modifiers, and keep wonder cost proportions. |
| `gameplay/ags_resource_deposits.scar`, `ags_handicaps.scar`, `ags_cardinal.scar` | Validate resource handles, protect cultivated pools, guard duplicate deposits, and log startup settings and selected handicap slots. |
| `conditions/`, `coreconditions/`, `diplomacy/`, `helpers/ags_teams.scar` | Harden victory tracking, directed treaty restoration, observer handling, and sacred-site lifecycle. |
| `tests/` | Check the installed archive and imports, regenerate pinned data, and exercise regressions including the 2v2 simulation. |
