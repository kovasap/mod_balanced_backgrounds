// =========================================================================================
// Balanced Backgrounds - Per-Background Higher Minimums, Asymmetry & Pending Level Tiers
// =========================================================================================
// All backgrounds share the exact same Maximum Level-1 attributes (defined in `params.nut`):
//   HP 45-65 | Fat 85-110 | Res 30-50 | Ini 95-120 | MAtk 47-62 | RAtk 32-55 | MDef 0-8 | RDef 0-10
//
// Backgrounds are differentiated by:
//   1. `MinBoosts`     : Higher minimum stat rolls (`+N` added to base Min, Max unchanged),
//                        reflecting each background's Vanilla/mod specialization.
//   2. `IsAsymmetrical`: Weakest backgrounds receive +1 additional positive talent star
//                        paired with -1 negative star (red X), plus Tier-1 access to the
//                        "Embrace Asymmetry" perk.
//   3. `PendingLevels` : Guaranteed starting pending level-ups `[min, max]` for highborn
//                        and veteran combat backgrounds (`null` = keep Vanilla level).
// =========================================================================================

local function bg( _boosts, _pending = null, _asym = false )
{
	return {
		MinBoosts = {
			Hitpoints     = ("HP"   in _boosts) ? _boosts.HP   : 0,
			Stamina       = ("FAT"  in _boosts) ? _boosts.FAT  : 0,
			Bravery       = ("RES"  in _boosts) ? _boosts.RES  : 0,
			Initiative    = ("INI"  in _boosts) ? _boosts.INI  : 0,
			MeleeSkill    = ("MATK" in _boosts) ? _boosts.MATK : 0,
			RangedSkill   = ("RATK" in _boosts) ? _boosts.RATK : 0,
			MeleeDefense  = ("MDEF" in _boosts) ? _boosts.MDEF : 0,
			RangedDefense = ("RDEF" in _boosts) ? _boosts.RDEF : 0
		},
		PendingLevels = _pending,
		IsAsymmetrical = _asym
	};
}

::BalancedBackgrounds.BackgroundStats <- {
	// -------------------------------------------------------------------------------------
	// ClassName Overrides (for subclasses sharing a parent `m.ID`, such as Nomad Ranged,
	// Indebted variants, Origin/Event variants, and Companions)
	// -------------------------------------------------------------------------------------
	ByClassName = {
		// Nomad (Ranged) shares `background.nomad` with melee Nomad
		nomad_ranged_background              = bg({ MATK = 4, RATK = 14, MDEF = 4, RDEF = 5 }, [1, 3]),

		// Indebted variants share `background.slave` (weakest backgrounds -> Asymmetrical)
		slave_southern_background            = bg({}, null, true),
		slave_barbarian_background           = bg({ FAT = 5 }, null, true),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg({ RES = 5, MATK = 10, RATK = 7, MDEF = 5, RDEF = 5 }),
		old_gladiator_background             = bg({ RES = 5, MATK = 10, RATK = 7, MDEF = 5, RDEF = 5 }),
		old_paladin_background               = bg({ HP = 8, RES = 14, INI = 12, MATK = 10, MDEF = 4 }),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg({ FAT = 5, RES = 8, MATK = 8, RATK = 5, MDEF = 5, RDEF = 5 }),
		companion_1h_southern_background     = bg({ FAT = 5, RES = 8, MATK = 8, RATK = 5, MDEF = 5, RDEF = 5 }),
		companion_2h_background              = bg({ HP = 8, FAT = 5, RES = 8, MATK = 8 }),
		companion_2h_southern_background     = bg({ HP = 8, FAT = 5, RES = 8, MATK = 8 }),
		companion_ranged_background          = bg({ RES = 5, INI = 5, MATK = 3, RATK = 13 }),
		companion_ranged_southern_background = bg({ RES = 5, INI = 5, MATK = 3, RATK = 13 })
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
		["background.adventurous_noble"]  = bg({ FAT = 3, RES = 15, MATK = 10, MDEF = 5 }, [2, 5]),
		["background.anatomist"]          = bg({ RES = 10, MATK = 7, RATK = 9 }),
		["background.apprentice"]         = bg({}),
		["background.assassin"]           = bg({ RES = 10, INI = 16, MATK = 10, MDEF = 5 }, [2, 5]),
		["background.assassin_southern"]  = bg({ RES = 10, INI = 16, MATK = 10, MDEF = 5 }, [2, 5]),
		["background.barbarian"]          = bg({ HP = 8, FAT = 8, RES = 8, INI = 8, MATK = 8 }, [1, 3]),
		["background.bastard"]            = bg({ MATK = 7 }, [1, 3]),
		["background.beast_slayer"]       = bg({ FAT = 6, RES = 11, INI = 6, MATK = 5, RATK = 9 }, [1, 3]),
		["background.beggar"]             = bg({}, null, true),
		["background.bowyer"]             = bg({ RATK = 10 }),
		["background.brawler"]            = bg({ HP = 8, FAT = 8, RES = 6, INI = 3, MATK = 3 }),
		["background.butcher"]            = bg({ HP = 2, FAT = 2, RES = 6, MATK = 3 }),
		["background.caravan_hand"]       = bg({ HP = 4, FAT = 6, RES = 3, MATK = 2 }),
		["background.cripple"]            = bg({}, null, true),
		["background.cultist"]            = bg({ FAT = 3, RES = 12 }),
		["background.daytaler"]           = bg({ FAT = 3 }),
		["background.deserter"]           = bg({ MATK = 5, RATK = 4, MDEF = 4, RDEF = 4 }),
		["background.disowned_noble"]     = bg({ MATK = 9, RATK = 5, MDEF = 2 }, [1, 3]),
		["background.eunuch"]             = bg({}, null, true),
		["background.executioner"]        = bg({ HP = 8, FAT = 11, RES = 11, MATK = 7 }, [1, 3]),
		["background.farmhand"]           = bg({ HP = 10, FAT = 15 }),
		["background.fisherman"]          = bg({ HP = 3, FAT = 5, RES = 3, INI = 3 }),
		["background.flagellant"]         = bg({ FAT = 8, RES = 12 }),
		["background.gambler"]            = bg({ RES = 12, INI = 11, RDEF = 5 }),
		["background.gladiator"]          = bg({ RES = 5, MATK = 10, RATK = 7, MDEF = 5, RDEF = 5 }, [2, 5]),
		["background.gravedigger"]        = bg({ HP = 2, FAT = 6, RES = 6 }),
		["background.graverobber"]        = bg({ FAT = 5, RES = 6, INI = 2, MATK = 2 }),
		["background.hedge_knight"]       = bg({ HP = 12, FAT = 12, RES = 7, MATK = 10, MDEF = 5 }, [2, 5]),
		["background.historian"]          = bg({}, null, true),
		["background.houndmaster"]        = bg({ HP = 3, FAT = 3, RES = 5, INI = 3, MDEF = 3 }),
		["background.hunter"]             = bg({ FAT = 6, RES = 3, INI = 3, RATK = 17, RDEF = 2 }, [1, 3]),
		["background.juggler"]            = bg({ INI = 11, RATK = 3 }),
		["background.killer_on_the_run"]  = bg({ INI = 3, MATK = 2, RATK = 3 }),
		["background.lumberjack"]         = bg({ HP = 10, FAT = 12, RES = 3, MATK = 3 }),
		["background.manhunter"]          = bg({ HP = 3, FAT = 4, RES = 6, INI = 4, MATK = 5, MDEF = 2 }),
		["background.mason"]              = bg({ FAT = 5 }),
		["background.messenger"]          = bg({ FAT = 12, RES = 3, RDEF = 3 }),
		["background.militia"]            = bg({ FAT = 4, RES = 4, MATK = 5, RATK = 5, MDEF = 2, RDEF = 2 }),
		["background.miller"]             = bg({ HP = 2, FAT = 7 }),
		["background.miner"]              = bg({ HP = 10, RES = 6, MATK = 3 }),
		["background.minstrel"]           = bg({ RES = 7, INI = 3 }, null, true),
		["background.monk"]               = bg({ RES = 11 }),
		["background.nomad"]              = bg({ MATK = 10, RATK = 3, MDEF = 5, RDEF = 5 }, [1, 3]),
		["background.paladin"]            = bg({ HP = 8, RES = 14, INI = 12, MATK = 10, MDEF = 4 }, [2, 5]),
		["background.peddler"]            = bg({ INI = 4, MDEF = 4, RDEF = 4 }),
		["background.pimp"]               = bg({ RES = 5, INI = 4, MDEF = 4, RDEF = 4 }),
		["background.poacher"]            = bg({ FAT = 2, INI = 2, RATK = 11 }),
		["background.raider"]             = bg({ MATK = 10, RATK = 3, MDEF = 5, RDEF = 5 }, [1, 3]),
		["background.ratcatcher"]         = bg({ INI = 15 }),
		["background.refugee"]            = bg({ FAT = 5 }, null, true),
		["background.retired_soldier"]    = bg({ RES = 11, MATK = 10, RATK = 3, MDEF = 5, RDEF = 5 }, [1, 3]),
		["background.sellsword"]          = bg({ RES = 5, MATK = 10, RATK = 11, MDEF = 5, RDEF = 5 }, [2, 5]),
		["background.servant"]            = bg({ INI = 3 }, null, true),
		["background.shepherd"]           = bg({ FAT = 3, RES = 3, RATK = 6 }),
		["background.slave"]              = bg({}, null, true),
		["background.squire"]             = bg({ FAT = 6, RES = 12, MATK = 6, RATK = 7, MDEF = 2, RDEF = 2 }, [1, 3]),
		["background.swordmaster"]        = bg({ RES = 11, MATK = 12, MDEF = 6 }, [2, 5]),
		["background.tailor"]             = bg({ INI = 3 }, null, true),
		["background.thief"]              = bg({ RES = 3, INI = 11, MDEF = 5, RDEF = 5 }),
		["background.vagabond"]           = bg({ FAT = 12 }),
		["background.wildman"]            = bg({ HP = 11, FAT = 18, RES = 11, MATK = 3 }),
		["background.witchhunter"]        = bg({ RES = 11, RATK = 11 }, [1, 3]),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg({ INI = 10, MATK = 10, RATK = 5 }),
		["background.converted_cultist"]       = bg({ RES = 6 }),
		["background.crucified"]               = bg({ RES = 5, MATK = 10, RATK = 11, MDEF = 5, RDEF = 5 }, [2, 5]),
		["background.crusader"]                = bg({ HP = 10, FAT = 10, RES = 15, MATK = 10 }),
		["background.kings_guard"]             = bg({ HP = 10, FAT = 10, RES = 12, MATK = 10, MDEF = 5 }),
		["background.lindwurm_slayer"]         = bg({ HP = 5, FAT = 5, RES = 11, INI = 10, MATK = 8, RATK = 9, MDEF = 4 }, [1, 3]),
		["background.monk_turned_flagellant"]  = bg({ FAT = 6, RES = 12 }),
		["background.orc_slayer"]              = bg({ HP = 10, FAT = 10, RES = 15, MATK = 10 }),
		["background.pacified_flagellant"]     = bg({ FAT = 6, RES = 10 }),
		["background.regent_in_absentia"]      = bg({ RES = 8, MATK = 6 }),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg({ RES = 11, MATK = 12, MDEF = 6 }),
		["background.rf_renowned_swordmaster"] = bg({ FAT = 8, RES = 11, INI = 15, MATK = 12, MDEF = 6 }, [2, 5]),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg({ FAT = 4, RATK = 14, RDEF = 2 }, [1, 3]),
		["background.hackflows_atilliator"]        = bg({ RATK = 11 }),
		["background.hackflows_barkeep"]           = bg({ HP = 8, FAT = 4, MATK = 2, MDEF = 2 }),
		["background.hackflows_berserker"]         = bg({ HP = 12, FAT = 18, RES = 12, MATK = 4 }, [1, 3]),
		["background.hackflows_blacksmith"]        = bg({ HP = 4, FAT = 4, MATK = 2 }),
		["background.hackflows_bodyguard"]         = bg({ HP = 8, FAT = 5, RES = 5, MATK = 2, MDEF = 6, RDEF = 6 }, [1, 3]),
		["background.hackflows_bounty_hunter"]     = bg({ FAT = 3, RES = 3, INI = 9, MATK = 10, RATK = 8, MDEF = 3 }, [1, 3]),
		["background.hackflows_carpenter"]         = bg({ HP = 4, MATK = 3 }),
		["background.hackflows_cartographer"]      = bg({}, null, true),
		["background.hackflows_champion"]          = bg({ HP = 14, FAT = 11, RES = 10, MATK = 12, MDEF = 6, RDEF = 4 }, [3, 6]),
		["background.hackflows_cobbler"]           = bg({ MATK = 2 }),
		["background.hackflows_con_artist"]        = bg({ INI = 5, MATK = 4, RATK = 2, MDEF = 2, RDEF = 2 }),
		["background.hackflows_cook"]              = bg({ HP = 10 }, null, true),
		["background.hackflows_dissenter"]         = bg({ RES = 15 }),
		["background.hackflows_drifter"]           = bg({ FAT = 7, INI = 5, RDEF = 2 }),
		["background.hackflows_druid"]             = bg({ HP = 5, FAT = 3, RES = 6 }),
		["background.hackflows_falconer"]          = bg({ INI = 16, RATK = 9, RDEF = 4 }),
		["background.hackflows_fletcher"]          = bg({ INI = 8, RATK = 11 }),
		["background.hackflows_folk_hero"]         = bg({ HP = 14, FAT = 15, RES = 5, MATK = 12, MDEF = 4, RDEF = 2 }, [3, 6]),
		["background.hackflows_gardener"]          = bg({ FAT = 4, INI = 4 }),
		["background.hackflows_hangman"]           = bg({ HP = 4, RES = 4 }),
		["background.hackflows_herbalist"]         = bg({}, null, true),
		["background.hackflows_lancer"]            = bg({ FAT = 6, RES = 6, INI = 5, MATK = 10, MDEF = 3, RDEF = 2 }, [1, 3]),
		["background.hackflows_leper"]             = bg({ HP = 10, RES = 3 }, null, true),
		["background.hackflows_locksmith"]         = bg({ INI = 4 }),
		["background.hackflows_master_archer"]     = bg({ RES = 4, INI = 10, RATK = 18, RDEF = 6 }, [2, 5]),
		["background.hackflows_myrmidon"]          = bg({ HP = 4, FAT = 4, INI = 3, MATK = 5, RATK = 7, MDEF = 2, RDEF = 2 }, [1, 3]),
		["background.hackflows_outlander"]         = bg({ HP = 3, FAT = 5, RES = 5, INI = 10, MATK = 10, RATK = 6, MDEF = 2, RDEF = 2 }, [1, 3]),
		["background.hackflows_painter"]           = bg({ INI = 3 }, null, true),
		["background.hackflows_paladin_commander"] = bg({ HP = 15, FAT = 16, RES = 15, MATK = 12, MDEF = 6 }, [3, 6]),
		["background.hackflows_pirate"]            = bg({ FAT = 5, INI = 5, MATK = 5, MDEF = 3, RDEF = 4 }, [1, 3]),
		["background.hackflows_roofer"]            = bg({ HP = 2, FAT = 8, MDEF = 5 }),
		["background.hackflows_skirmisher"]        = bg({ FAT = 7, INI = 10, MATK = 5, RATK = 11, RDEF = 2 }),
		["background.hackflows_surgeon"]           = bg({ RES = 4, MATK = 4 }),
		["background.hackflows_torturer"]          = bg({ HP = 8, FAT = 3, MATK = 4 }),
		["background.hackflows_town_watchman"]     = bg({ FAT = 5, INI = 3, MATK = 5, RATK = 6 })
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
