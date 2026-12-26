# Changelog

## 0.1.1-dev

- Fixed the 10× deposit startup crash caused by an unavailable retail SCAR event.
- Fixed the objective popup signature used by treaty expiration and victory or defeat. Treaty expiration restores relationships before showing the popup.
- Preserved civilisation-specific prefab villagers under the Standard default and made explicit count changes use the existing villager blueprint and stable squad selection.
- Integrated verified starting blueprint updates from Joshua Sachtleben’s fork. Added verified Scots and Vikings starts and newer City States themes.
- Read wonder prices from their actual blueprints and made neutral terrain queries independent of the local client.
- Added startup diagnostics and regression checks for the crash, treaty, prefab villager adjustment and wonder scaling.

## 0.1.0-dev

- Renamed the fork to Advanced Settings, assigned a separate mod ID and repaired the Traditional Chinese and Russian localisation inputs.
- Added independent starting stockpile, active gathering and resource deposit multipliers to the four configurable game modes.
- Added 90- and 120-minute treaties to Standard and King of the Hill. Retained the existing population and handicap settings.
- Added game-provided blueprint lookup for civilisations outside the legacy mapping, repaired a missing civilisation value in custom settled starts, and migrated the slot colour setter.
- Added automated lobby, localisation, and mocked SCAR checks.
- Established an official Content Editor packaging baseline for upstream commit `f86413b` against AoE IV `17.1.12465`.
- Added Windows build automation with optional local installation and recorded the architecture, compatibility findings, and test matrix.
