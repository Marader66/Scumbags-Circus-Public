// mr_skin_ghoul.nut
// Tier: T2  Role: Skirmisher    Style: Light Armor  Special: regular  | XP=100, HP=100, Stm=135, MS=115, MD=10, Init=115

// Skin ghoul — fast, fearless, claw-focused ghoul variant. Inherits
// vanilla ghoul (gets vanilla bust_ghoul body/head sprites and the
// vanilla ghoul AI agent). Skips the legend_skin_ghoul size-grow /
// swallow-whole mechanics — too entangled with custom Legends sprites
// (bust_ghoulskin_*) and skill chains. The mr_ variant is a code-only
// buff: more stats, more perks, claw active when available.

this.mr_skin_ghoul <- this.inherit("scripts/entity/tactical/enemies/ghoul", {
	m = {},

	function create()
	{
		this.ghoul.create();
		this.m.Type = this.Const.EntityType.Ghoul;
	}

	function onInit()
	{
		this.ghoul.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 20;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 5;
		b.Bravery       += 15;
		b.Initiative    += 10;
		b.IsAffectedByNight = false;
		b.IsImmuneToDisarm = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Pathfinder); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Footwork); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Nimble); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.KillingFrenzy); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
		// Claw active — drops cleanly if Legends doesn't define it.
		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendSkinGhoulClaws); } catch (e) {}
		this.m.Skills.update();
	}
});
