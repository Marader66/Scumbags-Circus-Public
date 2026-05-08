// Scumbags Circus scenario — Davkul-cult travelling circus troupe.
// Four performers (random role flavors via davkul_circus_performer
// background) start the show. They entertain, they pillage, they
// serve Davkul. Preferred prey: nobles and the wealthy. Goal: cause
// chaos; defeat the Usurper if needed (i.e. clear the dungeon).

this.scumbags_circus_scenario <- ::inherit("scripts/scenarios/world/tainted_world_scenario", {

	m = {
		ChaosPlagueChance = 5,
		RavenMarkChance = 1,
		IntroEvent = "event.sc_scumbags_circus_intro",
		// Hire-time davkul-mark roll (v0.16.0). When player hires a new
		// brother in the Scumbags Circus campaign, the brother rolls a
		// chance to be marked into the troupe — full conversion: davkul
		// trait + scumbags_mask special class + random mask helmet +
		// stage name. Tier-gated: 50% for low-born / Notorious-aligned
		// (the cult-recruits-from-the-fringes flavor), 20% for everyone
		// else.
		DavkulMarkChance = 20,
		DavkulMarkChanceLowborn = 50
	},

	function create() {
		this.m.ID = "scenario.scumbags_circus";
		this.m.Name = "Devious Laugh";
		this.m.Description =
			"[p=c][img]gfx/ui/events/event_94.png[/img][/p]"
			+ "[p]A travelling show with the brand of Davkul painted "
			+ "under the greasepaint. They juggle in village squares "
			+ "for crowds of laughing children — pull copper coins from "
			+ "behind small ears, give them back as souvenirs. Free "
			+ "apples to the orphan. Free bows to the kind. The painted "
			+ "ones see masks better than anyone, because they wear "
			+ "them — and what they see most clearly is which masks "
			+ "conceal cruelty. The baron who beats his stableboy. The "
			+ "merchant who shorts his apprentices. The lord who calls "
			+ "his wife property. Those get a private show, by special "
			+ "appointment, an audience of one whose curtain doesn't "
			+ "rise again.\n\n"
			+ "The brand of Davkul on each of their shoulders is the "
			+ "same brand. The painted faces are different. The pure of "
			+ "heart never have anything to fear — only the rotten do.\n\n"
			+ "[color=#aa1f1f]Davkul Performers:[/color] Four legendary "
			+ "circus cultists — dancers, clowns, jugglers, mystics, "
			+ "thieves, beast-tamers, the lot. Each with the brand and "
			+ "the mask. None of them break under fear or panic. The "
			+ "first one was a Maestro before the troupe formed; she "
			+ "still leads the cart.\n"
			+ "[color=#aa1f1f]A Code Beneath the Paint:[/color] +20% "
			+ "damage to noble or wealthy human enemies. They have a "
			+ "soft spot for children, and a sharp one for the cruel.\n"
			+ "[color=#aa1f1f]Performance Income:[/color] Performers "
			+ "earn from village crowds while travelling — early-tier "
			+ "wages effectively halved. As they grow into the rite, "
			+ "they perform less and kill more.\n"
			+ "[color=#aa1f1f]Chaos Tour:[/color] Light footprint, low "
			+ "starting funds. Build infamy among the rotten; the "
			+ "Usurper can wait until he can't.[/p]";
		this.m.Difficulty = 3;
		this.m.Order = 50;
		this.m.IsFixedLook = false;
		this.m.StartingRosterTier = this.Const.Roster.getTierForSize(4);
		this.m.StartingBusinessReputation = 50;
		this.m.RosterTierMax = this.Const.Roster.getTierForSize(20);
		this.m.RosterTierMaxCombat = this.Const.Roster.getTierForSize(12);
		this.setRosterReputationTiers(this.Const.Roster.createReputationTiers(this.m.StartingBusinessReputation));
	}

	function onSpawnAssets() {
		local roster = this.World.getPlayerRoster();

		// Spawn 4 performers. Each rolls its own role flavor inside
		// davkul_circus_performer_background.onAdded, so the band has
		// natural variety on every campaign start.
		local spawned = [];
		for (local i = 0; i < 4; i++) {
			local bro = roster.create("scripts/entity/tactical/player");
			bro.m.HireTime = this.Time.getVirtualTimeF();
			try {
				bro.setStartValuesEx(["davkul_circus_performer_background"]);
			} catch (e) {
				try { bro.setStartValuesEx(["sellsword_background"]); } catch (ex) {}
			}
			try { bro.getBackground().buildDescription(true); } catch (e) {}
			// 50/50 female roll. actor.setGender(1, true) swaps the
			// actor's m.Faces/m.Bodies/m.Hairs to female pools, re-rolls
			// VoiceSet, and sets WomanSounds. BUT setAppearance reads from
			// background.m (not actor.m), so the body sprite was already
			// painted from the male pool during setStartValuesEx. We
			// also need to flip the BACKGROUND's m and re-run
			// setAppearance to actually swap the silhouette.
			//
			// (GT v2.6.0 hit this same caveat — body sprite stuck male
			// after setGender. We solve it here by also poking the
			// background.m and forcing a re-paint.)
			try {
				if (::Math.rand(0, 1) == 1) {
					bro.setGender(1, true);
					try {
						local bg = bro.getBackground();
						if (bg != null) {
							bg.m.Faces = ::Const.Faces.AllFemale;
							bg.m.Bodies = ::Const.Bodies.AllFemale;
							bg.m.Hairs = ::Const.Hair.AllFemale;
							bg.m.Beards = null;
							bg.m.BeardChance = 0;
							bg.setAppearance();
						}
					} catch (e2) { ::logWarning("[scumbags_circus] gender re-render failed: " + e2); }
				}
			} catch (e) { ::logWarning("[scumbags_circus] gender roll failed: " + e); }
			// Layered theatrical armor + role-specific hat. Helper reads
			// the background's FlavorRole and equips a per-role kit.
			try {
				local role = "";
				try { role = bro.getBackground().m.FlavorRole; } catch (e) {}
				if (role != "" && "equipPerformerByRole" in ::MaraderRoster) {
					::MaraderRoster.equipPerformerByRole(bro, role);
				}
			} catch (e) {}
			// Random troupe mask for non-Maestro performers (i > 0).
			// brothers[0] is the Maestro and gets the named smile mask
			// in the post-loop override block. Run BEFORE troupe wash so
			// the desaturation hits the new mask sprite consistently.
			if (i > 0) {
				try {
					if ("equipRandomTroupeMask" in ::MaraderRoster) {
						::MaraderRoster.equipRandomTroupeMask(bro);
					}
				} catch (e) { ::logWarning("[scumbags_circus] troupe mask roll failed: " + e); }
			}
			// davkul-troupe 0.85 saturation wash on body / helmet / tattoo.
			// Run after equip so we hit the freshly-applied gear sprites.
			try {
				if ("applyTroupeWash" in ::MaraderRoster) {
					::MaraderRoster.applyTroupeWash(bro);
				}
			} catch (e) {}
			// v0.18.1: force a troupe-paint face brush AFTER setStartValuesEx
			// + setAppearance complete. bg.onAdded force-set runs too early
			// (Legends player.nut:1237 vs 1307) — setAppearance overrides it.
			// Calling here at scenario level is the LAST WRITER for face brush.
			try {
				if ("applyTroupePaintFace" in ::MaraderRoster) {
					::MaraderRoster.applyTroupePaintFace(bro);
				}
			} catch (e) {}
			// Force the stage name LAST — after every other write that
			// could touch m.Name (setStartValuesEx, equipPerformerByRole's
			// item.equip chain, etc). v0.14.7: moved here from before
			// equipPerformerByRole because v0.14.6 screenshots showed
			// only the maestro getting a stage name, others reverting.
			try {
				if ("StageNames" in ::MaraderRoster) {
					local pool = ::MaraderRoster.StageNames;
					bro.setName(pool[::Math.rand(0, pool.len() - 1)]);
				}
			} catch (e) {}
			spawned.push(bro);
		}

		// brothers[0] is the troupe leader — also serves as the avatar
		// for the campaign-over check. Without an IsPlayerCharacter
		// flag on at least one brother, ROTU's tainted_world parent
		// triggers immediate Game Over on first world-tick (v0.12.5).
		// Lone Wolf + Golden Throne set the same flag for the same reason.
		if (spawned.len() > 0) {
			try {
				spawned[0].getFlags().set("IsPlayerCharacter", true);
				spawned[0].setPlaceInFormation(4);
			} catch (e) { ::logWarning("[scumbags_circus] IsPlayerCharacter flag failed: " + e); }

			// Maestro gets ALL negative traits stripped post-spawn —
			// "neutral or good but random" per user 2026-04-28.
			// v0.14.16 extended list with additional vanilla + Legends
			// negatives observed missing in earlier scrubs.
			local maestroExcluded = [
				// Morale / mental
				"trait.coward", "trait.craven", "trait.fainthearted", "trait.dastard",
				"trait.insecure", "trait.superstitious", "trait.pessimist",
				"trait.hesitant", "trait.paranoid", "trait.depressive",
				"trait.irrational", "trait.daydreamer", "trait.deviant",
				// Physical / health
				"trait.fragile", "trait.tiny", "trait.bleeder", "trait.ailing",
				"trait.clubfooted", "trait.asthmatic", "trait.brittle",
				"trait.frail", "trait.disabled", "trait.short_sighted",
				"trait.shortsighted", "trait.night_blind",
				// Social / personality
				"trait.dumb", "trait.illiterate", "trait.weasel",
				"trait.drunkard", "trait.gluttonous", "trait.greedy",
				"trait.disloyal", "trait.dishonorable", "trait.deserter",
				"trait.swearer", "trait.swee", "trait.envious",
				"trait.spartan", "trait.short", "trait.annoying",
				"trait.imbecile", "trait.disowned", "trait.eccentric",
				// Combat / fear
				"trait.pacifist", "trait.impatient", "trait.lazy",
				"trait.fear_undead", "trait.fear_beasts", "trait.fear_greenskins",
				"trait.fear_orcs", "trait.legend_fear_dark", "trait.legend_fear_nobles",
				"trait.legend_predictable", "trait.legend_slack"
			];
			try {
				foreach (tid in maestroExcluded) {
					spawned[0].getSkills().removeByID(tid);
				}
			} catch (e) { ::logWarning("[scumbags_circus] Maestro negative-trait scrub failed: " + e); }

			// Force the maestro's name to "The Maestro" (regardless of
			// stage-name pool). Clear any vanilla title that might append
			// "the Romantic" / "the Magnificent" etc. so the display reads
			// just "The Maestro" without modifiers.
			try {
				spawned[0].setName("The Maestro");
				spawned[0].setTitle("");
			} catch (e) { ::logWarning("[scumbags_circus] Maestro name override failed: " + e); }

			// Maestro mask roll — seven masquerade archetypes, each pairs
			// two thematic Davkul blessings + a famed weapon that fits
			// the archetype. Replaces the previous "Davkul's Brand on
			// every Maestro" pattern with per-mask flavor for replay
			// variety.
			//
			// Pool indices (rollAndAddBlessings order): 0=fire 1=cold
			// 2=mirror 3=absorbtion 4=wind 5=earth 6=lightning.
			//
			// Bauta         — Mirror + Cold       — fencing sword (silvered, voiceless aristocrat)
			// Plague Doctor — Absorbtion + Fire   — warscythe (beaked, drawing affliction)
			// Harlequin     — Lightning + Wind    — flail + throwing axe (mercurial, lots of attacks)
			// Pierrot       — Mirror + Absorbtion — qatal + dagger (white-faced silent thief)
			// Volto         — Earth + Wind        — warhammer (the wandering face, breaks armor)
			// Sole          — Fire + Earth        — 2H mace (gilded sun, ceremonial dominance)
			// Gnaga         — Cold + Lightning    — sword (cunning cat, quick bite-then-numb)
			local masks = [
				{
					id = "m_bauta",
					name = "Bauta",
					weapon = "scripts/items/weapons/named/named_fencing_sword",
					bag = null,
					blessings = [
						"scripts/skills/traits/rotu_blessingof_mirror_trait",
						"scripts/skills/traits/rotu_blessingof_cold_trait"
					],
					indices = [2, 1]
				},
				{
					id = "m_plague",
					name = "Plague Doctor",
					weapon = "scripts/items/weapons/named/named_warscythe",
					bag = null,
					blessings = [
						"scripts/skills/traits/rotu_blessingof_absorbtion_trait",
						"scripts/skills/traits/rotu_blessingof_fire_trait"
					],
					indices = [3, 0]
				},
				{
					id = "m_harlequin",
					name = "Harlequin",
					weapon = "scripts/items/weapons/named/named_flail",
					bag = "scripts/items/weapons/named/named_throwing_axe",
					blessings = [
						"scripts/skills/traits/rotu_blessingof_lightning_trait",
						"scripts/skills/traits/rotu_blessingof_wind_trait"
					],
					indices = [6, 4]
				},
				{
					id = "m_pierrot",
					name = "Pierrot",
					weapon = "scripts/items/weapons/davkul_brand_dagger",
					bag = "scripts/items/weapons/named/named_dagger",
					blessings = [
						"scripts/skills/traits/rotu_blessingof_absorbtion_trait",
						"scripts/skills/traits/rotu_blessingof_wind_trait"
					],
					indices = [3, 4]
				},
				{
					id = "m_volto",
					name = "Volto",
					weapon = "scripts/items/weapons/named/named_warhammer",
					bag = null,
					blessings = [
						"scripts/skills/traits/rotu_blessingof_earth_trait",
						"scripts/skills/traits/rotu_blessingof_wind_trait"
					],
					indices = [5, 4]
				},
				{
					id = "m_sole",
					name = "Sole",
					weapon = "scripts/items/weapons/named/named_two_handed_mace",
					bag = null,
					blessings = [
						"scripts/skills/traits/rotu_blessingof_fire_trait",
						"scripts/skills/traits/rotu_blessingof_earth_trait"
					],
					indices = [0, 5]
				},
				{
					id = "m_gnaga",
					name = "Gnaga",
					weapon = "scripts/items/weapons/named/named_sword",
					bag = null,
					blessings = [
						"scripts/skills/traits/rotu_blessingof_cold_trait",
						"scripts/skills/traits/rotu_blessingof_lightning_trait"
					],
					indices = [1, 6]
				}
			];
			// Mask roll — Pierrot (Mirror+Absorbtion combo) weighted 2×
			// per user spec ("skewed a tiny bit in absorption/mirror
			// one"). The Pierrot index appears twice in the weighted
			// pool; the other 6 archetypes appear once each.
			//
			// Probability per mask:
			//   Pierrot:                  2/8 = 25%
			//   Bauta / Plague Doctor / Harlequin / Volto / Sole / Gnaga:
			//                             1/8 = 12.5% each
			local weightedMaskIndices = [0, 1, 2, 3, 3, 4, 5, 6];
			local mask = masks[weightedMaskIndices[::Math.rand(0, weightedMaskIndices.len() - 1)]];
			local maskName = mask.name;
			local weaponPath = mask.weapon;
			local blessingPaths = mask.blessings;
			local blessingIndices = mask.indices;
			local secondaryBagPath = mask.bag;

			// Strip whatever role-weapon equipPerformerByRole gave above
			// and equip the masked famed weapon. Harlequin also gets
			// throwing axes in the bag for the wind-flurry secondary.
			// The Maestro ALWAYS wears the named-smile face mask
			// (legend_helmet_facemask_named) — distinctive iconic identity
			// reserved for the troupe leader. Other 3 performers roll
			// from the 14-mask pool in equipRandomTroupeMask (preload).
			try {
				local items = spawned[0].getItems();
				local mh = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
				if (mh != null) items.unequip(mh);
				local oh = items.getItemAtSlot(::Const.ItemSlot.Offhand);
				if (oh != null) items.unequip(oh);
				local famed = ::new(weaponPath);
				if (famed != null) items.equip(famed);
				if (secondaryBagPath != null) {
					local secondary = ::new(secondaryBagPath);
					if (secondary != null) items.addToBag(secondary);
				}
				if ("equipMaskHelmet" in ::MaraderRoster) {
					::MaraderRoster.equipMaskHelmet(
						items,
						"scripts/items/legend_helmets/top/legend_helmet_facemask_named",
						"top"
					);
				}
				if ("applyMaskTint" in ::MaraderRoster) {
					::MaraderRoster.applyMaskTint(spawned[0], mask.id);
				}
				if ("attachMaskSpecial" in ::MaraderRoster) {
					::MaraderRoster.attachMaskSpecial(spawned[0], mask.id, true);
				}
				::logInfo("[scumbags_circus] Maestro mask: " + maskName + " — " + weaponPath + " + named smile mask + special class " + mask.id);
			} catch (e) { ::logWarning("[scumbags_circus] Maestro mask equip failed: " + e); }

			// Promote brothers[0] to Maestro IV (T3) with SlowProgression
			// flag — stronger out of the gate, all higher thresholds × 1.10.
			try {
				local trait = spawned[0].getSkills().getSkillByID("trait.davkul_circus");
				if (trait != null) {
					trait.m.TierStats.SlowProgression = true;
					trait.setTierLevel(3);
				}
			} catch (e) { ::logWarning("[scumbags_circus] T3 promotion failed: " + e); }

			// Override the random blessings rolled by setTierLevel(3) with
			// the mask-themed pair. T1 + T3 each rolled one random index,
			// so the Maestro currently has 2 blessings — strip them and
			// add the masked pair, then sync ChosenBlessings so the trait's
			// own bookkeeping matches.
			try {
				local skills = spawned[0].getSkills();
				foreach (id in [
					"trait.blessingof_fire", "trait.blessingof_cold",
					"trait.blessingof_mirror", "trait.blessingof_absorbtion",
					"trait.blessingof_wind", "trait.blessingof_earth",
					"trait.blessingof_lightning"
				]) {
					skills.removeByID(id);
				}
				foreach (path in blessingPaths) {
					try { skills.add(::new(path)); } catch (eAdd) {
						::logWarning("[scumbags_circus] mask blessing add failed: " + path + " — " + eAdd);
					}
				}
				local trait = skills.getSkillByID("trait.davkul_circus");
				if (trait != null) {
					trait.m.TierStats.ChosenBlessings = clone blessingIndices;
				}
			} catch (e) { ::logWarning("[scumbags_circus] Maestro mask blessing override failed: " + e); }

			// Maestro talent floors — troupe leader's mechanical signature.
			// Set per-attribute minimums; preserve any rolled value above
			// the floor. Talents max at 3 in BB, so 3 = locked-max.
			//   MD / Resolve / Initiative ≥ 3 (defensive + showmanship trio:
			//     never gets hit, never breaks, always strikes first)
			//   MS / Fatigue ≥ 2 (solid melee + endurance without going
			//     full duelist or marathon runner — those are for other
			//     brothers to specialize)
			try {
				local talents = spawned[0].m.Talents;
				if (talents != null) {
					local floors = [];
					floors.push([::Const.Attributes.MeleeDefense,  3]);
					floors.push([::Const.Attributes.Bravery,       3]);
					floors.push([::Const.Attributes.Initiative,    3]);
					floors.push([::Const.Attributes.MeleeSkill,    2]);
					floors.push([::Const.Attributes.Fatigue,       2]);
					foreach (pair in floors) {
						local idx = pair[0];
						local floor = pair[1];
						if (idx < talents.len() && talents[idx] < floor) talents[idx] = floor;
					}
				}
			} catch (e) { ::logWarning("[scumbags_circus] Maestro talent floor bump failed: " + e); }

			// Force the Maestro to ALWAYS get both KnifeClassTree (Knife
			// Dancer flavor) and JugglerClassTree (Juggler flavor). Other
			// performers roll one from the Class section randomly per Legends's
			// PerkTreeDynamic; the Maestro gets both as the troupe leader.
			try {
				local bg = spawned[0].getBackground();
				if (bg != null && bg.m.PerkTree != null) {
					local hasKnife = false, hasJuggler = false;
					foreach (tree in bg.m.PerkTree) {
						if (tree == ::Const.Perks.KnifeClassTree)   hasKnife = true;
						if (tree == ::Const.Perks.JugglerClassTree) hasJuggler = true;
					}
					if (!hasKnife)   bg.m.PerkTree.push(::Const.Perks.KnifeClassTree);
					if (!hasJuggler) bg.m.PerkTree.push(::Const.Perks.JugglerClassTree);
				}
			} catch (e) { ::logWarning("[scumbags_circus] Maestro perk-tree forcing failed: " + e); }
		}

		// v0.18.15: aligned to lean-start standard across our scenarios
		// (Cinderwatch 2.3.0, GT 2.11.2). Touring outfits travel light.
		try { this.World.Assets.m.Money = 60; } catch (e) {}
		try { this.World.Assets.m.ArmorParts = 25; } catch (e) {}
		try { this.World.Assets.m.Medicine = 20; } catch (e) {}
		try { this.World.Assets.m.Ammo = 25; } catch (e) {}
		try { this.World.Assets.m.FoodAdditionalDays += 20; } catch (e) {}
	}

	// Explicit onSpawnPlayer override that just delegates to super.
	//
	// BB's scenario engine doesn't traverse inheritance for onSpawnPlayer
	// — Cinderwatch and Golden Throne both DEFINE their own
	// onSpawnPlayer rather than rely on inheritance. v0.14.8 removed our
	// override entirely and the intro never fired (parent's onSpawnPlayer
	// was never called, so the scheduled `World.Events.fire(introEvent)`
	// never ran).
	//
	// Why a single-line super-call instead of duplicating Cinderwatch's
	// pattern: tainted_world_scenario.onSpawnPlayer already does
	// everything we need — picks a village tile, spawns the player_party,
	// sets the necromancer party look (which we'll override via flags
	// later if needed), schedules the intro fire. Adding our own
	// scheduleEvent on top would re-introduce the v0.14.7 double-fire.
	// Full replacement of tainted_world_scenario.onSpawnPlayer.
	// Mirrors Cinderwatch's pattern (cinderwatch_scenario.nut:249) — both
	// Cinderwatch and Golden Throne fully replace parent's onSpawnPlayer
	// rather than super-call it. v0.14.9 super-call didn't fire the event,
	// so we go with the proven full-replacement pattern.
	function onSpawnPlayer() {
		// v0.20.1-Dev: try Raven's Nest first (player-allied ROTU Steward
		// holding) so spawn is always next to a friendly settlement. Falls
		// through to vanilla village pick if Steward isn't loaded.
		local tile = null;
		if ("Rotu_Steward" in ::getroottable()
			&& "spawnInitialPlayerSettlements" in ::Rotu_Steward)
		{
			local holdings = ::Rotu_Steward.spawnInitialPlayerSettlements();
			if (holdings != null && holdings.len() > 0) {
				local pick = holdings[::Math.rand(0, holdings.len() - 1)];
				tile = ::Rotu_Steward.findAdjacentSpawnTile(pick, 4);
			}
		}

		if (tile == null) {
			// Vanilla fallback: small village on a road.
			local randomVillage;
			for (local i = 0; i != this.World.EntityManager.getSettlements().len(); ++i) {
				randomVillage = this.World.EntityManager.getSettlements()[i];
				if (!randomVillage.isMilitary()
					&& !randomVillage.isIsolatedFromRoads()
					&& randomVillage.getSize() == 1)
				{
					break;
				}
			}
			tile = randomVillage.getTile();
			do {
				local x = this.Math.rand(
					this.Math.max(2, tile.SquareCoords.X - 1),
					this.Math.min(this.Const.World.Settings.SizeX - 2, tile.SquareCoords.X + 1));
				local y = this.Math.rand(
					this.Math.max(2, tile.SquareCoords.Y - 1),
					this.Math.min(this.Const.World.Settings.SizeY - 2, tile.SquareCoords.Y + 1));
				if (!this.World.isValidTileSquare(x, y)) continue;
				local t = this.World.getTileSquare(x, y);
				if (t.Type == this.Const.World.TerrainType.Ocean
					|| t.Type == this.Const.World.TerrainType.Shore) continue;
				if (t.getDistanceTo(tile) == 0) continue;
				if (!t.HasRoad) continue;
				tile = t;
				break;
			} while (1);
		}

		this.World.State.m.Player = this.World.spawnEntity(
			"scripts/entity/world/player_party",
			tile.Coords.X, tile.Coords.Y
		);
		// No custom party look — vanilla mercenary figure fits the
		// travelling-circus tone. Parent set "figure_necromancer_01" which
		// is a wrong tonal match.
		try {
			::World.Ambitions.getAmbition("ambition.make_nobles_aware").setDone(true);
		} catch (e) {}
		this.World.getCamera().setPos(this.World.State.m.Player.getPos());

		// Schedule intro event fire 8 real-seconds after spawn.
		// 8000 ms (vs. parent class's 1000 ms) clears the FirstWorldInit
		// storm — PoV onShow hook + MSU queue 5 + mod_rivals queue 3 +
		// map placement all run in the same tick around 1-3s. Pushing
		// to 8s lets BB's WorldEventScreen settle before we push a popup.
		// Confirmed working 2026-04-28 / v0.14.15.
		// Gated by ScumbagsCircusIntroFired flag so save-load can't re-fire.
		local introEvent = this.m.IntroEvent;
		this.Time.scheduleEvent(this.TimeUnit.Real, 8000, function (_tag) {
			// v0.20.2-Dev: music left to vanilla random. v0.20.1-Dev tried
			// dead_mans_party but that's an MWU-only reference with no
			// actual file on disk — fatal'd BB. See WORKLOG entry
			// "post-EOD-5-rollback".
			if (introEvent == null) return;
			if (::World != null && ::World.Flags.get("ScumbagsCircusIntroFired") == true) return;
			try { this.World.Events.fire(introEvent); } catch (e) {}
		}, null);

		// Final stage-name pass on davkul performers.
		// Skips the maestro (IsPlayerCharacter flag) — onSpawnAssets
		// already locked their name to "The Maestro".
		try {
			if (!("StageNames" in ::MaraderRoster)) return;
			local pool = ::MaraderRoster.StageNames;
			local roster = this.World.getPlayerRoster().getAll();
			foreach (bro in roster) {
				try {
					if (bro.getFlags().has("IsPlayerCharacter")) continue;
					local bg = bro.getBackground();
					if (bg == null) continue;
					if (!("FlavorRole" in bg.m)) continue;
					if (bg.m.FlavorRole == "") continue;
					bro.setName(pool[::Math.rand(0, pool.len() - 1)]);
				} catch (e) {}
			}
		} catch (e) {}
	}

	function onInit() {
		this.tainted_world_scenario.onInit();
	}

	// Maestro Resurrection — DISABLED in v0.14.56 pending proper lifecycle
	// design. The onCombatFinished hook fired during world gen / scenario
	// init in unexpected ways, causing campaign-end-on-start. Re-enable
	// after testing with a more restrictive trigger condition (e.g. only
	// after combat that involved the Maestro actually taking damage).
	//
	// Logic preserved in _tryDavkulMaestroResurrection / _hasDavkulTrait /
	// _countBlessings helpers below for when we re-enable.

	function _countBlessings(_actor) {
		try {
			local n = 0;
			local skills = _actor.getSkills();
			if (skills == null) return 0;
			local traits = skills.query(::Const.SkillType.Trait);
			foreach (s in traits) {
				local id = s.getID();
				if (id != null && id.find("trait.blessingof_") == 0) n++;
			}
			return n;
		} catch (e) {
			return 0;
		}
	}

	function _hasDavkulTrait(_actor) {
		try {
			local skills = _actor.getSkills();
			if (skills == null) return false;
			local traits = skills.query(::Const.SkillType.Trait);
			foreach (s in traits) {
				if (s.getID() == "trait.davkul_circus") return true;
			}
			return false;
		} catch (e) {
			return false;
		}
	}

	function _tryDavkulMaestroResurrection() {
		local roster = ::World.getPlayerRoster().getAll();
		if (roster == null || roster.len() == 0) return;

		// Find dead Maestro: IsPlayerCharacter + has davkul trait + actually dead.
		// IMPORTANT: only `!bro.isAlive()` is a reliable death signal here.
		// `getHitpoints() <= 0` fires false positives during world-gen / scenario
		// init when HP isn't yet initialized — caused campaign-end-on-start in
		// v0.14.51-0.14.54 (fixed v0.14.55).
		local deadMaestro = null;
		foreach (bro in roster) {
			try {
				if (!("getFlags" in bro)) continue;
				if (!bro.getFlags().has("IsPlayerCharacter")) continue;
				if (!this._hasDavkulTrait(bro)) continue;
				if (!bro.isAlive()) {
					deadMaestro = bro;
					break;
				}
			} catch (eFind) {}
		}
		if (deadMaestro == null) return;

		// Find eligible sacrifices among other living davkul brothers
		local twoBlessing = [];
		local oneBlessing = [];
		foreach (bro in roster) {
			if (bro == deadMaestro) continue;
			try {
				if (!bro.isAlive()) continue;
				if (bro.isDying()) continue;
				if (bro.getHitpoints() <= 0) continue;
				if (!this._hasDavkulTrait(bro)) continue;
				local blessings = this._countBlessings(bro);
				if (blessings >= 2) twoBlessing.push(bro);
				else if (blessings == 1) oneBlessing.push(bro);
			} catch (eRoster) {}
		}

		// No eligible sacrifices → Maestro stays dead, normal campaign-end fires.
		if (twoBlessing.len() == 0 && oneBlessing.len() == 0) {
			::logInfo("[scumbags_circus] Maestro fell — no eligible sacrifice. Davkul keeps the body.");
			return;
		}

		// Pick sacrifice: prefer 2-blessing pool, fall back to 1-blessing.
		local sacrifice = null;
		local fullSacrifice = false;
		if (twoBlessing.len() > 0) {
			sacrifice = twoBlessing[::Math.rand(0, twoBlessing.len() - 1)];
			fullSacrifice = true;
		} else {
			sacrifice = oneBlessing[::Math.rand(0, oneBlessing.len() - 1)];
			fullSacrifice = false;
		}

		// Revive Maestro at 25% HP.
		try {
			local hpMax = deadMaestro.getHitpointsMax();
			deadMaestro.setHitpoints(::Math.max(1, ::Math.floor(hpMax * 0.25)));
			if ("setIsAlive" in deadMaestro) deadMaestro.setIsAlive(true);
			::logInfo("[scumbags_circus] Maestro " + deadMaestro.getName() + " resurrected — sacrifice: "
				+ sacrifice.getName() + " (" + (fullSacrifice ? "full death" : "1-blessing burden") + ")");
		} catch (eRevive) {
			::logWarning("[scumbags_circus] Maestro revive failed: " + eRevive);
			return;
		}

		// Apply sacrifice cost.
		if (fullSacrifice) {
			try {
				sacrifice.kill();
				::World.getPlayerRoster().remove(sacrifice);
			} catch (eKill) {
				::logWarning("[scumbags_circus] sacrifice kill failed: " + eKill);
			}
		} else {
			// 1-blessing brother: apply week-long burden debuff.
			try {
				local burden = ::new("scripts/skills/effects/davkul_resurrection_burden_effect");
				sacrifice.getSkills().add(burden);
			} catch (eBurden) {
				::logWarning("[scumbags_circus] burden add failed: " + eBurden);
			}
		}
	}

	// v0.16.0: hire-time davkul-mark roll. Fires when the player hires
	// any new brother in the Scumbags Circus campaign. On chance pass
	// (DavkulMarkChanceLowborn for criminal/Notorious bgs, DavkulMarkChance
	// for everyone else), the brother is fully converted into the troupe:
	//   - davkul_circus_trait (chaos-points tier progression — climb
	//     Heckler → Saint over time, same ladder as starters)
	//   - random troupe mask helmet equipped (replacing whatever helmet
	//     they came hiring with — equipRandomTroupeMask handles the
	//     unequip + equip + tint + scumbags_mask special skill attach)
	//   - stage name override from MaraderRoster.StageNames pool
	//   - mood bump + flavor log line so the conversion is visible
	//     in the event log
	function onHiredByScenario(_bro) {
		if (_bro == null) return;
		if (!("MaraderRoster" in ::getroottable())) return;

		// Detect low-born / criminal alignment via the background's
		// AlignmentMax. Same gate as the existing low-born tattoo helper
		// (see mod_marader_roster.nut:592-595). IsLowBorn is a phantom
		// field — never read it.
		local isLowborn = false;
		try {
			local bg = _bro.getBackground();
			if (bg != null
				&& "LegendMod" in ::Const
				&& "Alignment" in ::Const.LegendMod
				&& "AlignmentMax" in bg.m
				&& bg.m.AlignmentMax != null)
			{
				isLowborn = bg.m.AlignmentMax <= ::Const.LegendMod.Alignment.Notorious;
			}
		} catch (e) {}

		local chance = isLowborn ? this.m.DavkulMarkChanceLowborn : this.m.DavkulMarkChance;
		if (this.Math.rand(1, 100) > chance) return;

		// v0.17.0: full bg replacement — no vanilla base class kept.
		// The brother's old vanilla bg is removed and replaced with
		// davkul_circus_performer_background. The new bg's onAdded
		// auto-adds davkul_circus_trait + rolls a FlavorRole. The brother
		// keeps their level + items + perks — only the bg slot swaps.
		try {
			local oldBg = _bro.getBackground();
			if (oldBg != null && oldBg.m.ID != "background.davkul_circus_performer") {
				_bro.getSkills().removeByID(oldBg.m.ID);
			}
			if (_bro.getSkills().getSkillByID("background.davkul_circus_performer") == null) {
				_bro.getSkills().add(::new("scripts/skills/backgrounds/davkul_circus_performer_background"));
			}
		} catch (e) { ::logWarning("[scumbags_circus] hire bg replace failed: " + e); }

		// Stage name override — defensive in case the bg.onAdded path
		// didn't refresh the name when we swapped bgs mid-life.
		try {
			if ("StageNames" in ::MaraderRoster && ::MaraderRoster.StageNames.len() > 0) {
				local pool = ::MaraderRoster.StageNames;
				local pick = pool[this.Math.rand(0, pool.len() - 1)];
				_bro.setName(pick);
			}
		} catch (e) {}

		// v0.18.1: force a troupe-paint face brush. For hires, the bg
		// add doesn't auto-call setAppearance (only setStartValuesEx does),
		// so bg.onAdded's force-set might survive — but call here too as
		// belt-and-suspenders, deterministic last-writer.
		try {
			if ("applyTroupePaintFace" in ::MaraderRoster) {
				::MaraderRoster.applyTroupePaintFace(_bro);
			}
		} catch (e) {}

		// Mask helmet + tint + scumbags_mask special skill (one call)
		try {
			::MaraderRoster.equipRandomTroupeMask(_bro);
		} catch (e) { ::logWarning("[scumbags_circus] hire mask equip failed: " + e); }

		try {
			_bro.improveMood(2.0, "Welcomed into the troupe — masked, named, and Davkul-marked.");
		} catch (e) {}

		try {
			::logInfo("[scumbags_circus] " + _bro.getName() + " marked into the troupe (lowborn=" + isLowborn + ", chance=" + chance + "%).");
		} catch (e) {}
	}
});
