// mr_mummy_heavy.nut
// Tier: T3  Role: Bulwark       Style: 2H           Special: regular  | XP=200, HP=130, Stm=140, MS=65,  MD=15, Init=75

// Mummy heavy — polearm-wielding heavy variant. Inherits Legends's
// legend_mummy abstract.

this.mr_mummy_heavy <- this.inherit("scripts/entity/tactical/legend_mummy", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.LegendMummyHeavy;
		this.m.XP = this.Const.Tactical.Actor.LegendMummyHeavy.XP;
		this.m.ResurrectionValue = 5.0;
		this.m.ResurrectWithScript = "scripts/entity/tactical/enemies/mr_mummy_heavy";
		this.legend_mummy.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/skeleton_melee_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.legend_mummy.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.LegendMummyHeavy);
		b.Hitpoints     += 15;
		b.MeleeSkill    += 5;
		b.MeleeDefense  += 5;
		b.Initiative    -= 20;
		b.IsAffectedByNight = false;
		b.IsAffectedByInjuries = false;
		b.IsImmuneToBleeding = true;
		b.IsSpecializedInPolearms = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.ReachAdvantage); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CoupDeGrace); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBloodbath); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendCarnage); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
	}

	function assignRandomEquipment()
	{
		this.getItems().equip(this.Const.World.Common.pickItem([
			[1, "weapons/ancient/legend_fan_axe"],
			[1, "weapons/ancient/crypt_cleaver"],
			[1, "weapons/ancient/bladed_pike"],
			[1, "weapons/ancient/legend_great_khopesh"],
			[1, "weapons/ancient/rhomphaia"],
			[1, "weapons/ancient/legend_royal_lance"]
		], "scripts/items/"));

		local body = this.Const.World.Common.pickArmor([
			[1, ::Legends.Armor.Ancient.legend_mummy_bandages],
			[4, ::Legends.Armor.Ancient.legend_mummy_royal_plate]
		]);
		if (body != null) this.getItems().equip(body);

		local helm = this.Const.World.Common.pickHelmet([
			[2, ::Legends.Helmet.Ancient.ancient_wig],
			[5, ::Legends.Helmet.Ancient.legend_mummy_headband],
			[1, ::Legends.Helmet.Ancient.legend_mummy_crown_king]
		]);
		if (helm != null) this.getItems().equip(helm);
	}
});
