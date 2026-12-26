# Publish through Age of Empires IV

Advanced Settings is a **Game Mode** by **R4g3D**. The first public listing has no assigned mod ID yet. The project UUID is `19c4af32-1e5b-4fd6-aad1-1e10d013878d`. Keep this UUID for subsequent updates to the same listing.

## Verify the Game Mode category

1. Build and install the release archive locally. Restart the game and select the orange **Advanced Settings** entry in **Mods → My Mods**. Check the version in the description and the new cover.
2. In **Skirmish Game → Game Setup → Change**, verify that Standard and its variants are offered as modes. A Game Mode uses **Change**, while a Tuning Pack uses its own selector.
3. Open **Mods → Mod Publisher**, select the local release entry, and check that its category is **Game Mode**. If it shows **Observer**, stop at this step. Record the game and Editor builds, screenshot, release UUID and relevant warnings. Check whether a clean **Game Mode → Blank Template** from the same Editor has the same classification. [Official Game Mode creation](https://support.ageofempires.com/hc/en-us/articles/4420081112340-Creating-a-Game-Mode) · [Publisher instructions](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)

The November report reproduced Observer classification with a freshly generated Game Mode and the reference mod on `17.0.12182`. The latest official release notes do not identify a general fix. The installed Editor’s `tools/archives/ToolsData.sga` contains the current Blank Game Mode and Observer HUD templates. Both use an Extension. The Observer template adds a separate observer SCAR and `m_observerModeOnly=true`. This project matches the Game Mode template with five executable WinCondition descriptors and no Observer-only settings. [November report](https://forums.ageofempires.com/t/aoe4-content-editor-game-mode-mods-incorrectly-categorized-as-observer-after-update-17-0/291176) · [Current release notes](https://www.ageofempires.com/news/age-of-empires-iv-17-1-12388/)

The clean Windows Steam `17.1.12465` install showed one local **Advanced Settings** entry in Mod Manager and Mod Publisher. Both listed **Game Mode**. In Skirmish Game Setup, **Advanced Settings** was selectable and displayed its custom options, including the Resource Deposit Multiplier. The Publisher preview displayed the new cover and the embedded `[v1.0.0]` description crediting R4g3D. The unpublished entry’s author field read **Unknown**. Verify the publishing account at submission and confirm the author on the public entry after publication.

## First publication

1. Complete the [release checklist](RELEASING.md#first-release-checklist), including the [single 2v2 smoke test](TESTING.md#consolidated-compatibility-test).
2. Sign in with the publishing account whose display name is **R4g3D**. Open **Mods → Mod Publisher** and select the local **Advanced Settings** candidate.
3. Check **Game Mode**, the displayed version, and the cover. The build supplies the [embedded description](MOD_DESCRIPTION.md). Use the full listing copy wherever the official interface offers a description field. The GitHub README carries the full text independently.
4. After reviewing the listing, use **Publish Mod** in the official client. Open the published entry and record its public mod ID and URL in this guide and the GitHub release. The project UUID and the public listing ID are separate identifiers.
5. Ask the other player to find **Advanced Settings** by **R4g3D** in Browse Mods, subscribe, and confirm that it appears under **Game Setup → Change** and can join the intended custom lobby. [Official publishing and use guide](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)

## Publisher rejection

If the Publisher reports inappropriate content, capture the full scrollable dialog. The locale name and ID identify the row in `assets/locdb/Advanced Settings_<locale>.csv`. The 1.0.1 dialog flagged the author’s GitHub handle in the embedded summary and several ordinary Czech and Chinese game labels. The summary uses the original listing’s creator name, Zlatý Bludišťák. The full credits include Woprok and the source link.

The client can show a rejection after `warnings.log` records `errorCode: 0` and a mod ID. Confirm publication through the green **Published** entry or search from another account.

## Updating the existing listing

Keep the project UUID, publisher account, and public listing association. Build the new SemVer version and verify the updated local entry, then publish that local version from the existing project via **Mod Publisher**. The official publisher updates the linked public version. Check that its public ID is unchanged and the versioned description now matches the new GitHub tag. [Official update behaviour](https://support.ageofempires.com/hc/en-us/articles/4416968609044-Publishing-and-Using-Mods)
