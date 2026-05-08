// mr_orc_behemoth.nut
// Tier: T4  Role: Elite Fighter Style: 2H           Special: Champion | XP=600, HP=600, Stm=250, MS=75,  MD=5,  Init=120

// Orc behemoth — top-tier orc with Legends's behemoth body/head sprites.
// Sprite brushes are Legends-shipped; fallback to vanilla bust_orc_03 if
// the Legends asset pack is missing for any reason. We never bundle the
// .png — Legends ships it, we just reference by name.

this.mr_orc_behemoth <- this.inherit("scripts/entity/tactical/actor", {
	m = {},

	function create()
	{
		this.m.Type = this.Const.EntityType.OrcWarlord;
		this.m.BloodType = this.Const.BloodType.Red;
		this.m.BloodSplatterOffset = this.createVec(0, 0);
		this.m.DecapitateSplatterOffset = this.createVec(20, -20);
		this.m.DecapitateBloodAmount = 3.0;
		this.m.ConfidentMoraleBrush = "icon_confident_orcs";
		this.m.TD_ForceTier <- 2; // Tactical Doctrine: ELITE (big, not the smartest)
		this.actor.create();

		this.m.Sound[this.Const.Sound.ActorEvent.Death] = [
			"sounds/enemies/orcgiant_death_01.wav",
			"sounds/enemies/orcgiant_death_02.wav",
			"sounds/enemies/orcgiant_death_03.wav",
			"sounds/enemies/orcgiant_death_04.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Flee] = [
			"sounds/enemies/orcgiant_flee_01.wav",
			"sounds/enemies/orcgiant_flee_02.wav",
			"sounds/enemies/orcgiant_flee_03.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.DamageReceived] = [
			"sounds/enemies/orcgiant_hurt_01.wav",
			"sounds/enemies/orcgiant_hurt_02.wav",
			"sounds/enemies/orcgiant_hurt_03.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Idle] = [
			"sounds/enemies/orcgiant_idle_01.wav",
			"sounds/enemies/orcgiant_idle_02.wav",
			"sounds/enemies/orcgiant_idle_03.wav"
		];
		this.m.Sound[this.Const.Sound.ActorEvent.Move] = [
			"sounds/enemies/orc_fatigue_01.wav",
			"sounds/enemies/orc_fatigue_02.wav",
			"sounds/enemies/orc_fatigue_03.wav"
		];
		this.m.SoundPitch = 0.6;
		this.m.SoundVolume[this.Const.Sound.ActorEvent.Idle] = 1.25;

		this.m.AIAgent = this.new("scripts/ai/tactical/agents/legend_orc_behemoth_agent");
		this.m.AIAgent.setActor(this);
	}

	// Helper: setBrush with vanilla fallback. Logs once on miss for
	// diagnostics, then quietly uses the fallback on subsequent calls.
	function _setBrushSafe( _sprite, _legendBrush, _fallbackBrush )
	{
		try {
			_sprite.setBrush(_legendBrush);
		} catch (e) {
			::logWarning("[mr_orc_behemoth] brush '" + _legendBrush + "' missing — falling back to '" + _fallbackBrush + "'");
			_sprite.setBrush(_fallbackBrush);
		}
	}

	function onInit()
	{
		this.actor.onInit();
		local b = this.m.BaseProperties;
		// Pull Legends's tuned actor table directly — avoids re-tuning
		// stats from scratch.
		try {
			b.setValues(this.Const.Tactical.Actor.LegendOrcBehemoth);
		} catch (e) {
			// Fallback: orc warlord baseline if for some reason the
			// Legends actor table isn't present.
			b.setValues(this.Const.Tactical.Actor.OrcWarlord);
			b.Hitpoints += 50;
		}
		b.IsSpecializedInAxes = true;
		b.IsSpecializedInCleavers = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints * 2;
		this.m.CurrentProperties = clone b;
		this.m.ActionPointCosts = this.Const.DefaultMovementAPCost;
		this.m.FatigueCosts = this.Const.DefaultMovementFatigueCost;

		this.addSprite("socket").setBrush("bust_base_orcs");
		local body = this.addSprite("body");
		this._setBrushSafe(body, "legend_orc_behemoth_body_01", "bust_orc_03_body");
		local injury_body = this.addSprite("injury_body");
		injury_body.Visible = false;
		this._setBrushSafe(injury_body, "legend_orc_behemoth_body_01_bloodied", "bust_orc_03_body_injured");
		this.addSprite("armor");
		local head = this.addSprite("head");
		this._setBrushSafe(head, "legend_orc_behemoth_head_01", "bust_orc_03_head_01");
		head.Saturation = body.Saturation;
		head.Color = body.Color;
		local injury = this.addSprite("injury");
		injury.Visible = false;
		this._setBrushSafe(injury, "legend_orc_behemoth_head_01_bloodied", "bust_orc_03_head_injured");

		foreach (a in this.Const.CharacterSprites.Helmets) {
			this.addSprite(a);
		}
		local v = 15;
		local v2 = -5;
		foreach (a in this.Const.CharacterSprites.Helmets) {
			if (!this.hasSprite(a)) continue;
			this.setSpriteOffset(a, this.createVec(v2, v));
		}

		local body_blood = this.addSprite("body_blood");
		body_blood.setBrush("bust_orc_03_body_bloodied");
		body_blood.Visible = false;
		this.addDefaultStatusSprites();
		this.getSprite("status_rooted").Scale = 0.8;
		this.setSpriteOffset("status_rooted", this.createVec(0, 5));

		this.m.Items.getAppearance().Body = "legend_orc_behemoth_body_01";

		try { ::Legends.Effects.grant(this, ::Legends.Effect.DoubleGrip); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.HandToHand); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.LineBreaker); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.BatteringRam); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Stalwart); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.HoldOut); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
	}

	function onFactionChanged()
	{
		this.actor.onFactionChanged();
		local flip = !this.isAlliedWithPlayer();
		local v = 15;
		local v2 = -5;
		foreach (a in this.Const.CharacterSprites.Helmets) {
			if (!this.hasSprite(a)) continue;
			this.getSprite(a).setHorizontalFlipping(flip);
			this.setSpriteOffset(a, this.createVec(flip ? v2 : -v2, v));
		}
	}

	function assignRandomEquipment()
	{
		local weapons = [
			"scripts/items/weapons/greenskins/orc_axe_2h",
			"scripts/items/weapons/greenskins/orc_flail_2h"
		];
		this.m.Items.equip(this.new(weapons[this.Math.rand(0, weapons.len() - 1)]));

		// Behemoth armor + helmet are Legends entries. If the Legends
		// pool entry is missing for any reason, pickArmor returns null
		// and we fall back to the orc_warlord set.
		local armor = null;
		try {
			armor = this.Const.World.Common.pickArmor([
				[1, ::Legends.Armor.Greenskin.legend_orc_behemoth_armor]
			]);
		} catch (e) {}
		if (armor == null) {
			try {
				armor = this.Const.World.Common.pickArmor([
					[1, ::Legends.Armor.Greenskin.legend_orc_elite_heavy_armor]
				]);
			} catch (e) {}
		}
		if (armor != null) this.m.Items.equip(armor);

		local helm = null;
		try {
			helm = this.Const.World.Common.pickHelmet([
				[1, ::Legends.Helmet.Greenskin.legend_orc_behemoth_helmet]
			]);
		} catch (e) {}
		if (helm == null) {
			try {
				helm = this.Const.World.Common.pickHelmet([
					[1, ::Legends.Helmet.Greenskin.orc_warlord_helmet]
				]);
			} catch (e) {}
		}
		if (helm != null) this.m.Items.equip(helm);
	}
});
