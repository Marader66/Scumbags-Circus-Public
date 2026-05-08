// mr_orc_tyrant.nut
// Tier: T4  Role: Elite Fighter Style: Mixed        Special: regular  | XP=300, HP=140, Stm=180, MS=72,  MD=15, Init=120

// Orc tyrant — upgraded warlord with battle-forged plate and a stronger
// Warcry. Inherits vanilla orc_warlord (vanilla sprites + AI).

this.mr_orc_tyrant <- this.inherit("scripts/entity/tactical/enemies/orc_warlord", {
	m = {},

	function create()
	{
		this.orc_warlord.create();
		this.m.Type = this.Const.EntityType.OrcWarlord;
		this.m.TD_ForceTier <- 3; // Tactical Doctrine: GENIUS
		this.actor.create();
	}

	function onInit()
	{
		this.orc_warlord.onInit();
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.InspiringPresence); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
		// Replace the standard Warcry with an upgraded variant.
		try {
			::Legends.Actives.remove(this, ::Legends.Active.Warcry);
			::Legends.Actives.grant(this, ::Legends.Active.Warcry, function (_skill) {
				_skill.m.IsUpgraded = true;
			});
		} catch (e) {}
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
		this.m.Items.equip(this.new(weapons[this.Math.rand(0, weapons.len() - 1)]));

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Body) == null) {
			local item = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.legend_orc_elite_heavy_armor]
			]);
			if (item != null) this.m.Items.equip(item);
		}

		if (this.m.Items.getItemAtSlot(this.Const.ItemSlot.Head) == null) {
			local item = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.orc_warlord_helmet]
			]);
			if (item != null) this.m.Items.equip(item);
		}
	}
});
