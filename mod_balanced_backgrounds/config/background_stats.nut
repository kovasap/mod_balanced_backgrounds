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
//   4. `Notes`        : Concise flavor description shown in `BACKGROUND_STATS.md`.
//
// Every hireable Highborn/veteran (`PendingLevels != null`) shares its exact statline and
// flavor note with a thematic Lowborn twin — differing only in extra starting levels,
// starting gear, perk groups, and events.
//
// Whenever you edit this file or `params.nut`, regenerate `BACKGROUND_STATS.md` with:
//     python3 generate_background_stats.py
// =========================================================================================

local function bg( _aff, _pending = null, _allArounder = false, _notes = "" )
{
	if (typeof _pending == "string")
	{
		_notes = _pending;
		_pending = null;
	}
	else if (typeof _allArounder == "string")
	{
		_notes = _allArounder;
		_allArounder = false;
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
		IsAllArounder = _allArounder,
		Notes = _notes
	};
}

::BalancedBackgrounds.BackgroundStats <- {
	// -------------------------------------------------------------------------------------
	// ClassName Overrides (for subclasses sharing a parent `m.ID`, such as Nomad Ranged,
	// Indebted variants, Origin/Event variants, and Companions)
	// -------------------------------------------------------------------------------------
	ByClassName = {
		// Nomad (Ranged) shares `background.nomad` with melee Nomad (twin: Juggler)
		nomad_ranged_background              = bg({ RATK = 1, MDEF = 1, HP = -1, FAT = -1 }, [3, 4], "Agile skirmisher weaving past blows while loosing accurate throws and arrows"),

		// Indebted variants share `background.slave`
		slave_southern_background            = bg({ FAT = 1, INI = 2 }, "Nimble, tireless southern laborer"),
		slave_barbarian_background           = bg({ HP = 1, RES = 1, INI = 1 }, "Hardy, fierce northern captive"),

		// Origin / Event variants that keep their scenario/event starting level (`PendingLevels = null`)
		gladiator_origin_background          = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }, "Flashy arena fighter built for swift melee duels"),
		old_gladiator_background             = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }, "Aging pit fighter relying on technique and speed"),
		old_paladin_background               = bg({ RES = 2, MATK = 1, HP = -1, FAT = -1 }, "Aging oathbound zealot driven by iron faith and martial conviction"),

		// Starting Companions share `background.companion`
		companion_1h_background              = bg({}, null, true, "Dependable veteran companion with balanced stats"),
		companion_1h_southern_background     = bg({}, null, true, "Dependable veteran companion with balanced stats"),
		companion_2h_background              = bg({ HP = 1, MATK = 1 }, "Stout frontline companion swinging heavy weapons"),
		companion_2h_southern_background     = bg({ HP = 1, MATK = 1 }, "Stout frontline companion swinging heavy weapons"),
		companion_ranged_background          = bg({ RATK = 1, INI = 1 }, "Quick-eyed ranged companion"),
		companion_ranged_southern_background = bg({ RATK = 1, INI = 1 }, "Quick-eyed ranged companion")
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
		["background.adventurous_noble"]  = bg({ RES = 1, MATK = 1, MDEF = 1, HP = -1, FAT = -1, RDEF = -2 }, [4, 5], "Dashing, poised duelist unused to harsh toil or arrow fire"),
		["background.anatomist"]          = bg({ RES = 2, RATK = 1, HP = -1, MDEF = -1 }, "Fearless, clinical hunter of horrors with steady ranged precision"),
		["background.apprentice"]         = bg({}, null, true, "Adaptable recruit with balanced potential across all attributes"),
		["background.assassin"]           = bg({ INI = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [4, 5], "Lightning-fast, fragile shadow killer striking before foes react"),
		["background.assassin_southern"]  = bg({ INI = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [4, 5], "Lightning-fast, fragile shadow killer striking before foes react"),
		["background.barbarian"]          = bg({ HP = 2, MATK = 1, RES = -1 }, [3, 4], "Tough-as-nails melee scrapper trading blows through sheer grit"),
		["background.bastard"]            = bg({ MATK = 2, RES = -1, MDEF = -1 }, [3, 4], "Fiercely aggressive household fighter with rough discipline and guard"),
		["background.beast_slayer"]       = bg({ FAT = 1, RES = 1, RATK = 1, MDEF = -1 }, [3, 4], "Fearless beast tracker built for long hunts and steady ranged fire"),
		["background.beggar"]             = bg({ INI = 1, MDEF = 1, RDEF = 1 }, "Dodgy street survivor used to ducking blows and stones"),
		["background.bowyer"]             = bg({ RATK = 2, RES = -1 }, "Master bow-maker with a sharp eye but timid nerves"),
		["background.brawler"]            = bg({ HP = 2, MATK = 1, RES = -1 }, "Tough-as-nails melee scrapper trading blows through sheer grit"),
		["background.butcher"]            = bg({ RES = 1, MATK = 2, MDEF = -2 }, "Cold-blooded heavy chopper delivering lethal strikes with zero guard"),
		["background.caravan_hand"]       = bg({ HP = 1, FAT = 1, RES = 1 }, "Sturdy road escort used to long marches and ambushes"),
		["background.cripple"]            = bg({ MATK = 2, MDEF = 1, HP = -2, FAT = -1, INI = -1 }, "Peerless blade mastery trapped in an aging or broken body"),
		["background.cultist"]            = bg({ RES = 2, HP = 1, INI = -1 }, "Fanatical, pain-hardened Davkul devotee"),
		["background.daytaler"]           = bg({}, null, true, "Adaptable recruit with balanced potential across all attributes"),
		["background.deserter"]           = bg({ MATK = 1, MDEF = 1, RES = -2 }, "Drilled soldier who breaks easily under pressure"),
		["background.disowned_noble"]     = bg({ MATK = 2, FAT = -1, RES = -1 }, [3, 4], "Pampered, slick bladesman relying on sharp strikes over endurance"),
		["background.eunuch"]             = bg({ MDEF = 1, FAT = 1, RDEF = 1 }, "Composed palace guard skilled at defense and endurance"),
		["background.executioner"]        = bg({ RES = 1, MATK = 2, MDEF = -2 }, [3, 4], "Cold-blooded heavy chopper delivering lethal strikes with zero guard"),
		["background.farmhand"]           = bg({ HP = 1, FAT = 2, INI = -1 }, "Tireless, sturdy field laborer built for heavy gear"),
		["background.fisherman"]          = bg({ FAT = 1, MATK = 1 }, "Hard-working coastal fighter swinging heavy tools and weapons all day"),
		["background.flagellant"]         = bg({ RES = 2, MATK = 1, HP = -1, FAT = -1 }, "Fanatical zealot driven by iron faith and relentless melee conviction"),
		["background.gambler"]            = bg({ RES = 1, INI = 2 }, "Quick-witted risk-taker with cool nerves"),
		["background.gladiator"]          = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }, [4, 5], "Arena-hardened duelist relying on lethal speed and footwork"),
		["background.gravedigger"]        = bg({ FAT = 2, RES = 1, INI = -1 }, "Plodding, tireless laborer unfazed by the dead"),
		["background.graverobber"]        = bg({ MATK = 1, RDEF = 1 }, "Wiry tomb raider fighting dirty while keeping low under fire"),
		["background.hedge_knight"]       = bg({ HP = 1, FAT = 2, MATK = 1, RES = -1, INI = -2 }, [4, 5], "Heavy-handed powerhouse of immense stamina, slow and unruly"),
		["background.historian"]          = bg({ RES = 1, MDEF = 1, HP = -1, FAT = -1 }, "Cautious, composed scholar unsuited to physical strain"),
		["background.houndmaster"]        = bg({ FAT = 1, RES = 1, RATK = 1, MDEF = -1 }, "Fearless beast tracker built for long hunts and steady ranged fire"),
		["background.hunter"]             = bg({ RATK = 2, INI = 1, HP = -1, MDEF = -1 }, [3, 4], "Dead-eye woodsman with swift draw and light frame"),
		["background.juggler"]            = bg({ RATK = 1, MDEF = 1, HP = -1, FAT = -1 }, "Agile skirmisher weaving past blows while loosing accurate throws and arrows"),
		["background.killer_on_the_run"]  = bg({ INI = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, "Lightning-fast, fragile shadow killer striking before foes react"),
		["background.lumberjack"]         = bg({ HP = 1, FAT = 2, MATK = 1, RES = -1, INI = -2 }, "Heavy-handed powerhouse of immense stamina, slow and unruly"),
		["background.manhunter"]          = bg({ MATK = 1, MDEF = 1, HP = -1, FAT = -1, INI = -1 }, "Hardened veteran fighter with disciplined technique over raw vigor"),
		["background.mason"]              = bg({ HP = 1, FAT = 1, MDEF = 1 }, "Rock-solid stoneworker built like a fortress wall"),
		["background.messenger"]          = bg({ FAT = 2, RDEF = 1, MATK = -1 }, "Long-distance runner dodging arrows on the road"),
		["background.militia"]            = bg({ MATK = 1, RATK = 1, MDEF = 1, HP = -1, FAT = -1, RES = -1 }, "Versatile fighter trained in blade, shield, and bow"),
		["background.miller"]             = bg({ HP = 2, FAT = 1, INI = -1 }, "Broad-shouldered flour-hauler with lumbering strength"),
		["background.miner"]              = bg({ HP = 2, RES = 1, FAT = -1 }, "Iron-nerved tunnel delver with soot-shortened breath"),
		["background.minstrel"]           = bg({ RES = 1, MATK = 1, MDEF = 1, HP = -1, FAT = -1, RDEF = -2 }, "Dashing, poised duelist unused to harsh toil or arrow fire"),
		["background.monk"]               = bg({ RES = 2 }, "Serene, steadfast ascetic of unwavering resolve"),
		["background.nomad"]              = bg({ MATK = 1, MDEF = 1, RDEF = 1, HP = -1, RES = -1 }, [3, 4], "Wiry wanderer adept at dodging blade and arrow"),
		["background.paladin"]            = bg({ RES = 2, MATK = 1, HP = -1, FAT = -1 }, [4, 5], "Fanatical zealot driven by iron faith and relentless melee conviction"),
		["background.peddler"]            = bg({ MDEF = 2, RDEF = 1, MATK = -2 }, "Slippery merchant adept at staying alive, awful in a fight"),
		["background.pimp"]               = bg({ MATK = 2, FAT = -1, RES = -1 }, "Pampered, slick bladesman relying on sharp strikes over endurance"),
		["background.poacher"]            = bg({ RATK = 2, INI = 1, HP = -1, MDEF = -1 }, "Dead-eye woodsman with swift draw and light frame"),
		["background.raider"]             = bg({ FAT = 1, MATK = 1 }, [3, 4], "Hard-working coastal fighter swinging heavy tools and weapons all day"),
		["background.ratcatcher"]         = bg({ INI = 2, RDEF = 1 }, "Twitchy, evasive sewer hunter with lightning reflexes"),
		["background.refugee"]            = bg({ FAT = 2, INI = 1, RES = -1 }, "Hardened runaway with strong legs and frayed nerves"),
		["background.retired_soldier"]    = bg({ MATK = 1, MDEF = 1, HP = -1, FAT = -1, INI = -1 }, [3, 4], "Hardened veteran fighter with disciplined technique over raw vigor"),
		["background.sellsword"]          = bg({ MATK = 1, RATK = 1, MDEF = 1, HP = -1, FAT = -1, RES = -1 }, [4, 5], "Versatile fighter trained in blade, shield, and bow"),
		["background.servant"]            = bg({ MATK = 2, RES = -1, MDEF = -1 }, "Fiercely aggressive household fighter with rough discipline and guard"),
		["background.shepherd"]           = bg({ HP = 1, RATK = 1 }, "Hardy hill-walking herder handy with a sling"),
		["background.slave"]              = bg({ MATK = 1, MDEF = 1, INI = 1, FAT = -1, RES = -1, HP = -1 }, "Arena-hardened duelist relying on lethal speed and footwork"),
		["background.squire"]             = bg({}, [3, 4], true, "Adaptable recruit with balanced potential across all attributes"),
		["background.swordmaster"]        = bg({ MATK = 2, MDEF = 1, HP = -2, FAT = -1, INI = -1 }, [4, 5], "Peerless blade mastery trapped in an aging or broken body"),
		["background.tailor"]             = bg({ FAT = 1, RATK = 1 }, "Patient, steady-handed craftsperson with enduring precision"),
		["background.thief"]              = bg({ INI = 1, MDEF = 2, HP = -1, FAT = -1, MATK = -1 }, "Slippery cutpurse nearly untouchable in melee"),
		["background.vagabond"]           = bg({ MATK = 1, MDEF = 1, RDEF = 1, HP = -1, RES = -1 }, "Wiry wanderer adept at dodging blade and arrow"),
		["background.wildman"]            = bg({ HP = 2, FAT = 2, RES = 1, MDEF = -1, RDEF = -2 }, "Untamed powerhouse of monstrous vitality and zero guard"),
		["background.witchhunter"]        = bg({ RES = 2, RATK = 1, HP = -1, MDEF = -1 }, [3, 4], "Fearless, clinical hunter of horrors with steady ranged precision"),

		// =================================================================================
		// VANILLA EVENT & SPECIAL BACKGROUNDS
		// =================================================================================
		["background.belly_dancer"]            = bg({ INI = 2, MATK = 1 }, "Graceful, razor-quick dancer deadly with light blades"),
		["background.converted_cultist"]       = bg({ RES = 2, HP = 1, INI = -1 }, "Newly indoctrinated zealot hardened in body and faith"),
		["background.crucified"]               = bg({ RES = 2, MATK = 1, MDEF = 1, HP = -2, FAT = -1 }, [4, 5], "Shattered, fanatical crusader with unyielding skill"),
		["background.crusader"]                = bg({ HP = 1, RES = 2, MATK = 1, INI = -2, FAT = -1, RDEF = -1 }, "Holy knight of towering faith and relentless strikes"),
		["background.kings_guard"]             = bg({ HP = 1, FAT = 1, MATK = 1, MDEF = 1, INI = -2, RES = -1, RDEF = -2 }, "Elite royal bodyguard forged for heavy melee combat"),
		["background.lindwurm_slayer"]         = bg({ RES = 1, INI = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1, RDEF = -1 }, [3, 4], "Daring dragon-hunter versatile in every weapon"),
		["background.monk_turned_flagellant"]  = bg({ RES = 2, FAT = 1, HP = -1 }, "Broken ascetic channeling faith into raw endurance"),
		["background.orc_slayer"]              = bg({ HP = 1, FAT = 1, RES = 1, MATK = 1, INI = -2, MDEF = -1, RDEF = -1 }, "Grim greenskin-hunter built for brutal slugfests"),
		["background.pacified_flagellant"]     = bg({ RES = 2, FAT = 1, MATK = -1 }, "Calmed penitent retaining iron willpower and stamina"),
		["background.regent_in_absentia"]      = bg({ RES = 1, MATK = 1, FAT = -1 }, "Commanding noble officer with crisp martial training"),

		// =================================================================================
		// REFORGED BACKGROUNDS
		// =================================================================================
		["background.rf_old_swordmaster"]      = bg({ MATK = 2, MDEF = 1, HP = -2, FAT = -1, INI = -1 }, "Aging master duelist with supreme technique"),
		["background.rf_renowned_swordmaster"] = bg({ MATK = 2, MDEF = 1, INI = 1, HP = -2, FAT = -2, RDEF = -1 }, [4, 5], "Legendary swift duelist of unmatched blade artistry"),

		// =================================================================================
		// MORE BACKGROUNDS & EVENTS (XBE) BACKGROUNDS (36 — Alphabetical)
		// =================================================================================
		["background.hackflows_arbalester"]        = bg({ RATK = 2, RDEF = 1, HP = -1, INI = -1 }, [3, 4], "Disciplined crossbow specialist trading shots from cover"),
		["background.hackflows_atilliator"]        = bg({ RATK = 2, RDEF = 1, HP = -1, INI = -1 }, "Disciplined crossbow specialist trading shots from cover"),
		["background.hackflows_barkeep"]           = bg({ HP = 2, MDEF = 1, INI = -1 }, "Stout protector built to weather brawls and hold the door"),
		["background.hackflows_berserker"]         = bg({ HP = 2, FAT = 1, MATK = 1, MDEF = -1 }, [3, 4], "Raw-strength powerhouse shrugging off wounds in heavy melee"),
		["background.hackflows_blacksmith"]        = bg({ HP = 2, FAT = 1, MATK = 1, MDEF = -1 }, "Raw-strength powerhouse shrugging off wounds in heavy melee"),
		["background.hackflows_bodyguard"]         = bg({ HP = 2, MDEF = 1, INI = -1 }, [3, 4], "Stout protector built to weather brawls and hold the door"),
		["background.hackflows_bounty_hunter"]     = bg({ INI = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1 }, [3, 4], "Quick-draw hunter-tracker lethal up close or at range"),
		["background.hackflows_carpenter"]         = bg({ HP = 2, RES = 1, MATK = 1, INI = -1, MDEF = -2, RDEF = -1 }, "Stout-hearted commoner giant charging headlong without a guard"),
		["background.hackflows_cartographer"]      = bg({ RDEF = 2, INI = 1, RES = 1, HP = -1 }, "Keen-eyed scout reading terrain to avoid enemy fire"),
		["background.hackflows_champion"]          = bg({ HP = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -1, RES = -1 }, [5, 6], "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_cobbler"]           = bg({ FAT = 2, MDEF = 1, RES = -1 }, "Tireless tradesman light on their feet but wary of battle"),
		["background.hackflows_con_artist"]        = bg({ MATK = 2, INI = 1, HP = -1, MDEF = -1 }, "Aggressive quick-striker lunging first with ruthless accuracy"),
		["background.hackflows_cook"]              = bg({ HP = 2, INI = 1, RES = -1 }, "Hearty, quick-handed camp cook who dislikes real danger"),
		["background.hackflows_dissenter"]         = bg({ INI = 1, MATK = 1, RES = 1, HP = -1, FAT = -1 }, "Bold, defiant fighter relying on speed and nerve"),
		["background.hackflows_drifter"]           = bg({ INI = 1, MATK = 1 }, "Agile, opportunistic fighter darting in for fast strikes"),
		["background.hackflows_druid"]             = bg({ HP = 1, RES = 2, MATK = -1 }, "Wilderness mystic of deep vitality and unshakable spirit"),
		["background.hackflows_falconer"]          = bg({ INI = 1, MATK = 1, RATK = 1, HP = -1, FAT = -1 }, "Quick-draw hunter-tracker lethal up close or at range"),
		["background.hackflows_fletcher"]          = bg({ RATK = 2, RDEF = 1, INI = 1, HP = -2, MDEF = -1 }, "Peerless longbow specialist dueling archers at range"),
		["background.hackflows_folk_hero"]         = bg({ HP = 2, RES = 1, MATK = 1, INI = -1, MDEF = -2, RDEF = -1 }, [5, 6], "Stout-hearted commoner giant charging headlong without a guard"),
		["background.hackflows_gardener"]          = bg({ HP = 1, RDEF = 1 }, "Hardy outdoor tender used to rough weather and taking cover"),
		["background.hackflows_hangman"]           = bg({ RES = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -2 }, "Grim, iron-willed authority anchoring the line through sheer nerve"),
		["background.hackflows_herbalist"]         = bg({ RES = 1, RDEF = 1 }, "Composed wilderness gatherer calm under ambush"),
		["background.hackflows_lancer"]            = bg({ MATK = 2, INI = 1, HP = -1, MDEF = -1 }, [3, 4], "Aggressive quick-striker lunging first with ruthless accuracy"),
		["background.hackflows_leper"]             = bg({ HP = 2, RES = 2, FAT = -2 }, "Numb, fearless outcast impervious to pain and panic"),
		["background.hackflows_locksmith"]         = bg({ INI = 2, MDEF = 1 }, "Deft, quick-fingered craftsman slipping past grabs"),
		["background.hackflows_master_archer"]     = bg({ RATK = 2, RDEF = 1, INI = 1, HP = -2, MDEF = -1 }, [4, 5], "Peerless longbow specialist dueling archers at range"),
		["background.hackflows_myrmidon"]          = bg({ HP = 1, MATK = 1, RATK = 1, RES = -2, MDEF = -1 }, [3, 4], "Hardy spear-and-javelin skirmisher with volatile morale"),
		["background.hackflows_outlander"]         = bg({ INI = 1, MATK = 1, RES = 1, HP = -1, FAT = -1 }, [3, 4], "Bold, defiant fighter relying on speed and nerve"),
		["background.hackflows_painter"]           = bg({ INI = 2, RATK = 1 }, "Keen-eyed, nimble artist with swift precision"),
		["background.hackflows_paladin_commander"] = bg({ RES = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -2 }, [5, 6], "Grim, iron-willed authority anchoring the line through sheer nerve"),
		["background.hackflows_pirate"]            = bg({ INI = 1, MATK = 1 }, [3, 4], "Agile, opportunistic fighter darting in for fast strikes"),
		["background.hackflows_roofer"]            = bg({ FAT = 1, MDEF = 2, HP = -1, INI = -1, MATK = -1 }, "Sure-footed acrobat with uncanny balance and dodge"),
		["background.hackflows_skirmisher"]        = bg({ HP = 1, MATK = 1, RATK = 1, RES = -2, MDEF = -1 }, "Hardy spear-and-javelin skirmisher with volatile morale"),
		["background.hackflows_surgeon"]           = bg({ MATK = 1, RES = 1, FAT = -1 }, "Cool-headed battlefield sawbones with precise bladework"),
		["background.hackflows_torturer"]          = bg({ HP = 2, MATK = 1, MDEF = 1, INI = -2, FAT = -1, RES = -1 }, "Towering melee brute dominating close-quarters exchanges"),
		["background.hackflows_town_watchman"]     = bg({ MATK = 1, RATK = 1, RES = -1 }, "City levy trained in halberd and crossbow, timid in real war")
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
