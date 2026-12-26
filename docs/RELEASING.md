# Release Advanced Settings

`AGS_GLOBAL_SETTINGS_BUILD` in `assets/scar/ags_global_settings.scar` is the authoritative version. The game logs it with the `[Advanced Settings]` prefix. Localisation key 2 mirrors it in the Mod Browser. The version script also verifies the top changelog heading and checks that a tag agrees with the source. The RDO schema version and localisation database format version are Editor fields.

Use **MAJOR** for backwards-incompatible changes, **MINOR** for backwards-compatible features, and **PATCH** for fixes and compatibility updates.

```powershell
node scripts/release-version.js get
node scripts/release-version.js check v1.0.0
node scripts/release-version.js prepare v1.0.0 dist
```

For the next release, run `node scripts/release-version.js patch`, `minor` or `major`. Use `set 1.2.3` to set an explicit version. Update the first heading and release notes in [CHANGELOG.md](../CHANGELOG.md) after changing the version.

## First release checklist

1. Review `git status --short --branch` and `git diff upstream/master...HEAD`. Confirm the changes contain the mod source and build assets.
2. Run the [automated source and game-data checks](TESTING.md#automated-checks).
3. Confirm `node scripts/release-version.js check v1.0.0` passes.
4. Review [credits and asset provenance](../CONTRIBUTING.md) and confirm the GPL licence and corresponding source are included.
5. Commit the release-ready changes locally. Confirm the tree is clean and the chosen commit identifies the package.
6. Before any push, run `git ls-remote origin refs/heads/master` and verify SSH access. Use `git fetch origin` and `git rev-list --left-right --count origin/master...master`. The first count must be zero for a fast-forward. After approval, use `git push origin master`. The workstation’s first SSH check returned `Permission denied (publickey)`. Public HTTPS confirmed the fork history had no commits missing locally. [GitHub SSH troubleshooting](https://docs.github.com/en/authentication/troubleshooting-ssh/error-permission-denied-publickey)
7. Once the release commit is approved, create an annotated tag with `git tag -a v1.0.0 -m "Advanced Settings 1.0.0"`. Push that tag explicitly with `git push origin v1.0.0`. Use GitHub Actions to retrieve the source and release notes artifact.
8. Review a **draft** GitHub Release for that tag. Use the prepared notes and optionally attach the source bundle. Keep the GitHub release as a draft while verifying the compiled package and live test.
9. Build with the [official Content Editor or verified wrapper](BUILDING.md) and run the package check. Attach the verified, versioned SGA and SHA-256 sidecar to the draft when distributing the binary on GitHub.
10. Confirm the correct local title, UUID, version and cover in Age of Empires IV.
11. Verify the local mode picker and official Publisher category using the [Game Mode preflight](PUBLISHING.md#verify-the-game-mode-category). Resolve any Observer misclassification before publishing.
12. Complete the [single 2v2 smoke test](TESTING.md#consolidated-compatibility-test). Record the result against the tag and package hash.
13. Open the official **Mod Publisher** as R4g3D.
14. Review the listing and cover using [MOD_DESCRIPTION.md](MOD_DESCRIPTION.md) and confirm the final release notes.
15. With approval, publish the GitHub release and the in-game listing through their respective interfaces.
16. Record the public in-game mod ID and URL in [PUBLISHING.md](PUBLISHING.md) and the GitHub release notes.
17. Confirm that another player can subscribe, select the Game Mode, and use it in the intended custom lobby.

## What automation prepares

Pull requests and branch pushes validate the source. Version-tag pushes run the same checks, require the tag to match the project version and changelog, and upload a source ZIP, release notes, and a JSON manifest as a workflow artifact. The workflow has read-only repository permissions. Hosted runners use the source-only checks because the proprietary Windows game data and Content Editor are supplied by an installed game. [GitHub Actions artifacts](https://docs.github.com/en/actions/concepts/workflows-and-actions/workflow-artifacts)

Build compiled packages locally or on a Windows machine with the matching licensed game, official Editor, and verified build flags. A GitHub Release distributes the tagged corresponding source and any attached package. The in-game listing is published by the mod owner through the official Publisher. [GitHub releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) · [Official mod publisher](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)

## Source changes for 1.0.0

| Files | Change |
| --- | --- |
| `Advanced Settings.aoe4mod`, `assets/_default.burnproj`, `assets/mod.rdo`, `assets/mod.png` | Set the release identity, existing Extension burn configuration, versioned listing description and thumbnail. |
| `assets/locdb/*.csv`, `assets/scar/winconditions/*.rdo`, SCAR localisation references | Update localized public copy, publish distinct mode names, and migrate the UUID while retaining lobby keys and gameplay asset identifiers. |
| `assets/scar/ags_global_settings.scar`, `assets/scar/gameplay/ags_color_maintainer.scar`, `tests/gameplay.lua` | Set the release version and harden and test the two historical startup paths. |
| `scripts/`, `tests/` | Version commands, build staging, source and installed-game checks, reproducible release preparation, and SGA verification. |
| `.github/`, `.gitignore`, `.gitattributes` | Issue and PR forms, read-only validation and tag workflows, local cache exclusions and source archive rules. |
| `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `AGENTS.md`, `docs/` | Public feature overview, change history, contributor credits, trial and troubleshooting procedures, publisher checklist and historical incident report. |
