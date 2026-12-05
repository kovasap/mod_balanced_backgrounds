// =========================================================================================
// Balanced Backgrounds - Starting Origin Scenario Hooks
// =========================================================================================
// Wraps `onSpawnAssets()` across the `starting_scenario` tree so:
//   1. Day-1 Origin starting brothers preserve their scenario-defined starting levels
//      rather than rolling random tavern Highborn pending level-ups (`ScenarioSpawnDepth`).
//   2. After `onSpawnAssets()` finishes, every origin starting brother uses our exact same
//      Favored/Disfavored + random talent generation system (replacing Vanilla's hardcoded
//      origin star overrides such as Companions, Lone Wolf, Gladiators, Poachers, etc., as
//      well as removing Lone Wolf's legacy `-2` MeleeDefense adjustment).
//   3. Because Reforged rebuilds dynamic perk trees in `onSpawnPlayer()` immediately after
//      `onSpawnAssets()`, origin brothers' perk trees also align with their generated stats.
// =========================================================================================

::BalancedBackgrounds.hookTree("scripts/scenarios/world/starting_scenario", function( q )
{
	q.onSpawnAssets = @(__original) function()
	{
		::BalancedBackgrounds.Temp.ScenarioSpawnDepth++;

		try
		{
			__original();
			::BalancedBackgrounds.Temp.ScenarioSpawnDepth--;
		}
		catch (_err)
		{
			::BalancedBackgrounds.Temp.ScenarioSpawnDepth--;
			throw _err;
		}

		if (::BalancedBackgrounds.Temp.ScenarioSpawnDepth == 0 && ("State" in ::World) && ::World.State != null)
		{
			local isLoneWolf = this.getID() == "scenario.lone_wolf";
			local bros = ::World.getPlayerRoster().getAll();

			foreach (bro in bros)
			{
				if (bro == null || bro.getBackground() == null)
				{
					continue;
				}

				if (isLoneWolf)
				{
					// Undo Lone Wolf's legacy Vanilla `-2` MeleeDefense adjustment so the
					// avatar uses standard Hedge Knight attribute ranges verbatim.
					bro.getBaseProperties().MeleeDefense += 2;
				}

				::BalancedBackgrounds.Economy.applyStandardTalentsToActor(bro);
			}
		}
	};
});
