# Historical multiplayer incident analysis

The December 26, 2026 logs captured the original published **Advanced Game Settings**, subscription `55544`, on Steam `17.1.12465.0`. The supplied copy contains one client’s `warnings.log`, eight matching load-checksum dumps and map-generation records, older shutdown logs, and the original SGA. The warnings log records local lobby hosting and both peers’ load acknowledgements. It contains no separate non-host SCAR trace. Original source line numbers below refer to the scripts inside the supplied SGA.

## Match sequence

| Mission start | Configuration | First in-match failure | Checksum evidence |
| --- | --- | --- | --- |
| 17:58:17 | AGS and Res x100. Humans Jin Dynasty and English, AI Rus and Chinese. | 17:58:17.772, blueprint lookup nil dereference. | Both peers `130009db`, matching `DataCRC002.txt`. |
| 18:02:18 | AGS and Res x100. Humans Japanese and English, AI Order of the Dragon and HRE. | 18:02:19.149, nil colour slot. | Both peers `a8178c08`, matching `DataCRC003.txt`. |
| 18:03:41 | AGS alone, one human and one AI. | Neither fatal appears before the player leaves approximately six seconds later. | One peer `24683d41`, matching `DataCRC004.txt`. |
| 18:07:56 | AGS alone. Humans Japanese and English, AI Knights Templar and HRE. | 18:07:56.758, nil colour slot. | Both peers `fe43c460`, matching `DataCRC005.txt`. |
| 18:10:34 | AGS alone. Humans Japanese and English, AI HRE and Rus. | 18:10:34.851, nil colour slot. | Both peers `ea0d4e6c`, matching `DataCRC006.txt`. |
| 18:18:27 | Stock Standard, separate 600 Pop 100K Resource Limit pack, two humans and three AI. | The session runs until 20:09 without either fatal. | Both peers `fd73e12e`, matching `DataCRC007.txt`. |

The four failed 2v2 attempts use distinct map seeds and their map-generation records report completed generation, grass, atmosphere and impass processing. Lua loaded and both stations acknowledged the same load checksum within each match before the mission began. The checksums establish agreement at load. The logs provide no comparison of each peer’s later SCAR or rendering state. There is no reported desync before the four fatals.

## Confirmed SCAR defects

### Jin Dynasty squad lookup

- **Original error** — `data+4:scar\helpers\ags_blueprints.scar:882: attempt to index a nil value (field '?')`. It is the first match fatal at warnings lines 3858–3862.
- **Original path** — `helpers/ags_blueprints.scar:881–882`, `AGS_GetCivilizationUnit`. It evaluates `AGS_ENTITY_TABLE[player_civ][bp_type]` directly. The original table has no `jin_dynasty` row. The Jin human is the only race in that session missing from that table. The log omits a caller stack, so it cannot identify the requested squad or responsible starting option.
- **Current fix** — [AGS_GetCivilizationUnit](../assets/scar/helpers/ags_blueprints.scar) checks a verified playable profile, optional overrides and the stock resolver. The Jin profile supplies the exact villager, scout and king. An unresolved optional lookup can return nil safely. Replaying the original lookup with `jin_dynasty` in Lua reproduces the exact line and message. The current test checks the Jin lookup and an unknown faction.
- **Confidence and retest** — Confirmed script defect and matching input. The exact original caller is unknown. The live 2v2 still needs to demonstrate that the new package completes startup.

### Colour enforcement during OnInit

- **Original error** — `Invalid parameter 2 (type expected=unsigned long long, received=nil) in function Game_SetPlayerSlotColour`. The first occurrences are warnings lines 4634, 6101 and 6885. The repeated copies print the same error and stack after logging a simulation pause.
- **Original path** — Installed `Core.scar:153` calls `OnInit` → original `ags_cardinal.scar:35` dispatches `EarlyInitializations` → `ags_color_maintainer.scar:55` calls `AGS_ColorMaintainer_RefreshSlots` → line 106 passes the saved slot to `AGS_ColorMaintainer_ForceColor` → line 112 calls the native setter. Line 93 derives the slot from a hard-coded map of UI colour strings. An unrecognised colour produces nil. The precise original colour and which player supplied it were unlogged.
- **Startup impact** — The AGS delegate calls `UI_AllTerritoryHide` before the failure. Core calls `PostInit`, `Prefab_InitAll`, `Preset`, `InitComplete` and the normal match presentation later. The fatal aborts that initialisation pass during `OnInit`. That sequence and the recorded pause explain why a match can appear partly started and respond inconsistently to orders. The rendering path that produced the exact blue view is unconfirmed.
- **Current fix** — The fork already checks for a slot and uses `Game_SetPlayerColour`, the documented replacement for both deprecated setters. [The additional hardening](../assets/scar/gameplay/ags_color_maintainer.scar) handles missing palette results, normalises known colour strings, and logs which slot retains the game-assigned colour. Mocking an unknown colour reproduces the nil setter argument in the supplied original script. The current regression covers valid colours, unknown and missing colours, and a refresh after elimination.
- **Confidence and retest** — Confirmed cause of the startup abort in both tuning-pack configurations and with the original ten civilisations alone in the last attempt. High confidence it contributed to the incomplete world symptoms. The visual result and client-to-client behaviour need live evidence.

## Other errors and warnings

| Original evidence | Affected path and interpretation | Current status |
| --- | --- | --- |
| `Type checksum mismatch for executable type checksum ... against baked object checksum ...` at warnings 3042–3088 | Native loader while reflecting the original `info:mod.bin` and all five `data:scar/winconditions/ags_*.bin` files. No SCAR source line. The historical client later listed the same mode files and reached Lua startup. There are separate reflection warnings for other installed extensions. | Confirmed packaging incompatibility in the old build. The current official Editor emits matching descriptors for this game version and the release UUID loaded all five in Mod Manager. The historical reflection warnings do not account for the later Lua stacks. |
| `Failed during load of [info+5:mod.bin]` and its checksum mismatch, warnings 3291–3292 | The preceding archive entry at 3290 identifies **Res x100**. The exact local copy of subscription `56787` contains 88 RGD files and zero SCAR files. It has no race, upgrade or WinCondition overrides. | Confirmed stale pack metadata. Its attribute layer loaded in the recorded matches and both peers reached mission start. The two script failures are independently accounted for. The current game mode can multiply an already enlarged deposit if both systems are enabled. That combination still needs a separate check if it becomes relevant. |
| `MapGen - Failed to place balanced contested resource fish_river!`, comparable shore fish, sheep, berry and stone messages, and partial `wood_scattered_low_1` placement | Native map placement and fallback paths. The same kinds of messages appear in the no-pack attempts and in the later running stock Standard game. Generation completes in the corresponding map reports. | No confirmed mod defect. These messages are relevant to individual resource placement. They provide no evidence of global terrain generation failure. |
| `FILESYSTEM -- filepath failure, missing alias '.bin'` and `'.prefabdata'` | Engine lookup during generated-map loading. The same pattern appears in the stock control. No reported missing terrain or unit blueprint preceded the fatal. | No confirmed mod defect. Current identifier checks use the installed attribute archive. |
| `WorldwideUpdateAdvertisementAsync`, self-packet rejections, and lobby removal warnings | Lobby advertisement and teardown. The sessions still reach matching load acknowledgements and mission start. | No confirmed mod defect. The `network abort` and peer-disconnection messages in the failed attempts follow the fatal and leave actions. |
| `WSAEHOSTUNREACH: host unreachable` | Native socket warnings at 19:22, during the later stock Standard session. The older `unhandled` files largely show shutdown jobs flushed. | Outside the failed AGS startup window. No gameplay patch indicated. |

The previous fork-only 10× failure involving `GE_ResourceEnabled` is a separate incident. It remains covered by the deposit regression tests. [Resource compatibility](COMPATIBILITY.md#resource-deposit-evidence)

## Validation status

The matching checksum pairs, original SGA, and Lua reproductions identify the two startup defects without another multiplayer match. Remaining evidence is a clean live 2v2 with the current package on both peers. Include the optional **Enforce Colors** setting so the tested startup exercises the specific historical colour path. [Consolidated test](TESTING.md#consolidated-compatibility-test)
