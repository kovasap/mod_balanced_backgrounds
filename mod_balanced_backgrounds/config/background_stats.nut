// =========================================================================================
// Balanced Backgrounds - Per-Background Favored/Disfavored Stats & Pending Level Tiers
// =========================================================================================
// All backgrounds share the exact same base Level-1 attribute ranges (defined in `params.nut`).
// Backgrounds are differentiated by:
//   1. `Favored` stats   : Stats with +50% higher chance to receive positive talent stars,
//                          reflecting the background's Vanilla/mod strengths.
//   2. `Disfavored` stats: Stats with higher chance to receive a negative talent star
//                          (red minus sign), reflecting the background's Vanilla/mod weaknesses.
//   3. `PendingLevels`   : Guaranteed starting pending level-ups `[min, max]` for highborn
//                          and veteran combat backgrounds (`null` = keep Vanilla level).
//
// Attribute index shortcuts match ::Const.Attributes (0..7):
//   HP   = 0 (Hitpoints)
//   RES  = 1 (Bravery / Resolve)
//   FAT  = 2 (Fatigue / Stamina)
//   INI  = 3 (Initiative)
//   MATK = 4 (MeleeSkill)
//   RATK = 5 (RangedSkill)
//   MDEF = 6 (MeleeDefense)
//   RDEF = 7 (RangedDefense)
// =========================================================================================

local HP   = 0;
local RES  = 1;
local FAT  = 2;
local INI  = 3;
local MATK = 4;
local RATK = 5;
local MDEF = 6;
local RDEF = 7;

local function bg( _favored, _disfavored, _pending = null )
{
	return {
		Favored = _favored,
		Disfavored = _disfavored,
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
		nomad_ranged_background              = bg([RATK, MDEF, RDEF], [RES], [1, 3]),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg([FAT], [HP, RES, INI]),
		slave_barbarian_background           = bg([FAT], [RES, INI, MDEF, RDEF]),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg([RES, MATK, RATK, MDEF, RDEF], []),
		old_gladiator_background             = bg([RES, MATK, RATK, MDEF, RDEF], []),
		old_paladin_background               = bg([HP, RES, INI, MATK, MDEF], [FAT, RATK, RDEF]),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg([FAT, RES, MATK, MDEF, RDEF], []),
		companion_1h_southern_background     = bg([FAT, RES, MATK, MDEF, RDEF], []),
		companion_2h_background              = bg([HP, FAT, RES, MATK], [INI]),
		companion_2h_southern_background     = bg([HP, FAT, RES, MATK], [INI]),
		companion_ranged_background          = bg([RES, INI, RATK], []),
		companion_ranged_southern_background = bg([RES, INI, RATK], [])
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
		["background.adventurous_noble"]  = bg([RES, MATK, MDEF], [RDEF], [2, 5]),
		["background.anatomist"]          = bg([RES, MATK, RATK], [HP, FAT]),
		["background.apprentice"]         = bg([], []),
		["background.assassin"]           = bg([RES, INI, MATK, MDEF], [HP, FAT], [2, 5]),
		["background.assassin_southern"]  = bg([RES, INI, MATK, MDEF], [HP, FAT], [2, 5]),
		["background.barbarian"]          = bg([HP, FAT, RES, INI, MATK], [], [1, 3]),
		["background.bastard"]            = bg([MATK], [RES], [1, 3]),
		["background.beast_slayer"]       = bg([FAT, RES, INI, MATK, RATK], [], [1, 3]),
		["background.beggar"]             = bg([INI, MDEF, RDEF], [HP, FAT, RES]),
		["background.bowyer"]             = bg([RATK], [FAT, RES]),
		["background.brawler"]            = bg([HP, FAT, RES, MATK], []),
		["background.butcher"]            = bg([RES, MATK], [RATK]),
		["background.caravan_hand"]       = bg([HP, FAT, RES], []),
		["background.cripple"]            = bg([RES, MDEF], [HP, FAT, INI, MATK]),
		["background.cultist"]            = bg([FAT, RES], []),
		["background.daytaler"]           = bg([FAT], []),
		["background.deserter"]           = bg([MATK, MDEF, RDEF], [RES]),
		["background.disowned_noble"]     = bg([MATK, RATK], [FAT, RES], [1, 3]),
		["background.eunuch"]             = bg([MDEF, RDEF], [RES, INI]),
		["background.executioner"]        = bg([HP, FAT, RES, MATK], [INI, RATK, MDEF, RDEF], [1, 3]),
		["background.farmhand"]           = bg([HP, FAT], [RES]),
		["background.fisherman"]          = bg([HP, FAT, INI], []),
		["background.flagellant"]         = bg([FAT, RES], [HP]),
		["background.gambler"]            = bg([RES, INI, RDEF], [HP, FAT]),
		["background.gladiator"]          = bg([RES, MATK, RATK, MDEF, RDEF], [], [2, 5]),
		["background.gravedigger"]        = bg([FAT, RES], [INI]),
		["background.graverobber"]        = bg([FAT, RES], []),
		["background.hedge_knight"]       = bg([HP, FAT, RES, MATK, MDEF], [INI], [2, 5]),
		["background.historian"]          = bg([RES], [HP, FAT, MATK, RATK]),
		["background.houndmaster"]        = bg([RES, MDEF], []),
		["background.hunter"]             = bg([FAT, RATK], [], [1, 3]),
		["background.juggler"]            = bg([INI, RATK], [HP]),
		["background.killer_on_the_run"]  = bg([INI, MATK, RATK], [RES]),
		["background.lumberjack"]         = bg([HP, FAT], [INI]),
		["background.manhunter"]          = bg([FAT, RES, INI, MATK], [RDEF]),
		["background.mason"]              = bg([FAT], []),
		["background.messenger"]          = bg([FAT, RDEF], []),
		["background.militia"]            = bg([FAT, RES, MATK, RATK], []),
		["background.miller"]             = bg([FAT], []),
		["background.miner"]              = bg([HP, RES], [FAT]),
		["background.minstrel"]           = bg([RES, INI], [HP, FAT]),
		["background.monk"]               = bg([RES], [FAT, MATK]),
		["background.nomad"]              = bg([MATK, MDEF, RDEF], [RES], [1, 3]),
		["background.paladin"]            = bg([HP, RES, INI, MATK, MDEF], [FAT, RATK, RDEF], [2, 5]),
		["background.peddler"]            = bg([INI, MDEF, RDEF], [MATK]),
		["background.pimp"]               = bg([RES, INI, MDEF, RDEF], [MATK]),
		["background.poacher"]            = bg([RATK], []),
		["background.raider"]             = bg([MATK, MDEF, RDEF], [RES], [1, 3]),
		["background.ratcatcher"]         = bg([INI], [HP]),
		["background.refugee"]            = bg([FAT], [HP, RES]),
		["background.retired_soldier"]    = bg([RES, MATK, MDEF, RDEF], [HP, FAT, INI], [1, 3]),
		["background.sellsword"]          = bg([RES, MATK, RATK, MDEF, RDEF], [], [2, 5]),
		["background.servant"]            = bg([INI], [HP, FAT, RES]),
		["background.shepherd"]           = bg([RATK], []),
		["background.slave"]              = bg([FAT], [HP, RES, INI]),
		["background.squire"]             = bg([FAT, RES, MATK, RATK], [], [1, 3]),
		["background.swordmaster"]        = bg([RES, MATK, MDEF], [HP, FAT, INI, RATK], [2, 5]),
		["background.tailor"]             = bg([INI], [HP, FAT]),
		["background.thief"]              = bg([INI, MDEF, RDEF], []),
		["background.vagabond"]           = bg([FAT], [HP, RES]),
		["background.wildman"]            = bg([HP, FAT, RES], [INI, RATK, MDEF, RDEF]),
		["background.witchhunter"]        = bg([RES, RATK], [], [1, 3]),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg([INI, MATK, RATK], [HP, FAT, RES]),
		["background.converted_cultist"]       = bg([RES], []),
		["background.crucified"]               = bg([RES, MATK, RATK, MDEF, RDEF], [], [2, 5]),
		["background.crusader"]                = bg([HP, FAT, RES, MATK], [RATK, RDEF]),
		["background.kings_guard"]             = bg([HP, FAT, RES, MATK, MDEF], []),
		["background.lindwurm_slayer"]         = bg([HP, FAT, RES, INI, MATK, RATK, MDEF], [RDEF], [1, 3]),
		["background.monk_turned_flagellant"]  = bg([FAT, RES], [HP]),
		["background.orc_slayer"]              = bg([HP, FAT, RES, MATK], [RATK, RDEF]),
		["background.pacified_flagellant"]     = bg([FAT, RES], [HP]),
		["background.regent_in_absentia"]      = bg([RES, MATK], [FAT]),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg([RES, MATK, MDEF], [HP, FAT, INI, RATK]),
		["background.rf_renowned_swordmaster"] = bg([FAT, RES, INI, MATK, MDEF], [RATK], [2, 5]),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg([FAT, RATK], [HP], [1, 3]),
		["background.hackflows_atilliator"]        = bg([RATK], [FAT, RES]),
		["background.hackflows_barkeep"]           = bg([HP, FAT, MDEF], [INI]),
		["background.hackflows_berserker"]         = bg([HP, FAT, RES, MATK], [INI, RATK, MDEF, RDEF], [1, 3]),
		["background.hackflows_blacksmith"]        = bg([HP, FAT], []),
		["background.hackflows_bodyguard"]         = bg([HP, FAT, RES, MDEF, RDEF], [INI, RATK], [1, 3]),
		["background.hackflows_bounty_hunter"]     = bg([INI, MATK, RATK, MDEF], [], [1, 3]),
		["background.hackflows_carpenter"]         = bg([HP, MATK], [FAT]),
		["background.hackflows_cartographer"]      = bg([INI, RATK], [HP, FAT, RES]),
		["background.hackflows_champion"]          = bg([HP, FAT, RES, MATK, MDEF, RDEF], [INI], [3, 6]),
		["background.hackflows_cobbler"]           = bg([MATK], []),
		["background.hackflows_con_artist"]        = bg([INI, MATK, MDEF, RDEF], []),
		["background.hackflows_cook"]              = bg([HP], [RES, INI, RATK]),
		["background.hackflows_dissenter"]         = bg([RES], [MDEF]),
		["background.hackflows_drifter"]           = bg([FAT, INI], []),
		["background.hackflows_druid"]             = bg([HP, RES], []),
		["background.hackflows_falconer"]          = bg([INI, RATK, RDEF], [HP, MDEF]),
		["background.hackflows_fletcher"]          = bg([INI, RATK], [HP, RES]),
		["background.hackflows_folk_hero"]         = bg([HP, FAT, RES, MATK, MDEF], [], [3, 6]),
		["background.hackflows_gardener"]          = bg([FAT, INI], [RES]),
		["background.hackflows_hangman"]           = bg([HP, RES], []),
		["background.hackflows_herbalist"]         = bg([HP], [FAT, RES, MATK]),
		["background.hackflows_lancer"]            = bg([FAT, RES, INI, MATK, MDEF], [], [1, 3]),
		["background.hackflows_leper"]             = bg([HP, RES], [FAT, INI, MATK, RATK]),
		["background.hackflows_locksmith"]         = bg([INI], []),
		["background.hackflows_master_archer"]     = bg([RES, INI, RATK, RDEF], [HP, FAT, MATK, MDEF], [2, 5]),
		["background.hackflows_myrmidon"]          = bg([HP, FAT, INI, MATK, RATK], [RES], [1, 3]),
		["background.hackflows_outlander"]         = bg([FAT, RES, INI, MATK, RATK], [], [1, 3]),
		["background.hackflows_painter"]           = bg([INI, RATK], [HP, FAT]),
		["background.hackflows_paladin_commander"] = bg([HP, FAT, RES, MATK, MDEF], [INI, RDEF], [3, 6]),
		["background.hackflows_pirate"]            = bg([FAT, INI, MATK, MDEF, RDEF], [RES], [1, 3]),
		["background.hackflows_roofer"]            = bg([FAT, MDEF], [INI]),
		["background.hackflows_skirmisher"]        = bg([FAT, INI, MATK, RATK], [HP, RES]),
		["background.hackflows_surgeon"]           = bg([RES, MATK], []),
		["background.hackflows_torturer"]          = bg([HP, MATK], [MDEF, RDEF]),
		["background.hackflows_town_watchman"]     = bg([FAT, MATK, RATK], [])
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
