// mr_goblin_tribe_defender.nut
// Tier: T2  Role: Ranged        Style: Mixed        Special: regular  | XP=95,  HP=75,  Stm=110, MS=100, MD=18, Init=115

// Goblin tribe defender — heavy-armor goblin with crossbow + falchion sidearm.
// Inherits goblin directly (not goblin_fighter); uses goblin_leader_agent.

this.mr_goblin_tribe_defender <- this.inherit("scripts/entity/tactical/goblin", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.GoblinAmbusher;
		this.goblin.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/goblin_leader_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.goblin.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints      += 20;
		b.MeleeSkill     += 5;
		b.RangedSkill    += 10;
		b.MeleeDefense   += 8;
		b.RangedDefense  += 5;
		b.Bravery        += 10;
		b.IsSpecializedInSwords = true;
		b.IsSpecializedInCrossbows = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		this.getSprite("head").setBrush("bust_goblin_01_head_0" + this.Math.rand(1, 3));
		this.addDefaultStatusSprites();
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBallistics); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		this.m.Items.equip(this.new("scripts/items/ammo/quiver_of_bolts"));
		this.m.Items.equip(this.new("scripts/items/weapons/greenskins/goblin_crossbow"));
		this.m.Items.addToBag(this.new("scripts/items/weapons/greenskins/goblin_falchion"));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.goblin_heavy_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.goblin_leader_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
		try { ::MaraderRoster.scavengeLoot(this, 20, "named"); } catch (e) {}
	}
});
