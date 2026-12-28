// =========================================================================================
// Balanced Backgrounds - Per-Background Guaranteed Signature Stats & Pending Level Tiers
// =========================================================================================
// Signature + Random Completion System (max 7 points per rolled recruit):
//   - Primary   (4 pts each): MAtk, MDef
//   - Secondary (2 pts each): Fat, Res, RAtk
//   - Tertiary  (1 pt  each): HP, Ini, RDef
//
// Constraints:
//   - Each background defines 1 or 2 Guaranteed ("Signature") Favored Stats (1-6 pts;
//     never both Primaries). These are visible on the Hiring Screen before hiring.
//   - On recruit generation, the remaining points are randomly completed (uniformly) into
//     one of the 33 maximal valid 6- or 7-point profiles (`4+2+1 = 7`, `4+1+1 = 6`, or
//     `2+2+1+1 = 6`) that extends the signature without favoring all stats of any tier.
//   - Never disfavor stats (no X / XX), never highly favor stats (no **), no All-Arounders.
//   - Random bonus talent stars are rolled on top of the recruit's 3-4 favored stats.
//   - Highborn & veteran combat backgrounds (`PendingLevels != null`) start with extra
//     pending level-ups instead of inflated Level-1 stats, sharing their exact signature
//     with thematic Lowborn backgrounds.
//
// Whenever you edit this file or `params.nut`, regenerate `BACKGROUND_STATS.md` with:
//     python3 generate_background_stats.py
// =========================================================================================

local function bg( _aff, _pending = null, _notes = "" )
{
	if (typeof _pending == "string")
	{
		_notes = _pending;
		_pending = null;
	}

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
		IsAllArounder = false,
		Notes = _notes
	};
}

::BalancedBackgrounds.BackgroundStats <- {
	// -------------------------------------------------------------------------------------
	// ClassName Overrides (for subclasses sharing a parent `m.ID`, such as Nomad Ranged,
	// Indebted variants, Origin/Event variants, and Companions)
	// -------------------------------------------------------------------------------------
	ByClassName = {
		// Nomad (Ranged) shares `background.nomad` with melee Nomad
		nomad_ranged_background              = bg({ MDEF = 1, RATK = 1 }, [3, 4], "Desert skirmisher weaving past blows while loosing accurate throws"),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg({ FAT = 1, HP = 1 }, "Enduring, hardy southern captive hardened by scorching toil"),
		slave_barbarian_background           = bg({ FAT = 1, HP = 1 }, "Hardy, tireless northern captive forged in harsh wilds"),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg({ MATK = 1, HP = 1 }, "Flashy arena fighter built for gritty close-quarters duels"),
		old_gladiator_background             = bg({ MATK = 1, HP = 1 }, "Aging pit fighter relying on hard strikes and battle grit"),
		old_paladin_background               = bg({ MATK = 1, RES = 1 }, "Aging oathbound zealot driven by iron faith and martial conviction"),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg({ MDEF = 1, FAT = 1 }, "Dependable shield-bearing veteran built to hold the line"),
		companion_1h_southern_background     = bg({ MDEF = 1, FAT = 1 }, "Dependable shield-bearing veteran built to hold the line"),
		companion_2h_background              = bg({ MATK = 1, FAT = 1 }, "Stout frontline companion swinging heavy two-handed weapons"),
		companion_2h_southern_background     = bg({ MATK = 1, FAT = 1 }, "Stout frontline companion swinging heavy two-handed weapons"),
		companion_ranged_background          = bg({ FAT = 1, RATK = 1 }, "Quick-eyed ranged companion built for sustained volleys"),
		companion_ranged_southern_background = bg({ FAT = 1, RATK = 1 }, "Quick-eyed ranged companion built for sustained volleys")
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
		["background.adventurous_noble"]  = bg({ MATK = 1 }, [4, 5], "Dashing noble swordsman open to any frontline fighting style"),
		["background.anatomist"]          = bg({ RES = 1, RATK = 1 }, "Fearless, clinical scholar steady under dark magic and ranged fire"),
		["background.apprentice"]         = bg({ FAT = 1 }, "Eager, tireless trainee ready to grow into any company role"),
		["background.assassin"]           = bg({ MATK = 1, INI = 1 }, [4, 5], "Lightning-fast shadow killer striking before foes can react"),
		["background.assassin_southern"]  = bg({ MATK = 1, INI = 1 }, [4, 5], "Lightning-fast shadow killer striking before foes can react"),
		["background.barbarian"]          = bg({ MATK = 1, HP = 1 }, [3, 4], "Tough-as-nails northern scrapper thriving in brutal brawls"),
		["background.bastard"]            = bg({ MATK = 1 }, [3, 4], "Aggressive household fighter trained in lethal weaponwork"),
		["background.beast_slayer"]       = bg({ RATK = 1, HP = 1 }, [3, 4], "Hardy monster-tracker steady with bow, net, or hybrid gear"),
		["background.beggar"]             = bg({ RDEF = 1 }, "Low-profile street survivor — pure wildcard with 16 possible paths"),
		["background.bowyer"]             = bg({ RES = 1, RATK = 1 }, "Steady-nerved bow-maker built for calm, accurate ranged volleys"),
		["background.brawler"]            = bg({ MATK = 1, HP = 1 }, "Tough-as-nails tavern scrapper thriving in brutal brawls"),
		["background.butcher"]            = bg({ MATK = 1, RES = 1 }, "Cold-blooded chopper completely unfazed by gore and carnage"),
		["background.caravan_hand"]       = bg({ FAT = 1, HP = 1 }, "Sturdy road escort used to long marches and heavy packs"),
		["background.cripple"]            = bg({ INI = 1, RDEF = 1 }, "Wiry, low-profile survivor relying on quick reflexes and cover"),
		["background.cultist"]            = bg({ FAT = 1, RES = 1 }, "Fanatical, tireless Davkul devotee — pure non-Primary utility/banner"),
		["background.daytaler"]           = bg({ HP = 1 }, "Hearty everyday commoner — ultimate 16-build blank-slate wildcard"),
		["background.deserter"]           = bg({ MDEF = 1, RDEF = 1 }, "Cautious former soldier skilled at surviving blades and arrows alike"),
		["background.disowned_noble"]     = bg({ MATK = 1, INI = 1 }, [3, 4], "Slick noble bladesman favoring quick footwork and sharp strikes"),
		["background.eunuch"]             = bg({ MDEF = 1, RES = 1 }, "Composed palace guard standing firm under pressure"),
		["background.executioner"]        = bg({ MATK = 1, RES = 1 }, [3, 4], "Cold-blooded headsman completely unfazed by gore and carnage"),
		["background.farmhand"]           = bg({ FAT = 1, HP = 1 }, "Tireless, burly field laborer built for heavy loads and long fights"),
		["background.fisherman"]          = bg({ MATK = 1 }, "Hard-working coastal fighter handy with nets, spears, or heavy arms"),
		["background.flagellant"]         = bg({ MATK = 1, RES = 1 }, "Fanatical zealot driven forward by iron faith and fury"),
		["background.gambler"]            = bg({ RES = 1, INI = 1 }, "Quick-witted risk-taker with cool nerves and snappy timing"),
		["background.gladiator"]          = bg({ MATK = 1, HP = 1 }, [4, 5], "Arena-hardened duelist built for lethal, high-grit exchanges"),
		["background.gravedigger"]        = bg({ RES = 1, HP = 1 }, "Stoic, sturdy laborer unfazed by the dead and rough labor"),
		["background.graverobber"]        = bg({ MATK = 1, RDEF = 1 }, "Wiry tomb raider fighting dirty while keeping low under fire"),
		["background.hedge_knight"]       = bg({ MATK = 1, FAT = 1 }, [4, 5], "Heavy-handed powerhouse swinging massive weapons in full plate"),
		["background.historian"]          = bg({ RES = 1 }, "Composed scholar open to banner, support, or tactical hybrid roles"),
		["background.houndmaster"]        = bg({ RATK = 1, HP = 1 }, "Hardy pack-handler steady at range or backing up the line"),
		["background.hunter"]             = bg({ FAT = 1, RATK = 1 }, [3, 4], "Dead-eye woodsman built for sustained volleys and long hunts"),
		["background.juggler"]            = bg({ RATK = 1, INI = 1 }, "Nimble entertainer with quick hands for support, throws, or skirmishing"),
		["background.killer_on_the_run"]  = bg({ MATK = 1, INI = 1 }, "Lightning-fast killer striking first from the shadows"),
		["background.lumberjack"]         = bg({ MATK = 1, FAT = 1 }, "Heavy-handed woodsman swinging massive axes without tiring"),
		["background.manhunter"]          = bg({ MATK = 1, RDEF = 1 }, "Hardened captor pushing through ranged fire to run down targets"),
		["background.mason"]              = bg({ MDEF = 1, FAT = 1 }, "Rock-solid stoneworker holding the line in heavy gear"),
		["background.messenger"]          = bg({ FAT = 1, INI = 1 }, "Tireless long-distance runner built for speed and flanking"),
		["background.militia"]            = bg({ MATK = 1, RATK = 1 }, "Versatile town levy drilled in melee linework and ranged fire"),
		["background.miller"]             = bg({ MDEF = 1, FAT = 1 }, "Broad-shouldered flour-hauler holding firm through long brawls"),
		["background.miner"]              = bg({ MATK = 1, FAT = 1 }, "Hard-muscled pickaxe digger swinging heavy blows all day"),
		["background.minstrel"]           = bg({ FAT = 1, RES = 1 }, "Tireless, poised performer — pure non-Primary musician/banner/support"),
		["background.monk"]               = bg({ FAT = 1, RES = 1 }, "Serene, steadfast ascetic — pure non-Primary banner/support specialist"),
		["background.nomad"]              = bg({ MDEF = 1, HP = 1 }, [3, 4], "Wiry, resilient desert wanderer built to survive tough melees"),
		["background.paladin"]            = bg({ MATK = 1, RES = 1 }, [4, 5], "Oathbound zealot driven forward by iron faith and martial skill"),
		["background.peddler"]            = bg({ MDEF = 1 }, "Slippery merchant with a knack for staying alive in any role"),
		["background.pimp"]               = bg({ HP = 1, INI = 1 }, "Scrappy, quick-footed street operator adaptable to support or nimble fights"),
		["background.poacher"]            = bg({ FAT = 1, RATK = 1 }, "Enduring woodsman built for sustained archery and throwing"),
		["background.raider"]             = bg({ MATK = 1 }, [3, 4], "Fierce coastal reaver dangerous with any frontline weapon"),
		["background.ratcatcher"]         = bg({ RATK = 1, RDEF = 1 }, "Evasive sewer hunter snapping steady shots from cover"),
		["background.refugee"]            = bg({ FAT = 1, RDEF = 1 }, "Hardened runaway used to long marches and ducking stray arrows"),
		["background.retired_soldier"]    = bg({ MATK = 1, RDEF = 1 }, [3, 4], "Drilled line veteran marching steadily through enemy volleys"),
		["background.sellsword"]          = bg({ MATK = 1, RATK = 1 }, [4, 5], "Versatile mercenary veteran skilled with blade, polearm, and crossbow"),
		["background.servant"]            = bg({ INI = 1 }, "Nimble, attentive household hand — open 16-build agile wildcard"),
		["background.shepherd"]           = bg({ MDEF = 1, RATK = 1 }, "Watchful hill-walking herder defending the flock with sling and crook"),
		["background.slave"]              = bg({ MATK = 1, HP = 1 }, "Pit-hardened fighter relying on grit and lethal melee strikes"),
		["background.squire"]             = bg({ MDEF = 1, FAT = 1 }, [3, 4], "Noble trainee drilled in shieldwork and wearing heavy plate"),
		["background.swordmaster"]        = bg({ MATK = 1, INI = 1 }, [4, 5], "Peerless swift bladesman reading openings before foes move"),
		["background.tailor"]             = bg({ RATK = 1 }, "Steady-handed craftsperson — open ranged, hybrid, or utility wildcard"),
		["background.thief"]              = bg({ MDEF = 1, INI = 1 }, "Slippery cutpurse weaving effortlessly through close melee"),
		["background.vagabond"]           = bg({ MDEF = 1, HP = 1 }, "Hardy road wanderer built tough to weather rough ambushes"),
		["background.wildman"]            = bg({ FAT = 1, HP = 1 }, "Untamed powerhouse of monstrous stamina and raw physical vigor"),
		["background.witchhunter"]        = bg({ RES = 1, RATK = 1 }, [3, 4], "Fearless, clinical hunter of horrors steady with crossbow and bolt"),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg({ HP = 1, INI = 1 }, "Graceful, agile performer — nimble utility/entertainer or swift duelist"),
		["background.converted_cultist"]       = bg({ FAT = 1, RES = 1 }, "Newly indoctrinated zealot forged in endurance and unshakable faith"),
		["background.crucified"]               = bg({ MATK = 1, RDEF = 1 }, [4, 5], "Shattered, unyielding crusader marching relentlessly through fire"),
		["background.crusader"]                = bg({ MATK = 1, RES = 1 }, "Holy knight of towering faith and relentless frontline strikes"),
		["background.kings_guard"]             = bg({ MATK = 1, FAT = 1 }, "Elite royal bodyguard forged for heavy armor and massive weapons"),
		["background.lindwurm_slayer"]         = bg({ MATK = 1, RATK = 1 }, [3, 4], "Daring dragon-hunter versatile across melee and ranged arms"),
		["background.monk_turned_flagellant"]  = bg({ FAT = 1, RES = 1 }, "Broken ascetic channeling faith into raw stamina and resolve"),
		["background.orc_slayer"]              = bg({ MATK = 1, RES = 1 }, "Grim greenskin-hunter built for fearless frontline slugfests"),
		["background.pacified_flagellant"]     = bg({ FAT = 1, RES = 1 }, "Calmed penitent retaining iron willpower and endless stamina"),
		["background.regent_in_absentia"]      = bg({ MATK = 1 }, "Commanding noble officer with crisp martial training"),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg({ MATK = 1, INI = 1 }, "Aging master duelist with sharp timing and technique"),
		["background.rf_renowned_swordmaster"] = bg({ MATK = 1, INI = 1 }, [4, 5], "Legendary swift duelist of unmatched blade artistry"),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg({ MDEF = 1, RATK = 1 }, [3, 4], "Disciplined pavise crossbowman trading shots behind heavy cover"),
		["background.hackflows_atilliator"]        = bg({ MDEF = 1, RATK = 1 }, "Disciplined pavise crossbowman trading shots behind heavy cover"),
		["background.hackflows_barkeep"]           = bg({ MDEF = 1, RES = 1 }, "Cool-headed tavern protector built to weather brawls and hold the door"),
		["background.hackflows_berserker"]         = bg({ MATK = 1, FAT = 1 }, [3, 4], "Raw-strength powerhouse swinging heavy weapons relentlessly"),
		["background.hackflows_blacksmith"]        = bg({ MATK = 1, FAT = 1 }, "Raw-strength smith swinging heavy hammers without tiring"),
		["background.hackflows_bodyguard"]         = bg({ MDEF = 1, RES = 1 }, [3, 4], "Composed hired protector holding the line without flinching"),
		["background.hackflows_bounty_hunter"]     = bg({ MATK = 1, RATK = 1 }, [3, 4], "Versatile hunter-tracker lethal up close or at range"),
		["background.hackflows_carpenter"]         = bg({ MATK = 1, RES = 1 }, "Stout-hearted tradesman stepping boldly into melee"),
		["background.hackflows_cartographer"]      = bg({ RES = 1, RDEF = 1 }, "Keen-eyed scout reading terrain to stay calm and avoid enemy fire"),
		["background.hackflows_champion"]          = bg({ MATK = 1, HP = 1 }, [5, 6], "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_cobbler"]           = bg({ MDEF = 1, FAT = 1 }, "Tireless tradesman steady on their feet in prolonged defense"),
		["background.hackflows_con_artist"]        = bg({ MATK = 1, INI = 1 }, "Aggressive quick-striker lunging first with ruthless timing"),
		["background.hackflows_cook"]              = bg({ HP = 1, INI = 1 }, "Hearty, quick-handed camp cook adaptable to any company role"),
		["background.hackflows_dissenter"]         = bg({ MATK = 1 }, "Bold, defiant rebel dangerous in any frontline build"),
		["background.hackflows_drifter"]           = bg({ HP = 1, RDEF = 1 }, "Hardy road drifter skilled at surviving rough ambushes and fire"),
		["background.hackflows_druid"]             = bg({ FAT = 1, RES = 1 }, "Wilderness mystic of deep stamina and unshakable spirit"),
		["background.hackflows_falconer"]          = bg({ MATK = 1, RATK = 1 }, "Versatile hunter-tracker lethal up close or at range"),
		["background.hackflows_fletcher"]          = bg({ FAT = 1, RATK = 1 }, "Dedicated bowyer-archer built for sustained longbow volleys"),
		["background.hackflows_folk_hero"]         = bg({ MATK = 1, RES = 1 }, [5, 6], "Stout-hearted commoner champion charging fearlessly into melee"),
		["background.hackflows_gardener"]          = bg({ HP = 1, RDEF = 1 }, "Hardy outdoor tender used to rough weather and taking cover"),
		["background.hackflows_hangman"]           = bg({ MATK = 1, RDEF = 1 }, "Grim, cold-eyed authority advancing steadily under fire"),
		["background.hackflows_herbalist"]         = bg({ RES = 1, RDEF = 1 }, "Composed wilderness gatherer calm and evasive under ambush"),
		["background.hackflows_lancer"]            = bg({ MATK = 1, INI = 1 }, [3, 4], "Aggressive quick-striker lunging first with ruthless accuracy"),
		["background.hackflows_leper"]             = bg({ MDEF = 1, RES = 1 }, "Numb, fearless outcast shrugging off blows and panic"),
		["background.hackflows_locksmith"]         = bg({ MDEF = 1, INI = 1 }, "Deft, quick-fingered craftsman slipping past grabs"),
		["background.hackflows_master_archer"]     = bg({ FAT = 1, RATK = 1 }, [4, 5], "Peerless longbow specialist loosing relentless volleys"),
		["background.hackflows_myrmidon"]          = bg({ MATK = 1, RATK = 1 }, [3, 4], "Versatile spear-and-javelin skirmisher dangerous at any range"),
		["background.hackflows_outlander"]         = bg({ MATK = 1 }, [3, 4], "Bold, defiant fighter adaptable to any frontline weapon"),
		["background.hackflows_painter"]           = bg({ RATK = 1, INI = 1 }, "Keen-eyed, nimble artist with crisp ranged timing"),
		["background.hackflows_paladin_commander"] = bg({ MATK = 1, RDEF = 1 }, [5, 6], "Grim, battle-hardened commander advancing steadily under fire"),
		["background.hackflows_pirate"]            = bg({ MATK = 1, HP = 1 }, [3, 4], "Hard-bitten sea raider thriving in bloody close quarters"),
		["background.hackflows_roofer"]            = bg({ MDEF = 1, INI = 1 }, "Sure-footed acrobat with uncanny balance and reflexes"),
		["background.hackflows_skirmisher"]        = bg({ MATK = 1, RATK = 1 }, "Versatile spear-and-javelin skirmisher dangerous at any range"),
		["background.hackflows_surgeon"]           = bg({ RES = 1, INI = 1 }, "Cool-headed battlefield sawbones with swift, steady hands"),
		["background.hackflows_torturer"]          = bg({ MATK = 1, HP = 1 }, "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_town_watchman"]     = bg({ MDEF = 1, RDEF = 1 }, "City guard drilled in holding the line under blades and bolts")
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
