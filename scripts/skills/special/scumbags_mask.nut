this.scumbags_mask <- ::inherit("scripts/skills/skill", {
	m = {
		SubclassID = "",
		MaskName = "Mask",
		MaskFlavor = "",
		IsMaestro = false,
		IsSerialized = true
	},

	function create() {
		this.m.ID = "special.scumbags_mask";
		this.m.Name = "The Mask";
		this.m.Icon = "ui/perks/sc_scumbags_mask.png";
		this.m.Type = ::Const.SkillType.Special | ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsSerialized = true;
	}

	function setSubclass(_id, _isMaestro) {
		this.m.SubclassID = _id;
		this.m.IsMaestro = _isMaestro;
		if ("MaraderRoster" in ::getroottable() && "MaskRegistry" in ::MaraderRoster && _id in ::MaraderRoster.MaskRegistry) {
			local cfg = ::MaraderRoster.MaskRegistry[_id];
			this.m.MaskName = cfg.name;
			this.m.MaskFlavor = cfg.flavor;
		}
	}

	function getName() {
		return (this.m.IsMaestro ? "Maestro: " : "") + this.m.MaskName;
	}

	function getDescription() {
		local prefix = this.m.IsMaestro
			? "The face the troupe answers to. The Maestro mask grants the wearer the troupe's full mantle — voice, stage authority, and every blessing the lesser masks split between them."
			: "A mask of the Davkul Circus. While worn, the performer wears the troupe's signature defense, courage, and stagecraft.";
		return prefix + (this.m.MaskFlavor != "" ? "\n\n" + this.m.MaskFlavor : "");
	}

	function getTooltip() {
		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/melee_defense.png",
			  text = "[color=" + ::Const.UI.Color.PositiveValue + "]+3[/color] Melee Defense" },
			{ id = 4, type = "text", icon = "ui/icons/bravery.png",
			  text = "[color=" + ::Const.UI.Color.PositiveValue + "]+5[/color] Resolve" },
			{ id = 5, type = "text", icon = "ui/icons/initiative.png",
			  text = "[color=" + ::Const.UI.Color.PositiveValue + "]+3[/color] Initiative" }
		];
		if (this.m.IsMaestro) {
			ret.push({ id = 6, type = "text", icon = "ui/icons/action_points.png",
			  text = "[color=" + ::Const.UI.Color.PositiveValue + "]+1[/color] Action Point" });
			ret.push({ id = 7, type = "text", icon = "ui/icons/melee_skill.png",
			  text = "[color=" + ::Const.UI.Color.PositiveValue + "]+5%[/color] Melee Skill" });
		}
		local flavorLine = this._getFlavorTooltipLine();
		if (flavorLine != null) ret.push(flavorLine);
		return ret;
	}

	function _getFlavorTooltipLine() {
		if (!("MaraderRoster" in ::getroottable())) return null;
		if (!("MaskRegistry" in ::MaraderRoster)) return null;
		if (!(this.m.SubclassID in ::MaraderRoster.MaskRegistry)) return null;
		local cfg = ::MaraderRoster.MaskRegistry[this.m.SubclassID];
		if (!("perkText" in cfg)) return null;
		return { id = 99, type = "text", icon = "ui/icons/special.png", text = cfg.perkText };
	}

	function onUpdate(_p) {
		// Shared baseline (every mask).
		_p.MeleeDefense += 3;
		_p.Bravery += 5;
		_p.Initiative += 3;
		// Maestro upgrade.
		if (this.m.IsMaestro) {
			_p.ActionPoints += 1;
			_p.MeleeSkillMult *= 1.05;
		}
		// Subclass flavor — branched by SubclassID.
		// Property names verified against rotu_raven_mark + Legends effects.
		// ArmorDamageMult / FatigueEffectiveMax / MoraleEffectMult are
		// phantom on character Properties — substitute with real fields.
		switch (this.m.SubclassID) {
			// ── 14 troupe masks ──
			case "bauta":         _p.MeleeSkill += 5; break;
			case "colombina":     _p.Bravery += 5; break;
			case "plague_doctor": _p.IsImmuneToPoison = true; break;
			case "antico":        _p.DamageTotalMult *= 1.05; break;
			case "leone":         _p.Bravery += 5; _p.MoraleEffectMult *= 0.9; break;
			case "barbuto":       _p.MeleeDefense += 5; break;
			case "sole":          _p.Vision += 1; break;
			case "flesh_saint":   _p.IsImmuneToBleeding = true; break;
			case "goblin_sneer":  _p.Initiative += 5; break;
			case "brute":         _p.HitpointsMult *= 1.05; break;
			case "volto":         _p.StaminaMult *= 1.10; break;
			case "gladiator":     _p.RangedDefense += 5; break;
			case "carrion":       _p.DamageTotalMult *= 1.05; break;
			case "davkul_mask":   _p.MeleeDefense += 2; _p.RangedDefense += 2; break;
			// ── 7 Maestro archetypes ──
			case "m_bauta":       _p.MeleeSkill += 8; break;
			case "m_plague":      _p.IsImmuneToBleeding = true; _p.IsImmuneToPoison = true; break;
			case "m_harlequin":   _p.Initiative += 8; break;
			case "m_pierrot":     _p.DamageTotalMult *= 1.10; break;
			case "m_volto":       _p.DamageTotalMult *= 1.10; break;
			case "m_sole":        _p.Vision += 1; _p.Bravery += 5; break;
			case "m_gnaga":       _p.MeleeSkillMult *= 1.05; break;
		}
	}

	function onAfterUpdate(_p) {
		if (this.m.IsMaestro) {
			_p.IsAffectedByNight = false;
		}
	}

	function isHidden() { return false; }

	function onSerialize(_out) {
		this.skill.onSerialize(_out);
		_out.writeString(this.m.SubclassID);
		_out.writeBool(this.m.IsMaestro);
	}

	function onDeserialize(_in) {
		this.skill.onDeserialize(_in);
		this.m.SubclassID = _in.readString();
		this.m.IsMaestro = _in.readBool();
		// Re-sync display fields from registry post-load.
		if ("MaraderRoster" in ::getroottable() && "MaskRegistry" in ::MaraderRoster && this.m.SubclassID in ::MaraderRoster.MaskRegistry) {
			local cfg = ::MaraderRoster.MaskRegistry[this.m.SubclassID];
			this.m.MaskName = cfg.name;
			this.m.MaskFlavor = cfg.flavor;
		}
	}
});
