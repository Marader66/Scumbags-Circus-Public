// mr_mummy_priest.nut
// Tier: T3  Role: Caster        Style: Balanced     Special: regular  | XP=180, HP=120, Stm=130, MS=70,  MD=18, Init=80

// Mummy priest — kopis-wielding caster mummy with deep perk loadout.
// Inherits Legends's legend_mummy abstract.

this.mr_mummy_priest <- this.inherit("scripts/entity/tactical/legend_mummy", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.LegendMummyPriest;
		this.legend_mummy.create();
		this.m.XP = this.Const.Tactical.Actor.LegendMummyPriest.XP;
		this.m.ResurrectionValue = 2.0;
		this.m.ResurrectWithScript = "scripts/entity/tactical/enemies/mr_mummy_priest";
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/legend_mummy_queen_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.legend_mummy.onInit();
		// 5-variant skeleton body pool (vanilla atlas: bust_skeleton_body_01..05).
		// Each spawn rolls a different body so a fight with multiple priests
		// reads visually distinct instead of cloned. 2026-04-28.
		try { this.getSprite("body").setBrush("bust_skeleton_body_0" + this.Math.rand(1, 5)); } catch (e) {}
		this.setDirty(true);
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.LegendMummyPriest);
		b.Hitpoints     += 15;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 5;
		b.TargetAttractionMult = 3.0;
		b.IsAffectedByNight = false;
		b.IsAffectedByInjuries = false;
		b.IsImmuneToBleeding = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HoldOut); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CoupDeGrace); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Anticipation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HeadHunter); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBloodbath); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendCarnage); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
		try { ::Legends.Effects.grant(this, ::Legends.Effect.DoubleGrip); } catch (e) {}
	}

	function assignRandomEquipment()
	{
		this.getItems().equip(this.new("scripts/items/weapons/ancient/legend_kopis"));

		local body = this.Const.World.Common.pickArmor([
			[1, ::Legends.Armor.Ancient.legend_mummy_dress]
		]);
		if (body != null) this.getItems().equip(body);

		local helm = this.Const.World.Common.pickHelmet([
			[1, ::Legends.Helmet.Ancient.legend_mummy_headband],
			[1, ::Legends.Helmet.Ancient.legend_mummy_crown]
		]);
		if (helm != null) this.getItems().equip(helm);
	}
});
