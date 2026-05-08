// Davkul's Brand — circus-cult ritual dagger.
//
// Curved cleaver-type blade carried by all 4 starting performers in the
// Scumbags Circus scenario. Inherits from named_weapon. Element bonuses
// (Fire/Ice/Thunder) ride on top via VO's setWeaponElementalModifiers,
// reached through unified_stack_patch v11.30 Fix 8c which replaces VO's
// broken named_weapon.randomizeValues body. See
// `project_pinned_vo_rewrite_in_unified_patch.md`.
//
// Equipped at scenario start on the Maestro. Other roles can pick one
// up off a fallen brother. Wielders with any `trait.blessingof_*` (the
// ROTU davkul-circus blessing pool: fire / cold / mirror / absorbtion
// / wind / earth / lightning) gain Curtain Call as a once-per-battle
// signature finisher.

this.davkul_brand_dagger <- ::inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		this.m.ID = "weapon.davkul_brand_dagger";
		this.m.Name = "Davkul's Brand";
		this.m.Description = "A curved blade with the brand of Davkul burned into the hilt. The cult-painted carry one each, sharpened to a fingerprint edge. Reaches between ribs as if it knows the way. The audience never sees it land — the audience never gets to see the second time.";

		this.m.Icon = "weapons/melee/qatal_dagger_01_70x70.png";
		this.m.IconLarge = "weapons/melee/qatal_dagger_01.png";
		this.m.ArmamentIcon = "icon_qatal_dagger";

		this.m.WeaponType = ::Const.Items.WeaponType.Dagger;
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named
			| ::Const.Items.ItemType.Weapon
			| ::Const.Items.ItemType.MeleeWeapon
			| ::Const.Items.ItemType.OneHanded;
		this.m.IsDoubleGrippable = false;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;

		this.m.ShieldDamage = 0;
		this.m.Condition = 70;
		this.m.ConditionMax = 70;
		this.m.StaminaModifier = -4;
		this.m.Value = 1500;
		this.m.RegularDamage = 38;
		this.m.RegularDamageMax = 58;
		this.m.ArmorDamageMult = 0.6;
		this.m.DirectDamageMult = 0.30;
		this.m.ChanceToHitHead = 20;
		this.m.FatigueOnSkillUse = 6;

		this.randomizeValues();

		// Davkul's Brand never burns — strip any rolled Fire and reroute
		// to Ice or Thunder. If neither was rolled either, force one so
		// the Brand always carries some elemental signature. Schema fields
		// match VO's setWeaponElementalModifiers (mod_violet.nut:659).
		try {
			local f = this.m.Flags;
			if (f != null) {
				local fire    = f.has("Violet_FireDamage")    ? f.getAsInt("Violet_FireDamage")    : 0;
				local ice     = f.has("Violet_IceDamage")     ? f.getAsInt("Violet_IceDamage")     : 0;
				local thunder = f.has("Violet_ThunderDamage") ? f.getAsInt("Violet_ThunderDamage") : 0;

				if (fire > 0) {
					if (::Math.rand(0, 1) == 0) ice     = ::Math.max(ice,     fire);
					else                        thunder = ::Math.max(thunder, fire);
					fire = 0;
				}
				if (ice == 0 && thunder == 0) {
					local dmg = ::Math.rand(15, 30);
					if (::Math.rand(0, 1) == 0) ice = dmg;
					else                        thunder = dmg;
				}

				f.set("Violet_FireDamage",    fire);
				f.set("Violet_IceDamage",     ice);
				f.set("Violet_ThunderDamage", thunder);

				f.remove("Violet_ElementColor");
				if      (ice >= thunder && ice > 0)         f.set("Violet_ElementColor", ::Const.ElementInfo["Ice"].Color);
				else if (thunder > 0)                       f.set("Violet_ElementColor", ::Const.ElementInfo["Thunder"].Color);
			}
		} catch (e) { ::logWarning("[davkul_brand] no-fire element rebalance failed: " + e); }
	}

	// Upgrade deathblow → deathblow_skill variant with DeathblowBonus.
	function addSkill( _skill )
	{
		if (_skill.getID() == "actives.deathblow")
		{
			_skill = ::new("scripts/skills/actives/deathblow_skill");
			_skill.m.DeathblowBonus = true;
		}
		this.weapon.addSkill(_skill);
	}

	function onEquip()
	{
		this.named_weapon.onEquip();

		this.addSkill(::new("scripts/skills/actives/stab"));
		this.addSkill(::new("scripts/skills/actives/puncture"));

		// Grant Curtain Call if wielder has any ROTU davkul-circus blessing.
		try {
			local actor = this.getContainer().getActor();
			if (actor == null) return;
			local skills = actor.getSkills();
			if (skills == null) return;

			local hasBlessing = false;
			local traits = skills.query(::Const.SkillType.Trait);
			foreach (s in traits) {
				local id = s.getID();
				if (id != null && id.find("trait.blessingof_") == 0) {
					hasBlessing = true;
					break;
				}
			}
			if (hasBlessing) {
				this.addSkill(::new("scripts/skills/actives/davkul_curtain_call_skill"));
			}
		} catch (e) {
			::logWarning("[davkul_brand] onEquip blessing check failed: " + e);
		}
	}

	// +20% damage / armor damage vs noble / wealthy human targets.
	// Stacks with trait.davkul_circus's tier-0 anti-noble bonus.
	// Curtain Call carries its own +30% noble bonus on top of this.
	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_targetEntity == null) return;
		try {
			local bg = _targetEntity.getBackground();
			if (bg == null) return;
			local id = bg.getID();
			if (id == null) return;
			if (id == "background.legend_noble"
				|| id == "background.noble"
				|| id == "background.legend_wealthy"
				|| id == "background.legend_noble_commander"
				|| id == "background.usurper_lord")
			{
				_properties.DamageRegularMult *= 1.20;
				_properties.DamageArmorMult *= 1.20;
			}
		} catch (e) {}
	}
});
