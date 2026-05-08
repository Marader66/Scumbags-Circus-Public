// mr_goblin_berserker.nut
// Tier: T2  Role: Skirmisher    Style: 2H           Special: regular  | XP=80,  HP=65,  Stm=100, MS=110, MD=15, Init=130

// Goblin berserker — high-aggression dual-wield melee variant.
// Uses the orc berserker AI agent for the rage-charge behavior.

this.mr_goblin_berserker <- this.inherit("scripts/entity/tactical/enemies/goblin_fighter", {
	m = {},

	function create()
	{
		this.goblin.create();
		this.m.Type = this.Const.EntityType.GoblinAmbusher;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/orc_berserker_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.goblin_fighter.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints += 15;
		b.MeleeSkill += 8;
		b.Bravery += 20;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Bloodlust); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		this.m.Items.equip(this.new("scripts/items/weapons/greenskins/goblin_falchion"));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.goblin_medium_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.goblin_light_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
		try { ::MaraderRoster.scavengeLoot(this, 30, "chaos"); } catch (e) {}
	}
});
