// mr_bandit_veteran.nut
// Tier: T3  Role: Elite Fighter Style: 2H           Special: regular  | XP=280, HP=115, Stm=130, MS=70,  MD=30, Init=105

// Bandit veteran — elite human melee. Inherits vanilla `human` directly
// (not legend_randomized_unit_abstract) because BanditVeteran is the one
// bandit type Legends does NOT register in Const.RandomizedCharacterInfo,
// and the abstract's create() crashes on the lookup miss with an arith
// error downstream. legend_bandit_veteran in Legends uses the same
// human-inheriting pattern for the same reason.

this.mr_bandit_veteran <- this.inherit("scripts/entity/tactical/human", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.BanditVeteran;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = this.Const.Tactical.Actor.BanditVeteran.XP;
		this.human.create();
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.UntidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Raider;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/bandit_melee_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.human.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.BanditVeteran);
		b.Hitpoints     += 20;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 8;
		b.Bravery       += 15;
		b.IsSpecializedInSwords = true;
		b.IsSpecializedInAxes = true;
		b.IsSpecializedInMaces = true;
		b.IsSpecializedInFlails = true;
		b.IsSpecializedInPolearms = true;
		b.IsSpecializedInSpears = true;
		b.IsSpecializedInCleavers = true;
		b.IsSpecializedInHammers = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.setAppearance();
		this.getSprite("socket").setBrush("bust_base_bandits");
		local dirt = this.getSprite("dirt");
		dirt.Visible = true;
		dirt.Alpha = this.Math.rand(150, 255);
		try { ::MaraderRoster.tintRandomPiece(this); } catch (e) {}
		this.getSprite("shield_icon").setBrightness(0.85);

		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Rotation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CoupDeGrace); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Bullseye); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendLithe); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
	}

	function onAppearanceChanged( _appearance, _setDirty = true )
	{
		this.actor.onAppearanceChanged(_appearance, false);
		this.setDirty(true);
	}

	function assignRandomEquipment()
	{
		// Curated weapon pool — 2H heavies most of the time, 1H + shield
		// on a 25% roll. Weapon-specific perk grant for flavor.
		if (this.Math.rand(1, 100) <= 75) {
			local r = this.Math.rand(0, 5);
			if      (r == 0) { this.m.Items.equip(this.new("scripts/items/weapons/two_handed_mace")); try { ::Legends.Perks.grant(this, ::Legends.Perk.Colossus); } catch (e) {} }
			else if (r == 1) { this.m.Items.equip(this.new("scripts/items/weapons/two_handed_hammer")); try { ::Legends.Perks.grant(this, ::Legends.Perk.HeadHunter); } catch (e) {} }
			else if (r == 2) { this.m.Items.equip(this.new("scripts/items/weapons/two_handed_wooden_hammer")); }
			else if (r == 3) { this.m.Items.equip(this.new("scripts/items/weapons/longaxe")); try { ::Legends.Perks.grant(this, ::Legends.Perk.KillingFrenzy); } catch (e) {} }
			else if (r == 4) { this.m.Items.equip(this.new("scripts/items/weapons/pike")); try { ::Legends.Perks.grant(this, ::Legends.Perk.ReachAdvantage); } catch (e) {} }
			else if (r == 5) { this.m.Items.equip(this.new("scripts/items/weapons/warbrand")); }
		} else {
			local r = this.Math.rand(0, 4);
			if      (r == 0) { this.m.Items.equip(this.new("scripts/items/weapons/arming_sword")); }
			else if (r == 1) { this.m.Items.equip(this.new("scripts/items/weapons/falchion")); try { ::Legends.Perks.grant(this, ::Legends.Perk.Duelist); } catch (e) {} }
			else if (r == 2) { this.m.Items.equip(this.new("scripts/items/weapons/hand_axe")); }
			else if (r == 3) { this.m.Items.equip(this.new("scripts/items/weapons/morning_star")); }
			else if (r == 4) { this.m.Items.equip(this.new("scripts/items/weapons/military_pick")); }
			this.m.Items.equip(this.new("scripts/items/shields/kite_shield"));
		}

		// Body + helmet — vanilla flat items that exist as standalone
		// scripts; no Legends layering needed.
		local bodies = [
			"scripts/items/armor/mail_hauberk",
			"scripts/items/armor/coat_of_plates"
		];
		this.m.Items.equip(this.new(bodies[this.Math.rand(0, bodies.len() - 1)]));

		local helmets = [
			"scripts/items/helmets/barbute_helmet",
			"scripts/items/helmets/nasal_helmet",
			"scripts/items/helmets/closed_flat_top_helmet"
		];
		this.m.Items.equip(this.new(helmets[this.Math.rand(0, helmets.len() - 1)]));

		try { ::MaraderRoster.scavengeLoot(this, 20, "named"); } catch (e) {}
	}
});
