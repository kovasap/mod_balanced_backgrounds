// =========================================================================================
// Balanced Backgrounds - Tunable Mod Parameters
// =========================================================================================
// Edit the constants in this file to customize uniform base stat ranges, talent star
// probabilities (positive & negative), highborn pending level-up weights, stat/star-based
// daily wages, signing costs, and the equipment discount.
//
// Per-background favored/disfavored stats and highborn pending level-up tiers live in:
//     mod_balanced_backgrounds/config/background_stats.nut
// =========================================================================================

::BalancedBackgrounds.Params <- {
	// -------------------------------------------------------------------------------------
	// 1. Uniform Base Attribute Ranges (Applied to EVERY Background)
	// -------------------------------------------------------------------------------------
	// All backgrounds roll within the exact same [min, max] Level-1 attribute ranges.
	// Note: Under Hardened, Hardened's global +5 HP bonus applies on top as usual.
	UniformAttrRanges = {
		Hitpoints = [ 45, 65 ],
		Stamina = [ 85, 110 ],
		Bravery = [ 30, 50 ],
		Initiative = [ 95, 120 ],
		MeleeSkill = [ 47, 62 ],
		RangedSkill = [ 32, 55 ],
		MeleeDefense = [ 0, 8 ],
		RangedDefense = [ 0, 10 ]
	},

	// -------------------------------------------------------------------------------------
	// 2. Positive & Negative Talent Star Distributions
	// -------------------------------------------------------------------------------------
	// Positive talent count weights: [ [count, weight], ... ]
	// Vanilla always grants 3 talented stats. Mean here = 0.25*3 + 0.60*4 + 0.15*5 = 3.90
	// (+30% more common than Vanilla).
	PositiveTalentCountWeights = [
		[ 3, 25 ],
		[ 4, 60 ],
		[ 5, 15 ]
	],

	// Star-tier weights [1-star, 2-star, 3-star] (Vanilla 60 / 30 / 10).
	PositiveTalentTierWeights = [ 60, 30, 10 ],

	// Percentage chance (0..100) that each positive talent slot draws from the background's
	// `Favored` stats (when available) instead of totally uniformly across all open stats.
	// 50% favored + 50% totally random preserves both background identity and build variety.
	FavoredTalentChancePct = 50,

	// Negative talent (red minus sign) count weights: [ [count, weight], ... ]
	// Each negative talent reduces that stat's level-up roll range from [Min, Max] to
	// [Min, Max - 1] (-0.5/level, exact inverse of a 1-star talent).
	// Mean = 1.0 negative talent per recruit (applied only to attributes without positive stars).
	NegativeTalentCountWeights = [
		[ 0, 20 ],
		[ 1, 60 ],
		[ 2, 20 ]
	],

	// Percentage chance (0..100) that each negative talent slot draws from the background's
	// `Disfavored` stats (when available) instead of uniformly across remaining neutral stats.
	DisfavoredTalentChancePct = 65,

	// Always leave at least 1 attribute without positive stars so Hardened's Discovered Talent
	// and negative talents always have room to roll.
	LeaveAtLeastOneNonPositiveAttr = true,

	// -------------------------------------------------------------------------------------
	// 3. Highborn Starting Pending Level-Ups
	// -------------------------------------------------------------------------------------
	// Highborn / veteran backgrounds with a `PendingLevels = [min, max]` range in
	// `background_stats.nut` always spawn with pending level-ups to spend.
	// Unknown non-lowborn modded backgrounds with high Vanilla daily wage or starting Level >= 2
	// automatically receive `FallbackHighbornPendingRange`.
	EnableHighbornPendingLevels = true,
	FallbackHighbornDailyCost = 15,
	FallbackHighbornPendingRange = [ 1, 3 ],

	// Relative probability weights for rolling 1, 2, 3, 4, 5, or 6 pending level-ups
	// (sliced and normalized over each background's [min, max] pending level range).
	PendingLevelWeights = [ 28, 26, 20, 13, 8, 5 ],

	// -------------------------------------------------------------------------------------
	// 4. Stat & Star-Based Daily Wage, Signing Cost & Equipment Discount
	// -------------------------------------------------------------------------------------
	// DailyWage = max(MinDailyWage, round(DailyWageBase + DailyWagePerSSP * B_actor))
	// where B_actor combines BaseProperties SSP relative to the uniform midpoint + star SSP.
	MinDailyWage = 3,
	DailyWageBase = 6.5,
	DailyWagePerSSP = 0.16,

	// Economy SSP contribution per talent star (multiplied by SSPWeights[attr]):
	//   +1/+2/+3 stars add `stars * PositiveStarEconomyMult * SSPWeights[attr]`
	//   -1 (negative talent) adds `-NegativeStarEconomyMult * SSPWeights[attr]`
	PositiveStarEconomyMult = 1.5,
	NegativeStarEconomyMult = 0.75,

	// Equipment-free BaseHiringCost combines Level-1 stat+star SSP cost with Vanilla's
	// power-law pending level-up surcharge `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`,
	// rounded up to the nearest 10 crowns.
	HiringCostBaseMult = 6.5,
	HiringCostExpSlope = 0.030,
	PendingLevelCostMult = 500.0,
	PendingLevelCostExp = 1.5,

	// Multiplier applied to the base value (`item.getValue()`) of equipment a recruit brings.
	// Vanilla uses 1.25 (+25% markup); 0.80 gives a 20% discount to incentivize taking gear.
	EquipmentHiringMult = 0.80,

	// -------------------------------------------------------------------------------------
	// 5. Standard Stat Point (SSP) Weights for Pure Stat/Star-Based Wages & Signing Costs
	// -------------------------------------------------------------------------------------
	SSPWeights = {
		Hitpoints = 1.0,
		Bravery = 1.0,
		Stamina = 1.0,
		Initiative = 0.75,
		MeleeSkill = 1.5,
		RangedSkill = 1.0,
		MeleeDefense = 1.5,
		RangedDefense = 0.75
	},

	DualOffenseDiscount = 0.40,
	SecondaryNegDiscount = 0.40,
	OffRoleAttackNegDiscount = 0.35,
	GlassArcherBodyNegDiscount = 0.65
};
