// mr_bandit_poacher.nut
// Tier: T2  Role: Ranged        Style: Mixed        Special: regular  | XP=175, HP=80,  Stm=120, MS=65,  MD=25, Init=95

// Bandit poacher — ranged variant. Bullseye + LegendBallistics make the
// bow rolls actually hurt at distance.

this.mr_bandit_poacher <- this.inherit("scripts/entity/tactical/legend_randomized_unit_abstract", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.BanditPoacher;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = this.Const.Tactical.Actor.BanditPoacher.XP;
		this.legend_randomized_unit_abstract.create();
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.UntidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Raider;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/bandit_ranged_agent");
		this.m.AIAgent.setActor(this);
		if (this.Math.rand(1, 100) <= 10) {
			this.setGender(1);
		}
	}

	function onInit()
	{
		this.legend_randomized_unit_abstract.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.BanditPoacher);
		b.Hitpoints   += 5;
		b.RangedSkill += 10;
		b.RangedDefense += 5;
		b.Bravery     += 5;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.setAppearance();
		this.getSprite("socket").setBrush("bust_base_bandits");

		if (this.Math.rand(1, 100) <= 20) {
			local pox = this.getSprite("tattoo_head");
			pox.Visible = true;
			pox.setBrush("bust_head_darkeyes_01");
		} else {
			local dirt = this.getSprite("dirt");
			dirt.Visible = true;
			dirt.Alpha = this.Math.rand(150, 255);
		}
		try { ::MaraderRoster.tintRandomPiece(this); } catch (e) {}
		this.getSprite("shield_icon").setBrightness(0.85);

		try { ::Legends.Perks.grant(this, ::Legends.Perk.Bullseye); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBallistics); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
	}

	function onAppearanceChanged( _appearance, _setDirty = true )
	{
		this.actor.onAppearanceChanged(_appearance, false);
		this.setDirty(true);
	}

	function assignRandomEquipment()
	{
		this.legend_randomized_unit_abstract.assignRandomEquipment();
		this.m.Items.addToBag(this.new("scripts/items/weapons/knife"));
		try { ::MaraderRoster.scavengeLoot(this, 30, "chaos"); } catch (e) {}
	}
});
