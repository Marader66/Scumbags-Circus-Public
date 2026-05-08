// mr_wicht.nut
// Tier: T3  Role: Caster        Style: Light Armor  Special: Miniboss | XP=250, HP=105, Stm=160, MS=70,  MD=20, Init=100

// Wicht — ghost-tier undead. Inherits Legends's legend_wicht directly
// (Legends is hard dep). The parent class handles all the heavy custom
// rendering: distort animations on body/blur sprites, fog overlay,
// undead flag, custom death particle effect, immunities (bleeding,
// poison, stun, disarm, knockback, fire). We just stat-bump for the
// mr_ tier and add a couple extra perks.

this.mr_wicht <- this.inherit("scripts/entity/tactical/enemies/legend_wicht", {
	m = {},

	function create()
	{
		this.legend_wicht.create();
	}

	function onInit()
	{
		this.legend_wicht.onInit();
		try {
			local b = this.m.BaseProperties;
			b.Hitpoints     += 15;
			b.MeleeSkill    += 5;
			b.MeleeDefense  += 5;
			b.Bravery       += 10;
			this.m.ActionPoints = b.ActionPoints;
			this.m.Hitpoints = b.Hitpoints;
			this.m.CurrentProperties = clone b;
		} catch (e) { ::logWarning("[mr_wicht] stat-bump failed: " + e); }
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendImmovableObject); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
	}
});
