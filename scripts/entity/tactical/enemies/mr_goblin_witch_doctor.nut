// mr_goblin_witch_doctor.nut
// Tier: T2  Role: Caster        Style: Light Armor  Special: regular  | XP=75,  HP=55,  Stm=100, MS=105, MD=14, Init=120

// Goblin witch doctor — staff-wielding caster variant.
// Inherits goblin directly; uses goblin_shaman_agent.
// Skips Legends shaman racial trait and ancient-scroll loot — those carry
// IP-flavored Legends content and aren't part of this mod's portable bucket.

this.mr_goblin_witch_doctor <- this.inherit("scripts/entity/tactical/goblin", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.GoblinAmbusher;
		this.goblin.create();
		this.m.SoundPitch = this.Math.rand(90, 100) * 0.01;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/goblin_shaman_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.goblin.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints  += 10;
		b.MeleeSkill += 5;
		b.RangedSkill += 8;
		b.Bravery    += 15;
		b.Vision      = 8;
		b.TargetAttractionMult = 2.0;
		b.IsAffectedByNight = false;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		this.getSprite("head").setBrush("bust_goblin_02_head_01");
		this.addDefaultStatusSprites();
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendTrueBeliever); } catch (e) {}
	}

	function assignRandomEquipment()
	{
		this.m.Items.equip(this.new("scripts/items/weapons/greenskins/goblin_staff"));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.goblin_shaman_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.goblin_shaman_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
	}
});
