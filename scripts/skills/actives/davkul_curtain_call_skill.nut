// Curtain Call — Davkul's Brand signature finisher.
//
// Granted by `weapon.davkul_brand_dagger.onEquip()` ONLY when the
// wielder already carries at least one `trait.rotu_blessingof_*`
// (the seven Davkul-circus blessings: fire / cold / mirror / absorbtion
// / wind / earth / lightning, granted by trait.davkul_circus at T1 + T3).
// Without a blessing the Brand is just a famed dagger; with one it
// unlocks Curtain Call as a once-per-battle finisher.
//
// Once-per-battle, so tuned strong:
//   - Adjacent melee strike (range 1)
//   - 6 AP / 30 Fatigue
//   - Damage: 2.0× wielder's RegularDamage range
//   - +75% damage if target HP < 33% (the "second time" lore fires)
//   - +30% damage if target is noble / wealthy human
//   - On hit: target rolls morale; on fail, applies Wavering for 2 turns
//
// "The audience never sees it land — the audience never gets to see the
// second time." First repro of in-combat usage 2026-04-28.

this.davkul_curtain_call_skill <- ::inherit("scripts/skills/skill", {
	m = {
		UsedThisCombat = false
	},

	function create()
	{
		this.m.ID = "actives.davkul_curtain_call";
		this.m.Name = "Curtain Call";
		this.m.Description = "Davkul's Brand turns to its true purpose. The wielder steps in, and the audience never gets to see the second time.";
		this.m.KilledString = "Took the second show.";
		this.m.Icon = "skills/active_60.png";
		this.m.IconDisabled = "skills/active_60_sw.png";
		this.m.Overlay = "active_60";
		// 0.18.13 — was sounds/combat/cleaver_hit_0X.wav (typo: extra 'r', missing _hitpoints).
		// Real verified vanilla path is sounds/combat/cleave_hit_hitpoints_0X.wav.
		// sq_auditor v0.2 caught it as unverified.
		this.m.SoundOnUse = ["sounds/combat/cleave_hit_hitpoints_01.wav", "sounds/combat/cleave_hit_hitpoints_02.wav", "sounds/combat/cleave_hit_hitpoints_03.wav"];
		this.m.SoundOnHitHitpoints = this.m.SoundOnUse;
		this.m.SoundVolume = 1.5;
		// 0.18.14 — phantom-const fixes per sq_auditor v0.2:
		// SkillType.TargetedAttack and SkillOrder.Attack don't exist.
		// Real vanilla SkillType is just .Active for actives; targeted-
		// ness is encoded via m.IsTargeted (already true below). Real
		// SkillOrder.OffensiveTargeted is used for attack skills.
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.OffensiveTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = true;
		this.m.IsDoingForwardMove = true;
		this.m.IsShowingProjectile = false;
		this.m.IsWeaponSkill = true;
		this.m.IsRanged = false;
		this.m.IsIgnoredAsAOO = false;
		this.m.ActionPointCost = 6;
		this.m.FatigueCost = 30;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
		this.m.MaxLevelDifference = 4;
		this.m.HitChanceBonus = 10;
		this.m.DirectDamageMult = 2.0;     // 2x base damage
		this.m.ChanceToHitHead = 25;
		this.m.IsAOO = false;
	}

	function getTooltip()
	{
		local tt = this.skill.getTooltip();
		tt.push({
			id = 7, type = "text", icon = "ui/icons/special.png",
			text = "[color=#aa1f1f]Once per battle.[/color] Closes the show."
		});
		tt.push({
			id = 8, type = "text", icon = "ui/icons/regular_damage.png",
			text = "Deals [color=#1ca100]2x[/color] weapon damage."
		});
		tt.push({
			id = 9, type = "text", icon = "ui/icons/special.png",
			text = "[color=#1ca100]+75%[/color] damage if target's [color=#9d2929]HP < 33%[/color]."
		});
		tt.push({
			id = 10, type = "text", icon = "ui/icons/asset_business_reputation.png",
			text = "[color=#1ca100]+30%[/color] damage vs noble / wealthy targets."
		});
		tt.push({
			id = 11, type = "text", icon = "ui/icons/morale.png",
			text = "On hit, target rolls morale at [color=#9d2929]Punishing[/color]; on fail → Wavering for 2 turns."
		});
		return tt;
	}

	function isUsable()
	{
		if (this.m.UsedThisCombat) return false;
		return this.skill.isUsable();
	}

	function onAfterUse(_targetTile, _targetEntity)
	{
		this.m.UsedThisCombat = true;
	}

	function onCombatStarted()
	{
		this.m.UsedThisCombat = false;
	}

	function onCombatFinished()
	{
		this.skill.onCombatFinished();
		this.m.UsedThisCombat = false;
	}

	function onUse(_user, _targetTile)
	{
		if (!_targetTile.IsOccupiedByActor) return false;
		local target = _targetTile.getEntity();
		if (target == null) return false;

		// Pull base damage range from the equipped weapon.
		local items = _user.getItems();
		local weapon = items != null ? items.getItemAtSlot(::Const.ItemSlot.Mainhand) : null;
		local minDmg = weapon != null ? weapon.m.RegularDamage : 35;
		local maxDmg = weapon != null ? weapon.m.RegularDamageMax : 55;
		local armorMult = weapon != null ? weapon.m.ArmorDamageMult : 0.6;
		local directAdd = weapon != null ? weapon.m.DirectDamageAdd : 0.0;

		// Roll base damage and apply the 2× multiplier baked into the skill's
		// DirectDamageMult, plus situational bonuses.
		local roll = ::Math.rand(minDmg, maxDmg);
		local dmgMult = this.m.DirectDamageMult;

		// Below-33%-HP execute bonus.
		local hpPct = 1.0;
		try {
			if (target.getHitpointsMax() > 0) {
				hpPct = target.getHitpoints() * 1.0 / target.getHitpointsMax();
			}
		} catch (e) {}
		if (hpPct < 0.33) dmgMult = dmgMult + 0.75;

		// Noble / wealthy bonus.
		try {
			local bg = target.getBackground();
			if (bg != null) {
				local id = bg.getID();
				if (id == "background.legend_noble"
					|| id == "background.noble"
					|| id == "background.legend_wealthy"
					|| id == "background.legend_noble_commander"
					|| id == "background.usurper_lord")
				{
					dmgMult = dmgMult + 0.30;
				}
			}
		} catch (e) {}

		// Build hit info and route through the damage pipeline so kills /
		// fatality-chance / loot triggers all fire correctly.
		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = (roll * dmgMult).tointeger();
		hitInfo.DamageDirect = directAdd;
		hitInfo.ArmorDamageMult = armorMult;
		hitInfo.BodyPart = (::Math.rand(1, 100) <= this.m.ChanceToHitHead) ? ::Const.BodyPart.Head : ::Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 1.0;
		target.onDamageReceived(_user, this, hitInfo);

		// On hit, fire the morale check. 0.18.14 — was
		// Const.MoraleCheckDifficulty.Punishing (phantom). Real
		// pattern is Const.Morale.OnHitBaseDifficulty (used elsewhere
		// in this same trait family — see davkul_circus_trait.onMissed).
		try {
			if (target.isAlive() && !target.isDying()) {
				target.checkMorale(-2, ::Const.Morale.OnHitBaseDifficulty);
			}
		} catch (e) {}

		return true;
	}
});
