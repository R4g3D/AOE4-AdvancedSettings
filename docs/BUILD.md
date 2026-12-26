# Build and install locally

The unmodified upstream checkout at `f86413b` built on Windows using the Steam installation of Age of Empires IV `17.1.12465`. The official editor returned exit code 0. The archive was 1,890,938 bytes and contained 97 SCAR files, five compiled game-mode descriptors, mod metadata and artwork, and five localisation tables. The baseline was packaged in the workspace cache. Its lobby and match smoke tests are pending.

## Command line on Windows

Start PowerShell 5.1 or later in the repository root. Use the editor from your game installation. The editor was bundled with the local Steam game used for the baseline. The official Steam instructions also show how to find the Content Editor in the Tools list. [Launching the Content Editor](https://support.ageofempires.com/hc/en-us/articles/5407791017108-Launching-the-Age-of-Empires-IV-Content-Editor)

```powershell
$editor = 'D:\SteamLibrary\steamapps\common\Age of Empires IV\EssenceEditor.exe'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Build-Mod.ps1 -EditorPath $editor
```

The command sets `RemoteSigned` for the launched PowerShell process. If your Windows Group Policy prevents script execution, use the GUI steps below. [PowerShell execution policies](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)

The wrapper uses the installed editor's `--build_mod`, `--build_path`, `--intermediate_path`, `--burn_log_path`, `--no_burn_window`, and `--auto_close_burn_window` arguments. Each run has a fresh directory under `cache/build/`. The wrapper waits for the editor and checks for a successful exit and a fresh, nonempty `.sga`. Pass `-ProjectPath` to build a different checkout or a specific `.aoe4mod`. A wrapper rebuild and copy to a test profile both matched the original package byte for byte. Use the GUI below if a different editor distribution rejects those arguments.

## Install the package

The upstream baseline shares the published AGS identity. To test that exact build, disable the subscribed AGS in **Mods → My Mods** before loading the local copy. Close the game after making that selection so it will rescan local mods on its next launch.

To build and install into the active profile, pass `-Install`. The wrapper looks for a single Age of Empires IV profile under Windows Documents or OneDrive Documents. If it finds zero or multiple profiles, pass the folder explicitly. The local path on the workstation used for the baseline was under OneDrive Documents.

```powershell
$localMods = Join-Path $env:USERPROFILE 'OneDrive\Documents\My Games\Age of Empires IV\mods\extension\local'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Build-Mod.ps1 -EditorPath $editor -Install -LocalModsDirectory $localMods
```

To use an existing build, copy its `.sga` directly into the active profile's `mods\extension\local` folder. Installing with the wrapper replaces a local archive with the same filename. Launch AoE IV, confirm the local mod in **Mods → My Mods**, then open **Single Player → Skirmish Game → Game Setup → Change** and select the AGS game mode. The orange wrench identifies a local build. Follow the [baseline smoke test](TESTING.md#baseline-smoke-test). [Official local mod testing guide](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod)

## Content Editor GUI

1. Open the Age of Empires IV Content Editor.
2. Use **File → Open Mod** and select `Advanced Game Settings.aoe4mod` from the source checkout. For a repeatable upstream baseline, open a fresh `git archive` export of `f86413b`.
3. Choose **Build → Build Mod**. Confirm the build finishes and check the active game profile's `mods\extension\local` folder for the archive.
4. Restart the game and follow the skirmish steps above. Record any editor errors and the game build number. [Official local mod testing guide](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod)

The baseline package SHA-256 was `1F90DC26CA44C7093B4241094A74C0F7095D7A00FD79C9FD783F685BE622CCF7`. Record a new checksum when comparing two machines' test packages.
