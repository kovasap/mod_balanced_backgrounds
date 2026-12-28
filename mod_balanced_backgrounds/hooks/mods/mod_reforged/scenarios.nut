// =========================================================================================
// Balanced Backgrounds - Reforged Origin Scenario Compatibility Hooks
// =========================================================================================
// `starting_scenario.nut` already applies standard Favored/Disfavored + random talents to
// all origin starting brothers after `onSpawnAssets()` completes, including Reforged's
// `rf_random_solo`, `rf_random_trio`, and `rf_old_swordmaster` origins.
//
// For `rf_old_swordmaster` ("Young Blood" restriction), Reforged's `isRecruitValid` checks
// `onChangeAttributes().MeleeSkill[0] < 8`, which already filters out all MAtk-favored
// backgrounds (whose favored range starts at 63 -> +16). We also defensively enforce
// `profile.Affinities.MeleeSkill <= 0` so tuning `FavoredAttrRanges.MeleeSkill` never
// bypasses Young Blood.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_reforged"))
{
	::BalancedBackgrounds.hook("scripts/scenarios/world/rf_old_swordmaster_scenario", function( q )
	{
		q.isRecruitValid = @(__original) function( _bro )
		{
			if (!__original(_bro))
			{
				return false;
			}

			if (::BalancedBackgrounds.Params.EnableOriginRebalance && _bro != null && _bro.getBackground() != null)
			{
				local effAff = ::BalancedBackgrounds.Economy.getActorEffectiveAffinities(_bro, _bro.getBackground(), false);
				if (effAff != null && effAff.MeleeSkill > 0)
				{
					return false;
				}
			}

			return true;
		};
	});
}
