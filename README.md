# Balanced Backgrounds

All the bros you hire are humans - what they did in the past shouldn't give them
a permanent ceiling for their power level as they gain experience with your
company!

This mod rebalances all background stats so that the differences between them
are much less significant.
To be specific, backgrounds keep their thematic +5 or -5 to base stats relative
to the baseline Apprentice backgrounds.
Backgrounds with larger stat bonuses/maluses have them reduced so that on
average they stay at a similar power level to standard lowborns.
Backgrounds with below average stats have them buffed in a thematic way.

A complete list of all background changes can be found in
[BACKGROUND_STATS.md](BACKGROUND_STATS.md) in a similar format to
https://docs.google.com/spreadsheets/d/14WmAFNdYft-YVDjEW_BHQHFPfnuBhmMs-SKR6tIQ2Ws/edit?gid=1944605384#gid=1944605384.

All backgrounds are given +7/+7 to the min/max of ranged skill to make it
possible to find good ranged bros with this rebalance, since in the base game
these stats are concentrated heavily in certain backgrounds.
The same is done for resolve.

Initiative and resolve are kept with wider differences between backgrounds given
how those stats work in game.

With this change, the incentive to hire highborn bros is greatly diminished.
To keep them relevant, now highborn bros always start with some existing level
ups to spend.
Thematically, this is how their prior experience is reflected mechanically in
game.

This mod also makes daily wage and hiring cost a function of base stats alone,
not background.

Finally, this mod gives you the option to hire bros without their equipment if
you do not want to pay for it.
Thematically the bro will sell the equipment themselves and keep the money
before joining the company.

In this mod, equipment that comes with a bro has a 20% discount, incentivizing
you to roll with equipment bros happen to have on them.

## Notes

This mod should work with other mods that add more backgrounds, specifically
https://github.com/Suor/battle-brothers-xbe.

See [TECHNICALS.md](TECHNICALS.md) for implementation details and the recruit
simulator CLI.

### Previous Version (Talent Star Redistribution)

If you want to revert to or reference the previous version of this mod (which
rebalanced backgrounds via talent-star redistribution and stat variance curves
instead of case-by-case base stat rebalancing), see git revision
[`c7ac657`](https://github.com/kovasap/mod_balanced_backgrounds/tree/c7ac65784ebad181495567f23c7463c46270a68f).
