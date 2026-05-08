// mr_goblin_plunderer.nut
// Tier: T2  Role: Bulwark       Style: Heavy Armor  Special: regular  | XP=70,  HP=60,  Stm=100, MS=105, MD=18, Init=120

// Goblin plunderer — heavier-armor melee variant.

this.mr_goblin_plunderer <- this.inherit("scripts/entity/tactical/enemies/goblin_fighter", {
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
		b.Hitpoints += 10;
		b.MeleeDefense += 8;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.SteelBrow); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		local weapons = [
			"scripts/items/weapons/greenskins/goblin_falchion",
			"scripts/items/weapons/greenskins/goblin_spear",
			"scripts/items/weapons/greenskins/goblin_pike"
		];
		this.m.Items.equip(this.new(weapons[this.Math.rand(0, weapons.len() - 1)]));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.goblin_heavy_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.goblin_heavy_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
		try { ::MaraderRoster.scavengeLoot(this, 35, "chaos"); } catch (e) {}
	}
});
