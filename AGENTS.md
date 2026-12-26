# Working on AGS

- Read [the architecture](docs/ARCHITECTURE.md), [compatibility findings](docs/COMPATIBILITY.md), and [test procedures](docs/TESTING.md) before changing gameplay.
- Use the installed game’s `scardocs/api` and shipped SCAR examples to verify APIs and their arguments. Prefer existing module delegates, blueprint resolution, rules, and `AGS_Print`.
- Keep lobby descriptors, default and parsed settings, and localisation keys in sync. Preserve existing enum keys and defaults for old configurations.
- Keep simulation work deterministic. Use world or player APIs that are independent of the local client, and verify rules and one-time effects across save and restore.
- Build with the official Content Editor using [the build guide](docs/BUILDING.md). Record packaging, skirmish, multiplayer, and save/load results individually.
- Preserve upstream attribution and the GPL v3 licence. Keep commits small and local. Obtain explicit approval before pushing, publishing, changing remotes, or permanently renaming the project.
