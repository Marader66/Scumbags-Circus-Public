// mr_skeleton_gladiator.nut
// Tier: T2  Role: Ranged        Style: Shield       Special: regular  | XP=140, HP=85,  Stm=120, MS=65,  MD=15, Init=95

// Skeleton gladiator — net + throwing-spear skeleton with tower shield.
// Inherits vanilla skeleton parent class; all weapons + armor are vanilla
// ancient items shipped with BB.

this.mr_skeleton_gladiator <- this.inherit("scripts/entity/tactical/skeleton", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.SkeletonLight;
		this.m.XP = this.Const.Tactical.Actor.SkeletonLight.XP;
		this.m.ResurrectionValue = 3.0;
		this.m.ResurrectWithScript = "scripts/entity/tactical/enemies/mr_skeleton_gladiator";
		this.skeleton.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/skeleton_melee_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.skeleton.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 15;
		b.MeleeSkill    += 8;
		b.RangedSkill   += 10;
		b.MeleeDefense  += 5;
		b.IsAffectedByNight = false;
		b.IsAffectedByInjuries = false;
		b.IsImmuneToBleeding = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendMasteryNets); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.SpecThrowing); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Pathfinder); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.QuickHands); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		this.getItems().equip(this.new("scripts/items/weapons/ancient/ancient_spear"));
		this.getItems().equip(this.new("scripts/items/weapons/throwing_spear"));
		this.getItems().equip(this.new("scripts/items/weapons/throwing_spear"));
		this.getItems().equip(this.new("scripts/items/weapons/throwing_spear"));
		this.getItems().equip(this.new("scripts/items/tools/throwing_net"));
		this.getItems().equip(this.new("scripts/items/shields/ancient/tower_shield"));

		local body = this.Const.World.Common.pickArmor([
			[1, ::Legends.Armor.Ancient.ancient_ripped_cloth]
		]);
		if (body != null) this.getItems().equip(body);

		local helm = this.Const.World.Common.pickHelmet([
			[1, ::Legends.Helmet.None],
			[2, ::Legends.Helmet.Ancient.ancient_gladiator_helmet]
		]);
		if (helm != null) this.getItems().equip(helm);
	}
});
