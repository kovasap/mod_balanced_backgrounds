// =========================================================================================
// Balanced Backgrounds - Tunable Mod Parameters
// =========================================================================================
// Edit the constants in this file to customize global baseline bonuses, highborn pending
// level-up roll weights, stat-based daily wages, signing costs, and the equipment discount.
//
// Individual per-background attribute modifiers and pending level-up tiers live in:
//     mod_balanced_backgrounds/config/background_stats.nut
// =========================================================================================

::BalancedBackgrounds.Params <- {
	// -------------------------------------------------------------------------------------
	// 1. Global Baseline Bonuses Applied to Every Background
	// -------------------------------------------------------------------------------------
	// Added to the [min, max] delta of EVERY background (including third-party modded
	// backgrounds) so good ranged recruits and high-resolve recruits are reliably findable
	// across all backgrounds after flattening background stat extremes.
	GlobalRangedSkillBonus = 7,
	GlobalBraveryBonus = 7,

	// -------------------------------------------------------------------------------------
	// 2. Fallback Clamps for Unknown Third-Party Modded Backgrounds
	// -------------------------------------------------------------------------------------
	// Applied ONLY to backgrounds not explicitly listed in `background_stats.nut` (before
	// adding GlobalRangedSkillBonus and GlobalBraveryBonus). Initiative and Resolve allow
	// wider spreads than physical/combat stats.
	FallbackClamp = {
		Hitpoints = [ -5, 5 ],
		Bravery = [ -10, 12 ],
		Stamina = [ -5, 6 ],
		Initiative = [ -12, 15 ],
		MeleeSkill = [ -5, 5 ],
		RangedSkill = [ -5, 6 ],
		MeleeDefense = [ -4, 4 ],
		RangedDefense = [ -4, 4 ]
	},

	// -------------------------------------------------------------------------------------
	// 3. Highborn Starting Pending Level-Ups
	// -------------------------------------------------------------------------------------
	// When enabled, highborn / veteran backgrounds listed with a `PendingLevels = [min, max]`
	// range in `background_stats.nut` always spawn with pending level-ups to spend.
	// Unknown non-lowborn modded backgrounds with high Vanilla daily wage (>= FallbackHighbornDailyCost)
	// or Vanilla starting Level >= 2 automatically receive [1, 3] pending level-ups.
	EnableHighbornPendingLevels = true,
	FallbackHighbornDailyCost = 15,
	FallbackHighbornPendingRange = [ 1, 3 ],

	// Relative probability weights for rolling 1, 2, 3, 4, 5, or 6 pending level-ups
	// (sliced and normalized over each background's [min, max] pending level range).
	PendingLevelWeights = [ 28, 26, 20, 13, 8, 5 ],

	// -------------------------------------------------------------------------------------
	// 4. Stat-Based Daily Wage, Signing Cost & Equipment Discount
	// -------------------------------------------------------------------------------------
	// DailyWage = max(MinDailyWage, round(DailyWageBase + DailyWagePerSSP * B_actor))
	MinDailyWage = 3,
	DailyWageBase = 6.8,
	DailyWagePerSSP = 0.165,

	// Equipment-free BaseHiringCost combines Level-1 BaseProperties SSP cost with Vanilla's
	// power-law pending level-up surcharge `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`,
	// rounded up to the nearest 10 crowns:
	//   +1 pending lvl: +500c   | +4 pending lvls: +4,000c
	//   +2 pending lvls: +1,414c | +5 pending lvls: +5,590c
	//   +3 pending lvls: +2,598c | +6 pending lvls: +7,348c
	HiringCostBaseMult = 7.5,
	HiringCostExpSlope = 0.030,
	PendingLevelCostMult = 500.0,
	PendingLevelCostExp = 1.5,

	// Multiplier applied to the base value (`item.getValue()`) of equipment a recruit brings.
	// Vanilla uses 1.25 (+25% markup); 0.80 gives a 20% discount to incentivize taking gear.
	EquipmentHiringMult = 0.80,

	// -------------------------------------------------------------------------------------
	// 5. Standard Stat Point (SSP) Weights for Pure Stat-Based Wages & Signing Costs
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
