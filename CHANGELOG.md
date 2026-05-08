# Scumbags Circus — Changelog

## v0.8.1 (2026-04-28)

### Changed
- **Scenario split + Cutups-only ship.** v0.8.0's coin-flip Scumbags scenario replaced with a dedicated `scenario.cutups` ("The Cutups") origin. Greenwood Outlaws scenario design held back for a later version — its intro event file still ships but stays unregistered (dormant).

### Fixed
- Removed phantom `Const.World.Scenarios.addScenario()` call from preload — that API doesn't exist; BB auto-discovers scenarios from `scripts/scenarios/world/X.nut`. v0.8.0 logged "scenario registration failed" warnings on every load because of it.

## v0.8.0 (2026-04-28)

### Added
- **Scumbags origin scenario** (split in v0.8.1) — coin-flip Cutups vs Greenwood Outlaws.
- **Two intro events** registered:
  - `event.sc_cutups_scenario_intro`
  - `event.sc_greenwood_outlaws_scenario_intro` (greenwood file stays in build but unregistered as of v0.8.1)

## v0.7.11 (2026-04-28)

### Added
- Cutups + Greenwood Outlaws intro event files registered (dormant — scenario wiring landed in v0.8.0)

## v0.7.10 (2026-04-28)

### Changed
- Scavenged-loot helper rewritten to be Legends-API-safe. Pool entries are now 2-tuples `[type, value]` — `"ns"` entries route via `Const.World.Common.pickArmor/pickHelmet` (auto-tracks Legends path changes), `"raw"` entries direct `::new()` (Legends-internal cloaks/tabards/named helms + all weapons + all shields). Vanilla items now bulletproof against Legends restructures; Legends-internal items soft-degrade via try/catch on path rot.

## v0.7.9 (2026-04-28)

### Changed
- Scavenged-loot system tiered into "chaos" and "named" pools. Chaos pool: mixed-quality vanilla + Legends-named, used by pillager-tier enemies (bandits / low orcs / low goblins). Named pool: famed Legends-internal only, used by mid-elites (bandit veteran, goblin tribe defender). Boss-tier entities skip scavenge entirely.
- Phantom shield path fixes — `named_round_shield` and `named_kite_shield` don't exist in vanilla; swapped to verified `named_bandit_kite_shield`, `named_bandit_heater_shield`, etc.

## v0.7.8 (2026-04-28)

### Changed
- Replaced uniform `setArmorSaturation` calls on all 4 bandits with per-piece random tinting (`tintRandomPiece` helper). Picks one random visible armor/helmet sprite layer and applies a `varyColor(0.15) + varySaturation(0.3)` shift. Gets rid of the "everyone identically faded" look.

## v0.7.7 (2026-04-28)

### Added
- **Scavenged-loot chaos helper** (`::MaraderRoster.scavengeLoot`). Wired into 10 raider-class entities — 25-35% chance per spawn to swap one gear slot to a famed/named piece. "Robbed and pillaged" silhouette: low-tier scumbag wearing one stolen famed piece, rest of kit junk.
- Skeleton body randomization in `mr_mummy_priest` — 5-variant brush pool from vanilla atlas, multi-priest fights now read visually distinct.

## v0.7.6 (2026-04-28)

### Changed
- Display name updated from "Marader's Roster" to **"Scumbags Circus"**. Mod ID kept as `mod_marader_roster` for save-compat; build artifact renamed `zmod_scumbags_circus_*.zip`.

## v0.7.5 and earlier

30-entity roster expansion across 7 buckets, integrated with Legends's spawn rosters. See git history for full per-version detail.
