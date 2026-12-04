// =========================================================================================
// Balanced Backgrounds - Reforged Special Perk Group Compatibility Hooks
// =========================================================================================
// Reforged's `pg_special_rf_man_of_steel` and `pg_special_rf_marksmanship` return
// `talents[attr]` directly from `getSelfMultiplier(_perkTree)`. In Dynamic Perks, returning
// `-1` means "guaranteed spawn", which would invert a negative (`-1`) talent into a
// guaranteed special perk group. Clamp both multipliers to `>= 0`.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_reforged"))
{
	::BalancedBackgrounds.hook("scripts/mods/mod_reforged/perk_groups/special/pg_special_rf_man_of_steel", function( q )
	{
		q.getSelfMultiplier = @(__original) function( _perkTree )
		{
			return ::Math.max(0, __original(_perkTree));
		};
	});

	::BalancedBackgrounds.hook("scripts/mods/mod_reforged/perk_groups/special/pg_special_rf_marksmanship", function( q )
	{
		q.getSelfMultiplier = @(__original) function( _perkTree )
		{
			return ::Math.max(0, __original(_perkTree));
		};
	});
}
