# Scumbags Circus

A roster expansion for Battle Brothers, plus an origin scenario called **"A Devious Laugh"**. Built on Legends. Adds 30 enemy variants to the world's spawn rosters and a pillager-turning-mercenary starting party.

## What's in it

### 30 enemy variants across 7 buckets

Spawnable via `Const.World.Spawn.Troops` keys (`MR_*` prefix) and integrated into Legends's organic spawn rosters so they show up in normal world play:

- **Bandits** (4) — Thug, Raider, Poacher, Veteran
- **Goblins** (5) — Berserker, Harrier, Plunderer, Tribe Defender, Witch Doctor
- **Mummies** (5) — Light, Medium, Heavy, Priest, Queen
- **Orcs** (4) — Elite, Mad Berserker, Tyrant, Behemoth
- **Skeletons / ghouls** (4) — Skeleton Gladiator, Skin Ghoul + 2 variants
- **Beasts** (5) — Bear, Direwolf, White Direwolf + bodyguard, Wolf Alpha, Redback Spider + bodyguard
- **Crisis-tier** (4) — Vampire Lord, Wicht, Banshee, Hexe Leader

All entities inherit from vanilla / Legends parent classes — no custom sprites, no MWU references. Sprite variation comes from random brush rolls (skeleton bodies, goblin heads, redback bodies) drawn from vanilla atlases.

Per-piece random tint on bandit-class entities — each one gets a varied color + saturation shift on one armor/helmet sprite layer, so the bandit roster doesn't look identically faded.

### "A Devious Laugh" — origin scenario

Pickable from the New Campaign origin screen. Pillager war-party turning south as mercenaries — 4 brothers from raider and barbarian backgrounds, melee-focused, scrappy gear. Day-1 narrative intro fires the captured-monk-talks-the-captain-into-mercenary-work beat.

The Maestro is the leader of the troupe — `IsPlayerCharacter`-flagged, locked to the slot-0 brother, carries the named curved blade **Davkul's Brand** (anti-noble +20% damage / +20% armour damage, can roll Violet's elemental enchants), 50/50 female roll with full sprite re-render. Lower-tier performers carry their own role-flavored kits.

### Scavenged-loot variation system

Raider-class enemies (bandits, low orcs, low goblins) roll a 20-35% chance per spawn to swap one gear slot to a piece from a Legends-aware pool — chaos pool for pillagers (mixed quality), named pool for mid-elites (uniformly famed). Boss-tier entities skip the roll and keep their tailored elite kits. Vanilla items route via `Const.World.Common.pickArmor/pickHelmet` for auto-tracking against Legends rebalances.

## Spawn keys (for scripted combat / dev console)

| Key | Entity type |
|---|---|
| `MR_BanditThug`, `MR_BanditRaider`, `MR_BanditPoacher`, `MR_BanditVeteran` | Bandit variants |
| `MR_GoblinBerserker`, `MR_GoblinHarrier`, `MR_GoblinPlunderer`, `MR_GoblinTribeDefender`, `MR_GoblinWitchDoctor` | Goblin variants |
| `MR_MummyLight`, `MR_MummyMedium`, `MR_MummyHeavy`, `MR_MummyPriest`, `MR_MummyQueen` | Mummy variants |
| `MR_OrcElite`, `MR_OrcMadBerserker`, `MR_OrcTyrant`, `MR_OrcBehemoth` | Orc variants |
| `MR_SkeletonGladiator`, `MR_SkinGhoul`, `MR_SkinGhoulMed`, `MR_SkinGhoulHigh` | Undead / ghoul variants |
| `MR_Bear`, `MR_Direwolf`, `MR_WhiteDirewolf`, `MR_WhiteDirewolfBodyguard`, `MR_WolfAlpha`, `MR_RedbackSpider`, `MR_RedbackSpiderBodyguard` | Beast variants |
| `MR_VampireLord`, `MR_Wicht`, `MR_Banshee`, `MR_HexeLeader` | Crisis-tier |

## Install

Drop `zmod_scumbags_circus_<version>_INN.zip` into your Battle Brothers `data/` folder.

## Required mods

| Mod | Minimum version |
|-----|-----------------|
| Modern Hooks | 0.4.0 |
| MSU | 1.2.7 |
| Legends | 19.3.18 |
| ROTU Core | 2.1.2 |

## Save compatibility

The 1.x line is save-compat from v0.1.0 forward. New entities and the Devious Laugh scenario don't require fresh campaigns — drop into an existing save and the new spawns will start showing up in the world's roster pools.

## License

MIT. See `LICENSE`.

## Credits

Scenario texts adapted from material shared with permission. Entity stat tuning iterates on Legends's randomized-unit-abstract pipeline. Icon art credits in `CREDITS.md`.
