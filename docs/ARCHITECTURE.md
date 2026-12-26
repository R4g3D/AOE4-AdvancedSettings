# AGS architecture

The repository contains an Essence `Extension` project. [Advanced Settings.aoe4mod](../Advanced%20Settings.aoe4mod) points to `assets`, a `cache` intermediate directory, a localisation database and the Advanced Settings GUID. [The burn project](../assets/_default.burnproj) packages SCAR as text and uses separate burners for reflected objects, textures, and UCS locale tables. [Mod metadata](../assets/mod.rdo) defines the title and description through localised keys.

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
| Population | `ags_population_capacity.scar` reads the live cap and applies the requested maximum and free housing allowance once. Mongols keep their housing-free rule, with the existing City States reset. `ags_house_modifier.scar` tracks optional extra housing by entity ID. Standard exposes 600 maximum. |
| Gathering and other rates | `ags_game_rates.scar` applies one harvest factor per resource and entity type. The gathering multiplier takes precedence above 1×. `ags_handicaps.scar` has separate economic modifiers for gathering, carry capacity and trade. |
| Starting stockpiles | `ags_starting_resources.scar` writes the selected preset, then scales the four live stockpiles before Nomad settlement captures them for its starting trickle. Normal takes its amounts from the game. Tournament balance grants starting bonuses in `OnStarting`. |
| Deposits | `ags_resource_deposits.scar` scans once at `OnPlay` when enabled and then handles entity spawn and harvestable-animal death events. Eligibility follows game types, with exclusions for cultivated sources and faction tokens. A simulation table keyed by entity ID prevents repeated application. Restore resumes event processing when that history is available. |
| Treaty | `ags_treaty.scar` sets the timer, calls diplomacy to back up directed relations and ally players, and restores saved relations at expiry. The treaty uses the simulation timer and a one-second update rule. |
| AI | `ags_ai.scar` handles existing takeover and match-specific adjustments. Player-scoped economic and population modules use the shared player list. |
| Civilisation data | `ags_civilisation_data.scar` supplies verified starts, wonder identities, research grants and age progression items. `ags_blueprints.scar` uses the table, explicit overrides, and the stock civilisation/type cache. The lobby age options apply only their selected ages. |

Standard’s default villager option preserves the map prefab. Explicit counts use the first spawned villager’s blueprint when there is one, and select squads before deleting them. Other starting assets stay in place for a normal prefab start. City States and tree bombardment look up nearby neutral entities independently of the viewing client.

## Localisation and fork identity

The `.locdb` declares locales, while its companion CSVs hold numeric keys and text. The editor uses the database's filename when resolving companions. Advanced Settings registers English, Czech, French, Simplified Chinese, Traditional Chinese and Russian.

The project GUID, archive `NiceName`, RDO localisation GUID parts and SCAR `$guid:key` references all use the fork identity. The lobby keeps existing option keys and AGS numeric localisation IDs. The static project test checks the archive GUID, lobby options, and localisation references.
