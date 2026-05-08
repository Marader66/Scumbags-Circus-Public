// mr_goblin_harrier.nut
// Tier: T1  Role: Skirmisher    Style: Mixed        Special: regular  | XP=60,  HP=50,  Stm=95,  MS=110, MD=12, Init=125

// Goblin harrier — backstab / crippling-strikes melee variant.
// Inherits vanilla goblin_fighter; equips via Legends pickArmor/pickHelmet
// so layering + faction-tinting hooks are honored.

this.mr_goblin_harrier <- this.inherit("scripts/entity/tactical/enemies/goblin_fighter", {
	m = {},

	function create()
	{
		this.goblin.create();
		this.m.Type = this.Const.EntityType.GoblinAmbusher;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/goblin_melee_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.goblin_fighter.onInit();
		local b = this.m.BaseProperties;
		b.MeleeSkill += 5;
		b.MeleeDefense += 5;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Backstabber); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		local weapons = [
			"scripts/items/weapons/greenskins/goblin_falchion",
			"scripts/items/weapons/greenskins/goblin_spear",
			"scripts/items/weapons/greenskins/goblin_notched_blade",
			"scripts/items/weapons/greenskins/goblin_pike"
		];
		this.m.Items.equip(this.new(weapons[this.Math.rand(0, weapons.len() - 1)]));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.goblin_medium_armor],
				[2, ::Legends.Armor.Greenskin.goblin_heavy_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[25, ::Legends.Helmet.Greenskin.goblin_light_helmet],
				[75, ::Legends.Helmet.Greenskin.goblin_heavy_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		try { ::MaraderRoster.scavengeLoot(this, 35, "chaos"); } catch (e) {}
	}
});
