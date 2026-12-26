// =========================================================================================
// Balanced Backgrounds - Veteran Death BrosHired Refund Hooks (Retreat & World Events)
// =========================================================================================
// Complements `player.onDeath()` (which handles outright combat deaths) so that ALL
// permanent deaths of brothers Level >= `VeteranDeathRefundMinLevel` (default: 4) reduce
// `BrosHired` by 1:
//   1. `tactical_state.gatherBrothers`: unconscious survivors left behind on defeat/retreat.
//   2. `statistics_manager.addFallen`: out-of-combat world-event deaths (e.g., Cultist
//      sacrifice, Hedge Knight duel, etc.), which call `addFallen` before removing the
//      brother from `World.getPlayerRoster()`.
// Dismissals and permanent-injury survivals never trigger these hooks.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/states/tactical_state", function( q )
{
	q.gatherBrothers = @(__original) function( _isVictory )
	{
		local isArena = this.m.StrategicProperties != null && this.m.StrategicProperties.IsArenaMode;

		if (!_isVictory && !isArena && !this.isScenarioMode())
		{
			local survivors = this.Tactical.getSurvivorRoster().getAll();

			foreach (bro in survivors)
			{
				::BalancedBackgrounds.Economy.onVeteranBrotherDied(bro);
			}
		}

		__original(_isVictory);
	};
});

::BalancedBackgrounds.hook("scripts/statistics/statistics_manager", function( q )
{
	q.addFallen = @(__original) function( _fallen )
	{
		// Only resolve out-of-combat world-event deaths here; in-combat deaths are handled
		// directly by `player.onDeath` and `tactical_state.gatherBrothers`.
		local inTactical = ("State" in ::Tactical) && ::Tactical.State != null;

		if (!inTactical && _fallen != null && ("Name" in _fallen) && ("State" in ::World) && ::World.State != null)
		{
			local roster = ::World.getPlayerRoster();

			if (roster != null)
			{
				foreach (bro in roster.getAll())
				{
					if (bro != null && bro.getName() == _fallen.Name && !bro.getFlags().get("BB_DeathRefunded"))
					{
						::BalancedBackgrounds.Economy.onVeteranBrotherDied(bro);
						break;
					}
				}
			}
		}

		__original(_fallen);
	};
});
