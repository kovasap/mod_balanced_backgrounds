// =========================================================================================
// Balanced Backgrounds - Tunable Mod Parameters
// =========================================================================================
// Edit the constants in this file to customize Favored / Disfavored attribute ranges,
// All-Arounder bonuses, random talent star distribution, highborn pending level-up weights,
// total-bros-hired hiring cost scaling, lowborn daily wages, and the equipment discount.
//
// Per-background Favored (+1/+2), Disfavored (-1/-2), All-Arounder flags, and highborn
// pending level-up tiers live in:
//     mod_balanced_backgrounds/config/background_stats.nut
// =========================================================================================

::BalancedBackgrounds.Params <- {
	// -------------------------------------------------------------------------------------
	// 1. Attribute Ranges by Affinity Tier
	// -------------------------------------------------------------------------------------
	// Neutral (0) stats use Vanilla base human variance:
	//   HP 50-60 | Fat 90-100 | Res 30-40 | Ini 100-110 | MAtk 47-57 | RAtk 32-42 | MDef 0-5 | RDef 0-5
	//
	// Favored (+1 / +2) stats use a tight 3-value (+/- 1) spread anchored 5 points below
	// Vanilla's realistic background maximums, guaranteeing endgame-viable rolls.
	//
	// Disfavored (-1 / -2) stats use a tight 3-value (+/- 1) spread anchored 5 points above
	// Vanilla's background minimums, guaranteeing clear compensating weaknesses.
	//
	// Note: Under Hardened, Hardened's global +5 HP bonus applies on top as usual.
	FavoredAttrRanges = {
		Hitpoints     = [ 66, 68 ],   // Vanilla max 73 - 5 = 68  (+5 Hardened -> 71-73)
		Stamina       = [ 116, 118 ], // Vanilla max 123 - 5 = 118
		Bravery       = [ 53, 55 ],   // Vanilla max 60 - 5 = 55
		Initiative    = [ 118, 120 ], // Vanilla max 125 - 5 = 120
		MeleeSkill    = [ 63, 65 ],   // Tight endgame spread (L11 ~89 w/ 1*, ~94 w/ 2*)
		RangedSkill   = [ 52, 54 ],   // Vanilla max 59 - 5 = 54  (L11 ~88 w/ 1*, ~93 w/ 2*)
		MeleeDefense  = [ 8, 10 ],    // Tight endgame spread (L11 ~34 w/ 1*, ~39 w/ 2*)
		RangedDefense = [ 6, 8 ]      // Vanilla max 13 - 5 = 8
	},

	DisfavoredAttrRanges = {
		Hitpoints     = [ 40, 42 ],   // Raised from 33-35 so HP-disfavored melee/Nimble bros remain viable (+5 Hardened -> 45-47)
		Stamina       = [ 78, 80 ],   // Vanilla min 75 + 5 = 80
		Bravery       = [ 18, 20 ],   // Vanilla min 15 + 5 = 20
		Initiative    = [ 78, 80 ],   // Vanilla min 75 + 5 = 80
		MeleeSkill    = [ 40, 42 ],   // Vanilla min 37 + 5 = 42
		RangedSkill   = [ 30, 32 ],   // Vanilla min 27 + 5 = 32
		MeleeDefense  = [ -2, 0 ],    // Vanilla min -5 + 5 = 0
		RangedDefense = [ -7, -5 ]    // Vanilla min -10 + 5 = -5
	},

	// All-Arounder backgrounds (e.g. Apprentice, Daytaler, Squire) have no favored/disfavored
	// stats; instead they receive slightly elevated Vanilla-variance rolls across all 8 stats.
	AllArounderBonus = {
		Hitpoints     = 4,
		Stamina       = 4,
		Bravery       = 4,
		Initiative    = 4,
		MeleeSkill    = 4,
		RangedSkill   = 4,
		MeleeDefense  = 3,
		RangedDefense = 3
	},

	// -------------------------------------------------------------------------------------
	// 2. Talent Star Distribution
	// -------------------------------------------------------------------------------------
	// Favored stats receive +1 star; Highly Favored receive +2 stars.
	// Disfavored stats receive -1 (red X); Highly Disfavored receive -2 (red XX).
	// Negative talent stars ONLY appear on disfavored stats.
	//
	// Remaining random positive stars:
	//   - Backgrounds with >= 1 favored stat normally roll `BonusRandomTalentSlots` (1)
	//     non-disfavored stat, with a rare `BonusExtraSlotChance`% (10%) chance of rolling
	//     one extra slot (2 total). Each rolled slot adds +1 (`100 - BonusTwoStarChance`%)
	//     or +2 (`BonusTwoStarChance`%) stars, capped at 3 stars per stat.
	//   - All-Arounder backgrounds (0 favored stats) roll standard Vanilla 3-stat talents
	//     (`AllArounderRandomTalentSlots`, 60%/30%/10% for 1*/2*/3*).
	BonusRandomTalentSlots = 1,
	BonusExtraSlotChance = 10,
	BonusTwoStarChance = 30,
	AllArounderRandomTalentSlots = 3,
	MaxNegativeTalentDepth = 2,

	// -------------------------------------------------------------------------------------
	// 3. Highborn Starting Pending Level-Ups
	// -------------------------------------------------------------------------------------
	EnableHighbornPendingLevels = true,
	FallbackHighbornDailyCost = 15,
	FallbackHighbornPendingRange = [ 3, 4 ],

	// Relative probability weights for rolling 1..6 pending level-ups (capped at Level 7)
	// (sliced and normalized over each background's [min, max] pending level range).
	PendingLevelWeights = [ 28, 26, 22, 18, 14, 10 ],

	// -------------------------------------------------------------------------------------
	// 4. Scaling Hiring Costs, Lowborn Daily Wages & Equipment Discount
	// -------------------------------------------------------------------------------------
	// Base Level-1 equipment-free signing cost indexed by effective `BrosHired` in the
	// run (`::World.Statistics.getFlags().getAsInt("BrosHired") - OriginHireGrace`, minus
	// refunded L4+ deaths and dismissals). Calibrated to Hardened's economy (0.8x Expert
	// pay/sell, linear Renown scaling, 2x Medicine upkeep, and no Recruiter hiring discount):
	// first 3 hires stay flat at 400c (reaching a 6-bro core from a 3-bro baseline), then
	// scale from 550c (4th) up to 8,000c (14th+).
	HiringCostByBrosHired = [
		400,   //  1st bro hired (eff == 0)
		400,   //  2nd bro hired (eff == 1 — flat)
		400,   //  3rd bro hired (eff == 2 — flat; 6th bro on a 3-bro start)
		550,   //  4th bro hired (eff == 3)
		750,   //  5th bro hired (eff == 4)
		1000,  //  6th bro hired (eff == 5)
		1300,  //  7th bro hired (eff == 6)
		1700,  //  8th bro hired (eff == 7)
		2200,  //  9th bro hired (eff == 8)
		2850,  // 10th bro hired (eff == 9)
		3700,  // 11th bro hired (eff == 10)
		4800,  // 12th bro hired (eff == 11)
		6200,  // 13th bro hired (eff == 12)
		8000   // 14th+ bro hired (eff >= 13)
	],

	// Additional surcharge for Highborn starting pending level-ups:
	//   `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`
	// Tracks Hardened's steeper XP curve while preventing early-game cheese (+3..+6 -> L4..L7):
	//   +3: 2,029c | +4: 3,216c | +5: 4,596c | +6: 6,153c
	PendingLevelCostMult = 350.0,
	PendingLevelCostExp = 1.6,

	// Per-recruit random +/- percentage noise applied to base signing cost (5 -> 0.95..1.05).
	HiringCostNoisePct = 5,

	// Multiplier applied to the base value (`item.getValue()`) of equipment a recruit brings.
	// 0.80 gives a 20% discount to incentivize rolling with a recruit's starting gear.
	EquipmentHiringMult = 0.80,

	// Tryout cost computed from equipment-free base hiring cost (capped so late-game
	// tryouts stay practical while still meaningful).
	TryoutBaseCost = 25.0,
	TryoutCostPct = 0.10,
	TryoutMaxCost = 500,

	// Level-1 daily wage shared by all backgrounds, scaling steeply per regular level (L1 -> L11)
	// so veteran brothers pay between Vanilla Lowborn (~21c) and Highborn (~62c) wages at L11
	// (leaning slightly toward Highborn: 8c at L1 -> 46c/day at L11, then standard veteran mult).
	BaseDailyWage = 8,
	DailyWageMultPerLevel = 1.19,

	// Whenever a brother of `VeteranDeathRefundMinLevel` or higher dies permanently (combat,
	// retreat, or world event), or a brother of `VeteranDismissRefundMinLevel` or higher is
	// dismissed from the company, decrement the run's `BrosHired` counter by 1 (min 0) so
	// natural veteran turnover does not permanently inflate future hiring costs.
	// Early-level (< min level) deaths and dismissals still count.
	VeteranDeathRefundMinLevel = 4,
	VeteranDismissRefundMinLevel = 4,

	// Revert Hardened's Cart Upgrade requirement for the 11th and 12th frontline slots
	// since scaling hiring costs now prevent rushing 12 brothers early.
	RevertHardenedCartRosterLimit = true,

	// -------------------------------------------------------------------------------------
	// 5. Origin Rebalancing (Peasant Militia, Lone Wolf, Gladiators, Manhunters, Cultists)
	// -------------------------------------------------------------------------------------
	EnableOriginRebalance = true,

	// Anchor early hiring costs to a 3-brother starting baseline across all origins:
	//   - < 3 starting bros: grant `3 - startCount` extra flat-cost grace hires
	//     (1-bro starts get 5 hires at 400c; 2-bro starts get 4 hires at 400c -> 6-bro core).
	//   - > 3 starting bros: start `BrosHired` at `min(MilitiaStartingBrosHired, startCount - 3)`
	//     (e.g. Raiders/Cultists = 1, Manhunters = 3, Militia = 6).
	OriginBaselineStartingBros = 3,

	// Peasant Militia: starts at BrosHired = 6 (12 starters), caps favored stars at 1*,
	// disables bonus random star on specialized recruits, and caps All-Arounders at 2 slots.
	MilitiaStartingBrosHired = 6,
	MilitiaAllArounderTalentSlots = 2,

	// Lone Wolf: Level 5 Heroic Avatar + 20% discount on Highborn pending-level surcharges.
	LoneWolfStartingLevel = 5,
	LoneWolfPendingLevelCostMult = 0.80,

	// Gladiators: Level 4 bespoke Lion/Bear/Viper starters, 2.0x wages on starting trio,
	// and 1.25x company-wide wages to restore their iconic high-upkeep economy.
	GladiatorsStartingLevel = 4,
	GladiatorsStarterWageMult = 2.0,
	GladiatorsCompanyWageMult = 1.25,

	// Manhunters: starts at BrosHired = 3 (6 starters); Indebted suffer a Captive debuff
	// (-4 MAtk, -2 MDef, favored stars capped at 1*, no random bonus star) so Whip matters.
	ManhuntersStartingBrosHired = 3,
	ManhuntersSlaveMeleeSkillPenalty = -4,
	ManhuntersSlaveMeleeDefensePenalty = -2,

	// Davkul Cultists: starts at BrosHired = 1 (4 starters), +15% hiring cost, and toned-down
	// Chosen/Prophet raw stat bonuses (+10 HP, +3 MDef, +3 RDef) while keeping all immunities.
	CultistsStartingBrosHired = 1,
	CultistsHiringCostMult = 1.15,
	CultistBlessingHitpoints = 10,
	CultistBlessingMeleeDefense = 3,
	CultistBlessingRangedDefense = 3
};
