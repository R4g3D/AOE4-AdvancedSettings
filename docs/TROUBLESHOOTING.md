# Troubleshoot Advanced Settings

## Identify the build and mode

In **Mods → My Mods**, check the Advanced Settings description for its version and publisher information. Local builds have an orange wrench. The older Advanced Game Settings publications have their own identities. If both the preview and release builds are installed, use the release description and cover to identify the candidate. Match startup logs also include `[Advanced Settings] Build 1.0.0` or the running version.

If the local entry is absent, restart the client and verify the archive is in the active Documents or OneDrive Documents game profile. Check **Game Setup → Change** for the Game Mode. If it appears as Observer in the Mod Publisher, follow [category preflight](PUBLISHING.md#verify-the-game-mode-category).

The original mod's blue-world reports coincide with a colour-enforcement fatal during `OnInit`. An earlier run with Res x100 hit a separate Jin Dynasty lookup failure. Compare the first error and phase in your logs with the [historical analysis](MULTIPLAYER-INCIDENTS.md).

## Collect evidence from the first failing match

1. Record game build, mod version and package checksum on both PCs. Record the mode, map and seed, humans and AI slots, civilisations, teams, tuning pack, and exact lobby settings.
2. Note the last successful action and approximate game time. For blue terrain or invisible units, record whether both peers see it, whether villagers can be selected and ordered, and whether the match clock continues.
3. In the active `My Games\Age of Empires IV` folder, copy `warnings.log` and the matching folder in `LogFiles`. Include `scarlog.txt` when present and any associated `DataCRC*.txt` on each peer. Preserve the first fatal SCAR stack and surrounding `[Advanced Settings]` stage messages.
4. Review the excerpts for player account identifiers, chat, tokens, personal names and local paths before attaching them. File the report with the checked game settings and a short reproduction. [Bug report form](https://github.com/R4g3D/AOE4-AdvancedSettings/issues/new?template=bug.yml)

For the first two-human comparison, follow the [consolidated 2v2 settings](TESTING.md#consolidated-compatibility-test) with a stock map and Tuning Pack None. Packs can replace the base amount that the natural-deposit multiplier reads. Report a pack’s name and version if it is part of the failure. Use `Get-FileHash -Algorithm SHA256 -LiteralPath <path-to-sga>` to verify both local packages.

For a build failure, include the Editor version, the wrapper’s exit output and `burn.log` from the reported `cache/build/` directory. [Build guide](BUILDING.md) · [Official SCAR debugging guide](https://support.ageofempires.com/hc/en-us/articles/55101334665236-Script-Debugging)
