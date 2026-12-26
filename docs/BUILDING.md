# Build Advanced Settings

Use the Windows Age of Empires IV Content Editor that matches the target game build. The verified Steam installation reports version `17.1.12465`. Open `Advanced Settings.aoe4mod` from the repository root and select **Build → Build Mod**. The editor writes `Advanced_Settings.sga` under the active profile’s `My Games\Age of Empires IV\mods\extension\local` directory. Windows Documents may be redirected to OneDrive. [Official Editor installation](https://support.ageofempires.com/hc/en-us/articles/5407791017108-Launching-the-Age-of-Empires-IV-Content-Editor) · [Official local testing guide](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod)

## Repeatable PowerShell build

Run from the repository root and replace the Editor path for your installation.

```powershell
$editor = 'D:\SteamLibrary\steamapps\common\Age of Empires IV\EssenceEditor.exe'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Build-Mod.ps1 -EditorPath $editor
```

The wrapper runs the installed Editor’s locally verified `--build_mod`, `--build_path`, `--intermediate_path` and `--burn_log_path` flags, with the Editor’s noninteractive burn window options. Each run uses a fresh `cache/build/` directory. The wrapper checks the process exit code and requires exactly one nonempty archive. If an Editor distribution rejects the flags, use the GUI.

```powershell
$localMods = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Age of Empires IV\mods\extension\local'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Build-Mod.ps1 -EditorPath $editor -Install -LocalModsDirectory $localMods -ReleaseDirectory .\dist
node tests/check-package.js .\dist\Advanced_Settings-v1.0.1.sga
```

Omit `-LocalModsDirectory` when the wrapper can identify a single active profile. With multiple profiles, pass the correct Documents or OneDrive Documents path explicitly. The wrapper installs in `Advanced Settings (19c4af32)` for this release identity and replaces files only in that identity’s directory. A later version with the same UUID uses the same directory. `-ReleaseDirectory` creates a versioned package and `.sha256` sidecar for GitHub. The in-game build retains the Editor name.

After restarting the game, open **Mods → My Mods** and look for the orange local entry. The last paragraph of its description gives the release version and credits. In **Skirmish Game → Game Setup → Change**, look for **Advanced Settings** and its variants. Follow the [publisher preflight](PUBLISHING.md#verify-the-game-mode-category) before any public upload. [Official local testing guide](https://support.ageofempires.com/hc/en-us/articles/4898763114388-Testing-a-Mod)
