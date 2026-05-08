// mr_vampire_lord.nut
// Tier: T4  Role: Elite Fighter Style: Balanced     Special: Miniboss | XP=400, HP=155, Stm=170, MS=72,  MD=28, Init=120

// Vampire Lord — Legends-flavored vampiric noble. Inherits Legends's
// legend_vampire_lord directly. Parent handles the Lord/Lady gender
// roll (50/50), undead+vampire flags, vampire_agent AI, custom sound
// pack, vampire dust death loot, and the WasInjured tracking. We
// stat-bump and add a few perks.

this.mr_vampire_lord <- this.inherit("scripts/entity/tactical/enemies/legend_vampire_lord", {
	m = {},

	function create()
	{
		this.legend_vampire_lord.create();
	}

	function onInit()
	{
		this.legend_vampire_lord.onInit();
		try {
			local b = this.m.BaseProperties;
			b.Hitpoints     += 25;
			b.MeleeSkill    += 8;
			b.MeleeDefense  += 8;
			b.Initiative    += 10;
			b.Bravery       += 15;
			this.m.ActionPoints = b.ActionPoints;
			this.m.Hitpoints = b.Hitpoints;
			this.m.CurrentProperties = clone b;
		} catch (e) { ::logWarning("[mr_vampire_lord] stat-bump failed: " + e); }
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Anticipation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
	}
});
