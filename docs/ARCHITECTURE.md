# AGS architecture

The repository contains an Essence `Extension` project. [Advanced Game Settings.aoe4mod](../Advanced%20Game%20Settings.aoe4mod) points to `assets`, a `cache` intermediate directory, a localisation database and the original mod GUID. [The burn project](../assets/_default.burnproj) packages SCAR as text and uses separate burners for reflected objects, textures, and UCS locale tables. [Mod metadata](../assets/mod.rdo) defines the title and description through localised keys.

## Match entry and settings

The five reflected [win condition descriptors](../assets/scar/winconditions/) select scripts for Standard, Nomad, Tournament Nomad, King of the Hill, and City States. RDO option sections contain the lobby controls, defaults, enum keys and labels. Each mode imports [AGS Cardinal](../assets/scar/ags_cardinal.scar). Most use shared modules. Specialised modes adjust global settings or register additional modules.

| Engine delegate | AGS delegates or role |
| --- | --- |
| `OnGameSetup` | Read lobby options with `Setup_GetWinConditionOptions`, then dispatch `SetupSettings`, `AdjustSettings` and `UpdateModuleSettings`. |
| `OnInit` and `PostInit` | Run `EarlyInitializations` and `LateInitializations`. |
| `Preset` | Run `PresetInitialize`, `PresetExecute` and `PresetFinalize`. Settlement placement happens here. |
| `PreStart` | Run `PrepareStart`. The starting resource preset writes stockpiles here. |
| `Start` | Run `OnStarting` and then `OnPlay`. Treaty timing starts in `OnPlay`. |
| `OnGameRestore` | Installed engine `core.scar` calls registered modules' restore delegates. Confirm persistence of simulation state and rule registrations before using this hook. |
| `OnGameOver` | Registered modules clean up rules, events and UI as needed. |

[Global settings](../assets/scar/ags_global_settings.scar) own the defaults and parse the RDO keys into gameplay settings. Register new modules using `Core_RegisterModule`, keep relevant import order in `ags_cardinal.scar` and disable inactive modules in `UpdateModuleSettings`. Simulation modules act on `PLAYERS` and map entities. The local player is suitable for presentation and logging that has no simulation effects.

## Existing feature boundaries

| Feature | Current path |
| --- | --- |
| Population | `ags_population_capacity.scar` applies player modifiers for minimum and maximum capacity. Standard exposes both, including 600 maximum. `ags_house_modifier.scar` adds optional extra housing capacity by tracking house creation and loss. City States sets its own limits. |
| Gathering and other rates | `ags_game_rates.scar` uses per-player entity-type modifiers for food, wood, gold, stone, production, construction and repair. `ags_handicaps.scar` also has a separate economic modifier for gathering, carry capacity and trade. |
| Starting stockpiles | `ags_starting_resources.scar` writes preset amounts for the four stockpiles. Normal skips that module and keeps the game's start values. Nomad settlement captures those values for its starting trickle. Tournament balance grants starting bonuses in `OnStarting`. |
| Treaty | `ags_treaty.scar` sets the timer, calls diplomacy to back up directed relations and ally players, and restores saved relations at expiry. The treaty uses the simulation timer and a one-second update rule. |
| AI | `ags_ai.scar` handles existing takeover and match-specific adjustments. Player-scoped economic and population modules use the shared player list. |

## Localisation and fork identity

The `.locdb` declares locales, while its companion CSVs hold numeric keys and text. The editor uses the database's filename when resolving companions. The baseline archive contains English, Czech, French, Simplified Chinese, and an effectively empty Traditional Chinese table. The Traditional Chinese CSV has a different basename and the Russian CSV is absent from the locale list.

A fork identity change should update the `.aoe4mod` GUID, archive `NiceName` and name, mod and mode display strings, AGS-owned `m_modPart0` through `m_modPart3` values in RDOs, and AGS-owned `$guid:key` SCAR references. Keep base-game string IDs and existing AGS numeric keys. When changing the localisation basename, rename the database and its companions together and update the descriptor. Validate all AGS-owned keys and links between reflected objects, and verify both mods in the same client before calling the identity migration complete.
