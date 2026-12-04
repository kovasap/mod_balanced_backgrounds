// =========================================================================================
// Balanced Backgrounds - Reforged Origin Scenario Compatibility Hooks
// =========================================================================================
// Reforged's `rf_random_solo` and `rf_random_trio` upgrade starting brothers' talents with
// `if (bro.m.Talents[i] != 0) bro.m.Talents[i] = 3` (or `2`), which would accidentally turn
// negative (`-1` / `-2`) talents into 3-star or 2-star positive talents. Restore negative
// talents from `bro.m.BB_RolledTalents` after `onSpawnAssets()` finishes.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_reforged"))
{
	local function fixNegativeTalentsOnRoster()
	{
		if (!("State" in ::World) || ::World.State == null)
		{
			return;
		}

		local bros = ::World.getPlayerRoster().getAll();

		foreach (bro in bros)
		{
			if (bro == null || !("BB_RolledTalents" in bro.m) || bro.m.BB_RolledTalents == null)
			{
				continue;
			}

			local restored = false;

			for (local i = 0; i < bro.m.Talents.len() && i < bro.m.BB_RolledTalents.len(); ++i)
			{
				if (bro.m.BB_RolledTalents[i] < 0 && bro.m.Talents[i] > 0)
				{
					bro.m.Talents[i] = bro.m.BB_RolledTalents[i];
					restored = true;
				}
			}

			if (restored)
			{
				bro.m.Attributes = [];
				bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);

				if (bro.getSkills() != null)
				{
					bro.getSkills().update();
				}
			}
		}
	}

	::BalancedBackgrounds.hook("scripts/scenarios/world/rf_random_solo", function( q )
	{
		q.onSpawnAssets = @(__original) function()
		{
			__original();
			fixNegativeTalentsOnRoster();
		};
	});

	::BalancedBackgrounds.hook("scripts/scenarios/world/rf_random_trio", function( q )
	{
		q.onSpawnAssets = @(__original) function()
		{
			__original();
			fixNegativeTalentsOnRoster();
		};
	});
}
