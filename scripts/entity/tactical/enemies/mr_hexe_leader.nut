// mr_hexe_leader.nut
// Tier: T4  Role: Caster        Style: Light Armor  Special: Miniboss | XP=400, HP=160, Stm=180, MS=70,  MD=35, Init=120

// Hexe Leader — boss-tier witch. Inherits Legends's legend_hexe_leader
// directly. Parent handles the charm/control mechanic (IsCharming
// flag), DroppableRunes loot table, custom hexe sounds, and the
// hexe-specific AI/skill setup. We stat-bump + add a couple of perks.

this.mr_hexe_leader <- this.inherit("scripts/entity/tactical/enemies/legend_hexe_leader", {
	m = {},

	function create()
	{
		this.legend_hexe_leader.create();
	}

	function onInit()
	{
		this.legend_hexe_leader.onInit();
		try {
			local b = this.m.BaseProperties;
			b.Hitpoints     += 20;
			b.MeleeSkill    += 5;
			b.MeleeDefense  += 8;
			b.Initiative    += 10;
			b.Bravery       += 20;
			this.m.ActionPoints = b.ActionPoints;
			this.m.Hitpoints = b.Hitpoints;
			this.m.CurrentProperties = clone b;
		} catch (e) { ::logWarning("[mr_hexe_leader] stat-bump failed: " + e); }
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Anticipation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendComposure); } catch (e) {}
	}
});
