// mr_white_direwolf.nut
// Tier: T3  Role: Skirmisher    Style: Light Armor  Special: regular  | XP=200, HP=125, Stm=140, MS=120, MD=18, Init=125

// White direwolf — Legends-flavored werewolf-tier wolf. Inherits vanilla
// direwolf, then overlays Legends's white-wolf body/head sprite brushes
// with a fallback to vanilla direwolf brushes if the Legends asset pack
// is missing. Coat varies via the parent direwolf.onInit's
// varySaturation/varyColor calls — produces a natural Legends mottled
// look. Wolf Alpha / champion-promotion flow was deferred (0.6.0
// version of this file) because setting IsMiniboss tripped a third-
// party mod's broken death-decal hook (pyh_ champion brush missing →
// null-setter crash on champion death). Will revisit with a non-
// IsMiniboss differentiation path.

this.mr_white_direwolf <- this.inherit("scripts/entity/tactical/enemies/direwolf", {
	m = {},

	function create()
	{
		this.direwolf.create();
		this.m.Type = this.Const.EntityType.Direwolf;
		this.m.Name = "White Direwolf";
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/direwolf_agent");
		this.m.AIAgent.setActor(this);
	}

	function _setBrushSafe( _sprite, _legendBrush, _fallbackBrush )
	{
		try {
			_sprite.setBrush(_legendBrush);
		} catch (e) {
			::logWarning("[mr_white_direwolf] brush '" + _legendBrush + "' missing — falling back to '" + _fallbackBrush + "'");
			_sprite.setBrush(_fallbackBrush);
		}
	}

	function onInit()
	{
		this.direwolf.onInit();
		local b = this.m.BaseProperties;
		b.Hitpoints     += 30;
		b.MeleeSkill    += 10;
		b.MeleeDefense  += 8;
		b.Bravery       += 20;
		b.Initiative    += 10;
		b.IsAffectedByNight = false;
		b.IsImmuneToDisarm = true;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;

		try { this._setBrushSafe(this.getSprite("body"), "bust_direwolf_white_01_body", "bust_direwolf_01_body"); } catch (e) {}
		try { this._setBrushSafe(this.getSprite("head"), "bust_direwolf_white_01_head", "bust_direwolf_01_head"); } catch (e) {}
		try { this._setBrushSafe(this.getSprite("injury"), "bust_direwolf_white_injured", "bust_direwolf_01_body_injured"); } catch (e) {}
		this.setDirty(true);

		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendWhiteWolfBite); } catch (e) {}
		try { ::Legends.Actives.grant(this, ::Legends.Active.LegendWhiteWolfHowl); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Rotation); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Footwork); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Recover); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.CoupDeGrace); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Berserk); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Pathfinder); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Overwhelm); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Nimble); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.InspiringPresence); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.FastAdaption); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendStrengthInNumbers); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.Fearsome); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendBattleheart); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.LegendTerrifyingVisage); } catch (e) {}
	}
});
