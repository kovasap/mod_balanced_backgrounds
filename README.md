# Balanced Backgrounds

All the bros you hire are humans - what they did in the past shouldn't give them
a permanent ceiling for their power level as they gain experience with your
company!

With this mod, all backgrounds have the exact same max attribute ranges.
This means that no backgrounds are strictly better or worse than each other in
the best case looking at stats alone (not perk groups) - there is no reason now
to completely avoid different backgrounds, or upgrade out of specific "early
game only" backgrounds.
This should make it so that the average company has a more diverse set of
backgrounds, and so there are less "feel bad moments" where players are
encouraged to dismiss a bro they have trained up and used over many hours of
gametime because they see a highborn bro for hire that has strictly better stat
potential.

The new stat ranges are:

| Stat | Min | Max |
| :--- | :---: | :---: |
| **Hitpoints (HP)** | 45 | 65 |
| **Fatigue (Fat)** | 85 | 110 |
| **Resolve (Res)** | 30 | 50 |
| **Initiative (Ini)** | 95 | 120 |
| **Melee Skill (MAtk)** | 47 | 62 |
| **Ranged Skill (RAtk)** | 32 | 55 |
| **Melee Defense (MDef)** | 0 | 8 |
| **Ranged Defense (RDef)** | 0 | 10 |

To distinguish them, now each background has a different probability to have
higher minimums in specific stats.
For example, farmhands will have a +15 minimum to Fat, reflecting their vanilla
specialization.
This makes it so that some backgrounds are more consistent in some stats, but
all backgrounds have the same max theoretical potential.

The higher min stats for each backgrounds can be found in 
[BACKGROUND_STATS.md](BACKGROUND_STATS.md) in a similar format to
https://docs.google.com/spreadsheets/d/14WmAFNdYft-YVDjEW_BHQHFPfnuBhmMs-SKR6tIQ2Ws/edit?gid=1944605384#gid=1944605384.

Backgrounds still have the same odds to roll different perk groups (this is unchanged from base reforged/hardened).  So this also further distinguishes them.  

## Highborn

With this rework, the incentive to hire highborn bros is greatly diminished.
To keep them relevant, now highborn bros always start with some existing level
ups to spend.
Thematically, this is how their prior experience is reflected mechanically in
game.

Highborn still keep their perk groups distributions as well, making them useful
to hire if you are interested in specific perks.

## Talent Stars

With the above changes, talent stars become more important to distinguish
standout bros for specific roles.
Stars are still randomly distributed as before.

## Asymmetrical Bros

This mod also adds a new "negative" talent star (displayed as a red X) which
**reduces** the stats gained in a specific stat on each level up.
Only the weakest vanilla backgrounds have these (e.g. beggars and cripples).
These backgrounds will all have an additional talent star, which will be
balanced with a negative star in another stat according to this table:

| Positive Stat | Negative Stat |
| :---: | :---: |
| HP   | mDef |
| mAtk | Fat |
| mDef | Res |
| rAtk | Fat |
| rDef | INI |
| Fat  | HP |
| Res  | rDef |
| INI  | HP |

All of these bros will have access to a new "Embrace Asymmetry" perk, which is
now reworked to only be pickable before leveling up.
Once chosen, this perk grants two more positive talent stars in random stats, as
well as their two corresponding negative stars.

If a negative star would be given to a stat with talent stars in it, a talent
star is removed.

## Hiring Cost Changes

This mod also makes daily wage and hiring cost a function of base stats/stars alone,
not background.

Finally, this mod gives you the option to hire bros without their equipment if
you do not want to pay for it.
Thematically the bro will sell the equipment themselves and keep the money
before joining the company.

In this mod, equipment that comes with a bro has a 20% discount, incentivizing
you to roll with equipment bros happen to have on them.

## Perk Changes

Since bros now have similar statlines, some perks exclusive to lowborn
backgrounds are somewhat obselete.

### Keep it Simple

This perk now grants +10% damage to all basic attacks and -10% accuracy and -20%
damage to all non basic attacks.

## Notes

This mod should work with other mods that add more backgrounds, specifically
https://github.com/Suor/battle-brothers-xbe.

See [TECHNICALS.md](TECHNICALS.md) for implementation details and the recruit
simulator CLI.

## Previous Version (Talent Star Redistribution)

If you want to revert to or reference the previous version of this mod (which
rebalanced backgrounds via talent-star redistribution and stat variance curves
instead of case-by-case base stat rebalancing), see git revision
[`c7ac657`](https://github.com/kovasap/mod_balanced_backgrounds/tree/c7ac65784ebad181495567f23c7463c46270a68f).
