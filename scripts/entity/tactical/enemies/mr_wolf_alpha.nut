// mr_wolf_alpha.nut
// Tier: T4  Role: Elite Fighter Style: Light Armor  Special: Champion | XP=200, HP=185, Stm=160, MS=120, MD=23, Init=140

// Wolf Alpha — bright-white champion variant of the white direwolf.
// Inherits mr_white_direwolf so all the perks, actives, AI, and
// fallback brush logic come for free. Adds:
//   - "Wolf Alpha" display name (overrides "White Direwolf")
//   - Super-white coat: zeroes saturation + boosts brightness on body
//     and head sprites so the parent direwolf.onInit's varySaturation
//     and varyColor don't muddy the Legends white brush
//   - Champion-tier stats and a few extra perks
//
// Critically: NEVER calls actor.makeMiniboss() — IsMiniboss stays
// false. Pandora's Hobby's hook on direwolf onDeath checks IsMiniboss
// to decide whether to spawn its `pyh_bust_direwolf_champ_body_dead`
// brush (which it doesn't ship — the spawn returns null and crashes
// downstream on the null-setter). By staying off the IsMiniboss flag
// we sidestep that hook entirely while still getting the apex visual.

this.mr_wolf_alpha <- this.inherit("scripts/entity/tactical/enemies/mr_white_direwolf", {
	m = {},

	function create()
	{
		this.mr_white_direwolf.create();
		this.m.Name = "Wolf Alpha";
	}

	function onInit()
	{
		this.mr_white_direwolf.onInit();

		// Re-apply the name in case parent's onInit chain reset it
		// (some parent classes refresh m.Name from Strings.EntityName
		// on certain code paths).
		this.m.Name = "Wolf Alpha";

		// Super-white coat — reset the parent's varySaturation/
		// varyColor noise so the white brush renders clean.
		foreach (name in ["body", "head"]) {
			try {
				local s = this.getSprite(name);
				s.Color = this.createColor("ffffffff");
				s.Saturation = 0.0;
				s.setBrightness(1.2);
			} catch (e) {}
		}
		this.setDirty(true);

		// Champion-tier stat bumps on top of the regular white direwolf bump.
		local b = this.m.BaseProperties;
		b.Hitpoints     += 30;
		b.MeleeSkill    += 5;
		b.MeleeDefense  += 5;
		b.Bravery       += 10;
		b.Initiative    += 5;
		this.m.ActionPoints = b.ActionPoints;
		this.m.Hitpoints = b.Hitpoints;
		this.m.CurrentProperties = clone b;

		try { ::Legends.Perks.grant(this, ::Legends.Perk.BattleForged); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.KillingFrenzy); } catch (e) {}
		try { ::Legends.Perks.grant(this, ::Legends.Perk.NineLives); } catch (e) {}
		try { ::Legends.Traits.grant(this, ::Legends.Trait.Fearless); } catch (e) {}
	}
});
