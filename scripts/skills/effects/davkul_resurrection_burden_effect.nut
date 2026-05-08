// Davkul Resurrection Burden — applied to a 1-blessing brother whose
// life-essence was partially borrowed to bring back a fallen Maestro.
// 7-day debuff. The bro doesn't die (only 2-blessing brothers can be
// fully sacrificed); they survive but carry the weight of the cult's
// reaching for a week.

this.davkul_resurrection_burden_effect <- ::inherit("scripts/skills/skill", {
	m = {
		DaysRemaining = 7
	},

	function create()
	{
		this.m.ID = "effect.davkul_resurrection_burden";
		this.m.Name = "Resurrection Burden";
		this.m.Description = "Davkul borrowed your blood when the Maestro fell. The cult's hands are still on you, and they leave the body slow.";
		this.m.Icon = "ui/perks/sc_davkul_resurrection_burden.png";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.Order = ::Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
		this.m.IsRemovedAfterBattle = false;
	}

	function getTooltip()
	{
		local tt = this.skill.getTooltip();
		tt.push({
			id = 6, type = "text", icon = "ui/icons/special.png",
			text = "Davkul borrowed life from this brother to bring the Maestro back. They survived — but they carry the burden for [color=#9d2929]" + this.m.DaysRemaining + " days[/color]."
		});
		tt.push({
			id = 7, type = "text", icon = "ui/icons/hitpoints.png",
			text = "[color=#9d2929]-15%[/color] Hitpoints"
		});
		tt.push({
			id = 8, type = "text", icon = "ui/icons/fatigue.png",
			text = "[color=#9d2929]-15%[/color] Stamina"
		});
		tt.push({
			id = 9, type = "text", icon = "ui/icons/bravery.png",
			text = "[color=#9d2929]-10[/color] Bravery"
		});
		return tt;
	}

	function onUpdate(_properties)
	{
		_properties.HitpointsMult *= 0.85;
		_properties.StaminaMult *= 0.85;
		_properties.BraveryMult *= 0.90;
	}

	function onNewDay()
	{
		this.m.DaysRemaining -= 1;
		if (this.m.DaysRemaining <= 0) {
			this.removeSelf();
		}
	}

	function onSerialize(_out)
	{
		this.skill.onSerialize(_out);
		_out.writeI32(this.m.DaysRemaining);
	}

	function onDeserialize(_in)
	{
		this.skill.onDeserialize(_in);
		this.m.DaysRemaining = _in.readI32();
	}
});
