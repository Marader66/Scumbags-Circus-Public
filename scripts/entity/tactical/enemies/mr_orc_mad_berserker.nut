// mr_orc_mad_berserker.nut
// Tier: T3  Role: Skirmisher    Style: 2H           Special: regular  | XP=240, HP=130, Stm=170, MS=75,  MD=5,  Init=125

// Orc mad berserker — dual-wield rage variant of orc_berserker.
// Inherits vanilla orc_berserker (vanilla bust_orc_02 sprites). Tattoo paint
// stays in vanilla range 01-03; the legend variant pulled 04-06 which are
// Legends-only assets.

this.mr_orc_mad_berserker <- this.inherit("scripts/entity/tactical/enemies/orc_berserker", {
	m = {},

	function create()
	{
		this.orc_berserker.create();
		this.m.Type = this.Const.EntityType.OrcBerserker;
		this.actor.create();
	}

	function onInit()
	{
		this.orc_berserker.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints      += 20;
		b.MeleeSkill     += 8;
		b.Bravery        += 15;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Colossus); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Adrenaline); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Nimble); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
		this.m.Skills.update();
	}

	function assignRandomEquipment()
	{
		local weapons = [
			"scripts/items/weapons/greenskins/orc_axe",
			"scripts/items/weapons/greenskins/orc_cleaver",
			"scripts/items/weapons/greenskins/orc_flail_2h",
			"scripts/items/weapons/greenskins/orc_axe_2h"
		];
		local weapon = weapons[this.Math.rand(0, weapons.len() - 1)];
		this.m.Items.equip(this.new(weapon));
		if (!this.m.Items.hasBlockedSlot(this.Const.ItemSlot.Offhand)) {
			this.m.Items.equip(this.new(weapon));
			this.m.Items.updateDualWield();
		}
		try { ::MaraderRoster.scavengeLoot(this, 30, "chaos"); } catch (e) {}
	}
});
