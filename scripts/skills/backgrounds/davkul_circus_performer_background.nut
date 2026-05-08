// Davkul Circus Performer background — legendary tier hire.
//
// Single background class, randomized role flavor on creation. The
// flavor sets the displayed Title (Knife Dancer, Crimson Clown, etc.),
// the description text, and small stat-talent shifts. All flavors
// share trait.davkul_circus and trait.legend_talented.
//
// Flavor pool (8): dancer, clown, juggler, mystic, seer, thief,
// beast tamer, strongman. All read as "low-born / criminal / evil"
// per design intent — they're cultist performers playing to ratty
// inn crowds and noble courts, smiling while they plan the
// audience's slaughter.

this.davkul_circus_performer_background <- ::inherit("scripts/skills/backgrounds/character_background", {
	m = {
		FlavorRole = ""
	},

	function create() {
		// v0.19.5 — pre-seed perk-tree m fields BEFORE calling parent's
		// create(). Squirrel subclass m-table shadowing means our `m =
		// { FlavorRole = "" }` declaration replaces character_background's
		// hook-added m fields. Without this pre-seed, PerkTreeDynamicMins,
		// PerkTreeCustomMins, PerkTreeDynamicBase, PerkTreeDynamic,
		// CustomPerkTree, PerkTreeMap, PerkTree, IsGuaranteed all don't
		// exist on the instance — so character_background's buildPerkTree()
		// silently no-ops and the bg's baseline perk pool never rolls,
		// leaving Maestros with only the 3 themed trees 3M injects on top.
		// See feedback_squirrel_subclass_m_shadowing.md.
		//
		// Default values match Legends 19.3.21's character_background
		// hook lines 49-95. Universal Davkul fallback for the Base; the
		// per-role override happens in onAdded() AFTER FlavorRole rolls.
		this.m.PerkTreeDynamicMins  <- {
			Weapon = 8, Defense = 2, Traits = 7,
			Enemy = 1, EnemyChance = 0.01,
			Class = 1, ClassChance = 0.01,
			Profession = 1, ProfessionChance = 0.01,
			Magic = 1, MagicChance = 0
		};
		this.m.PerkTreeCustomMins <- {
			Weapon = 0, Defense = 0, Traits = 0,
			Enemy = 0, EnemyChance = 0.00,
			Class = 0, ClassChance = 0.00,
			Magic = 0, MagicChance = 0
		};
		this.m.PerkTreeDynamicBase <- {
			Weapon = [::Const.Perks.DaggerTree],
			Defense = [::Const.Perks.LightArmorTree],
			Traits = [::Const.Perks.AgileTree, ::Const.Perks.FastTree, ::Const.Perks.ViciousTree],
			Enemy = [],
			Class = [],
			Magic = []
		};
		this.m.PerkTreeDynamic <- null;
		this.m.CustomPerkTree  <- null;
		this.m.PerkTreeMap     <- null;
		this.m.PerkTree        <- null;
		this.m.IsGuaranteed    <- [];

		this.character_background.create();
		this.m.ID = "background.davkul_circus_performer";
		this.m.Name = "Davkul Circus Performer";
		// PLACEHOLDER ART — magenta + yellow border + "REPLACE ME" text.
		// Real background icon needs commissioning.
		// Path: zmod_scumbags_circus_0.8.0/gfx/ui/backgrounds/sc_placeholder.png.
		this.m.Icon = "ui/perks/sc_davkul_performer_bg.png";
		// v0.11.4: HiringCost 1500 → 750, DailyCost 8 → 5. Bad traits
		// now allowed (Excluded cleared) — performers can roll coward,
		// fragile, dumb, etc. The trait.davkul_circus baseline already
		// makes them fear/panic-immune so cowardice & morale-tier flaws
		// largely no-op anyway, but flavor-rich for in-game variety.
		// v0.12.1: dropped phantom `m.IsLowBorn = true` line — that slot
		// doesn't exist on character_background. See
		// `reference_phantom_field_blacklist.md`.
		this.m.HiringCost = 750;
		this.m.DailyCost = 5;
		this.m.AlignmentMin = ::Const.LegendMod.Alignment.Cruel;
		this.m.AlignmentMax = ::Const.LegendMod.Alignment.Notorious;
		// All-gender pools don't exist as Const.Faces / Const.Hair /
		// Const.Bodies values (verified against vanilla + Legends).
		// Using AllMale across the board — gender variety would need a
		// post-creation setGender swap, parked for a later pass.
		// Const.Beards.All IS real (verified).
		this.m.Faces = ::Const.Faces.AllMale;
		// v0.18.0: extend m.Faces with our own painted-face pool
		// (MaraderRoster.SCTroupePaint — 20 brushes from sc_troupe_paint
		// atlas, fully clean-room, public-shippable). Used as soft-bias
		// in setStartValuesEx; onAdded force-overrides for guaranteed paint.
		if ("MaraderRoster" in ::getroottable() && "SCTroupePaint" in ::MaraderRoster
			&& "UseTroupePaint" in ::MaraderRoster && ::MaraderRoster.UseTroupePaint) {
			this.m.Faces = clone this.m.Faces;
			this.m.Faces.extend(::MaraderRoster.SCTroupePaint);
		}
		this.m.Hairs = ::Const.Hair.AllMale;
		this.m.HairColors = ::Const.HairColors.All;
		this.m.Beards = ::Const.Beards.All;
		this.m.BeardChance = 30;
		this.m.Bodies = ::Const.Bodies.AllMale;
		// Override the vanilla CharacterNames pool with circus stage names.
		// Legends's character_background.onAdded reads m.Names first
		// (mod_legends/hooks/skills/backgrounds/character_background.nut:1604);
		// only falls back to Const.Strings.CharacterNames if Names is null/empty.
		// This is the canonical entry-point for per-background name pools.
		if ("StageNames" in ::MaraderRoster) {
			this.m.Names = ::MaraderRoster.StageNames;
		}
		this.m.ExcludedTalents = [];

		// v0.14.0: slim negative-trait blacklist — only the worst-of-worst
		// banned (game-breaking on a circus performer or mechanically
		// dead-on-arrival). Milder negatives (lazy, hesitant, glutton)
		// stay rollable for flavor variety. Maestro (brothers[0]) gets
		// ALL negatives stripped post-spawn in scenario.onSpawnAssets.
		this.m.Excluded = [
			"trait.dumb",          // 50% slower XP — too punishing for mystics
			"trait.fragile",       // -30% HP — too punishing for tier-V Saint progression
			"trait.pacifist",      // -MS — counter-thematic for a kill-the-cruel troupe
			"trait.clubfooted"     // -MD/RD — counter-thematic for dancers/acrobats
		];

		// All trees verified real on 2026-04-28 via grep against vanilla
		// + Legends. Phantoms removed: WhipTree (no whip tree exists),
		// HumanTree (no anti-human enemy tree exists), AssassinClassTree
		// (real assassin trees are AssassinLeftoverTree / AssassinMagicTree
		// — neither fits Class section thematically; KnifeClassTree +
		// JugglerClassTree fit better for circus performers).
		this.m.PerkTreeDynamic = {
			Weapon = [
				::Const.Perks.DaggerTree,
				::Const.Perks.SwordTree,
				::Const.Perks.ThrowingTree,
				::Const.Perks.AxeTree
			],
			Defense = [
				::Const.Perks.LightArmorTree
			],
			Traits = [
				::Const.Perks.AgileTree,
				::Const.Perks.IntelligentTree,
				::Const.Perks.ViciousTree,
				::Const.Perks.CalmTree,
				::Const.Perks.DeviousTree
			],
			// v0.19.3 — Enemy slot deliberately empty. Blood Taught's
			// dynamic Favoured Enemy system (Tinker collab) accumulates
			// kill-XP per enemy family and grants Legends Favoured Enemy
			// perks at thresholds. Static Enemy-tree picks would conflict
			// with that pipeline (double-add throws on duplicate skill).
			// Circus performers route ALL favoured-enemy progression
			// through Blood Taught instead.
			Enemy = [],
			Class = [
				::Const.Perks.KnifeClassTree,
				::Const.Perks.JugglerClassTree
			],
			Magic = []
		};
	}

	function getName() {
		switch (this.m.FlavorRole) {
			case "dancer":         return "Knife Dancer";
			case "clown":          return "Crimson Clown";
			case "juggler":        return "Knife Juggler";
			case "mystic":         return "Davkul Mystic";
			case "veiled_mystic":  return "Veiled Mystic";
			case "thief":          return "Pickpocket Acrobat";
			case "beast_tamer":    return "Beast Tamer";
			case "strongman":      return "Circus Strongman";
		}
		return "Davkul Circus Performer";
	}

	function onBuildDescription() {
		switch (this.m.FlavorRole) {
			case "dancer":
				return "Spins between blades like the music tells the steps. The children imitate the moves with bread-knives the next morning. The duke who slaps his servants learns the same dance, only the blades are real and the partner doesn't stop. Davkul keeps the count.";
			case "clown":
				return "The makeup is dried blood and ash, layered for laughter. The kids in the front row never stop howling. The lord at the back, in his fine fur, learns who the joke is on — slowly, with the audience watching, and the punchline involves teeth.";
			case "juggler":
				return "Catches knives by the handle, throws them by the blade. The children gasp. The bully who beats his sister claps a little too loudly, sweating. By the encore, the bully is the act — blade-rotation through where his ribs used to be.";
			case "mystic":
				return "Reads the future in old bones and lamb's blood. Tells the kind widow her boy will return safe. Tells the abusive steward the exact date, hour, and method. The method involves a chicken bone, a lot of patience, and the steward's own dining hall.";
			case "veiled_mystic":
				return "Lacquered face, lacquered voice, lacquered truths. Reads the noble's name in the candle-smoke before the noble announces it. Davkul whispers under the veil — sometimes a warning, mostly a sentence. Most of the names she reads aren't read again.";
			case "thief":
				return "Lifts the purse during the bow — only from the silk-trimmed who can spare it. Drops a copper into the orphan's bowl on the way out. Once a season, the count whose mistress the troupe burned wakes up in his own grave; he doesn't wake up the second time.";
			case "beast_tamer":
				return "His bear has two whistles. One is the somersault that makes the children shriek with joy. The other has been used four times now — three magistrates and a slaver, none of them quick deaths. The bear takes its time.";
			case "strongman":
				return "Bends iron for the village smith, free of charge. Lifts the wagon out of the mud for the farmer's wife. Has a list of ribs that are owed — the list is almost entirely noble. The barker calls him gentle. For the people who aren't on the list, the barker isn't lying.";
		}
		return "A wandering performer who took the brand of Davkul under the greasepaint. They juggle for children and bury the cruel — the show is the rite, the rite eats nobles.";
	}

	function onChangeAttributes() {
		// Per-flavor stat tweaks balanced to the role's layered armor kit.
		// Light kits (gambeson/cloth + thin mail) → Init / MS focus.
		// Medium kits (aketon + mail + cloak) → balanced.
		// Heavy or skin-out kits (gladiator harness + fur, robes) → HP /
		// Stamina or Bravery focus.
		local c = {
			Hitpoints = [0, 5],
			Bravery = [10, 10],
			Stamina = [0, 5],
			MeleeSkill = [5, 5],
			RangedSkill = [0, 5],
			MeleeDefense = [5, 5],
			RangedDefense = [0, 5],
			Initiative = [10, 10]
		};
		switch (this.m.FlavorRole) {
			case "dancer":
				// Lightest kit (gambeson + mail_simple + shoulder_cloth).
				// Pure mobile-melee stat profile.
				c.MeleeSkill[0] = 12; c.MeleeSkill[1] = 12;
				c.MeleeDefense[0] = 12; c.MeleeDefense[1] = 12;
				c.Initiative[0] = 18; c.Initiative[1] = 18;
				c.Stamina[0] = 5; c.Stamina[1] = 8;
				break;
			case "clown":
				// Patched + fur + cloak — medium-heavy weight.
				// Bravery anchor (the clown is the troupe's morale spike).
				c.Bravery[0] = 22; c.Bravery[1] = 15;
				c.MeleeSkill[0] = 6; c.MeleeSkill[1] = 8;
				c.Hitpoints[0] = 8; c.Hitpoints[1] = 8;
				c.Stamina[0] = 5; c.Stamina[1] = 5;
				break;
			case "juggler":
				// Aketon + mail_simple + scarf-wrap — medium ranged.
				c.RangedSkill[0] = 16; c.RangedSkill[1] = 15;
				c.RangedDefense[0] = 8; c.RangedDefense[1] = 8;
				c.Initiative[0] = 14; c.Initiative[1] = 12;
				break;
			case "mystic":
			case "veiled_mystic":
				// Robes + shawl/scarf + hood — light cloth, no chain.
				// Resolve / Init focused; lower HP.
				c.Bravery[0] = 18; c.Bravery[1] = 12;
				c.Initiative[0] = 12; c.Initiative[1] = 10;
				c.Hitpoints[0] = -3; c.Hitpoints[1] = 3;
				break;
			case "thief":
				// Studded aketon + mail_simple + shoulder_cloth — light.
				// Pure mobility / dodge profile.
				c.MeleeSkill[0] = 10; c.MeleeSkill[1] = 10;
				c.MeleeDefense[0] = 14; c.MeleeDefense[1] = 14;
				c.Initiative[0] = 20; c.Initiative[1] = 16;
				break;
			case "beast_tamer":
				// Thick tunic + mail + animal pelt — medium-heavy.
				// Tankier balanced profile; less Init.
				c.Bravery[0] = 16; c.Bravery[1] = 10;
				c.MeleeSkill[0] = 8; c.MeleeSkill[1] = 8;
				c.MeleeDefense[0] = 8; c.MeleeDefense[1] = 8;
				c.Hitpoints[0] = 10; c.Hitpoints[1] = 10;
				c.Stamina[0] = 8; c.Stamina[1] = 10;
				c.Initiative[0] = 5; c.Initiative[1] = 5;
				break;
			case "strongman":
				// Gladiator harness + fur + sash — light coverage but
				// strongest raw frame. HP / Stamina / Damage tank.
				c.Hitpoints[0] = 20; c.Hitpoints[1] = 15;
				c.MeleeSkill[0] = 8; c.MeleeSkill[1] = 8;
				c.Stamina[0] = 15; c.Stamina[1] = 12;
				c.Initiative[0] = 0; c.Initiative[1] = 0;
				break;
		}
		return c;
	}

	function onAdded() {
		this.character_background.onAdded();

		// Roll flavor at hire time.
		if (this.m.FlavorRole == "") {
			local roles = ["dancer", "clown", "juggler", "mystic", "veiled_mystic", "thief", "beast_tamer", "strongman"];
			this.m.FlavorRole = roles[::Math.rand(0, roles.len() - 1)];
		}

		// v0.19.5 — per-role baseline perk pool. Replaces the universal
		// Davkul fallback PerkTreeDynamicBase set in create() with a
		// role-specific pool, then re-rolls the perk tree so the picker
		// reflects it. Each role gets thematically-distinct weapon/defense/
		// trait/class/magic exposures.
		try {
			local roleBaselines = {
				dancer = {
					Weapon = [::Const.Perks.DaggerTree],
					Defense = [::Const.Perks.LightArmorTree],
					Traits = [::Const.Perks.AgileTree, ::Const.Perks.FastTree, ::Const.Perks.ViciousTree],
					Enemy = [], Magic = [],
					Class = [::Const.Perks.KnifeClassTree],
					MagicChance = 0
				},
				clown = {
					Weapon = [::Const.Perks.AxeTree, ::Const.Perks.PolearmTree],
					Defense = [::Const.Perks.LightArmorTree, ::Const.Perks.MediumArmorTree],
					Traits = [::Const.Perks.ViciousTree, ::Const.Perks.DeviousTree, ::Const.Perks.IndestructibleTree],
					Enemy = [], Class = [], Magic = [],
					MagicChance = 0
				},
				juggler = {
					Weapon = [::Const.Perks.ThrowingTree, ::Const.Perks.DaggerTree],
					Defense = [::Const.Perks.LightArmorTree],
					Traits = [::Const.Perks.FastTree, ::Const.Perks.AgileTree, ::Const.Perks.ViciousTree],
					Enemy = [], Magic = [],
					Class = [::Const.Perks.JugglerClassTree],
					MagicChance = 0
				},
				mystic = {
					Weapon = [::Const.Perks.DaggerTree],
					Defense = [::Const.Perks.LightArmorTree],
					Traits = [::Const.Perks.IndestructibleTree, ::Const.Perks.SturdyTree, ::Const.Perks.CalmTree],
					Enemy = [], Class = [],
					Magic = [::Const.Perks.WarlockMagicTree],
					MagicChance = 1.0
				},
				veiled_mystic = {
					Weapon = [::Const.Perks.DaggerTree],
					Defense = [::Const.Perks.LightArmorTree],
					Traits = [::Const.Perks.CalmTree, ::Const.Perks.SturdyTree, ::Const.Perks.IndestructibleTree],
					Enemy = [], Class = [],
					Magic = [::Const.Perks.SeerMagicTree],
					MagicChance = 1.0
				},
				thief = {
					Weapon = [::Const.Perks.DaggerTree, ::Const.Perks.ThrowingTree],
					Defense = [::Const.Perks.LightArmorTree],
					Traits = [::Const.Perks.DeviousTree, ::Const.Perks.AgileTree, ::Const.Perks.ViciousTree],
					Enemy = [], Class = [], Magic = [],
					MagicChance = 0
				},
				beast_tamer = {
					// Cleaver is the in-game class for whips
					// (legend_cat_o_nine_tails declares WeaponType.Cleaver | Whip).
					Weapon = [::Const.Perks.SpearTree, ::Const.Perks.CleaverTree],
					Defense = [::Const.Perks.MediumArmorTree],
					Traits = [::Const.Perks.FitTree, ::Const.Perks.IndestructibleTree, ::Const.Perks.CalmTree],
					Enemy = [],
					Class = [::Const.Perks.DogBreederProfessionTree],
					Magic = [::Const.Perks.ConjurationMagicTree],
					MagicChance = 1.0
				},
				strongman = {
					Weapon = [::Const.Perks.HammerTree, ::Const.Perks.MaceTree, ::Const.Perks.PolearmTree],
					Defense = [::Const.Perks.HeavyArmorTree],
					Traits = [::Const.Perks.IndestructibleTree, ::Const.Perks.SturdyTree],
					Enemy = [], Magic = [],
					Class = [::Const.Perks.HammerClassTree],
					MagicChance = 0
				}
			};
			if (this.m.FlavorRole in roleBaselines) {
				local baseline = roleBaselines[this.m.FlavorRole];
				// Replace the universal Davkul Base with the role-specific pool.
				this.m.PerkTreeDynamicBase = {
					Weapon  = baseline.Weapon,
					Defense = baseline.Defense,
					Traits  = baseline.Traits,
					Enemy   = baseline.Enemy,
					Class   = baseline.Class,
					Magic   = baseline.Magic
				};
				// Tweak Mins so MagicChance lands per-role (caster roles roll
				// their magic baseline; non-casters never roll magic baseline).
				this.m.PerkTreeDynamicMins.MagicChance = baseline.MagicChance;
				// Re-roll the perk tree against the new pool. Reset cache slots
				// to null so buildPerkTree() actually re-rolls vs returning
				// the stale tree from character_background.onAdded's earlier call.
				this.m.PerkTree = null;
				this.m.PerkTreeMap = null;
				this.m.CustomPerkTree = null;
				if ("buildPerkTree" in this) this.buildPerkTree();
			}
		} catch (e) { ::logWarning("[davkul_circus] per-role baseline apply failed: " + e); }

		// v0.18.0: force a troupe-paint face brush from our own atlas.
		// MaraderRoster.SCTroupePaint contains 20 painted-face brush IDs
		// (sc_troupe_face_01..20) — fully clean-room, public-shippable.
		// Direct setBrush here is the LAST WRITER: overrides whatever
		// setStartValuesEx rolled. Runs for BOTH starters (via
		// setStartValuesEx in onSpawnAssets) AND scenario-converted hires
		// (via skills.add of a fresh bg in onHiredByScenario).
		if ("MaraderRoster" in ::getroottable() && "UseTroupePaint" in ::MaraderRoster && ::MaraderRoster.UseTroupePaint) {
			try {
				local container = this.getContainer();
				if (container != null) {
					local actor = container.getActor();
					if (actor != null
						&& actor.hasSprite("head")
						&& "SCTroupePaint" in ::MaraderRoster
						&& ::MaraderRoster.SCTroupePaint.len() > 0)
					{
						local pool = ::MaraderRoster.SCTroupePaint;
						local face = pool[::Math.rand(0, pool.len() - 1)];
						actor.getSprite("head").setBrush(face);
					}
				}
			} catch (e) { ::logWarning("[davkul_circus] troupe-paint face apply failed: " + e); }
		}

		// Per-role placeholder icon — uses thematically-fitting vanilla / ROTU
		// portraits until commissioned art lands. Avoids Golden Throne's
		// emperor/empress and Cinderwatch's crusader.png so the circus has its
		// own visual identity in the roster screen.
		local roleIcons = {
			dancer        = "ui/backgrounds/background_bladedancer.png",
			clown         = "ui/backgrounds/background_puppet.png",
			juggler       = "ui/backgrounds/rotu_bard.png",
			mystic        = "ui/backgrounds/background_hexe.png",
			veiled_mystic = "ui/backgrounds/background_widow.png",
			thief         = "ui/backgrounds/pickpocket.png",
			beast_tamer   = "ui/backgrounds/wildwoman.png",
			strongman     = "ui/backgrounds/background_gladiator_prizefighter.png"
		};
		if (this.m.FlavorRole in roleIcons) {
			this.m.Icon = roleIcons[this.m.FlavorRole];
		}

		local actor = this.getContainer().getActor();
		if (actor == null) return;

		// Backup post-hoc setName. Primary path is m.Names in create()
		// which Legends's onAdded reads to pick the name; this catch-all
		// fires after super in case any code-path stamped a vanilla name
		// before our pool was consulted.
		try {
			if ("StageNames" in ::MaraderRoster) {
				local pool = ::MaraderRoster.StageNames;
				actor.setName(pool[::Math.rand(0, pool.len() - 1)]);
			}
		} catch (e) {}

		// Apply unifying Davkul-Circus trait + Legends's "talented" so
		// these legendary hires actually climb the ladder.
		try {
			if (actor.getSkills().getSkillByID("trait.davkul_circus") == null) {
				actor.getSkills().add(::new("scripts/skills/traits/davkul_circus_trait"));
			}
		} catch (e) {}
		try {
			if (actor.getSkills().getSkillByID("trait.legend_talented") == null) {
				actor.getSkills().add(::new("scripts/skills/traits/legend_talented_trait"));
			}
		} catch (e) {}

		// v0.17.0: role-specific tattoo_head facepaint stripped — vanilla
		// brushes (warpaint, necro, kohl) aren't part of the curated 20
		// references; clean slate until the pixel-art for those references
		// lands. Mask helmet covers the face anyway, so paint was rarely
		// visible. Body tattoo block below stays — it's body, not face.

		// v0.15.3: 50% chance of a davkul body tattoo overlay
		// (tattoo_10/11/13/14/21 family per bandit_cutups.nut). Only
		// fires for male body sprites — female bodies have no matching
		// tattoo brush in the atlas. Gated on body brush prefix to
		// silence "Unknown Brush requested" log spam.
		try {
			if (this.Math.rand(1, 100) <= 50) {
				local body = actor.getSprite("body");
				local tattooBody = actor.getSprite("tattoo_body");
				if (body != null && tattooBody != null && body.getBrush() != null) {
					local bodyName = body.getBrush().Name;
					if (bodyName != null && bodyName.find("bust_body_") == 0) {
						local pool = [10, 11, 13, 14, 21];
						local pick = pool[this.Math.rand(0, pool.len() - 1)];
						tattooBody.setBrush("tattoo_" + pick + "_" + bodyName);
						tattooBody.Visible = true;
					}
				}
			}
		} catch (e) {}
	}

	function onSerialize(_out) {
		this.character_background.onSerialize(_out);
		_out.writeString(this.m.FlavorRole);
	}

	function onDeserialize(_in) {
		this.character_background.onDeserialize(_in);
		this.m.FlavorRole = _in.readString();
	}
});
