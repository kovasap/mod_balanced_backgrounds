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
		Hitpoints     = [ 33, 35 ],   // Vanilla min 30 + 5 = 35  (+5 Hardened -> 38-40)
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
	FallbackHighbornPendingRange = [ 1, 3 ],

	// Relative probability weights for rolling 1, 2, 3, 4, 5, or 6 pending level-ups
	// (sliced and normalized over each background's [min, max] pending level range).
	PendingLevelWeights = [ 28, 26, 20, 13, 8, 5 ],

	// -------------------------------------------------------------------------------------
	// 4. Scaling Hiring Costs, Lowborn Daily Wages & Equipment Discount
	// -------------------------------------------------------------------------------------
	// Base Level-1 equipment-free signing cost indexed by total bros hired so far in the
	// run (`::World.Statistics.getFlags().getAsInt("BrosHired")`, including dead/dismissed
	// bros). Index 0 = 1st bro hired (500c), scaling smoothly to index 11+ = 12th+ bro (10,000c).
	HiringCostByBrosHired = [
		500,   //  1st bro hired (BrosHired == 0)
		650,   //  2nd bro hired (BrosHired == 1)
		850,   //  3rd bro hired (BrosHired == 2)
		1150,  //  4th bro hired (BrosHired == 3)
		1500,  //  5th bro hired (BrosHired == 4)
		1950,  //  6th bro hired (BrosHired == 5)
		2550,  //  7th bro hired (BrosHired == 6)
		3350,  //  8th bro hired (BrosHired == 7)
		4400,  //  9th bro hired (BrosHired == 8)
		5800,  // 10th bro hired (BrosHired == 9)
		7600,  // 11th bro hired (BrosHired == 10)
		10000  // 12th+ bro hired (BrosHired >= 11)
	],

	// Additional surcharge for Highborn starting pending level-ups:
	//   `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`
	PendingLevelCostMult = 500.0,
	PendingLevelCostExp = 1.5,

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

	// Modest lowborn Level-1 daily wage shared by all backgrounds (grows naturally with
	// character level via Vanilla/Hardened's standard level progression).
	BaseDailyWage = 8,

	// Revert Hardened's Cart Upgrade requirement for the 11th and 12th frontline slots
	// since scaling hiring costs now prevent rushing 12 brothers early.
	RevertHardenedCartRosterLimit = true
};
