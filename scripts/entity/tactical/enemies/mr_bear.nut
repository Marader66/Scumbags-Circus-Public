// mr_bear.nut
// Tier: T4  Role: Elite Fighter Style: Balanced     Special: Miniboss | XP=500, HP=230, Stm=200, MS=75,  MD=20, Init=100

// Bear — apex forest predator. Inherits vanilla `actor` directly
// (NOT legend_bear) to bypass both PoV's and ROTU's hooks on
// legend_bear. PoV's hook on legend_bear.onInit calls
// `mutate_entity(this.actor, ...)` which throws "the index 'm' does
// not exist" once per spawn when our subclass is in the chain. ROTU's
// hook on legend_bear's create/onInit also wraps unwanted behavior.
// By rooting at `actor`, neither hook fires. Trade-off: we re-implement
// the legend_bear setup inline (sounds, sprites, perks, AI agent,
// loot table). Side effect: bears get no PoV mutagens — acceptable;
// the goal is silent log spam, not feature parity with legend_bear.

this.mr_bear <- this.inherit("scripts/entity/tactical/actor", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.LegendBear;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.XP = this.Const.Tactical.Actor.LegendBear.XP;
		this.m.BloodSplatterOffset = this.createVec(0, 0);
		this.m.DecapitateSplatterOffset = this.createVec(40, -20);
		this.m.DecapitateBloodAmount = 3.0;
		this.m.ConfidentMoraleBrush = "icon_confident_orcs";
		this.actor.create();
		this.m.Sound[this.Const.Sound.ActorEvent.Death] = [
			"sounds/enemies/bear_dead.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Flee] = [
			"sounds/enemies/unhold_flee_01.wav",
			"sounds/enemies/unhold_flee_02.wav",
			"sounds/enemies/unhold_flee_03.wav",
			"sounds/enemies/unhold_flee_04.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.DamageReceived] = [
			"sounds/enemies/bear_hit1.wav",
			"sounds/enemies/bear_hit2.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Idle] = [
			"sounds/enemies/bear_idle1.wav",
			"sounds/enemies/bear_idle2.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Other1] = [
			"sounds/enemies/unhold_confused_01.wav",
			"sounds/enemies/unhold_confused_02.wav",
			"sounds/enemies/unhold_confused_03.wav",
			"sounds/enemies/unhold_confused_04.wav"
		];
		this.m.SoundPitch = this.Math.rand(0.9, 1.1);
		this.m.SoundVolumeOverall = 1.25;
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/legend_bear_agent");
		this.m.AIAgent.setActor(this);

		this.m.OnDeathLootTable.extend([
			[66, "scripts/items/supplies/strange_meat_item"]
		]);
		try {
			local rolls = ::Legends.S.extraLootChance(1);
			for (local i = 0; i < rolls; i++) {
				this.m.OnDeathLootTable.extend([
					[40, "scripts/items/trade/furs_item"],
					[40, "scripts/items/trade/furs_item"],
					[40, "scripts/items/loot/legend_bear_fur_item"]
				]);
			}
		} catch (e) {}
	}

	function playSound( _type, _volume, _pitch = 1.0 )
	{
		if (_type == this.Const.Sound.ActorEvent.Move && this.Math.rand(1, 100) <= 50) return;
		this.actor.playSound(_type, _volume, _pitch);
	}

	function onInit()
	{
		this.actor.onInit();
		local b = this.m.BaseProperties;
		b.setValues(this.Const.Tactical.Actor.LegendBear);
		b.IsImmuneToDisarm = true;
		b.Hitpoints     += 30;
		b.MeleeSkill    += 5;
		b.MeleeDefense  += 5;
		b.Bravery       += 15;

		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;
		this.m.Items.getAppearance().Body = "bear_01";

		this.addSprite("socket").setBrush("bust_base_beasts");
		local body = this.addSprite("body");
		body.setBrush("bear_01");
		body.varySaturation(0.1);
		body.varyColor(0.09, 0.09, 0.09);
		local injury_body = this.addSprite("injury");
		injury_body.Visible = false;
		injury_body.setBrush("bear_01_injured");
		this.addSprite("armor");
		local head = this.addSprite("head");
		head.setBrush("bear_head_01");
		head.Saturation = body.Saturation;
		head.Color = body.Color;
		this.addSprite("helmet");
		this.addDefaultStatusSprites();
		this.getSprite("status_rooted").Scale = 0.65;
		this.setSpriteOffset("status_rooted", this.createVec(-10, 16));
		this.setSpriteOffset("status_stunned", this.createVec(0, 10));
		this.setSpriteOffset("arrow", this.createVec(0, 10));

		try { ::Legends.Perks.grant(this, ::Legends.Perk.CripplingStrikes); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Pathfinder); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.SteelBrow); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BatteringRam); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Stalwart); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HoldOut); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendGrapple); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendBearBite); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendBearClaws); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.UnstoppableCharge); } catch (e) {}

		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBattleheart); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendLastStand); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
	}
});
