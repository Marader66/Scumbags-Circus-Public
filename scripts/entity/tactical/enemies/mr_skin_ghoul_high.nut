// mr_skin_ghoul_high.nut
// Tier: T3  Role: Skirmisher    Style: Light Armor  Special: regular  | XP=100, HP=160, Stm=155, MS=115, MD=15, Init=125

// Skin ghoul high — twice-grown stat band. Same caveat as the medium
// variant: the original Legends version animates a size grow via
// custom bust_ghoulskin_* sprites; ours inherits vanilla ghoul so we
// match via stats only.

this.mr_skin_ghoul_high <- this.inherit("scripts/entity/tactical/enemies/mr_skin_ghoul", {
	m = {},

	function create()
	{
		this.mr_skin_ghoul.create();
	}

	function onInit()
	{
		this.mr_skin_ghoul.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 60;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 5;
		b.Bravery       += 20;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleFlow); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendMuscularity); } catch (e) {}
	}
});
