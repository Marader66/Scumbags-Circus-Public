// mr_mummy_light.nut
// Tier: T1  Role: Frontline     Style: Shield       Special: regular  | XP=120, HP=65,  Stm=110, MS=60,  MD=10, Init=70

// Mummy light — undead skeleton-class melee with optional ranged sling
// roll. Inherits Legends's legend_mummy abstract (Legends is hard dep
// for mod_marader_roster, so leaning on its mummy parent is fine).

this.mr_mummy_light <- this.inherit("scripts/entity/tactical/legend_mummy", {
	m = {
		IsRanged = false
	},

	function create()
	{
		this.m.IsRanged = this.Math.rand(1, 5) == 1 ? true : false;
		this.m.Type = this.Const.EntityType.LegendMummyLight;
		this.m.XP = this.Const.Tactical.Actor.LegendMummyLight.XP;
		this.m.ResurrectionValue = 2.0;
		this.m.ResurrectWithScript = "scripts/entity/tactical/enemies/mr_mummy_light";
		this.legend_mummy.create();

		if (!this.m.IsRanged) {
			this.m.AIAgent = this.new("scripts/ai/tactical/agents/skeleton_melee_agent");
		} else {
			this.m.AIAgent = this.new("scripts/ai/tactical/agents/bandit_ranged_agent");
			try { this.m.AIAgent.removeBehavior(this.Const.AI.Behavior.ID.Retreat); } catch (e) {}
			try { this.m.AIAgent.removeBehavior(this.Const.AI.Behavior.ID.Flee); } catch (e) {}
		}
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.legend_mummy.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.LegendMummyLight);
		b.Hitpoints     += 10;
		b.MeleeSkill    += 5;
		b.IsAffectedByNight = false;
		b.IsAffectedByInjuries = false;
		b.IsImmuneToBleeding = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
	}

	function assignRandomEquipment()
	{
		if (!this.m.IsRanged) {
			this.getItems().equip(this.Const.World.Common.pickItem([
				[1, "weapons/ancient/broken_ancient_sword"],
				[1, "weapons/ancient/ancient_spear"],
				[1, "weapons/ancient/ancient_sword"],
				[1, "weapons/khopesh"]
			], "scripts/items/"));

			this.getItems().equip(this.Const.World.Common.pickItem([
				[66, "shields/ancient/legend_mummy_shield"],
				[33, null]
			], "scripts/items/"));
		} else {
			this.getItems().equip(this.new("scripts/items/weapons/legend_dilapitated_sling"));
			this.getItems().addToBag(this.new("scripts/items/weapons/khopesh"));
		}

		local body = this.Const.World.Common.pickArmor([
			[2, ::Legends.Armor.Ancient.legend_mummy_bandages],
			[3, ::Legends.Armor.None]
		]);
		if (body != null) this.getItems().equip(body);

		local helm = this.Const.World.Common.pickHelmet([
			[1, ::Legends.Helmet.Ancient.legend_mummy_bandages],
			[4, ::Legends.Helmet.None]
		]);
		if (helm != null) this.getItems().equip(helm);
	}
});
