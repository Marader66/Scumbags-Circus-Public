// mr_bandit_raider.nut
// Tier: T2  Role: Elite Fighter Style: Mixed        Special: regular  | XP=220, HP=100, Stm=125, MS=65,  MD=25, Init=95
// Reclassified Frontline → Elite Fighter 2026-05-02 (multi-weapon spec
// across 8 weapon types + BattleForged + Rotation reads as Elite kit).

// Bandit raider — mid-tier mixed-weapon melee variant. Specializes in
// every weapon class so the random-equipment roll always finds a buff.

this.mr_bandit_raider <- this.inherit("scripts/entity/tactical/legend_randomized_unit_abstract", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.BanditRaider;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = this.Const.Tactical.Actor.BanditRaider.XP;
		this.legend_randomized_unit_abstract.create();
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.UntidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Raider;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/bandit_melee_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.legend_randomized_unit_abstract.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.BanditRaider);
		b.Hitpoints     += 15;
		b.MeleeSkill    += 5;
		b.MeleeDefense  += 5;
		b.Bravery       += 10;
		b.IsSpecializedInSwords = true;
		b.IsSpecializedInAxes = true;
		b.IsSpecializedInMaces = true;
		b.IsSpecializedInFlails = true;
		b.IsSpecializedInPolearms = true;
		b.IsSpecializedInSpears = true;
		b.IsSpecializedInCleavers = true;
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
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Rotation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
	}

	function onAppearanceChanged( _appearance, _setDirty = true )
	{
		this.actor.onAppearanceChanged(_appearance, false);
		this.setDirty(true);
	}

	function assignRandomEquipment()
	{
		this.legend_randomized_unit_abstract.assignRandomEquipment();
		try { ::MaraderRoster.scavengeLoot(this, 30, "chaos"); } catch (e) {}
	}
});
