# Civilisation coverage on 17.1.12465

This matrix records data and mocked gameplay coverage. Every row has a verified capital and secondary Town Center, starter villager, scout, king, dock, and victory wonder. Standard starts preserve the map's prefab. Nomad, Scattered, Fortified and Regicide use the relevant civilisation blueprint when placing their extra assets. Production, defensive and religious lookups use the current game's civilisation/type resolver with explicit overrides where needed. City States uses its own themed neutral city roster.

All rows use the same shared conquest, annihilation, sacred-site, wonder, team-solidarity, resource, treaty, and slot-handicap modules. The counts show the player-level Technology Age preset through Imperial. Ending Age can limit the listed age-up mechanism. A 600 maximum can be applied to each faction at match setup. The faction's existing housing, pop cost, and later cap bonuses are accounted for by the engine. The combined in-engine 2v2 check is pending. [Official civilisation roster](https://www.ageofempires.com/civilizations/)

| Civilisation | Installed race key | Starting blueprint suffix | Age path / preset grants | Housing, economy and optional blueprint notes |
| --- | --- | --- | --- | --- |
| Abbasid Dynasty | `abbasid` | `abb` | House of Wisdom wings / 78 | Standard housing. The Administrative Wing uses the historical Trade Wing IDs. Its choice-based progression stays with the game. |
| Chinese | `chinese` | `chi` | Landmarks / 75 | Village and dynasty housing retain their faction behaviour. Dynasty activation stays with construction. |
| Delhi Sultanate | `sultanate` | `sul` | Landmarks / 75 | Delhi's own research IDs supply the preset. Scholars and normal free research continue through the game. |
| English | `english` | `eng` | Landmarks / 74 | Westminster Palace is also a secondary TC for the landmark restriction. |
| French | `french` | `fre` | Landmarks / 72 | Market and Dock trade switches use the 17.1 behaviour. |
| Holy Roman Empire | `hre` | `hre` | Landmarks / 79 | One research profile. Palace of Swabia is a TC landmark. Retains Prelate start behaviour. |
| Malians | `malian` | `mal` | Landmarks / 77 | Cattle as finite huntable food qualify when tagged `animal_gatherable`. Pasture and Pit Mine passive income use the game. The Malian TC landmark qualifies for the corresponding TC restriction. |
| Mongols | `mongol` | `mon` | Landmarks / 110 | Packed capital and moving buildings use Mongol types. Housing-free cap treatment is explicit. The Ovoo building is excluded. Raw stone linked to an Ovoo can last longer. |
| Ottomans | `ottoman` | `ott` | Landmarks / 70 | Uses real landmark blueprints. Military School income and production use the game. |
| Rus | `rus` | `rus` | Landmarks / 75 | Wooden Fort and Warrior Monk retain faction types. Hunting Cabin passive income is outside deposit scaling. |
| Byzantines | `byzantine` | `byz` | Landmarks / 68 | Olive Oil conversion and mercenary contracts stay in the game. Removed the stale Westminster Palace mapping. |
| Japanese | `japanese` | `jpn` | Landmarks / 76 | Farmhouse housing, Forge and religious alternatives use the current blueprints. The preset leaves Shinto/Buddhist landmark choices to the player. |
| Ayyubids | `abbasid_ha_01` | `abb_ha_01` | House of Wisdom wing choices / 73 | Uses the playable race rather than the separately installed campaign faction. The Camel Healer is an explicit religious lookup. |
| Jeanne d'Arc | `french_ha_01` | `fre_ha_01` | Landmarks / 74 | Hero choices stay in gameplay. Market/Dock control trade resources with the retail hotfix. |
| Order of the Dragon | `hre_ha_01` | `hre_ha_01` | Landmarks / 76 | Preset uses the variant's actual technologies. Gilded unit population costs stay in the game. Palace of Swabia is included as a TC landmark. |
| Zhu Xi's Legacy | `chinese_ha_01` | `chi_ha_01` | Landmarks / 71 | Variant-specific landmarks and dynasty succession. |
| House of Lancaster | `lancaster` | `lan` | Landmarks / 75 | Uses Lancaster's tree. Shared identifiers apply only where the tree lists them for Lancaster. Manor income uses the game. |
| Knights Templar | `templar` | `tem` | Commandery research / 75 | Branch selections remain in gameplay. Destructible Fortresses use the `mortal_landmark` tag for Conquest. |
| Golden Horde | `mongol_ha_gol` | `mon_ha_gol` | Golden Tent upgrades / 71 | A fixed capital and `building_house_mon_ha_gol` housing. Stockyard, tribute and edict income stay in the game. |
| Macedonian Dynasty | `byzantine_ha_mac` | `byz_ha_mac` | Landmarks / 96 | Silver is outside the four starting-resource and gathering factors. Faction conversions and income follow the game. |
| Sengoku Daimyo | `japanese_ha_sen` | `jpn_ha_sen` | Landmarks / 81 | Uses Sengoku-specific landmarks and research. The exported tree provides no standard Market for Early Market, and the generic resolver can skip it. |
| Tughlaq Dynasty | `sultanate_ha_tug` | `sul_ha_tug` | Landmarks / 56 | Native Worker Elephant production and labour remain intact. The game applies worker harvest modifiers where supported by the underlying gatherer blueprint. |
| Jin Dynasty | `jin_dynasty` | `jin` | Landmarks / 77 | Verified market and TC IDs end in `_2_jin`. Keeps prefab workers, including alternatives. Cultivated tributary farms and fish stay outside the finite-deposit factor. |
| Scots | `scots` | `sco` | Highland and Lowland landmarks / 81 | `building_defense_tower_house_sco` adds housing and receives the optional house bonus. The normal house uses `building_house_control_sco`. Fishponds and Highland Cattle grazing keep their faction behaviour. |
| Vikings | `vikings` | `vik` | Landmarks / 65 | `building_longhouse_vik` carries `house` and `scar_house`. Longhouse attachments, automatic research, Sagas and the faction's separate villager recruitment capacity keep their game rules. Later maximum-cap bonuses stack with the AGS setup modifier. |

## Raiders of the North identifiers

| Role | Scots | Vikings |
| --- | --- | --- |
| Capital and secondary TC | `building_town_center_capital_sco`, `building_town_center_sco` | `building_town_center_capital_vik`, `building_town_center_vik` |
| Start, scout, king | `unit_villager_1_sco`, `unit_scout_1_sco`, `unit_king_1_sco` | `unit_villager_1_vik`, `unit_scout_1_vik`, `unit_king_1_vik` |
| Wonder | `building_wonder_guardian_of_scotland_sco` | `building_wonder_age4_dreki_stave_church_vik` |
| Sample verified Feudal or Castle research | `upgrade_lochaber_axes_sco`, `upgrade_wallace_rally_sco` | `upgrade_infantry_ulfberht_swords_vik`, `upgrade_infantry_hail_of_arrows_vik` |
| Branch mechanics left to gameplay | Mustering summons and landmark construction | Longhouse attachments, Sagas and landmark research such as Folkekirken |

[Scots game guide](https://www.ageofempires.com/games/age-of-empires-iv/civilizations/scots/) · [Vikings game guide](https://www.ageofempires.com/games/age-of-empires-iv/civilizations/vikings/)

The playable data lives in [ags_civilisation_data.scar](../assets/scar/helpers/ags_civilisation_data.scar). The roster excludes `rogue_neutral`, observers and separately stored campaign races such as `ayyubid_cmp`. A future faction can still use available engine blueprint tags. Its Technology Age preset and explicit age-lock items require verified data. An unresolved optional lookup emits a diagnostic or skips the affected operation.

Age and producer metadata come from the December 7 export for 17.1.12388, pinned at `4152ba70724e8561c919032e6f0d3c5fbbd26c59`. Every emitted blueprint is cross-checked against the 17.1.12465 installation. SCAR exposes grant and availability setters. The installed references supply no general API to enumerate all faction research and evaluate arbitrary prerequisites. The generated preset includes verified ordinary player research and unit improvements and leaves mutually exclusive faction choices, summons, emplacements, landmark-only research, House of Wisdom and Golden Tent branch choices, and per-building upgrades to the normal rules. Starting Age grants generic age tiers. It leaves landmark selection and branch rewards to gameplay. [AoE4 World source snapshot](https://github.com/aoe4world/data/tree/4152ba70724e8561c919032e6f0d3c5fbbd26c59)
