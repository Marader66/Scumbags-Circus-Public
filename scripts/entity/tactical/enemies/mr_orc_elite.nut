// mr_orc_elite.nut
// Tier: T3  Role: Bulwark       Style: Shield       Special: regular  | XP=250, HP=125, Stm=160, MS=70,  MD=15, Init=120

// Orc elite — heavy-armor sword-and-board orc.
// Inherits vanilla orc_warrior (uses bust_orc_03 sprites, all vanilla art).
// Skips Legends's full create() override since the parent class already
// wires sounds + sprites correctly.

this.mr_orc_elite <- this.inherit("scripts/entity/tactical/enemies/orc_warrior", {
	m = {},

	function create()
	{
		this.orc_warrior.create();
		this.m.Type = this.Const.EntityType.OrcWarrior;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/orc_warrior_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.orc_warrior.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints      += 15;
		b.MeleeSkill     += 8;
		b.MeleeDefense   += 8;
		b.Bravery        += 10;
		b.IsSpecializedInAxes = true;
		b.IsSpecializedInCleavers = true;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Stalwart); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.ShieldBash); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HoldOut); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		local weapons = [
			"scripts/items/weapons/greenskins/orc_axe",
			"scripts/items/weapons/greenskins/orc_cleaver"
		];
		this.m.Items.equip(this.new(weapons[this.Math.rand(0, weapons.len() - 1)]));

		this.m.Items.equip(this.new("scripts/items/shields/greenskins/orc_heavy_shield"));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.legend_orc_elite_heavy_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.orc_elite_heavy_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
		try { ::MaraderRoster.scavengeLoot(this, 25, "chaos"); } catch (e) {}
	}
});
