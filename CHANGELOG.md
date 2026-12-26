# Changelog

## 1.0.2

- Reworded localisation entries flagged by the in-game Publisher. The summary credits the original creator under the published name Zlatý Bludišťák. Updated several Czech labels and the Chinese wording for a start without a dock.

## 1.0.1

- Reworked the Mod Browser summary in all six locales. The last paragraph gives the version and credits R4g3D, original Advanced Game Settings creator Woprok (Zlatý Bludišťák), and Joshua Sachtleben for compatibility updates.

## 1.0.0

First public release candidate of Advanced Settings, maintained by R4g3D. Built for Age of Empires IV Windows Steam `17.1.12465`.

- Independently packaged with a new mod UUID, five Advanced Settings mode entries, six localisations, and original cover artwork.
- Added separate starting stockpile and active gathering multipliers from 1× to 20× and natural deposit multipliers from 1× to 100×, including 10×. Finite deposits scale once. Ordinary farms, Scots Fishponds, Jin tributary fish, and Ovoo buildings preserve their economy rules.
- Retained the existing 600 maximum population option and applied it against the live cap. Preserved Mongol housing-free capacity, Golden Horde housing, and Vikings Longhouse mechanics. Recognised Scots Tower Houses for the optional additional housing bonus.
- Added 90- and 120-minute treaties to Standard and King of the Hill. Snapshot directed relationships before treaty changes and restore them before expiry presentation. Preserve slot-based economic and military handicaps.
- Incorporated verified starting blueprints from Joshua Sachtleben's fork. Added verified Scots and Vikings profiles beyond the reference. Updated starts, wonders, age progression, and player-level research data for all 25 playable civilisations.
- Fixed the retail 10× startup crash, the objective popup call verified against the community fixes, invalid optional blueprint lookups, and a missing civilisation reference during settled starts. Hardened victory tracking, multiplayer initialisation, neutral-world queries, and observer-safe presentation.
- Reproduced the original Jin Dynasty lookup and nil colour-slot failures from historical 2v2 logs. Added an unmapped-colour diagnostic and regression coverage for the original startup paths.
- Fixed a skirmish fatal in the Sacred Site objective update during a treaty. Religious and City States objectives resume checking capture progress after the treaty ends.
- Added source validation, installed-game cross-checks, reproducible version and build commands, and a single live 2v2 procedure. In-engine multiplayer verification remains pending.

## Development builds

### 0.1.2-dev

- Verified all 25 civilisation profiles against the current archive and replaced legacy research and ending-age tables with race-specific data. Added resource exclusions, cap and treaty hardening, victory tracking fixes, and a mocked 2v2.

### 0.1.1-dev

- Fixed the 10× deposit startup crash caused by an unavailable retail SCAR event.
- Fixed the objective popup signature used by treaty expiration and victory or defeat. Treaty expiration restores relationships before showing the popup.
- Preserved civilisation-specific prefab villagers under the Standard default and made explicit count changes use the existing villager blueprint and stable squad selection.
- Integrated verified starting blueprint updates from Joshua Sachtleben’s fork. Added verified Scots and Vikings starts and newer City States themes.
- Read wonder prices from their actual blueprints and made neutral terrain queries independent of the local client.
- Added startup diagnostics and regression checks for the crash, treaty, prefab villager adjustment and wonder scaling.

### 0.1.0-dev

- Renamed the fork to Advanced Settings, assigned a separate mod ID and repaired the Traditional Chinese and Russian localisation inputs.
- Added independent starting stockpile, active gathering and resource deposit multipliers to the four configurable game modes.
- Added 90- and 120-minute treaties to Standard and King of the Hill. Retained the existing population and handicap settings.
- Added game-provided blueprint lookup for civilisations outside the legacy mapping, repaired a missing civilisation value in custom settled starts, and migrated the slot colour setter.
- Added automated lobby, localisation, and mocked SCAR checks.
- Established an official Content Editor packaging baseline for upstream commit `f86413b` against AoE IV `17.1.12465`.
- Added Windows build automation with optional local installation and recorded the architecture, compatibility findings, and test matrix.
