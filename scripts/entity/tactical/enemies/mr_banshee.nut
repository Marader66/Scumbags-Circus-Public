// mr_banshee.nut
// Tier: T3  Role: Caster        Style: Light Armor  Special: Miniboss | XP=250, HP=110, Stm=150, MS=70,  MD=15, Init=115

// Banshee — ghost-tier wailing spirit. Inherits Legends's legend_banshee
// directly. The parent handles the distort animations, undead flag,
// scream particle effects, custom death decals, and the legend_banshee_
// essence loot drop. We add stat tweaks + a few perks.

this.mr_banshee <- this.inherit("scripts/entity/tactical/enemies/legend_banshee", {
	m = {},

	function create()
	{
		this.legend_banshee.create();
	}

	function onInit()
	{
		this.legend_banshee.onInit();
		try {
			local b = this.m.BaseProperties;
			b.Hitpoints     += 10;
			b.MeleeSkill    += 5;
			b.MeleeDefense  += 5;
			b.Initiative    += 10;
			b.Bravery       += 15;
			this.m.ActionPoints = b.ActionPoints;
			this.m.Hitpoints = b.Hitpoints;
			this.m.CurrentProperties = clone b;
		} catch (e) { ::logWarning("[mr_banshee] stat-bump failed: " + e); }
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Anticipation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
	}
});
