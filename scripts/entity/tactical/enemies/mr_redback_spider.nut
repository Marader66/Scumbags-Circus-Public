// mr_redback_spider.nut
// Tier: T2  Role: Frontline     Style: Light Armor  Special: regular  | XP=120, HP=85,  Stm=130, MS=110, MD=18, Init=135

// Redback spider — Legends-flavored venomous variant. Inherits vanilla
// spider, then overlays Legends's redback body/legs/head brushes via
// fallback path so the entity still renders as a vanilla spider if the
// Legends asset pack is missing. Heavy perk loadout, web active, poison
// immunity, pack-buff (StrengthInNumbers).

this.mr_redback_spider <- this.inherit("scripts/entity/tactical/enemies/spider", {
	m = {},

	function create()
	{
		this.spider.create();
		this.m.Type = this.Const.EntityType.Spider;
	}

	function _setBrushSafe( _sprite, _legendBrush, _fallbackBrush )
	{
		try {
			_sprite.setBrush(_legendBrush);
		} catch (e) {
			::logWarning("[mr_redback_spider] brush '" + _legendBrush + "' missing — falling back to '" + _fallbackBrush + "'");
			_sprite.setBrush(_fallbackBrush);
		}
	}

	function onInit()
	{
		this.spider.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 15;
		b.MeleeSkill    += 8;
		b.MeleeDefense  += 5;
		b.Initiative    += 8;
		b.IsAffectedByNight = false;
		b.IsImmuneToDisarm = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;

		// Re-skin to redback via Legends's brushes — vanilla spider
		// brushes are the fallback if assets are missing.
		try { this._setBrushSafe(this.getSprite("body"), "bust_spider_redback_body_0" + this.Math.rand(1, 4), "bust_spider_body_01"); } catch (e) {}
		try { this._setBrushSafe(this.getSprite("head"), "bust_spider_redback_head_01", "bust_spider_head_01"); } catch (e) {}
		try { this._setBrushSafe(this.getSprite("legs_back"), "bust_spider_redback_legs_back", "bust_spider_legs_back"); } catch (e) {}
		try { this._setBrushSafe(this.getSprite("legs_front"), "bust_spider_redback_legs_front", "bust_spider_legs_front"); } catch (e) {}
		this.setDirty(true);

		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendRedbackSpiderBite); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.Web); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Footwork); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Rotation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Pathfinder); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendStrengthInNumbers); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Nimble); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.KillingFrenzy); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Underdog); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Overwhelm); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendPoisonImmunity); } catch (e) {}
	}
});
