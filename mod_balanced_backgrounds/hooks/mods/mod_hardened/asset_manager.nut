// =========================================================================================
// Balanced Backgrounds - Hardened Cart Formation-Size Reversion
// =========================================================================================
// Hardened reduces `getBrothersMaxInCombat()` by 2 until the first two Cart Upgrades are
// purchased (locking the 11th and 12th frontline slots behind Cart Upgrades to discourage
// rushing 12 brothers early). Because Balanced Backgrounds' scaling hiring cost already
// solves early 12-bro rushing, revert Hardened's frontline cap nerf here.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_hardened"))
{
	::BalancedBackgrounds.hook("scripts/states/world/asset_manager", function( q )
	{
		q.getBrothersMaxInCombat = @(__original) function()
		{
			if (!::BalancedBackgrounds.Params.RevertHardenedCartRosterLimit)
			{
				return __original();
			}

			return this.m.BrothersMaxInCombat;
		};
	});
}
