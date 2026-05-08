// mr_redback_spider_bodyguard.nut
// Tier: T2  Role: Bulwark       Style: Light Armor  Special: regular  | XP=120, HP=85,  Stm=130, MS=110, MD=18, Init=135

// Redback spider bodyguard — same body, swapped to bodyguard AI agent
// (sticks near a defended target and intercepts approaches).

this.mr_redback_spider_bodyguard <- this.inherit("scripts/entity/tactical/enemies/mr_redback_spider", {
	m = {},

	function create()
	{
		this.mr_redback_spider.create();
		this.m.AIAgent = this.new("scripts/ai/tactical/agents/spider_bodyguard_agent");
		this.m.AIAgent.setActor(this);
	}
});
