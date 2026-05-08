// Davkul Circus trait — unifies the dancer / clown / juggler / mystic /
// seer / thief / animal-trainer / barbarian role-flavors of the
// davkul_circus_performer_background. Every Scumbags Circus brother
// carries this.
//
// Two layers:
//   - **Tier 0 baseline** (always-on): the troupe's signature kit —
//     +20% damage to nobles/rich, fear/panic immune, +10 init on combat
//     start, +5 Resolve, SurvivesAsUndead=false.
//
//   - **Tier 1-5 progression** (chaos-points fueled): structurally
//     parallels ROTU's `rotu_davkul_champion_trait` but every numerical
//     bonus is at 1/3 strength. Binary immunities (poison, surround,
//     night, fresh-injuries, bleeding) stay binary — can't be 1/3.
//
// Chaos Points fuel progression via two routes:
//   - **Kills**: full XPValue per target killed (matches ROTU). Per-kill
//     chance roll to advance once threshold met (ROTU pattern preserved).
//   - **Wounds inflicted**: combat-end accumulation of damage dealt
//     (DamageDealtHitpoints + DamageDealtArmor) at 0.25x weight. Slower
//     than kills but still contributes to threshold.
//
// At tier 3, the trait grants TWO random blessings from ROTU's 7-blessing
// pool (vs ROTU's single blessing). Each blessing is its own ROTU trait
// added via `::new()` — gated by filesystem presence so a missing ROTU
// install just no-ops.
//
// Tier names: Heckler → Performer → Headliner → Maestro → Maskbearer
// → Davkul Saint.

this.davkul_circus_trait <- ::inherit("scripts/skills/traits/character_trait", {
	m = {
		TierStats = {
			TierLevel = 0,
			ChaosPoints = 0,
			ChampKillsPoints = 0,
			ChosenBlessings = [],
			SlowProgression = false
		},
		Levels = ["Heckler", "Performer", "Headliner", "Maestro", "Maskbearer", "Davkul Saint"]
	},

	function create() {
		this.character_trait.create();
		this.m.ID = "trait.davkul_circus";
		this.m.Name = "Performer of Davkul";
		// PLACEHOLDER ART — magenta + yellow border + "REPLACE ME" text.
		// Real perk icon needs to be commissioned/drawn for this trait.
		// Path: zmod_scumbags_circus_0.8.0/gfx/ui/perks/sc_placeholder.png.
		this.m.Icon = "ui/perks/sc_davkul_circus_trait.png";
		this.m.IconMini = "perk_60_mini";
		this.m.Description = "Painted, masked, and branded for Davkul. The kind get apples and applause. The noble cruel get a private show — by appointment, in their own halls, with their own servants finally watching. The appointments are always kept. The corpses, mostly. Each one feeds the routine.";
		this.m.Type = this.m.Type | ::Const.SkillType.Trait;
	}

	function getTooltip() {
		local tier = this.getTierLevel();
		local result = this.character_trait.getTooltip();
		local points = this.m.TierStats.ChaosPoints;
		local champPoints = this.m.TierStats.ChampKillsPoints;

		// FlavorRole identity row — read from bg if performer bg, else
		// from actor flag (3M davkul-overlay hires keep their original
		// bg and store the rolled role on actor.flags). Either way,
		// surfacing the role at the top tells the player "this is a
		// Knife Dancer" vs "Crimson Clown" without opening the bg.
		local flavorRole = "";
		try {
			local actor = this.getContainer().getActor();
			if (actor != null) {
				local bg = actor.getBackground();
				if (bg != null && "m" in bg && "FlavorRole" in bg.m) {
					flavorRole = bg.m.FlavorRole;
				}
				if (flavorRole == "") {
					try { flavorRole = "" + actor.getFlags().get("DavkulFlavorRole"); } catch (e) {}
				}
			}
		} catch (e) {}
		if (flavorRole != "" && flavorRole != "null") {
			local nice = flavorRole;
			switch (flavorRole) {
				case "dancer":         nice = "Knife Dancer"; break;
				case "clown":          nice = "Crimson Clown"; break;
				case "juggler":        nice = "Knife Juggler"; break;
				case "mystic":         nice = "Davkul Mystic"; break;
				case "veiled_mystic":  nice = "Veiled Mystic"; break;
				case "thief":          nice = "Pickpocket Acrobat"; break;
				case "beast_tamer":    nice = "Beast Tamer"; break;
				case "strongman":      nice = "Circus Strongman"; break;
			}
			result.push({ id = 2, type = "text", icon = "ui/icons/special.png",
				text = "Flavor: [color=#aa1f1f]" + nice + "[/color]" });
		}

		// Magic-tree roll surface (3M only — flag set by _applyRolePackage
		// when a mystic/veiled_mystic role package fires).
		try {
			local actor = this.getContainer().getActor();
			if (actor != null) {
				local rolled = "" + actor.getFlags().get("ThreeMusketeers_MagicTreeRoll");
				if (rolled != "" && rolled != "null") {
					local schoolName = rolled;
					switch (rolled) {
						case "WarlockMagicTree":      schoolName = "Sorcery"; break;
						case "BasicNecroMagicTree":   schoolName = "Necromancy"; break;
						case "ConjurationMagicTree":  schoolName = "Conjuration"; break;
						case "DruidMagicTree":        schoolName = "Druidic Arts"; break;
						case "VampireMagicTree":      schoolName = "Vampiric"; break;
						case "SeerMagicTree":         schoolName = "Seer"; break;
						case "EvocationMagicTree":    schoolName = "Evocation"; break;
						case "DivinationMagicTree":   schoolName = "Divination"; break;
						case "IllusionistMagicTree":  schoolName = "Illusion"; break;
					}
					result.push({ id = 2.5, type = "text", icon = "ui/icons/special.png",
						text = "Magic school: [color=#aa1f1f]" + schoolName + "[/color] (rolled at hire)" });
				}
			}
		} catch (e) {}

		// Tier label
		result.push({ id = 3, type = "text",
			text = "[u]Davkul [color=#aa1f1f]" + this.m.Levels[tier] + " " + this.romanNumeral(tier + 1) + "[/color]:[/u]" });

		// Progression info
		switch (tier) {
			case 0:
			case 1:
			case 2:
				local thresholds = [150, 500, 1000];
				local maxChance = [100, 80, 50];
				result.push({ id = 18, type = "text", icon = "ui/icons/kills.png",
					text = "Chaos Points: [color=#aa1f1f]" + points + "[/color] / " + thresholds[tier]
						+ ". Chance to advance per kill: [color=#aa1f1f]"
						+ ::Math.min(maxChance[tier], ::Math.floor(points / thresholds[tier])) + "%[/color]." });
				break;
			case 3:
				result.push({ id = 18, type = "text", icon = "ui/icons/kills.png",
					text = "Chaos Points: [color=#aa1f1f]" + points + "[/color] / 2000. Champion kill points: [color=#aa1f1f]"
						+ champPoints + "[/color] / 1000." });
				break;
			case 4:
				result.push({ id = 18, type = "text", icon = "ui/icons/kills.png",
					text = "Chaos Points: [color=#aa1f1f]" + points + "[/color] / 3000. Champion kill points: [color=#aa1f1f]"
						+ champPoints + "[/color] / 2000. Final advance requires a champion kill." });
				break;
			case 5:
				result.push({ id = 18, type = "text",
					text = "[color=#aa1f1f]Final tier reached.[/color] The act has its master." });
				break;
		}

		// Tier bonuses (cumulative — show what's currently active)
		result.push({ id = 4, type = "text", icon = "ui/icons/melee_skill.png",
			text = "Deals [color=#aa1f1f]+20%[/color] damage to noble and wealthy human enemies." });
		result.push({ id = 5, type = "text", icon = "ui/icons/morale.png",
			text = "Unfazed by fellow performers dying or fleeing, and by hits to body or pride. The mask doesn't crack easily. T5 brings full morale immunity." });
		result.push({ id = 6, type = "text", icon = "ui/icons/initiative.png",
			text = "[color=#aa1f1f]+10 Initiative[/color] on combat start. Resolve [color=#aa1f1f]+5[/color] baseline." });

		// Performance income — text varies by tier
		local wageText;
		switch (tier) {
			case 0: wageText = "Performs for the crowd — earns [color=#aa1f1f]4[/color] gold/day, paying only [color=#aa1f1f]1[/color] effective wage."; break;
			case 1: wageText = "Still performing — earns [color=#aa1f1f]3[/color] gold/day, paying only [color=#aa1f1f]2[/color] effective wage."; break;
			case 2: wageText = "Less work, more cuts — earns [color=#aa1f1f]2[/color] gold/day, paying only [color=#aa1f1f]3[/color] effective wage."; break;
			case 3: wageText = "Mostly killing now — earns [color=#aa1f1f]1[/color] gold/day, paying [color=#aa1f1f]4[/color] effective wage."; break;
			default: wageText = "No longer performs. Full wage, full killer."; break;
		}
		result.push({ id = 7, type = "text", icon = "ui/icons/asset_money.png", text = wageText });

		if (tier >= 1) {
			result.push({ id = 10, type = "text", icon = "ui/icons/health.png",
				text = "Hitpoints [color=#aa1f1f]+13%[/color]. Melee & Ranged Defense [color=#aa1f1f]+7%[/color]." });
			if (this.m.TierStats.ChosenBlessings.len() >= 1) {
				result.push({ id = 11, type = "text", icon = "ui/icons/special.png",
					text = "First Davkul blessing: [color=#aa1f1f]" + this.getBlessingNamesString() + "[/color]" });
			}
		}
		if (tier >= 2) {
			result.push({ id = 12, type = "text", icon = "ui/icons/leveled_up.png",
				text = "Initiative [color=#aa1f1f]+7%[/color], Bravery [color=#aa1f1f]+7%[/color]. Movement fatigue [color=#aa1f1f]-17%[/color]." });
		}
		if (tier >= 3) {
			result.push({ id = 13, type = "text", icon = "ui/icons/melee_skill.png",
				text = "Damage [color=#aa1f1f]+3%[/color]. Melee & Ranged Skill [color=#aa1f1f]+3[/color]. Defenses & Init [color=#aa1f1f]+5%[/color]." });
			if (this.m.TierStats.ChosenBlessings.len() == 2) {
				result.push({ id = 14, type = "text", icon = "ui/icons/special.png",
					text = "Both blessings active: [color=#aa1f1f]" + this.getBlessingNamesString() + "[/color]" });
			}
		}
		if (tier >= 4) {
			result.push({ id = 15, type = "text", icon = "ui/icons/damage_received.png",
				text = "Damage taken [color=#aa1f1f]-7%[/color]. Surround & night immune. Poison immune. No food costs. Defenses & Init [color=#aa1f1f]+5%[/color] more." });
		}
		if (tier >= 5) {
			result.push({ id = 16, type = "text", icon = "ui/icons/special.png",
				text = "Fresh-injury & bleed immune. HP regen [color=#aa1f1f]1%[/color]/turn. Morale immune. Defenses & Init [color=#aa1f1f]+5%[/color] more (final +22% over base by here)." });
			result.push({ id = 17, type = "text", icon = "ui/icons/morale.png",
				text = "[color=#aa1f1f]Mocking the Audience:[/color] when an enemy attack misses, the attacker takes a morale check. The mask laughs first." });
		}

		return result;
	}

	function romanNumeral(_n) {
		local map = ["I", "II", "III", "IV", "V", "VI"];
		if (_n >= 1 && _n <= 6) return map[_n - 1];
		return "" + _n;
	}

	function getBlessingNamesString() {
		local names = ["Fire", "Cold", "Mirror", "Absorption", "Wind", "Earth", "Lightning"];
		local out = "";
		foreach (idx in this.m.TierStats.ChosenBlessings) {
			if (idx >= 0 && idx < names.len()) {
				out += (out == "" ? "" : ", ") + names[idx];
			}
		}
		return out;
	}

	function onUpdate(_properties) {
		local container = this.getContainer();
		if (container == null) return;
		local actor = container.getActor();
		if (actor == null) return;
		local tier = this.getTierLevel();

		// Tier 0 baseline (always-on signature). The IsAffectedBy* trio
		// covers most morale-loss triggers (no panic from getting hit,
		// no morale break from dying/fleeing allies). At T5 we set
		// MoraleEffectMult=0 for full morale immunity. NO IsImmuneToFear
		// or IsImmuneToPanic property exists in vanilla — those were
		// phantoms broken in v0.12.6, removed in v0.12.7.
		_properties.Bravery += 5;
		_properties.IsAffectedByLosingHitpoints = false;
		_properties.IsAffectedByDyingAllies = false;
		_properties.IsAffectedByFleeingAllies = false;
		_properties.SurvivesAsUndead = false;

		// Performance income — performers earn coin from crowds in town
		// while travelling, offsetting their daily wage. Scales down as
		// they tier up (higher-tier performers are full-time killers
		// who don't bother with the routine anymore). With base
		// DailyCost = 5 in the background, multipliers translate to:
		//   Tier 0 (Heckler):  pays 1/day (saves 4)
		//   Tier 1 (Performer): pays 2/day (saves 3)
		//   Tier 2 (Headliner): pays 3/day (saves 2)
		//   Tier 3 (Maestro):  pays 4/day (saves 1)
		//   Tier 4+:           full 5/day, the band's ceased performing
		if      (tier == 0) _properties.DailyWageMult *= 0.2;
		else if (tier == 1) _properties.DailyWageMult *= 0.4;
		else if (tier == 2) _properties.DailyWageMult *= 0.6;
		else if (tier == 3) _properties.DailyWageMult *= 0.8;

		// MD / RD / Init use additive accumulators so the +15% bonus
		// requested by user "additive more over the base davkul bonuses
		// by T5" stacks predictably (1.07 base + 0.05 * 3 tiers = 1.22
		// at T5 = +22% total = base +15%).
		local mdBonus = 1.0;
		local rdBonus = 1.0;
		local initBonus = 1.0;

		// Tier 1+
		if (tier >= 1) {
			_properties.HitpointsMult *= 1.13;
			mdBonus += 0.07;
			rdBonus += 0.07;
		}
		// Tier 2+
		if (tier >= 2) {
			_properties.MovementFatigueCostMult *= 0.83;
			_properties.Bravery *= 1.07;
			initBonus += 0.07;
		}
		// Tier 3+ — adds +5% to MD/RD/Init plus the damage/skill bumps
		if (tier >= 3) {
			_properties.DamageTotalMult *= 1.03;
			_properties.MeleeSkill += 3;
			_properties.RangedSkill += 3;
			mdBonus += 0.05;
			rdBonus += 0.05;
			initBonus += 0.05;
		}
		// Tier 4+ — keeps damage-taken reduction, surround/night immune,
		// no food. POISON IMMUNE moved here from T1 (was T1 in v0.10.0).
		// FREE WAGES dropped (was T4 in v0.10.0). MORALE-IMMUNE moved
		// to T5 (was T4 in v0.10.0).
		if (tier >= 4) {
			_properties.DamageReceivedTotalMult *= 0.93;
			_properties.IsImmuneToSurrounding = true;
			_properties.IsAffectedByNight = false;
			_properties.DailyFood = 0;
			_properties.IsImmuneToPoison = true;
			mdBonus += 0.05;
			rdBonus += 0.05;
			initBonus += 0.05;
		}
		// Tier 5+ — fresh-injury & bleed immune, HP regen, morale-immune
		// (moved from T4). ARMOR BUMPS DROPPED (was +3% body/head in
		// v0.10.0). The mocking-morale-check on missed attacks is the
		// new T5 capstone — implemented in onMissed below.
		if (tier >= 5) {
			_properties.IsAffectedByFreshInjuries = false;
			_properties.IsImmuneToBleeding = true;
			_properties.HitpointsRecoveryRateMult *= 1.01;
			_properties.MoraleEffectMult = 0.0;
			mdBonus += 0.05;
			rdBonus += 0.05;
			initBonus += 0.05;
		}

		_properties.MeleeDefenseMult *= mdBonus;
		_properties.RangedDefenseMult *= rdBonus;
		_properties.InitiativeMult *= initBonus;
	}

	function onMissed(_attacker, _skill) {
		this.character_trait.onMissed(_attacker, _skill);
		// T5 capstone: mocking. When an enemy's attack against this
		// performer misses, the enemy makes a morale check — they
		// flinched, the audience laughed, the brand of Davkul on the
		// performer's shoulder caught the light. Difficulty matches
		// the standard on-hit morale-check baseline.
		if (this.getTierLevel() < 5) return;
		if (_attacker == null) return;
		try {
			if (!_attacker.isAlive()) return;
			local container = this.getContainer();
			if (container == null) return;
			local actor = container.getActor();
			if (actor == null) return;
			if (_attacker.getID() == actor.getID()) return;
			_attacker.checkMorale(-1, this.Const.Morale.OnHitBaseDifficulty,
				this.Const.MoraleCheckType.Default, "", true);
		} catch (e) {}
	}

	function onAnySkillUsed(_skill, _targetEntity, _properties) {
		if (_targetEntity == null) return;
		try {
			local flags = _targetEntity.getFlags();
			if (flags.has("noble") || flags.has("rich") || flags.has("aristocrat")) {
				_properties.DamageRegularMult *= 1.2;
				_properties.DamageArmorMult *= 1.2;
			}
		} catch (e) {}
	}

	function onCombatStarted() {
		this.character_trait.onCombatStarted();
		local container = this.getContainer();
		if (container == null) return;
		local actor = container.getActor();
		if (actor == null) return;
		try {
			actor.getCurrentProperties().Initiative += 10;
		} catch (e) {}
	}

	function onTargetKilled(_targetEntity, _skill) {
		if (!::Tactical.isActive()) return;
		if (::Tactical.State.m.StrategicProperties != null && ::Tactical.State.m.StrategicProperties.IsArenaMode) return;
		if (_targetEntity == null) return;

		local current_tier = this.getTierLevel();
		if (current_tier >= 5) return;

		local container = this.getContainer();
		if (container == null) return;
		local actor = container.getActor();
		if (actor == null) return;

		local xpMult = 1.0;
		try { xpMult = actor.getCurrentProperties().XPGainMult; } catch (e) {}

		local points = this.m.TierStats.ChaosPoints;
		points += _targetEntity.getXPValue() * xpMult;

		local champ = this.m.TierStats.ChampKillsPoints;
		try { if (_targetEntity.m.IsMiniboss) champ += _targetEntity.getXPValue() * xpMult; } catch (e) {}

		// Slow-progression bonus tax — if this performer was spawned at
		// T3 by the scenario, all higher-tier thresholds are ×1.10.
		// Trade: head-start power for slower late-game advancement.
		local slowMult = this.m.TierStats.SlowProgression ? 1.10 : 1.0;

		// Tier 0-2: ROTU's standard threshold + chance pattern
		if (current_tier < 3) {
			local thresholds = [150, 500, 1000];
			local maxChance = [100, 80, 50];
			local thresh = thresholds[current_tier] * slowMult;
			if (points >= thresh) {
				local chance = ::Math.min(maxChance[current_tier], ::Math.floor(points / thresh));
				if (::Math.rand(1, 100) <= chance) {
					this.advanceTier();
					return;
				}
			}
			this.m.TierStats.ChaosPoints = points;
		}
		// Tier 3: champion-kill gated
		else if (current_tier == 3 && points >= 2000 * slowMult && champ >= 1000 * slowMult) {
			local chance = ::Math.min(20, ::Math.floor(points / (2000 * slowMult)))
			             + ::Math.min(25, ::Math.floor(champ / (1000 * slowMult)));
			if (::Math.rand(1, 100) <= chance) {
				this.advanceTier();
				return;
			}
			this.m.TierStats.ChaosPoints = points;
			this.m.TierStats.ChampKillsPoints = champ;
		}
		// Tier 4: final tier requires a champion kill THIS event
		else if (current_tier == 4 && _targetEntity.m.IsMiniboss && points >= 3000 * slowMult && champ >= 2000 * slowMult) {
			local chance = ::Math.min(10, ::Math.floor(points / (3000 * slowMult)))
			             + ::Math.min(15, ::Math.floor(champ / (2000 * slowMult)));
			if (::Math.rand(1, 100) <= chance) {
				this.advanceTier();
				return;
			}
			this.m.TierStats.ChaosPoints = points;
			this.m.TierStats.ChampKillsPoints = champ;
		}
		else {
			this.m.TierStats.ChaosPoints = points;
			this.m.TierStats.ChampKillsPoints = champ;
		}
	}

	function onCombatFinished() {
		this.character_trait.onCombatFinished();
		// Wound points — accumulated damage dealt during combat at 0.25x.
		// Doesn't fire the per-kill chance roll (that runs on each kill);
		// just buffs the threshold pool faster so the next kill is more
		// likely to advance.
		try {
			local container = this.getContainer();
			if (container == null) return;
			local actor = container.getActor();
			if (actor == null) return;
			local stats = actor.getCombatStats();
			local woundPoints = (stats.DamageDealtHitpoints + stats.DamageDealtArmor) * 0.25;
			this.m.TierStats.ChaosPoints += woundPoints;
		} catch (e) {}
	}

	function advanceTier() {
		local current = this.getTierLevel();
		local newTier = current + 1;
		if (newTier > 5) return;
		this.setTierLevel(newTier);
		this.m.TierStats.ChaosPoints = 0;
		this.m.TierStats.ChampKillsPoints = 0;
	}

	function setTierLevel(_level) {
		if (_level < 0 || _level > 5 || _level <= this.getTierLevel()) return;

		local container = this.getContainer();
		if (container == null) return;
		local actor = container.getActor();
		if (actor == null) return;
		local tile = actor.isPlacedOnMap() ? actor.getTile() : null;

		for (local tier = this.getTierLevel(); ++tier <= _level; ) {
			local levelName = this.m.Levels[tier];
			try {
				if ("EventLog" in this.Tactical) {
					this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " becomes a [color=#aa1f1f]" + levelName + "[/color] of Davkul!");
				}
			} catch (e) {}

			// One blessing at T1, second blessing at T3 (different from
			// the T1 pick). Spreads the chaos earlier and rewards
			// hitting the mid-tier milestone.
			if (tier == 1 && this.m.TierStats.ChosenBlessings.len() == 0) {
				this.rollAndAddBlessings(actor, 1);
			}
			if (tier == 3 && this.m.TierStats.ChosenBlessings.len() == 1) {
				this.rollAndAddBlessings(actor, 1);
			}

			// Particle flair — Darkflight start, like ROTU
			if (tile != null) {
				try {
					for (local i = 0; i < this.Const.Tactical.DarkflightStartParticles.len(); i++) {
						this.Tactical.spawnParticleEffect(
							true,
							this.Const.Tactical.DarkflightStartParticles[i].Brushes,
							tile,
							this.Const.Tactical.DarkflightStartParticles[i].Delay,
							this.Const.Tactical.DarkflightStartParticles[i].Quantity,
							this.Const.Tactical.DarkflightStartParticles[i].LifeTimeQuantity * 2,
							this.Const.Tactical.DarkflightStartParticles[i].SpawnRate,
							this.Const.Tactical.DarkflightStartParticles[i].Stages
						);
					}
				} catch (e) {}
			}
		}

		// Heal on tier-up
		try {
			if (actor.getHitpoints() < actor.getHitpointsMax()) {
				actor.setHitpoints(actor.getHitpointsMax());
			}
		} catch (e) {}

		this.m.TierStats.TierLevel = _level;
	}

	function rollAndAddBlessings(_actor, _count) {
		// 7 ROTU blessing trait paths. ::new() is filesystem-gated —
		// works only if ROTU is loaded. Try/catch ensures graceful
		// no-op if a blessing path goes stale.
		//
		// _count is how many NEW blessings to add this call. Skip any
		// indices already in m.TierStats.ChosenBlessings so a T3 add
		// doesn't duplicate the T1 pick.
		local pool = [
			"scripts/skills/traits/rotu_blessingof_fire_trait",
			"scripts/skills/traits/rotu_blessingof_cold_trait",
			"scripts/skills/traits/rotu_blessingof_mirror_trait",
			"scripts/skills/traits/rotu_blessingof_absorbtion_trait",
			"scripts/skills/traits/rotu_blessingof_wind_trait",
			"scripts/skills/traits/rotu_blessingof_earth_trait",
			"scripts/skills/traits/rotu_blessingof_lightning_trait"
		];
		local indices = [];
		local attempts = 0;
		while (indices.len() < _count && attempts < 50) {
			local i = ::Math.rand(0, pool.len() - 1);
			if (indices.find(i) == null && this.m.TierStats.ChosenBlessings.find(i) == null) {
				indices.push(i);
			}
			attempts++;
		}
		foreach (idx in indices) {
			try {
				local blessing = ::new(pool[idx]);
				_actor.getSkills().add(blessing);
				this.m.TierStats.ChosenBlessings.push(idx);
			} catch (e) {
				::logWarning("[davkul_circus] blessing add failed for index " + idx + ": " + e);
			}
		}
	}

	function getTierLevel() {
		return this.m.TierStats.TierLevel;
	}

	function onSerialize(_out) {
		this.character_trait.onSerialize(_out);
		_out.writeI32(this.m.TierStats.TierLevel);
		_out.writeI32(this.m.TierStats.ChaosPoints);
		_out.writeI32(this.m.TierStats.ChampKillsPoints);
		_out.writeBool(this.m.TierStats.SlowProgression);
		_out.writeU32(this.m.TierStats.ChosenBlessings.len());
		foreach (idx in this.m.TierStats.ChosenBlessings) _out.writeI32(idx);
	}

	function onDeserialize(_in) {
		this.character_trait.onDeserialize(_in);
		this.m.TierStats.TierLevel = _in.readI32();
		this.m.TierStats.ChaosPoints = _in.readI32();
		this.m.TierStats.ChampKillsPoints = _in.readI32();
		this.m.TierStats.SlowProgression = _in.readBool();
		local count = _in.readU32();
		this.m.TierStats.ChosenBlessings = [];
		for (local i = 0; i < count; i++) this.m.TierStats.ChosenBlessings.push(_in.readI32());
	}
});
