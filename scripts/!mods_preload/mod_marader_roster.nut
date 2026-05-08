::MaraderRoster <- {
	ID = "mod_marader_roster",
	Version = "1.0.0",
	Name = "Scumbags Circus"
};

::MaraderRoster.MH <- ::Hooks.register(::MaraderRoster.ID, ::MaraderRoster.Version, ::MaraderRoster.Name);

// Shared circus stage-name pool. Used by:
//   - davkul_circus_performer_background.create() (primary — sets m.Names so
//     Legends's character_background.onAdded picks from this pool)
//   - davkul_circus_performer_background.onAdded() (backup — actor.setName
//     after super)
//   - scumbags_circus_scenario.onSpawnAssets (last-writer for scenario
//     performers, after setStartValuesEx)
// v0.18.0: our own painted-face brush atlas (sc_troupe_paint.brush /
// sc_troupe_paint.png). 20 face brush IDs, each with a live + _dead
// variant. Generated procedurally from vanilla face bases via
// tools/troupe_paint_mockup.py + tools/troupe_paint_pack.py — fully
// clean-room, public-shippable, drops the MWU Cutups dependency for
// scumbags performer faces.
//
// Style mapping (1-indexed):
//   01-02 Pierrette    | 03-04 Harlequin diamond | 05-07 Sugar skull
//   08-10 Catrina rose | 11-12 Geisha minimalist | 13-14 Fae swirl
//   15-16 Kabuki lines | 17-19 Bauta             | 20 Harlequin diamond
::MaraderRoster.SCTroupePaint <- [
	"sc_troupe_face_01", "sc_troupe_face_02", "sc_troupe_face_03", "sc_troupe_face_04",
	"sc_troupe_face_05", "sc_troupe_face_06", "sc_troupe_face_07", "sc_troupe_face_08",
	"sc_troupe_face_09", "sc_troupe_face_10", "sc_troupe_face_11", "sc_troupe_face_12",
	"sc_troupe_face_13", "sc_troupe_face_14", "sc_troupe_face_15", "sc_troupe_face_16",
	"sc_troupe_face_17", "sc_troupe_face_18", "sc_troupe_face_19", "sc_troupe_face_20"
];

// Procedural face-paint application is parked. Atlas + brush IDs stay
// loaded so we can repurpose them as a faceplate / vanity-helm overlay
// later. Set true to re-enable face-brush override.
::MaraderRoster.UseTroupePaint <- false;

// Force-set a random troupe paint brush on an actor's head sprite.
// v0.18.1 fix: setStartValuesEx calls bg.setAppearance() AFTER bg.onAdded
// (Legends player.nut:1307 — line 1237 adds bg → fires onAdded; line 1307
// rolls appearance from m.Faces, overriding our onAdded force-set). So
// the paint must be re-applied at scenario level AFTER setStartValuesEx
// returns. This helper does that. Idempotent — call on starters via
// scenario.onSpawnAssets and on hires via onHiredByScenario.
::MaraderRoster.applyTroupePaintFace <- function (_actor) {
	if (_actor == null) return;
	if (!("UseTroupePaint" in ::MaraderRoster) || !::MaraderRoster.UseTroupePaint) return;
	if (!("SCTroupePaint" in ::MaraderRoster) || ::MaraderRoster.SCTroupePaint.len() == 0) return;
	try {
		if (!_actor.hasSprite("head")) return;
		local pool = ::MaraderRoster.SCTroupePaint;
		local face = pool[::Math.rand(0, pool.len() - 1)];
		_actor.getSprite("head").setBrush(face);
	} catch (e) {
		::logWarning("[scumbags_circus] applyTroupePaintFace failed: " + e);
	}
};

::MaraderRoster.StageNames <- [
	"Mad Tom", "The Fox", "Rooster", "Knuckles", "Squint",
	"Dirty Pete", "Whisper", "Boots", "Patches", "Stitches",
	"Hare-Lip", "One-Eye", "Limp", "Crooked Jim", "Wiggle",
	"Stab", "Fingers", "Mouse", "Crow", "Magpie",
	"Marigold", "Petals", "Tippy", "Mask", "Veil",
	"Smiles", "Grin", "Cheeks", "Topper", "Stilts",
	"Bones", "Tatters", "Prowler", "Whistle", "Breeze",
	"Dust", "Soot", "Ember", "Lash", "Twig",
	"Pip", "Fennel", "Sparrow", "Ferret", "Ratter",
	"Kingfisher", "Crowfoot", "Sleight", "Tarrow", "Fink",
	"Scrap", "Pickle", "Crumb", "Grub", "Cinder",
	"Bramble", "Thistle", "Splinter", "Husk", "Wisp",
	"Rattle", "Hush", "Nick", "Quill", "Sliver"
];

// Per-role armor + helmet loadouts for circus performers. Called from
// scenario.onSpawnAssets after setStartValuesEx so it overwrites the
// background's default addEquipment pick. Each role gets a 2-3 layer
// theatrical kit using Legends's setUpgrade() chain. All item paths
// verified against mod_legends-19.3.17/scripts/items/legend_*/.
//
// Layered visuals follow the cloth → mid-layer → cloak/overlay pattern
// (memory: feedback_legends_armor_layering.md).
::MaraderRoster.equipPerformerByRole <- function (_actor, _role) {
	if (_actor == null) return;
	local items = _actor.getItems();
	if (items == null) return;

	// Strip whatever the background gave us — clean slate per role.
	try {
		items.unequip(items.getItemAtSlot(::Const.ItemSlot.Body));
		items.unequip(items.getItemAtSlot(::Const.ItemSlot.Head));
	} catch (e) {}

	local function bodyAt(_path) {
		try { return ::new("scripts/items/" + _path); } catch (e) { return null; }
	}

	local body = null;
	local head = null;

	switch (_role) {
		case "dancer":
			// Mobile knife-dancer — gambeson + light mail + theatrical shoulder-cloth.
			body = bodyAt("legend_armor/cloth/legend_armor_gambeson");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/chain/legend_armor_mail_shirt_simple")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_shoulder_cloth")); } catch (e) {}
			}
			head = bodyAt("legend_helmets/hood/legend_helmet_cloth_bandana");
			if (head != null) {
				try { head.setUpgrade(bodyAt("legend_helmets/vanity/legend_helmet_feather_band")); } catch (e) {}
			}
			break;

		case "clown":
			// Crimson Clown — patched sackcloth + fur rabble + cloak.
			// Cutups-style hood-and-mask silhouette: patched hood under
			// a full face mask. The jester-hat earlier was too cartoonish
			// for the Davkul-cult tone; this is the deranged bandit-priest
			// look.
			body = bodyAt("legend_armor/cloth/legend_armor_sackcloth_patched");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/cloth/legend_armor_fur_rabble")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_cloak")); } catch (e) {}
			}
			head = bodyAt("legend_helmets/hood/legend_helmet_patched_hood");
			if (head != null) {
				try { head.setUpgrade(bodyAt("legend_helmets/hood/legend_helmet_full_mask")); } catch (e) {}
			}
			break;

		case "juggler":
			// Knife Juggler — quilted aketon + light mail + scarf wrap. Feathered hat for flair.
			body = bodyAt("legend_armor/cloth/legend_armor_quilted_aketon");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/chain/legend_armor_mail_shirt_simple")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_southern_scarf_wrap")); } catch (e) {}
			}
			// Cutups-style: padded cap + full face mask. The feathered hat
			// felt too noble; the mask reads as bandit-cult.
			head = bodyAt("legend_helmets/hood/legend_helmet_padded_cap");
			if (head != null) {
				try { head.setUpgrade(bodyAt("legend_helmets/hood/legend_helmet_full_mask")); } catch (e) {}
			}
			break;

		case "mystic":
			// Davkul Mystic — robes + noble shawl + relic hood. No metal.
			body = bodyAt("legend_armor/cloth/legend_armor_robes");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_noble_shawl")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_relic_hood")); } catch (e) {}
			}
			// Hood is on the body-cloak layer; no helmet slot piece.
			break;

		case "veiled_mystic":
			// Veiled Mystic — magic robes + scarf wrap + decorative hood + diviner wraps over the face.
			body = bodyAt("legend_armor/cloth/legend_armor_robes_magic");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_southern_scarf_wrap")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_decorative_hood")); } catch (e) {}
			}
			head = bodyAt("legend_helmets/hood/legend_helmet_diviner_wraps");
			break;

		case "thief":
			// Pickpocket Acrobat — studded aketon + mail + shoulder cloth. Chaperon under hood.
			body = bodyAt("legend_armor/cloth/legend_armor_studded_aketon");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/chain/legend_armor_mail_shirt_simple")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_shoulder_cloth")); } catch (e) {}
			}
			// Cutups-style: leather hood + full face mask. Cleaner thief
			// silhouette than chaperon, and matches the cult-bandit look
			// for the rest of the troupe.
			head = bodyAt("legend_helmets/hood/legend_helmet_leather_hood");
			if (head != null) {
				try { head.setUpgrade(bodyAt("legend_helmets/hood/legend_helmet_full_mask")); } catch (e) {}
			}
			break;

		case "beast_tamer":
			// Beast Tamer — primitive woodsman silhouette. v0.18.2 fix:
			// dropped plate-tier `thick_furs_armor` (rendered stretched
			// per user's screenshot — plate-tier armor needs cloth+chain
			// layered underneath to avoid sprite stretch). Sackcloth
			// patched cloth base + animal pelt cloak gives the rough
			// woodsman look without the layering issue. Leather hood
			// base + bear-head vanity crest unchanged.
			body = bodyAt("legend_armor/cloth/legend_armor_sackcloth_patched");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_animal_pelt")); } catch (e) {}
			}
			head = bodyAt("legend_helmets/hood/legend_helmet_leather_hood");
			if (head != null) {
				try { head.setUpgrade(bodyAt("legend_helmets/vanity/legend_helmet_bear_head")); } catch (e) {}
			}
			break;

		case "strongman":
			// Circus Strongman — bare-armed gladiator harness + fur rabble + sash.
			// 3-layer chain: cloth (gladiator harness) → cloth-mid (fur over
			// the shoulder) → cloak (sash, kept low-coverage for bare-armed look).
			body = bodyAt("legend_armor/cloth/legend_armor_southern_gladiator_harness");
			if (body != null) {
				try { body.setUpgrade(bodyAt("legend_armor/cloth/legend_armor_fur_rabble")); } catch (e) {}
				try { body.setUpgrade(bodyAt("legend_armor/cloak/legend_armor_sash")); } catch (e) {}
			}
			// Hood-slot headband — equips as base layer, no underlayer required.
			// "Typically worn by entertainers" per item flavor — fits the role.
			head = bodyAt("legend_helmets/hood/legend_helmet_southern_headband_coin");
			break;
	}

	if (body != null) try { items.equip(body); } catch (e) {}
	if (head != null) try { items.equip(head); } catch (e) {}

	// Strip the random weapon BB rolled in setStartValuesEx and equip
	// a role-fitting one. Bag drops a thrown ammo for ranged-flavored roles.
	try {
		items.unequip(items.getItemAtSlot(::Const.ItemSlot.Mainhand));
		items.unequip(items.getItemAtSlot(::Const.ItemSlot.Offhand));
	} catch (e) {}

	local function weapon(_path) {
		try { return ::new("scripts/items/weapons/" + _path); } catch (e) { return null; }
	}
	local mainhand = null;
	local offhand = null;
	local thrown = null;

	// All weapon paths verified against bandit_cutups.assignRandomEquipment
	// (mod_mwuprivateonly/scripts/entity/tactical/enemies/bandit_cutups.nut)
	// — those are proven-vanilla paths.
	switch (_role) {
		case "dancer":
			// Mobile knife-dancer — short curved blade + small dagger.
			mainhand = weapon("scramasax");
			offhand  = weapon("small_dagger");
			break;
		case "clown":
			// Crimson Clown — wicked axe (butcher-cleaver shape) +
			// small dagger. Punchline involves teeth.
			mainhand = weapon("wicked_axe");
			offhand  = weapon("small_dagger");
			break;
		case "juggler":
			// Knife Juggler — small knife + throwing knives in the bag.
			mainhand = weapon("small_knife");
			thrown   = weapon("throwing_knife");
			break;
		case "mystic":
			// Davkul Mystic — small ritual knife. The Brand is the
			// Maestro's sole identity weapon; mystics carry plain knives.
			mainhand = weapon("small_knife");
			break;
		case "veiled_mystic":
			// Veiled Mystic — small knife + small dagger.
			mainhand = weapon("small_knife");
			offhand  = weapon("small_dagger");
			break;
		case "thief":
			// Pickpocket Acrobat — paired daggers, pure rogue silhouette.
			mainhand = weapon("small_dagger");
			offhand  = weapon("small_dagger");
			break;
		case "beast_tamer":
			// Beast Tamer — boar spear (the bear takes its time).
			mainhand = weapon("boar_spear");
			break;
		case "strongman":
			// Circus Strongman — two-handed wooden hammer. Lifts wagons,
			// crushes ribs. No offhand — needs the swing room.
			mainhand = weapon("two_handed_wooden_hammer");
			if (mainhand == null) mainhand = weapon("morning_star");
			break;
	}

	if (mainhand != null) try { items.equip(mainhand); } catch (e) {}
	if (offhand != null) try { items.equip(offhand); } catch (e) {}
	if (thrown != null) try { items.addToBag(thrown); } catch (e) {}
};

// Apply davkul-troupe 0.85 saturation wash to performer body, helmet,
// and tattoo sprites. Mirrors the visual baseline used in
// `mod_mwuprivateonly/scripts/entity/tactical/enemies/bandit_cutups.nut`
// (the 0.85 setSaturation pass on body / helmet / helmet_damage). Gives
// the dirty bandit-cult look across the whole performer roster.
::MaraderRoster.applyTroupeWash <- function (_actor) {
	if (_actor == null) return;
	local slots = ["body", "armor", "armor_layer_chain", "armor_layer_plate",
		"armor_layer_tabbard", "armor_layer_cloak", "armor_layer_cloak_front",
		"armor_upgrade_back", "armor_upgrade_back_top", "armor_upgrade_front",
		"helmet", "helmet_damage",
		"helmet_helm", "helmet_helm_lower", "helmet_top", "helmet_top_lower",
		"helmet_vanity", "helmet_vanity_2", "helmet_vanity_lower",
		"tattoo_head"];
	foreach (s in slots) {
		try {
			if (_actor.hasSprite(s)) {
				_actor.getSprite(s).Saturation = 0.85;
			}
		} catch (e) {}
	}
};

// Random troupe mask — assigns one of 14 Legends mask helmets to a
// performer. Reserved for the 3 non-Maestro performers; the Maestro
// always wears `legend_helmet_facemask_named` (the named smile mask)
// per scenario.onSpawnAssets, so it's NOT in this pool.
//
// Each entry is {path, layer}. Layer is "top" / "helm" / "hood" /
// "standalone" — Legends's mask helmets are HelmetUpgrades, not
// standalone items. Top + helm layers REQUIRE a hood base via
// setUpgrade chain (the pattern equipPerformerByRole already uses for
// the role kits — see lines 83-86, 98-101, 134-137). Hood-layer items
// (full_mask) and vanilla `mask_of_davkul` ARE standalone helmets and
// equip directly.
//
// Pool covers human + cult + ancient + primitive face covers — visual
// variety for the troupe without breaking the masquerade aesthetic.
// Mummy / orc-horn / orc-metal masks deliberately excluded (don't fit
// the human circus look).
::MaraderRoster.TroupeMaskPool <- [
	{ id = "bauta",         path = "scripts/items/legend_helmets/top/legend_helmet_facemask",                  layer = "top"  },
	{ id = "colombina",     path = "scripts/items/legend_helmets/top/legend_helmet_eyemask",                   layer = "top"  },
	{ id = "plague_doctor", path = "scripts/items/legend_helmets/top/legend_helmet_mask_beak",                 layer = "top"  },
	{ id = "antico",        path = "scripts/items/legend_helmets/top/legend_helmet_ancient_mask",              layer = "top"  },
	{ id = "leone",         path = "scripts/items/legend_helmets/top/legend_helmet_ancient_lion_mask",         layer = "top"  },
	{ id = "barbuto",       path = "scripts/items/legend_helmets/top/legend_helmet_ancient_beard_mask",        layer = "top"  },
	{ id = "sole",          path = "scripts/items/legend_helmets/top/legend_helmet_golden_mask",               layer = "top"  },
	{ id = "flesh_saint",   path = "scripts/items/legend_helmets/top/legend_helmet_fleshcultist_mask",         layer = "top"  },
	{ id = "goblin_sneer",  path = "scripts/items/legend_helmets/top/legend_helmet_goblin_leather_mask",       layer = "top"  },
	{ id = "brute",         path = "scripts/items/legend_helmets/top/legend_helmet_orc_leather_mask",          layer = "top"  },
	{ id = "volto",         path = "scripts/items/legend_helmets/hood/legend_helmet_full_mask",                layer = "hood" },
	{ id = "gladiator",     path = "scripts/items/legend_helmets/helm/legend_helmet_southern_gladiator_helm_masked", layer = "helm" },
	{ id = "carrion",       path = "scripts/items/legend_helmets/helm/legend_helmet_rotten_flat_top_face_mask", layer = "helm" },
	{ id = "davkul_mask",   path = "scripts/items/helmets/legendary/mask_of_davkul",                           layer = "standalone" }
];

// Mask subclass registry. Each entry defines the mask's persona, flavor,
// and Arlecchino-style code-side tint palette. The scumbags_mask special
// skill (scripts/skills/special/scumbags_mask.nut) reads `name` + `flavor`
// for tooltip + getName, and dispatches mechanical effects in `onUpdate`
// via the SubclassID switch.
//
// Tint format: { r = [0.0..1.0], g, b, sat = [-1.0..1.0] } or null for none.
// Applied via varyColor + varySaturation on the mask sprite layer at
// equip time (Arlecchino aesthetic approximation: gold / red / black /
// wine palette variations on Legends mask brushes).
::MaraderRoster.MaskRegistry <- {
	// ── 14 troupe masks ──
	bauta         = { name = "The Bauta",         flavor = "Voiceless aristocrat. Speaks only with steel.",                  perkText = "[color=ffd44a]+5[/color] Melee Skill",                                                tint = { r = 0.05, g = 0.0, b = 0.0,  sat = 0.0 } },
	colombina     = { name = "The Colombina",     flavor = "Eye-mask sociable — laughs while the others stab.",              perkText = "[color=ffd44a]+5[/color] Resolve",                                                    tint = { r = 0.10, g = 0.05, b = 0.0, sat = 0.1 } },
	plague_doctor = { name = "The Plague Doctor", flavor = "Beaked, drawing affliction from those it touches.",              perkText = "Immune to [color=66ff66]Poison[/color]",                                              tint = { r = -0.05, g = -0.05, b = 0.05, sat = -0.1 } },
	antico        = { name = "The Antico",         flavor = "Classical bone-faced. Strikes through plate the old way.",       perkText = "[color=ffd44a]+5%[/color] Damage",                                                     tint = { r = 0.10, g = 0.10, b = 0.05, sat = 0.0 } },
	leone         = { name = "The Leone",          flavor = "Lion-faced. The roar steadies friends and shakes the rest.",     perkText = "[color=ffd44a]+5[/color] Resolve, morale loss [color=ffd44a]reduced 10%[/color]",     tint = { r = 0.15, g = 0.05, b = 0.0,  sat = 0.2 } },
	barbuto       = { name = "The Barbuto",        flavor = "Bearded patriarch. Stoic in every direction.",                   perkText = "[color=ffd44a]+5[/color] Melee Defense",                                              tint = { r = 0.0,  g = 0.0,  b = 0.0,  sat = -0.2 } },
	sole          = { name = "The Sole",            flavor = "Gilded sun-mask. Burns through fog and shadow.",                perkText = "[color=ffd44a]+1[/color] Vision",                                                     tint = { r = 0.20, g = 0.15, b = 0.0,  sat = 0.3 } },
	flesh_saint   = { name = "The Flesh Saint",    flavor = "Cult-relic visage. The skin under it has stopped bleeding.",     perkText = "Immune to [color=ff4444]Bleeding[/color]",                                            tint = { r = 0.05, g = -0.05, b = -0.05, sat = -0.15 } },
	goblin_sneer  = { name = "The Goblin Sneer",   flavor = "Sly tribal grin. Quick to move, quicker to vanish.",             perkText = "[color=ffd44a]+5[/color] Initiative",                                                 tint = { r = -0.05, g = 0.10, b = -0.05, sat = 0.1 } },
	brute         = { name = "The Brute",           flavor = "Heavyweight tribal slab. Built to take it.",                   perkText = "[color=ffd44a]+5%[/color] Hitpoints",                                                  tint = { r = 0.0,  g = 0.0,  b = 0.05, sat = -0.2 } },
	volto         = { name = "The Volto",           flavor = "Full-face wanderer. Endurance forged in the road.",             perkText = "[color=ffd44a]+10%[/color] Maximum Stamina",                                           tint = { r = 0.05, g = 0.0,  b = 0.10, sat = 0.0 } },
	gladiator     = { name = "The Gladiator",      flavor = "Arena reflex. Watches for the throw before it leaves the hand.", perkText = "[color=ffd44a]+5[/color] Ranged Defense",                                             tint = { r = 0.10, g = 0.05, b = 0.0,  sat = 0.1 } },
	carrion       = { name = "The Carrion",        flavor = "Necrotic edge. Every cut reads as a death-blow.",                perkText = "[color=ffd44a]+5%[/color] Damage",                                                    tint = { r = -0.10, g = -0.10, b = -0.05, sat = -0.15 } },
	davkul_mask   = { name = "Mask of Davkul",     flavor = "The cult's own face. Already blessed, doubly defended.",         perkText = "[color=ffd44a]+2[/color] Melee Defense, [color=ffd44a]+2[/color] Ranged Defense",     tint = { r = 0.05, g = 0.0,  b = 0.0,  sat = 0.1 } },

	// ── 7 Maestro archetypes (mirror scenario weapon kits) ──
	m_bauta     = { name = "Maestro Bauta",         flavor = "The voiceless one who leads. Fencing-line authority.",          perkText = "[color=ffd44a]+8[/color] Melee Skill",                                                tint = { r = 0.0, g = 0.0, b = 0.0, sat = -0.1 } },
	m_plague    = { name = "Maestro Plague Doctor", flavor = "The drawer of all afflictions, immune to its own work.",        perkText = "Immune to [color=66ff66]Poison[/color] and [color=ff4444]Bleeding[/color]",           tint = { r = 0.0, g = 0.0, b = 0.05, sat = -0.05 } },
	m_harlequin = { name = "Maestro Harlequin",     flavor = "Mercurial mask of a thousand strokes.",                         perkText = "[color=ffd44a]+8[/color] Initiative",                                                  tint = { r = 0.10, g = 0.05, b = 0.10, sat = 0.2 } },
	m_pierrot   = { name = "Maestro Pierrot",       flavor = "White-faced and silent. The blade comes before the question.",  perkText = "[color=ffd44a]+10%[/color] Damage",                                                   tint = { r = 0.15, g = 0.15, b = 0.15, sat = -0.3 } },
	m_volto     = { name = "Maestro Volto",         flavor = "The full mask. Plate falls away under the warhammer.",          perkText = "[color=ffd44a]+10%[/color] Damage",                                                    tint = { r = 0.05, g = 0.0,  b = 0.15, sat = 0.1 } },
	m_sole      = { name = "Maestro Sole",          flavor = "The gilded sun. Dominance by ceremony.",                        perkText = "[color=ffd44a]+1[/color] Vision, [color=ffd44a]+5[/color] Resolve",                  tint = { r = 0.25, g = 0.20, b = 0.0, sat = 0.4 } },
	m_gnaga     = { name = "Maestro Gnaga",         flavor = "The cunning cat — bite-then-numb tempo.",                       perkText = "[color=ffd44a]+5%[/color] Melee Skill",                                                tint = { r = 0.05, g = 0.10, b = 0.05, sat = 0.1 } }
};

// Apply an Arlecchino-palette tint to the mask's sprite layer at equip
// time. Looks up the SubclassID's tint config in MaskRegistry and
// applies varyColor + varySaturation to the layer the mask lives on
// (top / helm / vanity). Falls back silently if the layer isn't present
// or the tint is null.
::MaraderRoster.applyMaskTint <- function (_actor, _subclassID) {
	if (_actor == null || _subclassID == "") return;
	if (!(_subclassID in ::MaraderRoster.MaskRegistry)) return;
	local cfg = ::MaraderRoster.MaskRegistry[_subclassID];
	if (!("tint" in cfg) || cfg.tint == null) return;
	local layers = ["helmet_top", "helmet_helm", "helmet_vanity", "helmet"];
	foreach (layer in layers) {
		try {
			if (_actor.hasSprite(layer)) {
				local sprite = _actor.getSprite(layer);
				sprite.varyColor(cfg.tint.r, cfg.tint.g, cfg.tint.b);
				sprite.varySaturation(cfg.tint.sat);
				break; // tint the first present mask layer only
			}
		} catch (e) {}
	}
};

// Attach the scumbags_mask special skill keyed to a SubclassID. Idempotent —
// drops any existing scumbags_mask before adding the new one. Use _isMaestro
// = true for the upgraded baseline + Maestro-tier flavor.
::MaraderRoster.attachMaskSpecial <- function (_actor, _subclassID, _isMaestro) {
	if (_actor == null) return;
	try {
		local skills = _actor.getSkills();
		if (skills == null) return;
		local existing = skills.getSkillByID("special.scumbags_mask");
		if (existing != null) skills.removeByID("special.scumbags_mask");
		local mask = ::new("scripts/skills/special/scumbags_mask");
		if (mask == null) return;
		mask.setSubclass(_subclassID, _isMaestro);
		skills.add(mask);
	} catch (e) {
		::logWarning("[scumbags_circus] attachMaskSpecial failed (" + _subclassID + "): " + e);
	}
};

// Equip a layered mask helmet. For top/helm-layer upgrades, a low-profile
// base hood (legend_helmet_simple_hood) is created first and the mask is
// chained on via setUpgrade — matches the pattern equipPerformerByRole
// uses for circus role kits. Hood-layer + standalone items equip directly.
::MaraderRoster.equipMaskHelmet <- function (_items, _path, _layer) {
	if (_items == null || _path == null) return;
	try {
		local oldHead = _items.getItemAtSlot(::Const.ItemSlot.Head);
		if (oldHead != null) _items.unequip(oldHead);
		local mask = ::new(_path);
		if (mask == null) return;
		if (_layer == "top" || _layer == "helm") {
			local baseHood = ::new("scripts/items/legend_helmets/hood/legend_helmet_simple_hood");
			if (baseHood != null) {
				try { baseHood.setUpgrade(mask); } catch (eUp) {}
				_items.equip(baseHood);
			} else {
				_items.equip(mask);
			}
		} else {
			_items.equip(mask);
		}
	} catch (e) {
		::logWarning("[scumbags_circus] mask helmet equip failed (" + _path + " / " + _layer + "): " + e);
	}
};

::MaraderRoster.equipRandomTroupeMask <- function (_actor) {
	if (_actor == null) return;
	// v0.19.0 — gated by MSU MaskRollChance (default 100).
	local chance = ::MaraderRoster.getSetting("MaskRollChance", 100);
	if (::Math.rand(1, 100) > chance) return;
	local items = _actor.getItems();
	if (items == null) return;
	local pool = ::MaraderRoster.TroupeMaskPool;
	local pick = pool[::Math.rand(0, pool.len() - 1)];
	::MaraderRoster.equipMaskHelmet(items, pick.path, pick.layer);
	::MaraderRoster.applyMaskTint(_actor, pick.id);
	::MaraderRoster.attachMaskSpecial(_actor, pick.id, false);
};

// Per-piece random tint helper. Replaces the uniform setArmorSaturation
// pattern. Picks ONE visible armor/helmet sprite layer and applies a
// random color + saturation shift to just that piece — leaves the rest
// of the silhouette at engine-default. Result: thug with a faded red
// tabard alongside a normal-color body, raider with a green-tinged
// helmet, etc. Adds to the "robbed and pillaged" chaos visual.
::MaraderRoster.tintRandomPiece <- function (_actor) {
	// v0.19.0 — gated by MSU TintRollChance (default 100).
	local chance = ::MaraderRoster.getSetting("TintRollChance", 100);
	if (::Math.rand(1, 100) > chance) return;
	local candidates = [
		"armor", "surcoat",
		"armor_layer_chain", "armor_layer_plate", "armor_layer_tabbard",
		"armor_layer_cloak", "armor_layer_cloak_front",
		"armor_upgrade_back", "armor_upgrade_back_top", "armor_upgrade_front",
		"helmet",
		"helmet_helm", "helmet_top", "helmet_vanity"
	];
	// Filter to layers actually present on this actor.
	local present = [];
	foreach (id in candidates) {
		try { if (_actor.hasSprite(id)) present.push(id); } catch (e) {}
	}
	if (present.len() == 0) return;
	local pick = present[::Math.rand(0, present.len() - 1)];
	try {
		local sprite = _actor.getSprite(pick);
		// FB-style natural variation, dialed wider for chaos visibility:
		// per-channel ±15% color + ±30% saturation. Won't push the piece
		// into outright primary colors but produces a clearly-different
		// hue/wear from the other pieces.
		sprite.varyColor(0.15, 0.15, 0.15);
		sprite.varySaturation(0.3);
	} catch (e) {}
};

// Scavenged-loot chaos helper — Legends-API safe.
//
// Pool entries are 2-tuples [type, value]:
//   ["ns", ::Legends.Armor.Standard.X]   — uses Legends's pickArmor/pickHelmet
//                                          API; auto-tracks Legends path changes,
//                                          honors any rebalanced configs
//   ["raw", "scripts/items/.../X"]        — direct ::new() for items not in the
//                                          Legends namespace (named cloaks,
//                                          named helmets, weapons, shields —
//                                          Legends has no pickWeapon/pickShield
//                                          API so weapons/shields are all raw)
//
// _tier:
//   "chaos" — mixed-quality pool. Pillager loot — vanilla mid/low + a few
//             famed Legends-internal pieces. Use for bandit thug/raider/poacher,
//             orc elite/berserker, goblin plunderer/harrier/berserker.
//   "named" — uniform high-quality pool. Mid-elite tier — varied within
//             "all famed" so the unit reads coordinated. Use for bandit
//             veteran, goblin tribe defender.
//
// Boss-tier (orc tyrant, mummy queen, vampire lord, hexe leader, banshee,
// wicht, MR bodyguards, wolf alpha) skips scavenge entirely.
//
// Defensive design: each ::new()/pickArmor()/equip() wrapped in try/catch.
// If a Legends-internal raw path goes stale on a future Legends version,
// that specific entry silently no-ops — feature variety degrades but the
// mod still runs. Namespace entries auto-update via Legends's API.
//
// Verified against vanilla + Legends 19.3.16 on 2026-04-28.
::MaraderRoster.scavengeLoot <- function (_actor, _chance, _tier = "chaos") {
	// v0.19.0 — multiplier from MSU ScavengeChanceMult (default 1.0). Cap at 100.
	local mult = ::MaraderRoster.getSetting("ScavengeChanceMult", 1.0);
	local effective = (_chance * mult).tointeger();
	if (effective > 100) effective = 100;
	if (effective < 0) effective = 0;
	if (::Math.rand(1, 100) > effective) return false;

	local chaosPool = {
		body = [
			["ns",  ::Legends.Armor.Standard.gambeson],
			["ns",  ::Legends.Armor.Standard.padded_surcoat],
			["ns",  ::Legends.Armor.Standard.leather_lamellar],
			["ns",  ::Legends.Armor.Standard.mail_shirt],
			["ns",  ::Legends.Armor.Standard.leather_wraps],
			["raw", "scripts/items/legend_armor/named/legend_armor_named_tabard"],
			["raw", "scripts/items/legend_armor/cloak/legend_armor_cloak_rich"],
			["raw", "scripts/items/legend_armor/cloak/legend_armor_cloak_fur"],
			["raw", "scripts/items/legend_armor/cloak/legend_armor_cloak_noble"]
		],
		head = [
			["ns",  ::Legends.Helmet.Standard.sallet_helmet],
			["ns",  ::Legends.Helmet.Standard.barbute_helmet],
			["ns",  ::Legends.Helmet.Standard.nasal_helmet],
			["raw", "scripts/items/legend_helmets/hood/legend_helmet_aventail_named"],
			["raw", "scripts/items/legend_helmets/helm/legend_helmet_kettle_helm"],
			["raw", "scripts/items/legend_helmets/helm/legend_helmet_kettle_hat"]
		],
		mainhand = [
			["raw", "scripts/items/weapons/named/named_sword"],
			["raw", "scripts/items/weapons/named/named_axe"],
			["raw", "scripts/items/weapons/arming_sword"],
			["raw", "scripts/items/weapons/falchion"],
			["raw", "scripts/items/weapons/hand_axe"],
			["raw", "scripts/items/weapons/military_pick"]
		],
		offhand = [
			["raw", "scripts/items/shields/named/named_bandit_kite_shield"],
			["raw", "scripts/items/shields/named/named_bandit_heater_shield"],
			["raw", "scripts/items/shields/heater_shield"],
			["raw", "scripts/items/shields/kite_shield"],
			["raw", "scripts/items/shields/wooden_shield"]
		]
	};

	local namedPool = {
		body = [
			["raw", "scripts/items/legend_armor/named/legend_armor_named_tabard"],
			["raw", "scripts/items/legend_armor/cloak/legend_armor_cloak_rich"],
			["raw", "scripts/items/legend_armor/cloak/legend_armor_cloak_emperors"]
		],
		head = [
			["raw", "scripts/items/legend_helmets/hood/legend_helmet_aventail_named"],
			["raw", "scripts/items/legend_helmets/helm/legend_helmet_bascinet_named"],
			["raw", "scripts/items/legend_helmets/top/legend_helmet_facemask_named"]
		],
		mainhand = [
			["raw", "scripts/items/weapons/named/named_sword"],
			["raw", "scripts/items/weapons/named/named_axe"],
			["raw", "scripts/items/weapons/named/named_warhammer"],
			["raw", "scripts/items/weapons/named/named_warbrand"]
		],
		offhand = [
			["raw", "scripts/items/shields/named/named_full_metal_heater_shield"],
			["raw", "scripts/items/shields/named/named_red_white_shield"],
			["raw", "scripts/items/shields/named/named_shield"]
		]
	};

	local pools = (_tier == "named") ? namedPool : chaosPool;
	local slots = ["body", "head", "mainhand", "offhand"];
	local slot = slots[::Math.rand(0, slots.len() - 1)];
	local pool = pools[slot];
	if (pool.len() == 0) return false;
	local entry = pool[::Math.rand(0, pool.len() - 1)];
	local kind = entry[0];
	local value = entry[1];

	local slotConst;
	switch (slot) {
		case "body":     slotConst = ::Const.ItemSlot.Body; break;
		case "head":     slotConst = ::Const.ItemSlot.Head; break;
		case "mainhand": slotConst = ::Const.ItemSlot.Mainhand; break;
		case "offhand":  slotConst = ::Const.ItemSlot.Offhand; break;
	}

	local item = null;
	try {
		if (kind == "ns") {
			// Route through Legends's pickArmor/pickHelmet — auto-tracks
			// any path changes Legends makes between versions.
			if (slot == "body") {
				item = ::Const.World.Common.pickArmor([[1, value]]);
			} else if (slot == "head") {
				item = ::Const.World.Common.pickHelmet([[1, value]]);
			}
		} else {
			// Direct ::new() for raw paths (Legends-internal cloaks +
			// named pieces, all weapons, all shields).
			item = ::new(value);
		}
	} catch (e) {}

	if (item == null) return false;

	try {
		local items = _actor.getItems();
		local cur = items.getItemAtSlot(slotConst);
		if (cur != null) items.unequip(cur);
		items.equip(item);
		return true;
	} catch (e) { return false; }
};

// v0.17.0: applyLowbornTattoo + applyTroupePaint + character_background
// hook all stripped. They applied vanilla tattoo_head brushes (warpaint,
// necro, kohl, etc.) which aren't part of the curated 20 facepaint
// references we're commissioning pixel art for. Clean slate until
// those land. The `ScumbagsTattooApplied` and `ScumbagsTroupePaint`
// actor flags become orphaned but harmless (just persisted booleans).

// ── Dependencies (documentation only — no hard-require gate) ──────────
// Same convention as Golden Throne / Cinderwatch / Unified Patch.
::MaraderRoster.Deps <- {
	Required = {
		mod_legends      = "19.3.18",
		mod_ROTUC        = "2.1.2",
		mod_msu          = "1.2.7",
		mod_modern_hooks = "0.4.0"
	},
	TestedAgainst = {},
	SaveCompatFrom = "0.1.0"
};

::MaraderRoster.MH.queue(">mod_legends", ">mod_msu", function () {
	::logInfo("[" + ::MaraderRoster.ID + " v" + ::MaraderRoster.Version + "] registering troop specs.");

	// Register the Scumbags Circus intro event. Greenwood Outlaws scenario
	// + intro stay parked as drafts in docs/ until we ship them.
	if ("World" in ::getroottable() && "Events" in ::World && ::World.Events != null) {
		try { ::World.Events.register("event.sc_scumbags_circus_intro", "scripts/events/events/scenario/sc_scumbags_circus_intro_event"); } catch (e) {}
	}

	if (!("Const" in ::getroottable())
		|| !("World" in ::Const)
		|| !("Spawn" in ::Const.World)
		|| !("Troops" in ::Const.World.Spawn))
	{
		::logWarning("[" + ::MaraderRoster.ID + "] Spawn.Troops not available — entities won't be wireable into scripted combat.");
		return;
	}

	// Faction omitted on each spec — matches vanilla pattern; Faction
	// is set at spawn-time via newslot in the calling event.
	local goblins = [
		{ key = "MR_GoblinHarrier",       script = "scripts/entity/tactical/enemies/mr_goblin_harrier" },
		{ key = "MR_GoblinPlunderer",     script = "scripts/entity/tactical/enemies/mr_goblin_plunderer" },
		{ key = "MR_GoblinBerserker",     script = "scripts/entity/tactical/enemies/mr_goblin_berserker" },
		{ key = "MR_GoblinTribeDefender", script = "scripts/entity/tactical/enemies/mr_goblin_tribe_defender" },
		{ key = "MR_GoblinWitchDoctor",   script = "scripts/entity/tactical/enemies/mr_goblin_witch_doctor" }
	];

	foreach (e in goblins) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = ::Const.EntityType.GoblinAmbusher,
			Variant  = 0,
			Script   = e.script,
			Strength = 8,
			Cost     = 8,
			Row      = 0
		};
	}

	// Orc-bucket portable variants. Behemoth uses Legends sprite brushes
	// (legend_orc_behemoth_body_01 etc.) with vanilla bust_orc_03_*
	// fallbacks if the asset pack is missing — see entity for details.
	local orcs = [
		{ key = "MR_OrcElite",        script = "scripts/entity/tactical/enemies/mr_orc_elite",         id = ::Const.EntityType.OrcWarrior,   strength = 60 },
		{ key = "MR_OrcMadBerserker", script = "scripts/entity/tactical/enemies/mr_orc_mad_berserker", id = ::Const.EntityType.OrcBerserker, strength = 50 },
		{ key = "MR_OrcTyrant",       script = "scripts/entity/tactical/enemies/mr_orc_tyrant",        id = ::Const.EntityType.OrcWarlord,   strength = 90 },
		{ key = "MR_OrcBehemoth",     script = "scripts/entity/tactical/enemies/mr_orc_behemoth",      id = ::Const.EntityType.OrcWarlord,   strength = 120 }
	];

	foreach (e in orcs) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	// Bandit-bucket portable variants. Inherit Legends's randomized
	// unit abstract for appearance/equipment rolling. Wolf-rider /
	// rabble / low-tier duplicates excluded.
	local bandits = [
		{ key = "MR_BanditThug",    script = "scripts/entity/tactical/enemies/mr_bandit_thug",    id = ::Const.EntityType.BanditThug,    strength = 6 },
		{ key = "MR_BanditRaider",  script = "scripts/entity/tactical/enemies/mr_bandit_raider",  id = ::Const.EntityType.BanditRaider,  strength = 14 },
		{ key = "MR_BanditPoacher", script = "scripts/entity/tactical/enemies/mr_bandit_poacher", id = ::Const.EntityType.BanditPoacher, strength = 8 },
		{ key = "MR_BanditCaptain", script = "scripts/entity/tactical/enemies/mr_bandit_captain", id = ::Const.EntityType.BanditRaider,  strength = 22 },
		{ key = "MR_BanditVeteran", script = "scripts/entity/tactical/enemies/mr_bandit_veteran", id = ::Const.EntityType.BanditVeteran, strength = 30 }
	];

	foreach (e in bandits) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	// Undead-bucket portable variants. Wicht / banshee / vampire_lord
	// excluded (custom rendering with distort animations + heavy
	// actor-class overrides). Skin ghoul ports as a code-only buffed
	// vanilla ghoul; full Legends size-grow + swallow-whole mechanics
	// not portable cleanly without their custom sprite atlas.
	local undead = [
		{ key = "MR_SkeletonGladiator", script = "scripts/entity/tactical/enemies/mr_skeleton_gladiator", id = ::Const.EntityType.SkeletonLight,     strength = 18 },
		{ key = "MR_SkinGhoul",         script = "scripts/entity/tactical/enemies/mr_skin_ghoul",         id = ::Const.EntityType.Ghoul,              strength = 14 },
		{ key = "MR_SkinGhoulMed",      script = "scripts/entity/tactical/enemies/mr_skin_ghoul_med",     id = ::Const.EntityType.Ghoul,              strength = 22 },
		{ key = "MR_SkinGhoulHigh",     script = "scripts/entity/tactical/enemies/mr_skin_ghoul_high",    id = ::Const.EntityType.Ghoul,              strength = 32 },
		{ key = "MR_MummyLight",        script = "scripts/entity/tactical/enemies/mr_mummy_light",        id = ::Const.EntityType.LegendMummyLight,   strength = 16 },
		{ key = "MR_MummyMedium",       script = "scripts/entity/tactical/enemies/mr_mummy_medium",       id = ::Const.EntityType.LegendMummyMedium,  strength = 28 },
		{ key = "MR_MummyHeavy",        script = "scripts/entity/tactical/enemies/mr_mummy_heavy",        id = ::Const.EntityType.LegendMummyHeavy,   strength = 45 },
		{ key = "MR_MummyPriest",       script = "scripts/entity/tactical/enemies/mr_mummy_priest",       id = ::Const.EntityType.LegendMummyPriest,  strength = 60 },
		{ key = "MR_MummyQueen",        script = "scripts/entity/tactical/enemies/mr_mummy_queen",        id = ::Const.EntityType.LegendMummyQueen,   strength = 80 }
	];

	foreach (e in undead) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	// Beasts-bucket portable variants. White direwolf re-skins via
	// Legends's brushes with vanilla direwolf fallback. Bear / alps /
	// stollwurm / basilisks / demons deferred — each is a Behemoth-class
	// effort that needs its own focused session.
	local beasts = [
		{ key = "MR_WhiteDirewolf",          script = "scripts/entity/tactical/enemies/mr_white_direwolf",            id = ::Const.EntityType.Direwolf,   strength = 30 },
		{ key = "MR_WhiteDirewolfBodyguard", script = "scripts/entity/tactical/enemies/mr_white_direwolf_bodyguard", id = ::Const.EntityType.Direwolf,   strength = 36 },
		{ key = "MR_WolfAlpha",              script = "scripts/entity/tactical/enemies/mr_wolf_alpha",                id = ::Const.EntityType.Direwolf,   strength = 60 },
		{ key = "MR_Bear",                   script = "scripts/entity/tactical/enemies/mr_bear",                      id = ::Const.EntityType.LegendBear, strength = 70 }
	];

	foreach (e in beasts) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	// Spiders-bucket portable variants. Redback re-skins via Legends's
	// brushes with vanilla spider fallback. Spider cluster deferred
	// (custom multi-entity rendering).
	local spiders = [
		{ key = "MR_RedbackSpider",          script = "scripts/entity/tactical/enemies/mr_redback_spider",          id = ::Const.EntityType.Spider, strength = 22 },
		{ key = "MR_RedbackSpiderBodyguard", script = "scripts/entity/tactical/enemies/mr_redback_spider_bodyguard", id = ::Const.EntityType.Spider, strength = 26 }
	];

	foreach (e in spiders) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	// Bosses-bucket. Each inherits its respective Legends class
	// directly (Legends is hard dep) and overrides only stat bumps +
	// extra perks. The parents handle all the heavy custom rendering
	// (distort animations, undead flags, custom death decals, charm
	// mechanics, gender-pair rolls).
	local bosses = [
		{ key = "MR_Wicht",        script = "scripts/entity/tactical/enemies/mr_wicht",        id = ::Const.EntityType.LegendWicht,       strength = 50 },
		{ key = "MR_Banshee",      script = "scripts/entity/tactical/enemies/mr_banshee",      id = ::Const.EntityType.LegendBanshee,     strength = 60 },
		{ key = "MR_VampireLord",  script = "scripts/entity/tactical/enemies/mr_vampire_lord", id = ::Const.EntityType.LegendVampireLord, strength = 100 },
		{ key = "MR_HexeLeader",   script = "scripts/entity/tactical/enemies/mr_hexe_leader",  id = ::Const.EntityType.LegendHexeLeader,  strength = 110 }
	];

	foreach (e in bosses) {
		if (e.key in ::Const.World.Spawn.Troops) continue;
		::Const.World.Spawn.Troops[e.key] <- {
			ID       = e.id,
			Variant  = 0,
			Script   = e.script,
			Strength = e.strength,
			Cost     = e.strength,
			Row      = 0
		};
	}

	local roster = [];
	roster.extend(goblins);
	roster.extend(orcs);
	roster.extend(bandits);
	roster.extend(undead);
	roster.extend(beasts);
	roster.extend(spiders);
	roster.extend(bosses);

	::logInfo("[" + ::MaraderRoster.ID + "] " + roster.len() + " troop specs registered.");
});

// ── Spawn-pool integration (added v0.7.4) ─────────────────────────────
// Pushes MR variants into Legends's faction spawn pools so they appear
// in organic world spawns. Without this block, MR specs were registered
// in Const.World.Spawn.Troops but unreachable by the world's spawn-roll
// system — only direct startScriptedCombat could summon them.
//
// MR_Bear is intentionally skipped (parked bug — `the index 'm' does
// not exist` log spam after two attempted fixes). Mummies are skipped
// because Legends mummies are scenario/contract-spawned, not roamer-
// pool members; pushing them would mean rolling mummies as random
// roamers which doesn't match canonical behavior.

::MaraderRoster.MH.queue(">mod_legends", ">mod_msu", function () {
	if (!("Const" in ::getroottable()) || !("World" in ::Const) || !("Spawn" in ::Const.World)) {
		::logWarning("[" + ::MaraderRoster.ID + "] Const.World.Spawn missing — spawn-pool integration skipped.");
		return;
	}

	// Find the bucket whose Types array contains an entry with Type == anchor,
	// push newEntry into that same Types array. Returns count of pools updated.
	local _addBeside = function (spawnPool, anchorTypeKey, newEntry) {
		if (spawnPool == null || !("Troops" in spawnPool)) return 0;
		if (!(anchorTypeKey in ::Const.World.Spawn.Troops)) return 0;
		local anchor = ::Const.World.Spawn.Troops[anchorTypeKey];
		local injected = 0;
		foreach (slot in spawnPool.Troops) {
			if (!("Types" in slot)) continue;
			foreach (t in slot.Types) {
				if ("Type" in t && t.Type == anchor) {
					slot.Types.push(newEntry);
					injected++;
					break;  // only push once per slot, even if anchor appears multiple times
				}
			}
		}
		return injected;
	};

	local _addToPool = function (poolName, mrKey, anchorKey, minR, cost) {
		if (!(poolName in ::Const.World.Spawn)) return 0;
		if (!(mrKey in ::Const.World.Spawn.Troops)) return 0;
		local entry = {
			Type = ::Const.World.Spawn.Troops[mrKey],
			MinR = minR,
			Cost = cost
		};
		return _addBeside(::Const.World.Spawn[poolName], anchorKey, entry);
	};

	local total = 0;

	// ── Bandits (push into BanditRoamers, BanditRaiders, BanditDefenders) ──
	foreach (pool in ["BanditRoamers", "BanditRaiders", "BanditDefenders"]) {
		total += _addToPool(pool, "MR_BanditThug",     "BanditThug",          80,  9);
		total += _addToPool(pool, "MR_BanditPoacher",  "BanditRabblePoacher", 80,  9);
		total += _addToPool(pool, "MR_BanditRaider",   "BanditRaider",        250, 22);
		total += _addToPool(pool, "MR_BanditVeteran",  "BanditVeteran",       525, 32);
	}

	// ── Goblins (GoblinRoamers, GoblinRaiders, GoblinDefenders) ──
	foreach (pool in ["GoblinRoamers", "GoblinRaiders", "GoblinDefenders"]) {
		total += _addToPool(pool, "MR_GoblinHarrier",       "GoblinAmbusher", 100, 12);
		total += _addToPool(pool, "MR_GoblinPlunderer",     "GoblinAmbusher", 200, 14);
		total += _addToPool(pool, "MR_GoblinBerserker",     "GoblinBerserker", 250, 16);
		total += _addToPool(pool, "MR_GoblinTribeDefender", "GoblinShieldwall", 300, 18);
		total += _addToPool(pool, "MR_GoblinWitchDoctor",   "GoblinShaman",    400, 22);
	}

	// ── Orcs (OrcRoamers, OrcRaiders, OrcDefenders) ──
	foreach (pool in ["OrcRoamers", "OrcRaiders", "OrcDefenders"]) {
		total += _addToPool(pool, "MR_OrcElite",        "OrcWarrior",  250, 22);
		total += _addToPool(pool, "MR_OrcMadBerserker", "OrcBerserker", 350, 28);
		total += _addToPool(pool, "MR_OrcTyrant",       "OrcWarlord",  600, 50);
		total += _addToPool(pool, "MR_OrcBehemoth",     "OrcWarlord",  700, 55);
	}

	// ── Undead (skeletons + ghouls in UndeadArmy / VampiresAndSkeletons) ──
	foreach (pool in ["UndeadArmy", "VampiresAndSkeletons"]) {
		total += _addToPool(pool, "MR_SkeletonGladiator", "SkeletonHeavy", 300, 18);
		total += _addToPool(pool, "MR_SkinGhoul",         "Ghoul",         100, 8);
		total += _addToPool(pool, "MR_SkinGhoulMed",      "Ghoul",         250, 14);
		total += _addToPool(pool, "MR_SkinGhoulHigh",     "Ghoul",         450, 22);
	}

	// ── Beasts (Spiders, Direwolves) ──
	total += _addToPool("Spiders", "MR_RedbackSpider",            "Spider",   100, 7);
	total += _addToPool("Spiders", "MR_RedbackSpiderBodyguard",   "Spider",   250, 12);
	total += _addToPool("Direwolves", "MR_WhiteDirewolf",           "Direwolf", 200, 10);
	total += _addToPool("Direwolves", "MR_WhiteDirewolfBodyguard",  "Direwolf", 350, 14);
	total += _addToPool("Direwolves", "MR_WolfAlpha",               "Direwolf", 500, 20);

	// ── Boss-tier (Vampires, Wicht, Banshee, Hexe — champion slots) ──
	// Lower confidence on exact anchor existence in Legends 19.3.19;
	// _addToPool returns 0 silently if the anchor isn't found, so a
	// missed pool is logged in the total without crashing.
	total += _addToPool("Vampires", "MR_VampireLord", "LegendVampireLord", 600, 50);
	foreach (pool in ["UndeadArmy", "Necromancer"]) {
		total += _addToPool(pool, "MR_Wicht",   "LegendWicht",   500, 35);
		total += _addToPool(pool, "MR_Banshee", "LegendBanshee", 600, 40);
	}
	total += _addToPool("HexenAndMore", "MR_HexeLeader", "Hexe", 600, 50);

	::logInfo("[" + ::MaraderRoster.ID + "] spawn-pool integration applied: " + total + " injection points across Legends spawn rosters. MR variants now reachable via organic world spawns.");
});

// ── Scumbags Circus origin scenario (v0.9.0) ─────────────────────────
// The scenario class file at scripts/scenarios/world/
// scumbags_circus_scenario.nut auto-loads from the zip path. The
// background + trait files at scripts/skills/backgrounds/ and
// scripts/skills/traits/ also auto-load.
//
// This block: ROTU integration. `>mod_ROTUC` queue so Mod_ROTU.Scenario
// / ValidOriginIDs are present before we push.

::MaraderRoster.MH.queue(">mod_ROTUC", ">mod_legends", ">mod_msu", function () {
	if ("Mod_ROTU" in ::getroottable() && "Scenario" in ::Mod_ROTU && "ValidOriginIDs" in ::Mod_ROTU) {
		try {
			if (!("ScumbagsCircus" in ::Mod_ROTU.Scenario)) {
				::Mod_ROTU.Scenario.ScumbagsCircus <- "scenario.scumbags_circus";
			}
			if (::Mod_ROTU.ValidOriginIDs.find("scenario.scumbags_circus") == null) {
				::Mod_ROTU.ValidOriginIDs.push("scenario.scumbags_circus");
			}
			::logInfo("[" + ::MaraderRoster.ID + "] scenario.scumbags_circus registered with ROTU.");
		} catch (e) {
			::logWarning("[" + ::MaraderRoster.ID + "] ROTU scenario hook failed: " + e);
		}
	}
});

// ── MSU mod settings scaffold ───────────────────────────────────────────────
// Page-based scaffold so future Scumbags Circus tunables drop in cleanly:
//   "Boss Scaling" page → RoTu mini-boss curve, future variant chances
//   "Performer Tuning" page → starting wealth, role bonuses, etc. (parked)
//   "Misc" page → log toggles, dev-test flags (parked)
//
// All settings persist via MSU's standard PersistentData. Read with:
//   ::MaraderRoster.MSUMod.ModSettings.getSetting("settingId").getValue()
::MaraderRoster.MH.queue(">mod_msu", function () {
	if (!("MSU" in ::getroottable())
		|| !("Class" in ::MSU)
		|| !("Mod" in ::MSU.Class))
	{
		::logWarning("[" + ::MaraderRoster.ID + "] MSU not available — settings page skipped.");
		return;
	}

	::MaraderRoster.MSUMod <- ::MSU.Class.Mod(
		::MaraderRoster.ID,
		::MaraderRoster.Version,
		::MaraderRoster.Name
	);

	// Boss Scaling page — first tunable goes here.
	local pageBoss = ::MaraderRoster.MSUMod.ModSettings.addPage("Boss Scaling");
	pageBoss.addTitle("BossScalingTitle",
		"World Mini-Boss Scaling",
		"Adjusts how often regular enemy units promote to mini-boss tier as the campaign ages. Affects ALL combats stack-wide when enabled, not just Scumbags Circus.");

	pageBoss.addBooleanSetting(
		"RotuMinibossScaling",
		false,  // default OFF — opt-in
		"RoTu - mini boss scaling",
		"Replaces ROTU's default Day 200 cap with a smoother Day 500 curve, and drops ROTU's hard 'every variant troop becomes a miniboss past Day 100' override. Result: mini-bosses ramp up gradually over a longer arc instead of saturating mid-campaign. Default OFF — opt in for longer / smoother boss progression."
	);

	// v0.19.0 — Performer Tuning page. Per-actor decoration chance knobs
	// for the troupe (mask / tint / scavenge). All read at the call site
	// so toggling is live mid-campaign.
	local pagePerf = ::MaraderRoster.MSUMod.ModSettings.addPage("Performer Tuning");
	pagePerf.addTitle("PerformerTuningTitle",
		"Per-Actor Decoration Chances",
		"How often Scumbags decoration applies to fresh spawns. Affects every Scumbags-tagged spawn, not just the scenario.");
	pagePerf.addRangeSetting("MaskRollChance", 100, 0, 100, 5,
		"Troupe-mask roll chance",
		"Chance a non-Maestro rolls a troupe mask. Maestros always get their archetype mask.");
	pagePerf.addRangeSetting("TintRollChance", 100, 0, 100, 5,
		"Per-piece tint roll chance",
		"Chance a spawn gets one armor or helmet layer recolored.");
	pagePerf.addRangeSetting("ScavengeChanceMult", 1.0, 0.0, 2.0, 0.1,
		"Scavenged-loot chance multiplier",
		"Multiplier on raider scavenge chance. 0 = none, 1 = default 20-35%, 2 = doubled (capped at 100%).");
	pagePerf.addBooleanSetting("VerboseLog", false,
		"Verbose logging",
		"Extra log lines for masks, tints, scavenge, and chaos points.");

	::logInfo("[" + ::MaraderRoster.ID + "] MSU mod-settings page registered.");
});

// v0.19.0 — settings reader. Wraps MSU lookup in try/catch with static-default
// fallback so pre-MSU-init reads during Modern Hooks order resolution don't
// throw. Same pattern as Cinderwatch + Golden Throne.
::MaraderRoster.getSetting <- function (_key, _default) {
	try {
		if (!("MSUMod" in ::MaraderRoster)) return _default;
		local mod = ::MaraderRoster.MSUMod;
		if (mod == null) return _default;
		local s = mod.ModSettings.getSetting(_key);
		if (s == null) return _default;
		return s.getValue();
	} catch (e) {}
	return _default;
};

// ── RoTu mini-boss scaling override (gated on MSU setting) ─────────────────
// Runs after unified stack patch's addTroop replacement. When the MSU toggle
// is ON, replaces ::Const.World.Common.addTroop with our extended-curve
// version. When OFF, leaves the unified-patch's vanilla-faithful addTroop
// in place. Setting is read INSIDE the function so toggling it mid-campaign
// takes effect on next combat.
::MaraderRoster.MH.queue(">zzmod_unified_stack_patch", ">mod_ROTUC", ">mod_legends", ">mod_msu", function () {
	::Const.World.Common.addTroop = function ( _party, _troop, _updateStrength = true, _minibossify = 0 )
	{
		local troop = clone _troop.Type;
		troop.Party   <- this.WeakTableRef(_party);
		troop.Faction <- _party.getFaction();
		troop.Name    <- "";
		if ("Credits" in _troop) { troop.Credits <- _troop.Credits; }

		local days = this.World.getTime().Days;

		// Read MSU setting at invocation time so toggling is live.
		local rotuMinibossScaling = false;
		try {
			if ("MaraderRoster" in ::getroottable()
				&& "MSUMod" in ::MaraderRoster
				&& ::MaraderRoster.MSUMod != null)
			{
				rotuMinibossScaling = ::MaraderRoster.MSUMod.ModSettings.getSetting("RotuMinibossScaling").getValue();
			}
		} catch (e) {}

		if (troop.Variant > 0)
		{
			local upperBound = ("DieRoll" in troop) ? troop.DieRoll : 100;

			if (rotuMinibossScaling) {
				// Setting ON: drop ROTU's "always-miniboss past Day 100"
				// override. Variant troops always roll for promotion based
				// on their Variant value alone, regardless of day.
				_minibossify = _minibossify + this.World.Assets.m.ChampionChanceAdditional;
				if (!this.Const.DLC.Wildmen
					|| this.Math.rand(1, upperBound) > troop.Variant + _minibossify)
				{
					troop.Variant = 0;
				}
				else
				{
					troop.Strength = this.Math.round(troop.Strength * 1.8);
					troop.Variant = this.Math.rand(1, 255);
					if ("NameList" in _troop.Type && _troop.Type.NameList != null) {
						troop.Name = this.generateName(_troop.Type.NameList)
							+ ((("TitleList" in _troop.Type) && _troop.Type.TitleList != null)
								? " " + _troop.Type.TitleList[this.Math.rand(0, _troop.Type.TitleList.len() - 1)]
								: "");
					}
					else if (_troop.Type.ID in this.Const.Strings.EntityName) {
						troop.Name = this.Const.Strings.EntityName[_troop.Type.ID];
					}
				}
			} else {
				// Setting OFF: ROTU vanilla behavior — past SecondSpike
				// (Day 100), variant troops auto-promote.
				_minibossify = _minibossify + this.World.Assets.m.ChampionChanceAdditional;
				if (!this.Const.DLC.Wildmen
					|| (days < ::Mod_ROTU.SecondSpike
						&& this.Math.rand(1, upperBound) > troop.Variant))
				{
					troop.Variant = 0;
				}
				else
				{
					troop.Strength = this.Math.round(troop.Strength * 1.8);
					troop.Variant = this.Math.rand(1, 255);
					if ("NameList" in _troop.Type && _troop.Type.NameList != null) {
						troop.Name = this.generateName(_troop.Type.NameList)
							+ ((("TitleList" in _troop.Type) && _troop.Type.TitleList != null)
								? " " + _troop.Type.TitleList[this.Math.rand(0, _troop.Type.TitleList.len() - 1)]
								: "");
					}
					else if (_troop.Type.ID in this.Const.Strings.EntityName) {
						troop.Name = this.Const.Strings.EntityName[_troop.Type.ID];
					}
				}
			}
		}
		else
		{
			local upperBound = ("DieRoll" in troop) ? troop.DieRoll : 100;
			local chance;
			if (rotuMinibossScaling) {
				// Setting ON: smoothed Day 500 cap.
				//   floor(days/10) + floor(days/100)*4 + floor(days/200)*6
				//   Day 50  → 5%      Day 200 → 34%
				//   Day 100 → 14%     Day 300 → 46%
				//   Day 150 → 24%     Day 400 → 68%
				//                     Day 500 → ~80% (capped)
				chance = this.Math.min(80,
					this.Math.floor(days / 10)
					+ this.Math.floor(days / 100) * 4
					+ this.Math.floor(days / 200) * 6);
			} else {
				// Setting OFF: ROTU vanilla — caps at Day 200.
				chance = this.Math.min(80,
					this.Math.floor(days / 5)
					+ this.Math.floor(days / 50) * 5
					+ this.Math.floor(days / 100) * 10);
			}

			if (!this.Const.DLC.Wildmen || this.Math.rand(1, upperBound) > chance)
			{
				troop.Variant = 0;
			}
			else
			{
				troop.Strength = this.Math.round(troop.Strength * 1.2);
				troop.Variant  = this.Math.rand(1, 255);
				if ("NameList" in _troop.Type && _troop.Type.NameList != null) {
					troop.Name = this.generateName(_troop.Type.NameList)
						+ ((("TitleList" in _troop.Type) && _troop.Type.TitleList != null)
							? " " + _troop.Type.TitleList[this.Math.rand(0, _troop.Type.TitleList.len() - 1)]
							: "");
				}
				else if (_troop.Type.ID in this.Const.Strings.EntityName) {
					troop.Name = this.Const.Strings.EntityName[_troop.Type.ID];
				}
			}
		}

		_party.getTroops().push(troop);
		if (_updateStrength) {
			_party.updateStrength();
		}
		return troop;
	};

	::logInfo("[" + ::MaraderRoster.ID + "] addTroop wrapped — RoTu mini-boss scaling toggle active.");
});

// Brand randomizeValues override removed in v0.14.49 — unified stack
// patch v11.30 now provides a corrected named_weapon.randomizeValues
// for ALL named weapons via Fix 8c (AfterHooks bucket). The Brand calls
// this.randomizeValues() normally and inherits the corrected behavior.
