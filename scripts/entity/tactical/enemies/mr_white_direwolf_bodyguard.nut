// mr_white_direwolf_bodyguard.nut
// Tier: T3  Role: Bulwark       Style: Light Armor  Special: regular  | XP=200, HP=125, Stm=140, MS=120, MD=18, Init=125

// White direwolf bodyguard — same body as the white direwolf, just
// wired to the bodyguard AI agent (sticks close to a target ally and
// intercepts enemy approaches). Trivial inheritance from our white wolf.

this.mr_white_direwolf_bodyguard <- this.inherit("scripts/entity/tactical/enemies/mr_white_direwolf", {
	m = {},

	function create()
	{
		this.mr_white_direwolf.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/direwolf_bodyguard_agent");
		this.m.AIAgent.setActor(this);
	}
});
