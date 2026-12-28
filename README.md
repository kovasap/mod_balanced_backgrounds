# Balanced Backgrounds

An overview of this mod and some others I've been working on can be found at https://www.youtube.com/watch?v=g02Lj_zP2b8.  This might be outdated as I change things.

## Motivation

I have some persistent annoyances with how recruiting brothers works in Battle
Brothers (+ the Reforged mod).
In short, these are:

1. The process of hiring and firing many bros to find the one that I want is too
   grindy for me, especially when looking for a specific role I want to fill in
   my company.
2. Lowborn backgrounds are "obseleted" by highborn because their max power level
   is strictly worse.
   This is annoying because it encourages abandoning/replacing bros that you
   have spent a lot of time training up and fitting into your company strategy.
3. Many backgrounds have no redeeming qualities compared to others.
   Since I almost never hire these bros, I don't get to see their unique events
   or build stories around them.
4. In reforged specifically you will often get "dud" bros where perk groups
   don't complement bro stats or vice versa.
   Sometimes it is fun to work around this, but why do that when you can just
   hire a non-dud?
5. I don't like the presence of "god bros" or "trash bros" that have either no
   weaknesses or no strengths.
   I would rather have the challenge of building around a bro's weaknesses to
   have the reward of a competitive final build regardless of what I'm starting
   with.
6. "Tempo bros" and "meat bros" rub me the wrong way.
   It takes so long to level up bros in this game that I don't like hiring
   brothers that I know I will throw away eventually because their long term
   stats are not competitive.
7. Thematically (and maybe philosophically) I don't like how some bros have a
   better level 11 potential than others determined by how they rolled when
   being generated.
   When all bros in my company are veterans of 100s of battles against magical
   forces, I don't like how the "nature" of a bro still has such a huge
   influence over all that "nurture".

I realize some of these points may be controversial.
That's ok - this mod is not necessarily for everyone!

This mod aims to solve these problems by overhauling background stats.
The biggest changes are:

1. The cost to hire bros is much higher, and scales based on the number of bros
   you have hired so far.
   This means the total number of bros you can hire in a specific campaign is
   effectively capped because they get so expensive.
2. Every bro should have at least some endgame viable stats - you should never
   hire a bro that is "useless" or strictly worse than other bros for a particular role due to their stats.
   This is done by giving every background **1 or 2 Guaranteed ("Signature") Favored Stats**
   (visible on the hiring screen). Then each recruit then randomly completes
   their remaining points into a full **6- or 7-point profile** under a strict
   tier budget (Primary: `MAtk`/`MDef` = 4 pts, Secondary: `Fat`/`Res`/`RAtk` =
   2 pts, Tertiary: `HP`/`Ini`/`RDef` = 1 pt), with random bonus talent stars
   rolled on top — preserving the discovery of figuring out what each new bro
   should become while guaranteeing every bro is endgame-viable.
4. All bros share the same baseline stats, modified only by their favored stats.
   Highborn are distinguished by starting with extra level-ups (and the
   equipment they often start with).

See [GOALS.md](GOALS.md) for much more detail.

See [BACKGROUND_STATS.md](BACKGROUND_STATS.md) for details about individual background stats.

## Notes

This mod should work with other mods that add more backgrounds, specifically
https://github.com/Suor/battle-brothers-xbe, which it is designed to be used
with.

See [TECHNICALS.md](TECHNICALS.md) for implementation details and the recruit
simulator CLI.

## Previous Version (Talent Star Redistribution)

If you want to revert to or reference the previous version of this mod (which
rebalanced backgrounds via talent-star redistribution and stat variance curves
instead of case-by-case base stat rebalancing), see git revision
[`c7ac657`](https://github.com/kovasap/mod_balanced_backgrounds/tree/c7ac65784ebad181495567f23c7463c46270a68f).
There are some other large reworks in the git history that I abandoned as well.
