// =========================================================================================
// Balanced Backgrounds - Starting Origin Scenario Hooks
// =========================================================================================
// Wraps `onSpawnAssets()` across the `starting_scenario` tree with `ScenarioSpawnDepth > 0`
// so Day-1 Origin starting brothers preserve their scenario-defined starting levels rather
// than rolling tavern Highborn pending level-ups.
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
	};
});
