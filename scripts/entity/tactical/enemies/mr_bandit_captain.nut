// mr_bandit_captain.nut
// Tier: T2  Role: Elite Fighter Style: Shield       Special: regular  | XP=240, HP=95,  Stm=135, MS=68,  MD=28, Init=95

// Bandit captain — T2 elite slot. Sits between the raider and the
// veteran in roamer rosters: rallies nearby raiders, holds shield,
// hits harder than a raider but lacks the veteran's 2H burst.
//
// Type stays BanditRaider so the camp/contract systems don't treat
// it as a camp boss. Higher XP + InspiringPresence + ShieldExpert
// give it the captain flavor without hijacking BanditLeader's role.

this.mr_bandit_captain <- this.inherit("scripts/entity/tactical/legend_randomized_unit_abstract", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.BanditRaider;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = 240;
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
		b.Hitpoints     += 10;
		b.Stamina       += 10;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 8;
		b.Bravery       += 15;
		b.IsSpecializedInSwords = true;
		b.IsSpecializedInMaces = true;
		b.IsSpecializedInSpears = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.setAppearance();
		this.getSprite("socket").setBrush("bust_base_bandits");
		local dirt = this.getSprite("dirt");
		dirt.Visible = true;
		dirt.Alpha = this.Math.rand(150, 255);
		try { ::MaraderRoster.tintRandomPiece(this); } catch (e) {}
		this.getSprite("shield_icon").setBrightness(0.95);

		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.InspiringPresence); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Brawny); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Rotation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.ShieldExpert); } catch (e) {}
	}

	function onAppearanceChanged( _appearance, _setDirty = true )
	{
		this.actor.onAppearanceChanged(_appearance, false);
		this.setDirty(true);
	}

	function assignRandomEquipment()
	{
		this.legend_randomized_unit_abstract.assignRandomEquipment();
		try { ::MaraderRoster.scavengeLoot(this, 25, "named"); } catch (e) {}
	}
});
