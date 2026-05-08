// mr_bandit_thug.nut
// Tier: T1  Role: Frontline     Style: Balanced     Special: regular  | XP=150, HP=75,  Stm=110, MS=60,  MD=15, Init=85

// Bandit thug — basic melee variant. Inherits Legends's randomized unit
// abstract (drives appearance + equipment rolling) and customizes the
// Type / AI / perks / sprite touches to match a thug profile.

this.mr_bandit_thug <- this.inherit("scripts/entity/tactical/legend_randomized_unit_abstract", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.BanditThug;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = this.Const.Tactical.Actor.BanditThug.XP;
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
		b.setValues(this.Const.Tactical.Actor.BanditThug);
		b.Hitpoints  += 10;
		b.MeleeSkill += 5;
		b.Bravery    += 5;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.setAppearance();
		this.getSprite("socket").setBrush("bust_base_bandits");

		if (this.Math.rand(1, 100) <= 25) {
			local pox = this.getSprite("tattoo_head");
			pox.Visible = true;
			pox.setBrush("bust_head_pox_01");
		} else {
			local dirt = this.getSprite("dirt");
			dirt.Visible = true;
		}
		try { ::MaraderRoster.tintRandomPiece(this); } catch (e) {}
		this.getSprite("shield_icon").setBrightness(0.9);

		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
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
