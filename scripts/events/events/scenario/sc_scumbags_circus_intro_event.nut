// Scumbags Circus intro event — fires Day 1 of the scenario. The
// troupe has just packed up after a "performance" at a noble's
// estate. The audience is being mourned. The cart rolls south.

this.sc_scumbags_circus_intro_event <- this.inherit("scripts/events/event", {
	m = {},
	function create() {
		this.m.ID = "event.sc_scumbags_circus_intro";
		this.m.IsSpecial = true;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/event_94.png[/img]The Baron's hall is quiet now. The greasepaint, smudged. The juggling pins, somewhere on the floor between bodies. The painted seer counts coin from a stolen purse with one hand and tucks a noble's signet ring into her belt with the other. The strongman drags the last guard out the side door so the smell does not ruin the dance hall before someone civilized arrives to find it. The clown sits on the Baron's throne and laughs at his own joke.\n\nYou tap the side of the cart. %performer1% climbs in beside the bear cage. %performer2% drops the last torch and follows. %performer3% finishes a bow nobody is left alive to applaud. The cart rolls.\n\nThe brand of Davkul on each of your shoulders is the same brand. The painted faces are different. The audience never could tell which one was which until it didn't matter. That's the routine. That's the rite.\n\nThe road south runs long, and there are many noble halls between here and wherever the Usurper sits dreaming. The show goes on.",
			Image = "",
			Banner = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "The show goes on.",
					function getResult( _event )
					{
						return 0;
					}
				}
			],
			function start( _event )
			{
				try { ::World.Flags.set("ScumbagsCircusIntroFired", true); } catch (e) {}
				try {
					local banner = this.World.Assets.getBanner();
					if (banner != null && banner != "") {
						this.Banner = "ui/banners/" + banner + "s.png";
					}
				} catch (e) {}
				try {
					local brothers = this.World.getPlayerRoster().getAll();
					if (brothers.len() > 0) this.Characters.push(brothers[0].getImagePath());
					if (brothers.len() > 1) this.Characters.push(brothers[1].getImagePath());
				} catch (e) {}
			}
		});
	}

	function isValid()
	{
		if (::World == null) return false;
		// Once-per-campaign gate.
		if (::World.Flags.get("ScumbagsCircusIntroFired")) return false;
		// Scenario gate — only fires inside Scumbags Circus. Belt-and-
		// suspenders against save-load edge cases or special-event pool
		// retries that could otherwise pull this event by ID in a
		// different campaign.
		local scenarioID = "";
		try { scenarioID = ::World.Assets.getOrigin().getID(); } catch (e) { return false; }
		if (scenarioID != "scenario.scumbags_circus" && scenarioID != "scenario.three_musketeers") return false;
		return true;
	}

	function onUpdateScore()
	{
		this.m.Score = this.isValid() ? 100 : 0;
	}

	function onPrepare()
	{
		this.m.Title = "Scumbags Circus";
	}

	function onPrepareVariables( _vars )
	{
		local brothers = this.World.getPlayerRoster().getAll();
		if (brothers.len() > 0) _vars.push(["performer1", brothers[0].getName()]);
		if (brothers.len() > 1) _vars.push(["performer2", brothers[1].getName()]);
		if (brothers.len() > 2) _vars.push(["performer3", brothers[2].getName()]);
	}

	function onClear()
	{
	}
});
