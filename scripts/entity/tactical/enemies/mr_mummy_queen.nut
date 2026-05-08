// mr_mummy_queen.nut
// Tier: T4  Role: Elite Fighter Style: 2H           Special: Champion | XP=300, HP=160, Stm=150, MS=72,  MD=28, Init=85

// Mummy queen — royal lance, vampiric/alp racial, Darkflight teleport.
// Inherits Legends's legend_mummy abstract; deepest perk loadout.

this.mr_mummy_queen <- this.inherit("scripts/entity/tactical/legend_mummy", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.LegendMummyQueen;
		this.m.XP = this.Const.Tactical.Actor.LegendMummyQueen.XP;
		this.m.ResurrectionValue = 5.0;
		this.m.ResurrectWithScript = "scripts/entity/tactical/enemies/mr_mummy_queen";
		this.m.TD_ForceTier <- 3; // Tactical Doctrine: GENIUS
		this.legend_mummy.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/legend_mummy_queen_agent");
		this.m.AIAgent.setActor(this);
	}

	function onInit()
	{
		this.legend_mummy.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.LegendMummyQueen);
		b.Hitpoints     += 20;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 8;
		b.Bravery       += 15;
		b.IsAffectedByNight = false;
		b.IsAffectedByInjuries = false;
		b.IsImmuneToBleeding = true;
		b.IsImmuneToDisarm = true;
		b.IsSpecializedInPolearms = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HoldOut); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CoupDeGrace); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Underdog); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Anticipation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HeadHunter); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBloodbath); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendCarnage); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
		try { ::Legends.Effects.grant(this, ::Legends.Effect.DoubleGrip); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.RacialVampire); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.RacialAlp); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.Darkflight); } catch (e) {}
	}

	function assignRandomEquipment()
	{
		this.getItems().equip(this.new("scripts/items/weapons/named/legend_named_royal_lance"));

		local body = this.Const.World.Common.pickArmor([
			[1, ::Legends.Armor.Ancient.legend_mummy_dress]
		]);
		if (body != null) this.getItems().equip(body);

		local helm = this.Const.World.Common.pickHelmet([
			[1, ::Legends.Helmet.Ancient.legend_mummy_crown]
		]);
		if (helm != null) this.getItems().equip(helm);
	}
});
