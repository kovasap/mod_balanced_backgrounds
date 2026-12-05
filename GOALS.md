# GOALS

## Compatibility

Compatibility with https://github.com/Suor/battle-brothers-xbe is a core part of
this mod, as that mod adds backgrounds that this mod needs to fully flesh out
stat combinations.

This mod requires https://github.com/Suor/battle-brothers-xbe as well and
reforged and hardened in order to function.
It also was tested and used with
https://github.com/kovasap/mod_learning_weapons.
It should NOT be used with the clever recuiter mod.

## Problems This Mod Tries to Address

### 1. "Rolling" for Good Bros is Lame

Hiring and then firing bros in the hopes of getting one with endgame potential
stats is not fun.

Use of a mod like "Clever Recruiter" fixes this somewhat, but you still need to
comb through many bros in town and pay the tryout fee to find what you are
looking for.

Instead, it would be ideal if every bro that you hired had endgame potential for
some role (guided by their background), but with enough variance to make you
think and be creative with picking perks/gear for them.

### 2. Some Backgrounds Are Terrible

There are some backgrounds that you should just never hire from if you are
playing seriously.
It's lame that events and flavor from these backgrounds is essentially wasted.

### 3. Some Backgrounds Have Better Endgame Potential Than Others

There are many backgrounds that are good in the early game, but the game pushes
you to replace with better backgrounds as you get the money to.
It's lame to be pushed to dismiss bros you have played with a lot and made a
core part of your company.

### 4. Searching for a Bro to Fill a Specific Role is Hard

Because bro stats are randomly assigned, searching for a bro with specific stats
to fill a specific role you want on the company requires a lot of "bro rolling",
which I don't like.

## Solution

Every background should offer something unique to players that is endgame-viable
and not dependent on "getting lucky" when hiring that background to get.

### Favored / Disfavored Stats

Every background should have one or more favored stats that they have a high and
tight stat spread for, giving some guarantee that they will be good at that stat
(like poachers and ranged skill in the base game).
The stat spread should be 3 (+/-1) points, and the max should be 5 points less than
the vanilla max for these stats.

Likewise, some backgrounds should have disfavored stats that they have a low and
tight spread for, guaranteeing that they will be bad at that stat (like retired
soldiers and hp in the base game).
The stat spread should be 3 (+/-1) points, and the max should be 5 points more than
the vanilla min for these stats.

Their other stats should have vanilla variance.

Favored and disfavored stats should be shown on the backgrounds tooltip like the
mod ["Backgrounds and Attribute
Ranges"](https://www.nexusmods.com/battlebrothers/mods/287).
If that mod is also installed, it should be ignored / overwritten by this mod.
To be more specific, we should re-implement that mod in this mod, with attribute
ranges.
Favored attributes should have stars next to them and disfavored ones should
have Xs to denote this.

Stats can be Highly Favored or just regular Favored, same with Disfavored.

#### Stat Combinations

It's important that selecting favored/disfavored stats for each background is
done in a way that maximizes possible build diversity and prevents some
backgrounds from being just better than others.

Specifically, if particularly useful stats like mAtk and mDef are favored, there
should be compensating drawbacks.
For example, a retired soldier could have both mAtk and mDef favored if they
additionally have disfavored HP, Stamina, and Initiative.

All backgrounds should have different combinations of (highly) favored and
disfavored stats (including the backgrounds from the "more backgrounds and
events" mod), with the caveat that backgrounds that are significantly different
in other ways can have the same combinations.
For example, a lowborn could have a corresponding highborn with the same
combinations, since the highborn should have different perks and start with
different levels.
Also some backgrounds with unique perk groups should also feel free to have
similar combinations as those without them.

Some backgrounds (like apprentice) should be "all-arounders" that have slightly
elevated stats across the board but no favored stats.

The BACKGROUND_STATS.md file should contain all the favored/disfavored stat
data.
When generating new iterations of this mod, we should make sure to update the
script that generates that file (generate_background_stats.py) and run it.

### Talent Stars

Favored stats should also be granted a talent star, whereas disfavored stats
should be granted a "negative" talent star.
This is to insulate somewhat from level up rng hurting a favored stat too much.

Highly favored / disfavored stats get 2 stars.

Other talent stars should be randomly distributed.
"Negative" talent stars should only show up on disfavored stats.

### Highborn

Highborn (traditionally better and more expensive vanilla backgrounds) should no
longer be distinguished by their higher starting stats.
Instead, all highborn should come with pending level ups to denote their prior
experience in combat.
They should be priced higher to account for this.

Choosing to buy a highborn should for the player be a tradeoff between the power
spike of getting more experience vs buying other stuff with that money.

Highborn still keep their perk groups distributions as well, making them useful
to hire if you are interested in specific perks.

I may remove or nerf specific highborn perks that are way better than the others
(like swordmaster perks), now that they don't have the associated high bro cost
to gate them.

### Increase Hiring Cost

All bros should cost a similar and high amount of crowns to hire.
Then their daily wage should be generally modest (all brothers get payed lowbown
amounts daily).

Additionally, the cost to hire new bros should scale with the number of bros you
have hired SO FAR IN THE RUN (including dead bros), so new bros are more
expensive than old ones.

The count of hired bros so far should be made clear on the hiring screen to show
what is causing higher prices.

IMPORTANT: Party wiping or losing too many bros can essentially lose you the run
because rehiring will be too expensive to be feasible!
This is by design.

This should make your first bros cost 500 or so crowns, scaling to 10,000 for
your 12th+ bro.
I need to do some verification that these numbers are reasonable.
5% noise is added to the cost to make it not look so uniform.

This should make "rolling" for bros prohibitively expensive.

As a part of this change, the hardened change that requires buying a cart to get
your 11th and 12th bro slot should be reverted, as high hiring cost should solve
the problem that change was put in place for (rushing to 12 bros right away as
the best strategy).

### Hiring Without Equipment

This mod gives you the option to hire bros without their equipment if
you do not want to pay for it.
Thematically the bro will sell the equipment themselves and keep the money
before joining the company.

In this mod, equipment that comes with a bro has a 20% discount, incentivizing
you to roll with equipment bros happen to have on them.

### Tryouts

Tryouts show available perks and traits only, not stats, just like base reforged.

### Endgame Potential

In the roster stat screen, there should be a checkbox to toggle "endgame
potential" for each stat.
If checked, the stat bars should shrink away from the right side to make room
for a number that estimates the stat value at level 11 if chosen on every
subsequent level up (including stars and permanent injuries, but excluding the
effects of armor / weapons / temporary injuries).

### Perk Changes

Since bros now have similar statlines, some perks exclusive to lowborn
backgrounds are somewhat obselete.

#### Keep it Simple

This perk now grants +10% damage to all basic attacks and -10% accuracy and -20%
damage to all non basic attacks.
