// =========================================================================================
// Balanced Backgrounds - Per-Background Favored Stat Profiles & Pending Level Tiers
// =========================================================================================
// Stat Point Budget Rules (max 7 points per background):
//   - Primary   (4 pts each): MAtk, MDef
//   - Secondary (2 pts each): Fat, Res, RAtk
//   - Tertiary  (1 pt  each): HP, Ini, RDef
//
// Constraints:
//   - Max budget of 7 points per background.
//   - Cannot favor ALL stats of any single tier (max 1 Primary, max 2 Secondary, max 2 Tertiary).
//   - Every background uses one of the 33 maximal non-dominated profiles (`4+2+1 = 7`,
//     `4+1+1 = 6`, or `2+2+1+1 = 6`), guaranteeing NO background is strictly better than another.
//   - Never disfavor stats (no X / XX).
//   - Never highly favor stats (only +1 star, no **).
//   - No All-Arounder backgrounds; every background has favored stats plus random talent
//     stars rolled on top.
//   - Highborn & veteran combat backgrounds (`PendingLevels != null`) start with extra
//     pending level-ups instead of inflated Level-1 stats, sharing their stat profile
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
		nomad_ranged_background              = bg({ MDEF = 1, RATK = 1, INI = 1 }, [3, 4], "Agile skirmisher weaving past blows while loosing quick, accurate throws"),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Enduring, agile southern laborer hardened by scorching toil"),
		slave_barbarian_background           = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Hardy, fierce northern captive hardened by harsh wilds"),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg({ MATK = 1, HP = 1, INI = 1 }, "Flashy arena fighter built for swift, hardy melee duels"),
		old_gladiator_background             = bg({ MATK = 1, HP = 1, INI = 1 }, "Aging pit fighter relying on swift strikes and grit"),
		old_paladin_background               = bg({ MATK = 1, RES = 1, HP = 1 }, "Aging oathbound zealot driven by iron faith and martial conviction"),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg({ MDEF = 1, FAT = 1, HP = 1 }, "Dependable shield-bearing veteran built to hold the line"),
		companion_1h_southern_background     = bg({ MDEF = 1, FAT = 1, HP = 1 }, "Dependable shield-bearing veteran built to hold the line"),
		companion_2h_background              = bg({ MATK = 1, FAT = 1, HP = 1 }, "Stout frontline companion swinging heavy two-handed weapons"),
		companion_2h_southern_background     = bg({ MATK = 1, FAT = 1, HP = 1 }, "Stout frontline companion swinging heavy two-handed weapons"),
		companion_ranged_background          = bg({ FAT = 1, RATK = 1, HP = 1, INI = 1 }, "Quick-eyed ranged companion built for sustained volleys"),
		companion_ranged_southern_background = bg({ FAT = 1, RATK = 1, HP = 1, INI = 1 }, "Quick-eyed ranged companion built for sustained volleys")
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
		["background.adventurous_noble"]  = bg({ MATK = 1, RES = 1, INI = 1 }, [4, 5], "Dashing noble swordsman fighting with poise, speed, and courage"),
		["background.anatomist"]          = bg({ RES = 1, RATK = 1, HP = 1, RDEF = 1 }, "Fearless, clinical scholar steady under dark magic and arrow fire"),
		["background.apprentice"]         = bg({ MDEF = 1, FAT = 1, HP = 1 }, "Eager trainee drilled in shieldwork and carrying heavy gear"),
		["background.assassin"]           = bg({ MATK = 1, INI = 1, RDEF = 1 }, [4, 5], "Lightning-fast shadow killer slipping past ranged fire"),
		["background.assassin_southern"]  = bg({ MATK = 1, INI = 1, RDEF = 1 }, [4, 5], "Lightning-fast shadow killer slipping past ranged fire"),
		["background.barbarian"]          = bg({ MATK = 1, HP = 1, INI = 1 }, [3, 4], "Tough-as-nails melee scrapper rushing headlong into brawls"),
		["background.bastard"]            = bg({ MATK = 1, FAT = 1, INI = 1 }, [3, 4], "Fiercely aggressive household fighter lunging fast with heavy blades"),
		["background.beast_slayer"]       = bg({ FAT = 1, RATK = 1, HP = 1, INI = 1 }, [3, 4], "Hardy, swift beast tracker built for long hunts and steady fire"),
		["background.beggar"]             = bg({ MDEF = 1, INI = 1, RDEF = 1 }, "Dodgy street survivor used to ducking blows and stones"),
		["background.bowyer"]             = bg({ RES = 1, RATK = 1, HP = 1, INI = 1 }, "Steady-nerved bow-maker with crisp, quick ranged draw"),
		["background.brawler"]            = bg({ MATK = 1, HP = 1, INI = 1 }, "Tough-as-nails melee scrapper rushing headlong into brawls"),
		["background.butcher"]            = bg({ MATK = 1, RES = 1, HP = 1 }, "Cold-blooded, hardy chopper unfazed by gore and carnage"),
		["background.caravan_hand"]       = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Sturdy road escort used to long marches and sudden ambushes"),
		["background.cripple"]            = bg({ MATK = 1, INI = 1, RDEF = 1 }, "Cunning, low-profile scrapper relying on sharp timing and strikes"),
		["background.cultist"]            = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Fanatical, pain-hardened Davkul devotee marching through fire"),
		["background.daytaler"]           = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Hard-working commoner with well-rounded grit and endurance"),
		["background.deserter"]           = bg({ MDEF = 1, INI = 1, RDEF = 1 }, "Cautious former soldier skilled at staying alive and slipping away"),
		["background.disowned_noble"]     = bg({ MATK = 1, HP = 1, INI = 1 }, [3, 4], "Slick noble bladesman favoring quick footwork and sharp strikes"),
		["background.eunuch"]             = bg({ MDEF = 1, FAT = 1, RDEF = 1 }, "Composed palace guard skilled at enduring both blades and arrows"),
		["background.executioner"]        = bg({ MATK = 1, RES = 1, HP = 1 }, [3, 4], "Cold-blooded, hardy chopper unfazed by gore and carnage"),
		["background.farmhand"]           = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Tireless, sturdy field laborer built for heavy gear and hard slog"),
		["background.fisherman"]          = bg({ MATK = 1, FAT = 1, INI = 1 }, "Quick, hard-working coastal fighter swinging heavy tools all day"),
		["background.flagellant"]         = bg({ MATK = 1, RES = 1, HP = 1 }, "Fanatical, pain-hardened zealot driven by iron faith and fury"),
		["background.gambler"]            = bg({ MDEF = 1, RES = 1, INI = 1 }, "Quick-witted risk-taker with cool nerves and lucky footwork"),
		["background.gladiator"]          = bg({ MATK = 1, HP = 1, INI = 1 }, [4, 5], "Arena-hardened duelist relying on lethal speed and athletic grit"),
		["background.gravedigger"]        = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Stoic, tireless laborer unfazed by the dead and rough weather"),
		["background.graverobber"]        = bg({ MATK = 1, HP = 1, RDEF = 1 }, "Wiry tomb raider fighting dirty while keeping low under fire"),
		["background.hedge_knight"]       = bg({ MATK = 1, FAT = 1, HP = 1 }, [4, 5], "Heavy-handed powerhouse swinging massive weapons in full plate"),
		["background.historian"]          = bg({ MDEF = 1, RES = 1, INI = 1 }, "Cautious, quick-thinking scholar keeping a cool head behind a shield"),
		["background.houndmaster"]        = bg({ FAT = 1, RATK = 1, HP = 1, INI = 1 }, "Hardy, swift beast tracker built for long hunts and steady fire"),
		["background.hunter"]             = bg({ FAT = 1, RATK = 1, INI = 1, RDEF = 1 }, [3, 4], "Dead-eye woodsman with swift draw, endurance, and forest cover"),
		["background.juggler"]            = bg({ MDEF = 1, RATK = 1, INI = 1 }, "Agile skirmisher weaving past blows while loosing quick throws"),
		["background.killer_on_the_run"]  = bg({ MATK = 1, INI = 1, RDEF = 1 }, "Lightning-fast shadow killer slipping past ranged fire"),
		["background.lumberjack"]         = bg({ MATK = 1, FAT = 1, HP = 1 }, "Heavy-handed, sturdy woodsman swinging massive axes without tiring"),
		["background.manhunter"]          = bg({ MATK = 1, FAT = 1, RDEF = 1 }, "Hardened captor pushing through fire with relentless stamina"),
		["background.mason"]              = bg({ MDEF = 1, FAT = 1, HP = 1 }, "Rock-solid stoneworker holding the line like a fortress wall"),
		["background.messenger"]          = bg({ FAT = 1, RES = 1, INI = 1, RDEF = 1 }, "Long-distance courier braving ambushes and arrows on the road"),
		["background.militia"]            = bg({ MATK = 1, RATK = 1, HP = 1 }, "Hardy levy drilled in spear, halberd, and ranged fire"),
		["background.miller"]             = bg({ MDEF = 1, FAT = 1, HP = 1 }, "Broad-shouldered flour-hauler built tough to weather long brawls"),
		["background.miner"]              = bg({ MATK = 1, FAT = 1, HP = 1 }, "Hard-muscled pickaxe digger swinging heavy blows without tiring"),
		["background.minstrel"]           = bg({ MATK = 1, RES = 1, INI = 1 }, "Dashing, poised entertainer fighting with flair, speed, and nerve"),
		["background.monk"]               = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Serene, steadfast ascetic of unwavering resolve and endurance"),
		["background.nomad"]              = bg({ MDEF = 1, HP = 1, RDEF = 1 }, [3, 4], "Wiry desert wanderer adept at surviving blade and arrow alike"),
		["background.paladin"]            = bg({ MATK = 1, RES = 1, HP = 1 }, [4, 5], "Fanatical, pain-hardened zealot driven by iron faith and fury"),
		["background.peddler"]            = bg({ MDEF = 1, INI = 1, RDEF = 1 }, "Slippery merchant adept at ducking every blow and arrow"),
		["background.pimp"]               = bg({ MATK = 1, HP = 1, INI = 1 }, "Slick street bladesman relying on quick footwork and sharp strikes"),
		["background.poacher"]            = bg({ FAT = 1, RATK = 1, INI = 1, RDEF = 1 }, "Dead-eye woodsman with swift draw, endurance, and forest cover"),
		["background.raider"]             = bg({ MATK = 1, FAT = 1, INI = 1 }, [3, 4], "Quick, hard-working coastal fighter swinging heavy weapons all day"),
		["background.ratcatcher"]         = bg({ FAT = 1, RATK = 1, HP = 1, RDEF = 1 }, "Tough, evasive sewer hunter snapping steady shots from cover"),
		["background.refugee"]            = bg({ FAT = 1, RES = 1, INI = 1, RDEF = 1 }, "Hardened runaway with strong legs, survival nerve, and evasion"),
		["background.retired_soldier"]    = bg({ MATK = 1, FAT = 1, RDEF = 1 }, [3, 4], "Drilled line veteran marching tirelessly through blades and volleys"),
		["background.sellsword"]          = bg({ MATK = 1, RATK = 1, HP = 1 }, [4, 5], "Hardy, versatile mercenary skilled with blade, polearm, and crossbow"),
		["background.servant"]            = bg({ MATK = 1, FAT = 1, INI = 1 }, "Fiercely aggressive household fighter lunging fast with heavy weapons"),
		["background.shepherd"]           = bg({ MDEF = 1, RATK = 1, HP = 1 }, "Hardy hill-walking herder defending the flock with sling and crook"),
		["background.slave"]              = bg({ MATK = 1, HP = 1, INI = 1 }, "Arena-hardened duelist relying on lethal speed and athletic grit"),
		["background.squire"]             = bg({ MDEF = 1, FAT = 1, HP = 1 }, [3, 4], "Eager noble trainee drilled in shieldwork and carrying heavy gear"),
		["background.swordmaster"]        = bg({ MATK = 1, INI = 1, RDEF = 1 }, [4, 5], "Peerless swift bladesman reading blows before they land"),
		["background.tailor"]             = bg({ FAT = 1, RATK = 1, HP = 1, INI = 1 }, "Patient, steady-handed craftsperson with enduring nimble precision"),
		["background.thief"]              = bg({ MDEF = 1, HP = 1, INI = 1 }, "Slippery cutpurse weaving effortlessly through close melee"),
		["background.vagabond"]           = bg({ MDEF = 1, HP = 1, RDEF = 1 }, "Wiry wanderer adept at surviving blade and arrow alike"),
		["background.wildman"]            = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Untamed powerhouse of monstrous stamina, vigor, and raw fury"),
		["background.witchhunter"]        = bg({ RES = 1, RATK = 1, HP = 1, RDEF = 1 }, [3, 4], "Fearless, clinical hunter of horrors steady under fire"),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg({ MATK = 1, HP = 1, INI = 1 }, "Graceful, razor-quick dancer deadly with light blades"),
		["background.converted_cultist"]       = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Newly indoctrinated zealot hardened in body, stamina, and faith"),
		["background.crucified"]               = bg({ MATK = 1, RES = 1, RDEF = 1 }, [4, 5], "Shattered, fanatical crusader marching unyielding through fire"),
		["background.crusader"]                = bg({ MATK = 1, RES = 1, HP = 1 }, "Holy knight of towering faith, vigor, and relentless strikes"),
		["background.kings_guard"]             = bg({ MATK = 1, FAT = 1, HP = 1 }, "Elite royal bodyguard forged for heavy melee combat"),
		["background.lindwurm_slayer"]         = bg({ MATK = 1, RATK = 1, INI = 1 }, [3, 4], "Daring, quick-reacting dragon-hunter versatile in every weapon"),
		["background.monk_turned_flagellant"]  = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Broken ascetic channeling faith into raw endurance"),
		["background.orc_slayer"]              = bg({ MATK = 1, RES = 1, HP = 1 }, "Grim greenskin-hunter built for fearless frontline slugfests"),
		["background.pacified_flagellant"]     = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Calmed penitent retaining iron willpower and stamina"),
		["background.regent_in_absentia"]      = bg({ MATK = 1, RES = 1, INI = 1 }, "Commanding noble officer with crisp, poised martial training"),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg({ MATK = 1, INI = 1, RDEF = 1 }, "Aging master duelist with sharp timing and technique"),
		["background.rf_renowned_swordmaster"] = bg({ MATK = 1, INI = 1, RDEF = 1 }, [4, 5], "Legendary swift duelist of unmatched blade artistry"),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg({ MDEF = 1, RATK = 1, RDEF = 1 }, [3, 4], "Disciplined pavise crossbowman trading shots behind heavy cover"),
		["background.hackflows_atilliator"]        = bg({ MDEF = 1, RATK = 1, RDEF = 1 }, "Disciplined pavise crossbowman trading shots behind heavy cover"),
		["background.hackflows_barkeep"]           = bg({ MDEF = 1, RES = 1, HP = 1 }, "Stout, cool-headed protector built to weather brawls and hold the door"),
		["background.hackflows_berserker"]         = bg({ MATK = 1, FAT = 1, HP = 1 }, [3, 4], "Raw-strength powerhouse swinging heavy weapons relentlessly"),
		["background.hackflows_blacksmith"]        = bg({ MATK = 1, FAT = 1, HP = 1 }, "Raw-strength powerhouse swinging heavy weapons relentlessly"),
		["background.hackflows_bodyguard"]         = bg({ MDEF = 1, RES = 1, HP = 1 }, [3, 4], "Stout, cool-headed protector built to weather brawls and hold the door"),
		["background.hackflows_bounty_hunter"]     = bg({ MATK = 1, RATK = 1, INI = 1 }, [3, 4], "Quick-draw hunter-tracker lethal up close or at range"),
		["background.hackflows_carpenter"]         = bg({ MATK = 1, RES = 1, HP = 1 }, "Stout-hearted commoner giant charging boldly into melee"),
		["background.hackflows_cartographer"]      = bg({ MDEF = 1, RES = 1, RDEF = 1 }, "Keen-eyed scout reading terrain to avoid blows and enemy fire"),
		["background.hackflows_champion"]          = bg({ MATK = 1, HP = 1, INI = 1 }, [5, 6], "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_cobbler"]           = bg({ MDEF = 1, FAT = 1, INI = 1 }, "Tireless tradesman light on their feet in prolonged defense"),
		["background.hackflows_con_artist"]        = bg({ MATK = 1, HP = 1, INI = 1 }, "Aggressive quick-striker lunging first with ruthless accuracy"),
		["background.hackflows_cook"]              = bg({ FAT = 1, RES = 1, HP = 1, INI = 1 }, "Hearty, quick-handed camp cook built for long campaigns"),
		["background.hackflows_dissenter"]         = bg({ MATK = 1, RES = 1, INI = 1 }, "Bold, defiant fighter relying on speed and nerve"),
		["background.hackflows_drifter"]           = bg({ MATK = 1, HP = 1, INI = 1 }, "Agile, opportunistic fighter darting in for fast strikes"),
		["background.hackflows_druid"]             = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Wilderness mystic of deep vitality, stamina, and unshakable spirit"),
		["background.hackflows_falconer"]          = bg({ MATK = 1, RATK = 1, INI = 1 }, "Quick-draw hunter-tracker lethal up close or at range"),
		["background.hackflows_fletcher"]          = bg({ FAT = 1, RATK = 1, INI = 1, RDEF = 1 }, "Peerless longbow specialist dueling archers from afar"),
		["background.hackflows_folk_hero"]         = bg({ MATK = 1, RES = 1, HP = 1 }, [5, 6], "Stout-hearted commoner giant charging boldly into melee"),
		["background.hackflows_gardener"]          = bg({ FAT = 1, RES = 1, HP = 1, RDEF = 1 }, "Hardy outdoor tender used to rough weather and taking cover"),
		["background.hackflows_hangman"]           = bg({ MATK = 1, RES = 1, RDEF = 1 }, "Grim, iron-willed authority standing steady under fire"),
		["background.hackflows_herbalist"]         = bg({ MDEF = 1, RES = 1, RDEF = 1 }, "Composed wilderness gatherer calm and evasive under ambush"),
		["background.hackflows_lancer"]            = bg({ MATK = 1, HP = 1, INI = 1 }, [3, 4], "Aggressive quick-striker lunging first with ruthless accuracy"),
		["background.hackflows_leper"]             = bg({ MDEF = 1, RES = 1, HP = 1 }, "Numb, fearless outcast shrugging off blows and panic"),
		["background.hackflows_locksmith"]         = bg({ MDEF = 1, HP = 1, INI = 1 }, "Deft, quick-fingered craftsman slipping past grabs"),
		["background.hackflows_master_archer"]     = bg({ FAT = 1, RATK = 1, INI = 1, RDEF = 1 }, [4, 5], "Peerless longbow specialist dueling archers from afar"),
		["background.hackflows_myrmidon"]          = bg({ MATK = 1, RATK = 1, HP = 1 }, [3, 4], "Hardy spear-and-javelin skirmisher dangerous at any range"),
		["background.hackflows_outlander"]         = bg({ MATK = 1, RES = 1, INI = 1 }, [3, 4], "Bold, defiant fighter relying on speed and nerve"),
		["background.hackflows_painter"]           = bg({ RES = 1, RATK = 1, INI = 1, RDEF = 1 }, "Keen-eyed, nimble artist with composed ranged precision"),
		["background.hackflows_paladin_commander"] = bg({ MATK = 1, RES = 1, RDEF = 1 }, [5, 6], "Grim, iron-willed authority standing steady under fire"),
		["background.hackflows_pirate"]            = bg({ MATK = 1, HP = 1, INI = 1 }, [3, 4], "Agile, opportunistic fighter darting in for fast strikes"),
		["background.hackflows_roofer"]            = bg({ MDEF = 1, FAT = 1, INI = 1 }, "Sure-footed acrobat with uncanny balance and endurance"),
		["background.hackflows_skirmisher"]        = bg({ MATK = 1, RATK = 1, HP = 1 }, "Hardy spear-and-javelin skirmisher dangerous at any range"),
		["background.hackflows_surgeon"]           = bg({ MATK = 1, RES = 1, INI = 1 }, "Cool-headed battlefield sawbones with swift, precise bladework"),
		["background.hackflows_torturer"]          = bg({ MATK = 1, HP = 1, INI = 1 }, "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_town_watchman"]     = bg({ MATK = 1, RATK = 1, RDEF = 1 }, "City levy drilled in halberd, crossbow, and taking cover")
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
