// =========================================================================================
// Balanced Backgrounds - Case-by-Case Per-Background Stat Modifiers & Pending Level Tiers
// =========================================================================================
// Every background below is balanced individually on a case-by-case basis relative to the
// baseline Apprentice background:
//
//   Base Human + Global Bonuses (Apprentice = [0, 0] on all 8 attributes):
//     Hitpoints     :  50 - 60   (avg 55.0)
//     Stamina (Fat) :  90 - 100  (avg 95.0)
//     Bravery (Res) :  37 - 47   (avg 42.0)  [Vanilla 30-40 + GlobalBraveryBonus (+7/+7)]
//     Initiative    : 100 - 110  (avg 105.0)
//     MeleeSkill    :  47 - 57   (avg 52.0)
//     RangedSkill   :  39 - 49   (avg 44.0)  [Vanilla 32-42 + GlobalRangedSkillBonus (+7/+7)]
//     MeleeDefense  :   0 - 5    (avg 2.5)
//     RangedDefense :   0 - 5    (avg 2.5)
//
// Design Rules:
//   - Physical & combat stats (HP, Fat, MAtk, RAtk) stay within thematic ~[-5, +5] modifiers
//     (rarely +/-6 for defining specialists with clear trade-offs).
//   - Defenses (MDef, RDef) stay within thematic ~[-4, +4] (rarely +/-5..6 on defining
//     specialists or nobles who scorn cover).
//   - Initiative and Resolve retain wider thematic spreads (~[-12, +14] and ~[-10, +12])
//     because of how those stats function in game.
//   - Below-average Vanilla/XBE backgrounds receive thematic buffs so every background is
//     viable and interesting to build.
//   - Highborn & elite veteran backgrounds have their excessive stat bonuses trimmed to
//     lowborn-comparable power levels, and instead always start with guaranteed pending
//     level-ups (`PendingLevels = [min, max]`) to represent their prior experience.
//
// Helper signature:
//   bg( [hpMin, hpMax], [fatMin, fatMax], [resMin, resMax], [iniMin, iniMax],
//       [matkMin, matkMax], [ratkMin, ratkMax], [mdefMin, mdefMax], [rdefMin, rdefMax],
//       pendingLevels = null )
// =========================================================================================

local function bg( _hp, _fat, _res, _ini, _matk, _ratk, _mdef, _rdef, _pending = null )
{
	return {
		Attrs = {
			Hitpoints = _hp,
			Stamina = _fat,
			Bravery = _res,
			Initiative = _ini,
			MeleeSkill = _matk,
			RangedSkill = _ratk,
			MeleeDefense = _mdef,
			RangedDefense = _rdef
		},
		PendingLevels = _pending
	};
}

::BalancedBackgrounds.BackgroundStats <- {
	// -------------------------------------------------------------------------------------
	// ClassName Overrides (for subclasses sharing a parent `m.ID`, such as Nomad Ranged,
	// Indebted variants, Origin/Event variants, and Companions)
	// -------------------------------------------------------------------------------------
	ByClassName = {
		// Nomad (Ranged) shares `background.nomad` with melee Nomad
		nomad_ranged_background              = bg([ -2, -2], [  2,  0], [ -4, -4], [  3,  3], [  1,  1], [  5,  5], [  1,  1], [  3,  3], [1, 3]),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg([ -4, -4], [  5,  5], [ -6, -4], [  4,  4], [  3,  3], [  0,  0], [  2,  2], [  0,  0]),
		slave_barbarian_background           = bg([  5,  5], [  5,  5], [ -6, -4], [ -5, -5], [  5,  5], [ -3, -3], [ -1, -1], [ -2, -2]),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg([  0,  0], [ -5, -5], [  5,  5], [  4,  4], [  5,  5], [  2,  2], [  2,  2], [  2,  2]),
		old_gladiator_background             = bg([  0,  0], [ -5, -5], [  5,  5], [  4,  4], [  5,  5], [  2,  2], [  2,  2], [  2,  2]),
		old_paladin_background               = bg([  2,  2], [ -4, -4], [ 10, 10], [  8,  8], [  4,  4], [ -5, -5], [  2,  2], [ -6, -5]),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg([  0,  0], [  2,  2], [  5,  4], [  0,  0], [  3,  3], [  2,  2], [  2,  2], [  1,  1]),
		companion_1h_southern_background     = bg([  0,  0], [  2,  2], [  5,  4], [  0,  0], [  3,  3], [  2,  2], [  2,  2], [  1,  1]),
		companion_2h_background              = bg([  5,  3], [  3,  3], [  6,  5], [ -5, -2], [  4,  3], [ -2, -2], [  1,  1], [  0,  0]),
		companion_2h_southern_background     = bg([  5,  3], [  3,  3], [  6,  5], [ -5, -2], [  4,  3], [ -2, -2], [  1,  1], [  0,  0]),
		companion_ranged_background          = bg([  0,  0], [  0,  0], [  4,  4], [  5,  5], [  2,  0], [  5,  5], [  0,  0], [  1,  1]),
		companion_ranged_southern_background = bg([  0,  0], [  0,  0], [  4,  4], [  5,  5], [  2,  0], [  5,  5], [  0,  0], [  1,  1])
	},

	// -------------------------------------------------------------------------------------
	// Per-Background Entries Keyed by `this.m.ID`
	// (Southern clones such as `beggar_southern_background` inherit their parent's `m.ID`
	// and automatically use the matching entry below.)
	// -------------------------------------------------------------------------------------
	ByID = {
		// =================================================================================
		// VANILLA BACKGROUNDS (Hireable — Alphabetical)
		// =================================================================================
		//                                     HP          Fat         Res         Ini         MAtk        RAtk        MDef        RDef        Pending
		["background.adventurous_noble"]  = bg([ -2, -2], [  0,  2], [ 10, 10], [  0,  0], [  4,  4], [ -4, -4], [  2,  2], [ -6, -5], [2, 5]),
		["background.anatomist"]          = bg([ -4, -4], [ -3, -5], [  8,  8], [  0,  0], [  4,  4], [  4,  4], [  0,  0], [  0,  0]),
		["background.apprentice"]         = bg([  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.assassin"]           = bg([ -5, -5], [ -5, -5], [  6,  6], [ 14, 12], [  4,  4], [ -3, -3], [  3,  3], [  0,  0], [2, 5]),
		["background.assassin_southern"]  = bg([ -5, -5], [ -5, -5], [  6,  6], [ 14, 12], [  3,  3], [  3,  3], [  2,  3], [  0,  0], [2, 5]),
		["background.barbarian"]          = bg([  4,  4], [  4,  4], [  7,  5], [  4,  6], [  4,  3], [ -5, -5], [ -3, -2], [ -4, -4], [1, 3]),
		["background.bastard"]            = bg([  2,  2], [  2,  2], [ -4, -4], [  3,  3], [  5,  5], [  0,  0], [ -2,  3], [  0,  0], [1, 3]),
		["background.beast_slayer"]       = bg([  0,  2], [  2,  3], [  7,  7], [  4,  4], [  3,  3], [  3,  3], [ -2, -2], [ -2, -2], [1, 3]),
		["background.beggar"]             = bg([ -3, -3], [ -2, -2], [ -4, -2], [  8,  8], [  2,  2], [  0,  0], [  3,  3], [  3,  3]),
		["background.bowyer"]             = bg([  0,  0], [ -2,  0], [ -2,  0], [  4,  4], [  0,  0], [  5,  5], [  0,  0], [  2,  2]),
		["background.brawler"]            = bg([  4,  5], [  4,  3], [  5,  5], [  4,  0], [  4,  2], [ -5, -5], [  0,  0], [ -3, -2]),
		["background.butcher"]            = bg([  0,  4], [  0,  4], [  7,  5], [  0,  0], [  3,  2], [ -3,  0], [  0,  0], [  0,  0]),
		["background.caravan_hand"]       = bg([  3,  4], [  4,  5], [  3,  3], [  0,  0], [  3,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.cripple"]            = bg([ -5, -3], [ -3,  0], [  8, 10], [-12, -8], [ -2, -2], [  3,  3], [  3,  4], [  0,  0]),
		["background.cultist"]            = bg([ -3,  3], [  3,  3], [ 12, 10], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.daytaler"]           = bg([  2,  2], [  3,  5], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.deserter"]           = bg([  0,  0], [  0,  0], [-10, -8], [  3,  3], [  4,  4], [  3,  0], [  2,  3], [  2,  3]),
		["background.disowned_noble"]     = bg([ -2, -2], [ -4, -3], [ -3, -2], [  3,  3], [  5,  5], [  3,  3], [  2,  3], [  0,  0], [1, 3]),
		["background.eunuch"]             = bg([  3,  3], [  3,  3], [  5,  5], [ -4, -4], [  0,  0], [  0,  0], [  2,  3], [  2,  2]),
		["background.executioner"]        = bg([  5,  4], [  4,  5], [ 10,  8], [ -6, -6], [  4,  5], [ -5, -2], [ -4, -2], [ -4, -4], [1, 3]),
		["background.farmhand"]           = bg([  5,  5], [  5,  6], [ -3, -3], [ -3, -3], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.fisherman"]          = bg([  4,  0], [  4,  4], [  4,  0], [  0,  5], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.flagellant"]         = bg([ -5, -3], [  5,  5], [ 12, 12], [  0,  0], [  2,  2], [  0,  0], [  0,  0], [  0,  0]),
		["background.gambler"]            = bg([ -2, -2], [ -4, -4], [ 10, 10], [ 10, 10], [  0,  0], [  0,  0], [  1,  2], [  2,  4]),
		["background.gladiator"]          = bg([  0,  0], [ -5, -5], [  5,  5], [  4,  4], [  5,  5], [  2,  2], [  2,  2], [  2,  2], [2, 5]),
		["background.gravedigger"]        = bg([  0,  4], [  4,  5], [  7,  5], [ -5,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.graverobber"]        = bg([  0,  0], [  4,  4], [  7,  5], [  0,  4], [  3,  0], [  0,  0], [  0,  1], [  0,  1]),
		["background.hedge_knight"]       = bg([  4,  4], [  4,  4], [  5,  4], [-12,-10], [  4,  4], [ -5, -5], [  2,  2], [ -4, -4], [2, 5]),
		["background.historian"]          = bg([ -3, -3], [ -4, -4], [ 10, 10], [  5,  5], [ -2, -2], [  3,  3], [  2,  3], [  2,  3]),
		["background.houndmaster"]        = bg([  4,  0], [  4,  0], [  5,  5], [  5,  0], [  0,  0], [  0,  0], [  2,  2], [  0,  0]),
		["background.hunter"]             = bg([ -2, -2], [  3,  3], [  2,  4], [  4,  6], [ -3, -3], [  6,  6], [ -2, -2], [  2,  3], [1, 3]),
		["background.juggler"]            = bg([ -3, -3], [  0,  0], [  0,  0], [ 12, 12], [  0,  0], [  4,  5], [  2,  2], [  2,  3]),
		["background.killer_on_the_run"]  = bg([  0,  0], [  2,  2], [ -4, -4], [  6,  6], [  4,  3], [  2,  3], [  0,  0], [  0,  0]),
		["background.lumberjack"]         = bg([  5,  5], [  5,  5], [  2,  4], [ -6, -4], [  3,  0], [  0,  0], [ -2, -2], [  0,  0]),
		["background.manhunter"]          = bg([  2,  2], [  2,  3], [  6,  5], [  3,  4], [  3,  3], [ -2, -2], [  1,  1], [ -2, -2]),
		["background.mason"]              = bg([  3,  3], [  5,  5], [  0,  0], [ -3, -3], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.messenger"]          = bg([  0,  0], [  5,  5], [  4,  0], [  4,  4], [  0,  0], [  0,  0], [  0,  2], [  2,  2]),
		["background.militia"]            = bg([  0,  0], [  2,  3], [  3,  4], [  0,  0], [  3,  3], [  3,  3], [  1,  1], [  1,  1]),
		["background.miller"]             = bg([  3,  3], [  5,  5], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.miner"]              = bg([  5,  5], [ -4, -4], [  6,  8], [  0,  0], [  4,  3], [  0,  0], [  0,  0], [  0,  0]),
		["background.minstrel"]           = bg([ -3, -2], [ -4, -4], [  8, 10], [  8, 10], [  0,  0], [  3,  3], [  0,  0], [  2,  3]),
		["background.monk"]               = bg([  2,  3], [ -4, -2], [ 12, 12], [  0,  0], [ -3, -3], [  0,  0], [  3,  3], [  2,  2]),
		["background.nomad"]              = bg([  0,  0], [  2,  0], [ -4, -4], [  3,  3], [  5,  5], [  2,  0], [  2,  3], [  2,  3], [1, 3]),
		["background.paladin"]            = bg([  2,  2], [ -4, -4], [ 10, 10], [  8,  8], [  4,  4], [ -5, -5], [  2,  2], [ -6, -5], [2, 5]),
		["background.peddler"]            = bg([  0,  0], [  3,  3], [  0,  0], [  6,  8], [ -4, -4], [  0,  0], [  4,  5], [  4,  5]),
		["background.pimp"]               = bg([  0,  0], [  0,  0], [  5,  5], [  4,  7], [ -2,  0], [  0,  0], [  2,  4], [  2,  4]),
		["background.poacher"]            = bg([ -2, -2], [  2,  0], [ -4,  4], [  3,  5], [  0,  0], [  5,  4], [  0,  0], [  1,  1]),
		["background.raider"]             = bg([  0,  0], [  2,  0], [ -4, -4], [  3,  3], [  5,  5], [  2,  0], [  2,  3], [  2,  3], [1, 3]),
		["background.ratcatcher"]         = bg([ -3, -3], [  0,  0], [  2,  2], [ 14, 14], [  0,  0], [  3,  3], [  2,  2], [  0,  0]),
		["background.refugee"]            = bg([ -4, -3], [  5,  5], [ -4, -4], [  6,  6], [  0,  0], [  0,  0], [  2,  2], [  3,  3]),
		["background.retired_soldier"]    = bg([ -5, -5], [ -5, -5], [ 10,  8], [ -8,-10], [  5,  5], [  2,  0], [  3,  4], [  3,  4], [1, 3]),
		["background.sellsword"]          = bg([ -2, -2], [  0,  0], [  4,  4], [  0,  0], [  4,  4], [  4,  4], [  2,  2], [  2,  2], [2, 5]),
		["background.servant"]            = bg([ -3, -3], [ -3, -3], [ -3, -3], [  8,  8], [  0,  0], [  3,  3], [  3,  3], [  3,  3]),
		["background.shepherd"]           = bg([  0,  0], [  0,  4], [  4,  0], [  0,  0], [  0,  0], [  4,  5], [  0,  0], [  0,  0]),
		["background.slave"]              = bg([ -3, -3], [  5,  5], [ -4, -2], [ -3, -3], [  4,  4], [  0,  0], [  2,  3], [  0,  0]),
		["background.squire"]             = bg([ -2, -2], [  2,  2], [  7,  7], [  0,  0], [  3,  3], [  3,  3], [  1,  1], [  1,  1], [1, 3]),
		["background.swordmaster"]        = bg([ -5, -5], [ -5, -5], [ 10, 10], [ -8, -8], [  6,  6], [ -5, -5], [  4,  5], [  0,  0], [2, 5]),
		["background.tailor"]             = bg([ -2,  0], [ -3, -3], [  0,  0], [  6,  8], [  2,  3], [  4,  5], [  1,  2], [  0,  0]),
		["background.thief"]              = bg([ -3, -3], [ -2, -2], [  4,  0], [ 12, 10], [  0,  0], [  0,  0], [  3,  4], [  3,  4]),
		["background.vagabond"]           = bg([ -2,  0], [  5,  5], [ -5, -5], [  5,  5], [  0,  0], [  0,  0], [  1,  2], [  2,  2]),
		["background.wildman"]            = bg([  5,  5], [  6,  6], [ 10,  8], [ -5, -5], [  4,  0], [ -5, -2], [ -4, -2], [ -4, -4]),
		["background.witchhunter"]        = bg([ -2, -2], [  0,  0], [ 10, 10], [  0,  0], [  0,  0], [  5,  4], [  0,  0], [  0,  0], [1, 3]),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg([ -4, -4], [ -4, -4], [ -4, -4], [ 12, 12], [  5,  5], [  3,  3], [  2,  2], [  2,  2]),
		["background.converted_cultist"]       = bg([  0,  0], [  0,  0], [  8,  8], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.crucified"]               = bg([ -2, -2], [ -2, -2], [  6,  6], [  0,  0], [  4,  4], [  4,  4], [  2,  2], [  2,  2], [2, 5]),
		["background.crusader"]                = bg([  4,  4], [  4,  4], [ 10, 10], [ -8, -8], [  4,  4], [ -5, -5], [  0,  0], [ -5, -3]),
		["background.kings_guard"]             = bg([  3,  3], [  3,  3], [  8,  8], [ -6, -6], [  4,  4], [ -5, -5], [  2,  2], [ -4, -4]),
		["background.lindwurm_slayer"]         = bg([  2,  2], [  2,  2], [  7,  7], [  4,  5], [  3,  3], [  2,  2], [  0,  0], [ -5, -5], [1, 3]),
		["background.monk_turned_flagellant"]  = bg([ -4, -3], [  3,  3], [ 12, 12], [  0,  0], [  0,  0], [  0,  0], [  1,  1], [  0,  0]),
		["background.orc_slayer"]              = bg([  4,  4], [  4,  4], [ 10, 10], [ -8, -8], [  4,  4], [ -5, -5], [  0,  0], [ -5, -3]),
		["background.pacified_flagellant"]     = bg([ -3, -2], [  3,  3], [ 10, 10], [  0,  0], [  0,  0], [  0,  0], [  1,  1], [  0,  0]),
		["background.regent_in_absentia"]      = bg([  0,  0], [ -3, -3], [  6,  6], [  0,  0], [  4,  4], [  2,  2], [  1,  2], [  0,  0]),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg([ -5, -5], [ -5, -5], [ 10, 10], [ -8, -8], [  6,  6], [ -5, -5], [  4,  5], [  0,  0]),
		["background.rf_renowned_swordmaster"] = bg([ -4, -4], [  0,  0], [  6,  6], [  6,  5], [  5,  5], [ -5, -5], [  3,  4], [ -4, -4], [2, 5]),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg([ -3,  0], [  3,  3], [  0,  0], [  0,  0], [  0,  0], [  5,  6], [  0,  0], [  0,  2], [1, 3]),
		["background.hackflows_atilliator"]        = bg([  0,  0], [ -2,  0], [ -2,  0], [  3,  3], [  0,  0], [  5,  6], [  0,  0], [  2,  2]),
		["background.hackflows_barkeep"]           = bg([  4,  5], [  3,  3], [  0,  0], [ -5, -5], [  3,  0], [  0,  0], [  2,  2], [  0,  0]),
		["background.hackflows_berserker"]         = bg([  5,  5], [  5,  6], [ 12, 10], [ -5, -5], [  5,  3], [ -5, -5], [ -3, -3], [ -5, -5], [1, 3]),
		["background.hackflows_blacksmith"]        = bg([  4,  4], [  4,  4], [  0,  0], [  0,  0], [  2,  2], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_bodyguard"]         = bg([  4,  4], [  3,  3], [  5,  5], [-12,-10], [  1,  1], [ -4, -4], [  4,  5], [  3,  4], [1, 3]),
		["background.hackflows_bounty_hunter"]     = bg([ -2, -2], [  2,  2], [  4,  0], [  5,  6], [  4,  4], [  3,  3], [  1,  1], [ -2, -2], [1, 3]),
		["background.hackflows_carpenter"]         = bg([  4,  4], [  2,  2], [  0,  0], [  0,  0], [  3,  3], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_cartographer"]      = bg([ -4, -3], [ -3, -3], [  2,  2], [  6,  6], [  0,  0], [  5,  5], [  0,  0], [  3,  3]),
		["background.hackflows_champion"]          = bg([  4,  4], [  3,  4], [  6,  6], [-12, -8], [  4,  4], [ -5, -5], [  2,  3], [ -3, -3], [3, 6]),
		["background.hackflows_cobbler"]           = bg([  0,  0], [  3,  3], [  0,  0], [  3,  3], [  2,  2], [  0,  0], [  1,  1], [  0,  0]),
		["background.hackflows_con_artist"]        = bg([  0,  0], [  0,  0], [  0,  0], [  5,  5], [  3,  3], [  2,  2], [  1,  1], [  1,  1]),
		["background.hackflows_cook"]              = bg([  5,  5], [  3,  0], [ -3, -3], [ -3, -3], [  3,  3], [ -2,  0], [  0,  0], [  0,  0]),
		["background.hackflows_dissenter"]         = bg([  0,  0], [  0,  0], [ 12, 12], [  0,  0], [  0,  0], [  0,  0], [ -2, -2], [ -1,  1]),
		["background.hackflows_drifter"]           = bg([ -3,  2], [  5,  5], [  0,  0], [  5,  5], [  0,  0], [  0,  0], [  0,  0], [  0,  3]),
		["background.hackflows_druid"]             = bg([  4,  4], [  0,  4], [  6,  6], [  0,  0], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_falconer"]          = bg([ -3, -3], [  0,  0], [  0,  0], [ 12, 14], [  0,  0], [  4,  5], [ -3,  0], [  3,  3]),
		["background.hackflows_fletcher"]          = bg([ -3,  0], [  0,  0], [ -4,  0], [  5,  8], [  0,  0], [  5,  5], [  0,  0], [  0,  0]),
		["background.hackflows_folk_hero"]         = bg([  4,  4], [  4,  4], [  5,  5], [ -5, -5], [  4,  4], [ -5, -5], [  1,  1], [ -3, -3], [3, 6]),
		["background.hackflows_gardener"]          = bg([  2,  2], [  4,  4], [ -3, -3], [  4,  4], [  2,  2], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_hangman"]           = bg([  4,  4], [  0,  0], [  4,  4], [  0, -2], [  0,  0], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_herbalist"]         = bg([  5,  5], [  0,  0], [  4,  4], [  3,  3], [ -2, -2], [  3,  3], [  0,  0], [  0,  0]),
		["background.hackflows_lancer"]            = bg([ -2, -2], [  3,  4], [  6,  3], [  4,  4], [  4,  4], [ -4, -4], [  1,  2], [  0,  2], [1, 3]),
		["background.hackflows_leper"]             = bg([  5,  5], [ -4, -4], [ 10, 10], [ -8, -6], [ -2,  0], [ -5, -5], [  3,  3], [  0,  0]),
		["background.hackflows_locksmith"]         = bg([  0,  0], [  0,  0], [  0,  0], [  6,  6], [  2,  2], [  3,  3], [  1,  2], [  0,  0]),
		["background.hackflows_master_archer"]     = bg([ -2, -2], [ -2, -2], [  5,  5], [ 10, 10], [ -5, -5], [  6,  7], [ -2, -2], [  4,  4], [2, 5]),
		["background.hackflows_myrmidon"]          = bg([  3,  3], [  3,  3], [ -4, -4], [  3,  3], [  4,  4], [  3,  4], [  0,  2], [  0,  2], [1, 3]),
		["background.hackflows_outlander"]         = bg([  0,  3], [  0,  4], [  0,  4], [  5,  5], [  4,  3], [  0,  4], [  0,  1], [  0,  1], [1, 3]),
		["background.hackflows_painter"]           = bg([ -4, -2], [ -2,  0], [  0,  6], [  6,  8], [  0,  0], [  5,  5], [  0,  0], [  2,  2]),
		["background.hackflows_paladin_commander"] = bg([  4,  4], [  4,  4], [  9,  9], [-12, -8], [  4,  4], [ -5, -5], [  1,  2], [ -5, -4], [3, 6]),
		["background.hackflows_pirate"]            = bg([  0,  0], [  4,  4], [  0, -3], [  5,  5], [  4,  2], [  0,  0], [  2,  1], [  2,  2], [1, 3]),
		["background.hackflows_roofer"]            = bg([  2,  2], [  4,  5], [  0,  0], [ -3, -3], [  0,  0], [  0,  0], [  3,  4], [  0,  0]),
		["background.hackflows_skirmisher"]        = bg([ -4,  0], [  4,  5], [ -4,  0], [  8,  8], [  3,  3], [  5,  3], [  0,  1], [  0,  2]),
		["background.hackflows_surgeon"]           = bg([  0,  0], [  0,  0], [  4,  4], [  0,  0], [  4,  4], [  0,  0], [  0,  0], [  0,  0]),
		["background.hackflows_torturer"]          = bg([  4,  5], [  2,  3], [ -5,  5], [  0,  0], [  3,  4], [  0,  0], [  0, -2], [ -2,  0]),
		["background.hackflows_town_watchman"]     = bg([  0,  3], [  4,  4], [ -3,  5], [  0,  5], [  3,  3], [  3,  4], [  0,  0], [  0,  0])
	},

	// Look up the handcrafted config entry for a background instance (ClassName first, then m.ID).
	function getEntry( _bg )
	{
		if (_bg == null)
		{
			return null;
		}

		if (("ClassName" in _bg) && (_bg.ClassName in this.ByClassName))
		{
			return this.ByClassName[_bg.ClassName];
		}

		local id = _bg.getID();

		if (id != null && (id in this.ByID))
		{
			return this.ByID[id];
		}

		return null;
	}
};
