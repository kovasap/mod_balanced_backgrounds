// =========================================================================================
// Balanced Backgrounds - Veteran BrosHired Refund Hooks (Retreat, World Events & Dismissal)
// =========================================================================================
// Complements `player.onDeath()` (which handles outright combat deaths) so that:
//   1. `tactical_state.gatherBrothers`: unconscious survivors of Level >=
//      `VeteranDeathRefundMinLevel` (default: 4) left behind on defeat/retreat refund 1.
//   2. `statistics_manager.addFallen`: out-of-combat world-event deaths (e.g., Cultist
//      sacrifice, Hedge Knight duel) of Level >= `VeteranDeathRefundMinLevel` refund 1.
//   3. `character_screen.onDismissCharacter`: dismissing a brother of Level >=
//      `VeteranDismissRefundMinLevel` (default: 4) from the roster refunds 1.
// Early-level (< min level) deaths/dismissals and permanent-injury survivals do not refund.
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

::BalancedBackgrounds.hook("scripts/ui/screens/character/character_screen", function( q )
{
	q.onDismissCharacter = @(__original) function( _data )
	{
		local bro = (_data != null && _data.len() > 0) ? ::Tactical.getEntityByID(_data[0]) : null;
		__original(_data);

		if (bro != null)
		{
			::BalancedBackgrounds.Economy.onVeteranBrotherDismissed(bro);
		}
	};
});
