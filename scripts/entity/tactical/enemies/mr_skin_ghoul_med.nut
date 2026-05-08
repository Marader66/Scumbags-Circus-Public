// mr_skin_ghoul_med.nut
// Tier: T2  Role: Skirmisher    Style: Light Armor  Special: regular  | XP=100, HP=130, Stm=145, MS=115, MD=12, Init=120

// Skin ghoul medium — stat-bumped variant of mr_skin_ghoul. The Legends
// original uses a size-grow mechanic with custom bust_ghoulskin_*
// sprites; we don't have those here (inherit vanilla ghoul instead),
// so the visual stays vanilla but stats land in the mid-tier band that
// a once-grown skin ghoul would have.

this.mr_skin_ghoul_med <- this.inherit("scripts/entity/tactical/enemies/mr_skin_ghoul", {
	m = {},

	function create()
	{
		this.mr_skin_ghoul.create();
	}

	function onInit()
	{
		this.mr_skin_ghoul.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 30;
		b.MeleeSkill    += 5;
		b.MeleeDefense  += 3;
		b.Bravery       += 10;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
	}
});
