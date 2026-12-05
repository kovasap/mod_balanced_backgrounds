// =========================================================================================
// Balanced Backgrounds - Per-Background Favored/Disfavored Stats & Pending Level Tiers
// =========================================================================================
// Each background defines:
//   1. `Affinities`   : Per-attribute affinity tier:
//                         +2 = Highly Favored   (tight high range + 2 guaranteed stars)
//                         +1 = Favored          (tight high range + 1 guaranteed star)
//                          0 = Neutral          (Vanilla base human variance)
//                         -1 = Disfavored       (tight low range  + 1 red X)
//                         -2 = Highly Disfavored(tight low range  + 2 red XX)
//   2. `PendingLevels`: Guaranteed starting pending level-ups `[min, max]` for Highborn
//                       and veteran combat backgrounds (`null` = keep Vanilla level).
//   3. `IsAllArounder`: When true, all 8 stats use slightly elevated Vanilla-variance rolls
//                       with no favored/disfavored stats and full 3-stat random talents.
//
// Whenever you edit this file or `params.nut`, regenerate `BACKGROUND_STATS.md` with:
//     python3 generate_background_stats.py
// =========================================================================================

local function bg( _aff, _pending = null, _allArounder = false )
{
	return {
		Affinities = {
			Hitpoints     = ("HP"   in _aff) ? _aff.HP   : 0,
			Stamina       = ("FAT"  in _aff) ? _aff.FAT  : 0,
			Bravery       = ("RES"  in _aff) ? _aff.RES  : 0,
			Initiative    = ("INI"  in _aff) ? _aff.INI  : 0,
			MeleeSkill    = ("MATK" in _aff) ? _aff.MATK : 0,
			RangedSkill   = ("RATK" in _aff) ? _aff.RATK : 0,
			MeleeDefense  = ("MDEF" in _aff) ? _aff.MDEF : 0,
			RangedDefense = ("RDEF" in _aff) ? _aff.RDEF : 0
		},
		PendingLevels = _pending,
		IsAllArounder = _allArounder
	};
}

::BalancedBackgrounds.BackgroundStats <- {
	// -------------------------------------------------------------------------------------
	// ClassName Overrides (for subclasses sharing a parent `m.ID`, such as Nomad Ranged,
	// Indebted variants, Origin/Event variants, and Companions)
	// -------------------------------------------------------------------------------------
	ByClassName = {
		// Nomad (Ranged) shares `background.nomad` with melee Nomad
		nomad_ranged_background              = bg({ RATK = 1, MDEF = 1, RDEF = 1, HP = -1, FAT = -1 }, [1, 3]),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg({ FAT = 1, INI = 1, RES = -1 }),
		slave_barbarian_background           = bg({ HP = 1, FAT = 1, RES = -1, INI = -1 }),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }),
		old_gladiator_background             = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }),
		old_paladin_background               = bg({ RES = 2, MATK = 1, INI = 1, FAT = -1, HP = -1, RDEF = -1 }),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg({}, null, true),
		companion_1h_southern_background     = bg({}, null, true),
		companion_2h_background              = bg({ HP = 1, MATK = 1, INI = -1 }),
		companion_2h_southern_background     = bg({ HP = 1, MATK = 1, INI = -1 }),
		companion_ranged_background          = bg({ RATK = 1, INI = 1, HP = -1 }),
		companion_ranged_southern_background = bg({ RATK = 1, INI = 1, HP = -1 })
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
		["background.adventurous_noble"]  = bg({ RES = 1, MATK = 1, MDEF = 1, HP = -1, FAT = -1, RDEF = -2 }, [2, 5]),
		["background.anatomist"]          = bg({ RES = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1 }),
		["background.apprentice"]         = bg({}, null, true),
		["background.assassin"]           = bg({ INI = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [2, 5]),
		["background.assassin_southern"]  = bg({ INI = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [2, 5]),
		["background.barbarian"]          = bg({ HP = 1, FAT = 1, MATK = 1, MDEF = -1, RDEF = -1 }, [1, 3]),
		["background.bastard"]            = bg({ MATK = 2, RES = -1, MDEF = -1 }, [1, 3]),
		["background.beast_slayer"]       = bg({ RES = 1, RATK = 1, FAT = 1, MDEF = -1 }, [1, 3]),
		["background.beggar"]             = bg({ INI = 1, MDEF = 1, HP = -1 }),
		["background.bowyer"]             = bg({ RATK = 2, RES = -1 }),
		["background.brawler"]            = bg({ HP = 2, MATK = 1, RES = -1, MDEF = -1 }),
		["background.butcher"]            = bg({ MATK = 1, RES = 1, MDEF = -1 }),
		["background.caravan_hand"]       = bg({ HP = 1, FAT = 1, INI = -1 }),
		["background.cripple"]            = bg({ RES = 2, MATK = 1, HP = -2, INI = -1 }),
		["background.cultist"]            = bg({ RES = 2, HP = 1, MDEF = -1, INI = -1 }),
		["background.daytaler"]           = bg({}, null, true),
		["background.deserter"]           = bg({ MATK = 1, MDEF = 1, RES = -2 }),
		["background.disowned_noble"]     = bg({ MATK = 2, FAT = -1, RES = -1 }, [1, 3]),
		["background.eunuch"]             = bg({ MDEF = 1, FAT = 1, RES = -1, INI = -1 }),
		["background.executioner"]        = bg({ HP = 1, FAT = 1, MATK = 1, INI = -1, MDEF = -1, RDEF = -1 }, [1, 3]),
		["background.farmhand"]           = bg({ HP = 1, FAT = 2, RES = -1, INI = -1 }),
		["background.fisherman"]          = bg({ FAT = 1, INI = 1, RDEF = 1, RES = -1 }),
		["background.flagellant"]         = bg({ RES = 2, FAT = 1, HP = -1, MDEF = -1 }),
		["background.gambler"]            = bg({ RES = 1, INI = 2, HP = -1, FAT = -1 }),
		["background.gladiator"]          = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }, [2, 5]),
		["background.gravedigger"]        = bg({ FAT = 1, RES = 1, INI = -1 }),
		["background.graverobber"]        = bg({ FAT = 1, RES = 1, MATK = 1, HP = -1, MDEF = -1 }),
		["background.hedge_knight"]       = bg({ HP = 1, FAT = 1, MATK = 1, INI = -2, RDEF = -2 }, [2, 5]),
		["background.historian"]          = bg({ RES = 1, MDEF = 1, HP = -1, FAT = -1 }),
		["background.houndmaster"]        = bg({ RES = 1, MDEF = 1, MATK = -1 }),
		["background.hunter"]             = bg({ RATK = 2, INI = 1, HP = -1, MDEF = -1 }, [1, 3]),
		["background.juggler"]            = bg({ INI = 2, RATK = 1, HP = -1, RES = -1 }),
		["background.killer_on_the_run"]  = bg({ MATK = 1, INI = 1, RES = -1 }),
		["background.lumberjack"]         = bg({ FAT = 2, MATK = 1, MDEF = -1, INI = -1 }),
		["background.manhunter"]          = bg({ MATK = 1, FAT = 1, RES = 1, HP = -1, INI = -1 }),
		["background.mason"]              = bg({ HP = 1, FAT = 1, MDEF = 1, INI = -1, MATK = -1 }),
		["background.messenger"]          = bg({ FAT = 2, RDEF = 1, MATK = -1 }),
		["background.militia"]            = bg({ MATK = 1, RATK = 1, RES = -1 }),
		["background.miller"]             = bg({ FAT = 2, INI = -1 }),
		["background.miner"]              = bg({ HP = 2, RES = 1, FAT = -2 }),
		["background.minstrel"]           = bg({ RES = 2, INI = 1, HP = -1, FAT = -1 }),
		["background.monk"]               = bg({ RES = 2, MATK = -1 }),
		["background.nomad"]              = bg({ MATK = 1, MDEF = 1, RDEF = 1, HP = -1, RES = -1 }, [1, 3]),
		["background.paladin"]            = bg({ RES = 2, MATK = 1, INI = 1, FAT = -1, HP = -1, RDEF = -1 }, [2, 5]),
		["background.peddler"]            = bg({ MDEF = 2, RDEF = 1, MATK = -2 }),
		["background.pimp"]               = bg({ RES = 1, MDEF = 1, RDEF = 1, MATK = -1, FAT = -1 }),
		["background.poacher"]            = bg({ RATK = 1, INI = 1, HP = -1 }),
		["background.raider"]             = bg({ MATK = 1, MDEF = 1, FAT = 1, RES = -2, RDEF = -1 }, [1, 3]),
		["background.ratcatcher"]         = bg({ INI = 2, RDEF = 1, HP = -1 }),
		["background.refugee"]            = bg({ FAT = 1, MDEF = 1, HP = -1, RES = -1 }),
		["background.retired_soldier"]    = bg({ MATK = 1, MDEF = 1, HP = -1, FAT = -1, INI = -1 }, [1, 3]),
		["background.sellsword"]          = bg({ MATK = 1, RATK = 1, MDEF = 1, HP = -1, FAT = -1, RES = -1 }, [2, 5]),
		["background.servant"]            = bg({ INI = 1, MDEF = 1, FAT = -1 }),
		["background.shepherd"]           = bg({ RATK = 1, RES = 1, FAT = 1, MDEF = -1 }),
		["background.slave"]              = bg({ INI = 1, MDEF = 1, RES = -1 }),
		["background.squire"]             = bg({}, [1, 3], true),
		["background.swordmaster"]        = bg({ MATK = 2, MDEF = 1, HP = -2, FAT = -1, INI = -1 }, [2, 5]),
		["background.tailor"]             = bg({ INI = 1, RATK = 1, FAT = -1 }),
		["background.thief"]              = bg({ INI = 1, MDEF = 2, HP = -1, FAT = -1, MATK = -1 }),
		["background.vagabond"]           = bg({ FAT = 2, HP = 1, RES = -2 }),
		["background.wildman"]            = bg({ HP = 1, FAT = 2, RES = 1, MDEF = -1, RDEF = -2 }),
		["background.witchhunter"]        = bg({ RES = 2, RATK = 1, HP = -1, MDEF = -1 }, [1, 3]),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg({ INI = 2, MATK = 1, HP = -1, FAT = -1 }),
		["background.converted_cultist"]       = bg({ RES = 2, HP = 1, MDEF = -1, INI = -1 }),
		["background.crucified"]               = bg({ RES = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [2, 5]),
		["background.crusader"]                = bg({ HP = 1, RES = 2, MATK = 1, INI = -2, FAT = -1, RDEF = -1 }),
		["background.kings_guard"]             = bg({ HP = 1, FAT = 1, MATK = 1, MDEF = 1, INI = -2, RES = -1, RDEF = -2 }),
		["background.lindwurm_slayer"]         = bg({ RES = 1, INI = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1, RDEF = -1 }, [1, 3]),
		["background.monk_turned_flagellant"]  = bg({ RES = 2, FAT = 1, HP = -1, MDEF = -1 }),
		["background.orc_slayer"]              = bg({ HP = 1, FAT = 1, RES = 1, MATK = 1, INI = -2, MDEF = -1, RDEF = -1 }),
		["background.pacified_flagellant"]     = bg({ RES = 2, FAT = 1, HP = -1, MATK = -1 }),
		["background.regent_in_absentia"]      = bg({ RES = 1, MATK = 1, FAT = -1 }),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg({ MATK = 2, MDEF = 1, HP = -2, FAT = -1, INI = -1 }),
		["background.rf_renowned_swordmaster"] = bg({ MATK = 2, MDEF = 1, INI = 1, HP = -2, FAT = -2, RDEF = -1 }, [2, 5]),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg({ RATK = 2, RDEF = 1, HP = -1, INI = -1 }, [1, 3]),
		["background.hackflows_atilliator"]        = bg({ RATK = 2, FAT = -1 }),
		["background.hackflows_barkeep"]           = bg({ HP = 2, MDEF = 1, INI = -2, FAT = -1 }),
		["background.hackflows_berserker"]         = bg({ HP = 2, FAT = 1, MATK = 1, MDEF = -2, RDEF = -2 }, [1, 3]),
		["background.hackflows_blacksmith"]        = bg({ HP = 1, FAT = 1, MATK = 1, INI = -1, MDEF = -1 }),
		["background.hackflows_bodyguard"]         = bg({ HP = 1, MDEF = 2, RDEF = 1, INI = -2, MATK = -1 }, [1, 3]),
		["background.hackflows_bounty_hunter"]     = bg({ INI = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1 }, [1, 3]),
		["background.hackflows_carpenter"]         = bg({ HP = 1, MATK = 1, FAT = -1 }),
		["background.hackflows_cartographer"]      = bg({ RDEF = 2, INI = 1, RES = 1, HP = -1, FAT = -1 }),
		["background.hackflows_champion"]          = bg({ HP = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -1, RES = -1 }, [3, 6]),
		["background.hackflows_cobbler"]           = bg({ FAT = 1, MDEF = 1, RES = -1 }),
		["background.hackflows_con_artist"]        = bg({ INI = 1, MATK = 1, RDEF = 1, HP = -1, RES = -1 }),
		["background.hackflows_cook"]              = bg({ HP = 2, RES = -1 }),
		["background.hackflows_dissenter"]         = bg({ RES = 2, INI = 1, MDEF = -1 }),
		["background.hackflows_drifter"]           = bg({ FAT = 1, INI = 1, RDEF = 1, HP = -1 }),
		["background.hackflows_druid"]             = bg({ HP = 1, RES = 2, FAT = -1, MATK = -1 }),
		["background.hackflows_falconer"]          = bg({ INI = 2, RATK = 1, RDEF = 1, HP = -1, MDEF = -1 }),
		["background.hackflows_fletcher"]          = bg({ RATK = 2, INI = 1, HP = -1, RES = -1 }),
		["background.hackflows_folk_hero"]         = bg({ HP = 1, FAT = 1, RES = 1, MATK = 1, MDEF = -2, INI = -1 }, [3, 6]),
		["background.hackflows_gardener"]          = bg({ HP = 1, FAT = 1, RDEF = 1, MATK = -1 }),
		["background.hackflows_hangman"]           = bg({ HP = 1, RES = 2, FAT = -1, INI = -1 }),
		["background.hackflows_herbalist"]         = bg({ HP = 1, RES = 1, RDEF = 1, MATK = -1 }),
		["background.hackflows_lancer"]            = bg({ MATK = 2, INI = 1, HP = -1, MDEF = -1 }, [1, 3]),
		["background.hackflows_leper"]             = bg({ HP = 2, RES = 1, FAT = -1, INI = -1, RATK = -1 }),
		["background.hackflows_locksmith"]         = bg({ INI = 2, MDEF = 1, HP = -1, MATK = -1 }),
		["background.hackflows_master_archer"]     = bg({ RATK = 2, RDEF = 1, INI = 1, HP = -2, MDEF = -1 }, [2, 5]),
		["background.hackflows_myrmidon"]          = bg({ HP = 1, MATK = 1, RATK = 1, RES = -2, MDEF = -1 }, [1, 3]),
		["background.hackflows_outlander"]         = bg({ INI = 1, MATK = 1, RES = 1, HP = -1, FAT = -1 }, [1, 3]),
		["background.hackflows_painter"]           = bg({ INI = 1, RATK = 1, RDEF = 1, HP = -1, FAT = -1 }),
		["background.hackflows_paladin_commander"] = bg({ RES = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -2 }, [3, 6]),
		["background.hackflows_pirate"]            = bg({ FAT = 1, INI = 1, MATK = 1, RES = -1, HP = -1 }, [1, 3]),
		["background.hackflows_roofer"]            = bg({ FAT = 1, MDEF = 2, HP = -1, INI = -1, MATK = -1 }),
		["background.hackflows_skirmisher"]        = bg({ FAT = 1, INI = 1, RATK = 1, HP = -1, RES = -1 }),
		["background.hackflows_surgeon"]           = bg({ MATK = 1, RES = 1, FAT = -1 }),
		["background.hackflows_torturer"]          = bg({ HP = 1, MATK = 1, RES = 1, INI = -1, MDEF = -1 }),
		["background.hackflows_town_watchman"]     = bg({ FAT = 1, MATK = 1, RATK = 1, INI = -1, MDEF = -1 })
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
