# Advanced Settings

![Advanced Settings cover](assets/mod.png)

Advanced Settings is a custom Game Mode for Age of Empires IV, maintained by **R4g3D**. It extends skirmishes and custom lobbies with configurable starts, victory conditions, economy, population, diplomacy, and team rules. The first public release candidate targets Windows Steam game build **17.1.12465**.

## Features

| Area | Options |
| --- | --- |
| Economy and population | Maximum population up to **600** in Standard, a configurable minimum, and optional additional housing. Use separate multipliers for starting stockpiles and active gathering, from **1× to 20×**, and for finite natural deposits, from **1× to 100×**, including **10×**. |
| Starts and progression | Settled, fortified, nomadic, and scattered starts where available. Configure starting villagers, scouts, keeps, ages and technology grants. Standard preserves the civilisation’s normal starting units by default. Optional early Market, Dock or Town Center restrictions, double worker production, treasures and tree bombardment. |
| Victory | Configure Conquest targets, Annihilation, Sacred Sites, Wonder, Regicide, Score, and team rules. Options include wonder cost scaling, empowered kings, and team solidarity. |
| Teams and AI | Starting treaties with automatic expiry, including 90- and 120-minute options in Standard and King of the Hill. Optional diplomacy, tributes, team vision, team balance, AI takeover and slot-based economic or military handicaps. Assign handicaps to the AI slots when playing cooperatively against AI. |
| Match controls | Map vision, score visibility, unit and game rates, simulation speed, and other lobby controls where exposed. |

**Standard** offers the widest range of options. **Nomad** adds scattered starts and an optional scout, **Tournament Nomad** uses The Nomadic Clash presets, **King of the Hill** focuses on the central site, and **City States** uses its neutral-city objective and a fixed 150 population limit. Tournament Nomad retains its fixed economy. [Lobby and SCAR architecture](docs/ARCHITECTURE.md)

## Install and play

After the official listing goes live, open **Mods → Browse Mods** in Age of Empires IV, search for **Advanced Settings** by **R4g3D**, and subscribe. In a skirmish or custom lobby use **Game Setup → Change** to select the mode. The [publishing guide](docs/PUBLISHING.md) tracks the listing status. Preview builds are available by building and installing the project locally. [Official mod installation and use guide](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)

## Civilisations and multiplayer

The checked-in compatibility data cover the **25 playable civilisations** through **Raiders of the North**, including all variants from The Sultans Ascend, Knights of Cross and Rose, Dynasties of the East, and Yue Fei’s Legacy. The game controls DLC ownership. The automated checks cover the roster, starting blueprints, kings, wonders, and age data. Technology Age grants verified ordinary research. Landmark choices, summons and per-building upgrades remain part of normal gameplay. [Civilisation and DLC matrix](docs/CIVILISATIONS.md) · [Patch analysis](docs/GAME-PATCHES.md)

The fork fixes a confirmed fatal startup error with the earlier 10× deposit option and hardens shared startup, observer presentation, and treaty restoration. The local build and mocked 2v2 pass. Live two-human versus two-AI play, client synchronisation, and tuning-pack combinations still need runtime evidence. AI planning and training above 200 are controlled by the game. [Compatibility and known limits](docs/COMPATIBILITY.md) · [Single multiplayer smoke test](docs/TESTING.md#consolidated-compatibility-test)

## Build, contribute or report a problem

Open `Advanced Settings.aoe4mod` in the official Windows Content Editor and use **Build → Build Mod**, or use the repository’s build script. Use the [build guide](docs/BUILDING.md), [contributing guide](CONTRIBUTING.md), and [release checklist](docs/RELEASING.md).

For a bug report, record the game build, mod version, civilisation and team slots, mode, map, tuning pack, and relevant settings. For a multiplayer crash, include both clients’ first SCAR error and the package checksum. Review logs for personal information before attaching them. [Open an issue](https://github.com/R4g3D/AOE4-AdvancedSettings/issues/new/choose) · [Troubleshooting](docs/TROUBLESHOOTING.md)

## Credits and licence

- **Woprok** created and developed the original Advanced Game Settings game modes and lobby scripting. [Original repository](https://github.com/Woprok/AOE4-AdvancedGameSettings)
- **Joshua Sachtleben** maintained a reference fork with subsequent updates and civilisation compatibility work. Selected verified starting blueprints and community fixes informed this release. [Reference repository](https://github.com/joshuasachtleben/AOE4-AdvancedGameSettings)
- **R4g3D** maintains Advanced Settings. This fork adds expanded resource controls, longer treaties, current-game compatibility fixes, packaging, and release tooling. [Advanced Settings repository](https://github.com/R4g3D/AOE4-AdvancedSettings)

Existing contributor and Relic notices are retained. The source is distributed under [GNU GPL version 3](LICENSE.md), and a released package’s corresponding source is provided through its GitHub tag. Advanced Settings is independently maintained. [Asset provenance and contributor guidance](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)
