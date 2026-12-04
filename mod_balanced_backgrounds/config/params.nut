// =========================================================================================
// Balanced Backgrounds - Tunable Mod Parameters
// =========================================================================================
// Edit the constants in this file to customize base attribute ranges (shared uniform max
// across all backgrounds), asymmetrical bro talent pairing, highborn pending level-up
// weights, stat/star-based daily wages, signing costs, and the equipment discount.
//
// Per-background higher minimums (`MinBoosts`), `IsAsymmetrical` flags, and highborn
// pending level-up tiers live in:
//     mod_balanced_backgrounds/config/background_stats.nut
// =========================================================================================

::BalancedBackgrounds.Params <- {
	// -------------------------------------------------------------------------------------
	// 1. Base Attribute Ranges (Uniform Max Across EVERY Background)
	// -------------------------------------------------------------------------------------
	// Every background shares the exact same Maximum attribute values. Backgrounds are
	// differentiated by raising their Minimum values in specific stats (`MinBoosts` in
	// `background_stats.nut`), never exceeding Max - MinRollSpan.
	// Note: Under Hardened, Hardened's global +5 HP bonus applies on top as usual.
	BaseAttrRanges = {
		Hitpoints = [ 45, 65 ],
		Stamina = [ 85, 110 ],
		Bravery = [ 30, 50 ],
		Initiative = [ 95, 120 ],
		MeleeSkill = [ 47, 62 ],
		RangedSkill = [ 32, 55 ],
		MeleeDefense = [ 0, 8 ],
		RangedDefense = [ 0, 10 ]
	},

	// Minimum roll span kept when deriving fallback MinBoosts for unlisted third-party mods.
	FallbackMinRollSpan = {
		Hitpoints = 5,
		Stamina = 5,
		Bravery = 5,
		Initiative = 5,
		MeleeSkill = 3,
		RangedSkill = 5,
		MeleeDefense = 2,
		RangedDefense = 3
	},

	// -------------------------------------------------------------------------------------
	// 2. Asymmetrical Bros & "Embrace Asymmetry" Paired Positive -> Negative Table
	// -------------------------------------------------------------------------------------
	// Indexed by ::Const.Attributes (0..7):
	//   HP(0) -> MDef(6), Res(1) -> RDef(7), Fat(2) -> HP(0), Ini(3) -> HP(0),
	//   MAtk(4) -> Fat(2), RAtk(5) -> Fat(2), MDef(6) -> Res(1), RDef(7) -> Ini(3)
	AsymmetryNegPair = [
		6, // 0: Hitpoints    -> MeleeDefense
		7, // 1: Bravery      -> RangedDefense
		0, // 2: Fatigue      -> Hitpoints
		0, // 3: Initiative   -> Hitpoints
		2, // 4: MeleeSkill   -> Fatigue
		2, // 5: RangedSkill  -> Fatigue
		1, // 6: MeleeDefense -> Bravery
		3  // 7: RangedDefense -> Initiative
	],

	// Number of paired (+1 positive star, -1 negative star) trades granted on spawn to
	// Asymmetrical backgrounds, and granted when picking the "Embrace Asymmetry" perk.
	AsymmetryStartingPairs = 1,
	EmbraceAsymmetryPairs = 2,

	// Maximum negative talent depth (-1 = red X, -2 = double red XX).
	MaxNegativeTalentDepth = 2,

	// Threshold for auto-classifying unlisted third-party modded backgrounds as Asymmetrical
	// (when the sum of their unmodded attribute modifier midpoints is below this value).
	FallbackAsymmetryStatSumThreshold = -3.0,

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
	// 4. Stat & Star-Based Daily Wage, Signing Cost & Equipment Discount
	// -------------------------------------------------------------------------------------
	// DailyWage = max(MinDailyWage, round(DailyWageBase + DailyWagePerSSP * B_actor))
	// where B_actor combines BaseProperties SSP relative to the base midpoint + star SSP.
	MinDailyWage = 3,
	DailyWageBase = 7.0,
	DailyWagePerSSP = 0.16,

	// Economy SSP contribution per talent star (multiplied by SSPWeights[attr]):
	//   +1/+2/+3 stars add `stars * PositiveStarEconomyMult * SSPWeights[attr]`
	//   -1/-2 negative stars add `stars * NegativeStarEconomyMult * SSPWeights[attr]`
	PositiveStarEconomyMult = 1.5,
	NegativeStarEconomyMult = 0.75,

	// Equipment-free BaseHiringCost combines Level-1 stat+star SSP cost with Vanilla's
	// power-law pending level-up surcharge `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`,
	// rounded up to the nearest 10 crowns.
	HiringCostBaseMult = 7.0,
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
