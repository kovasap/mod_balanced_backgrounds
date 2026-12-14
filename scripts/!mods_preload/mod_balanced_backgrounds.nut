// =========================================================================================
// Balanced Backgrounds - Mod Preload & Hook Loader
// =========================================================================================
// Registers the mod, integrates with MSU when available, and provides a unified hooking API
// supporting Modern Hooks (::Hooks, used by Reforged and Hardened) as well as legacy
// mod_hooks.
//
// Queues late after MSU, Modular Vanilla, Dynamic Perks, Reforged, Hardened, and More
// Backgrounds & Events (XBE) so our Favored/Disfavored stat spreads, guaranteed+random
// talent stars, Highborn pending level-ups, BrosHired-scaled signing costs, lowborn daily
// wages, Hardened cart-slot reversion, and Keep it Simple perk rework apply cleanly on top.
// =========================================================================================

::BalancedBackgrounds <- {
	ID = "mod_balanced_backgrounds",
	Version = "5.0.0",
	Name = "Balanced Backgrounds",
	GitHubURL = "https://github.com/kovasap/mod_balanced_backgrounds",

	// Re-entrancy counters used when wrapping inherited background and scenario methods so
	// fallback affinity inspection and Day-1 scenario spawns behave predictably.
	Temp = {
		AttrOverrideDepth = 0,
		ScenarioSpawnDepth = 0
	}
};

local loadOrder = [
	">mod_msu",
	">mod_modular_vanilla",
	">mod_dynamic_perks",
	">mod_reforged",
	">mod_hardened",
	">mod_backgrounds_and_events",
	">mod_clever_recruiter"
];

// Register frontend CSS and JS hooks for the Town Hire Screen ("Include Equipment" &
// "Bros Hired" counter), Background Attribute Ranges tooltip, and Character Screen
// (red X/XX negative talent icons & "Endgame Potential" toggle).
local function registerUI()
{
	local cssFiles = [
		"ui/mods/mod_balanced_backgrounds/css/hire_dialog_module.css",
		"ui/mods/mod_balanced_backgrounds/css/negative_talent.css",
		"ui/mods/mod_balanced_backgrounds/css/background_tooltip.css"
	];
	local jsFiles = [
		"ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js",
		"ui/mods/mod_balanced_backgrounds/js/negative_talent.js",
		"ui/mods/mod_balanced_backgrounds/js/background_tooltip.js"
	];

	if ("Hooks" in ::getroottable())
	{
		foreach (path in cssFiles)
		{
			::Hooks.registerCSS(path);
		}
		foreach (path in jsFiles)
		{
			::Hooks.registerJS(path);
		}
	}
	else
	{
		foreach (path in cssFiles)
		{
			::mods_registerCSS(path);
		}
		foreach (path in jsFiles)
		{
			::mods_registerJS(path);
		}
	}
}

// Entrypoint executed once all upstream overhaul/background mods have registered their scripts.
local function loadModFiles()
{
	if ("MSU" in ::getroottable())
	{
		::BalancedBackgrounds.Mod <- ::MSU.Class.Mod(::BalancedBackgrounds.ID, ::BalancedBackgrounds.Version, ::BalancedBackgrounds.Name);
		::BalancedBackgrounds.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, ::BalancedBackgrounds.GitHubURL);
		::BalancedBackgrounds.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);
	}

	::include("mod_balanced_backgrounds/config/params");
	::include("mod_balanced_backgrounds/config/background_stats");
	::include("mod_balanced_backgrounds/config/economy");
	::include("mod_balanced_backgrounds/hooks/skills/backgrounds/character_background");
	::include("mod_balanced_backgrounds/hooks/skills/traits/cultist_traits");
	::include("mod_balanced_backgrounds/hooks/entity/tactical/player");
	::include("mod_balanced_backgrounds/hooks/scenarios/world/starting_scenario");
	::include("mod_balanced_backgrounds/hooks/ui/global/data_helper");
	::include("mod_balanced_backgrounds/hooks/ui/screens/world/modules/world_town_screen/town_hire_dialog_module");
	::include("mod_balanced_backgrounds/hooks/ui/screens/tooltip/tooltip_events");
	::include("mod_balanced_backgrounds/hooks/mods/mod_reforged/perk_groups");
	::include("mod_balanced_backgrounds/hooks/mods/mod_reforged/scenarios");
	::include("mod_balanced_backgrounds/hooks/mods/mod_hardened/asset_manager");
	::include("mod_balanced_backgrounds/hooks/mods/mod_hardened/perk_hd_keep_it_simple");

	registerUI();
}

if ("Hooks" in ::getroottable())
{
	::BalancedBackgrounds.HooksMod <- ::Hooks.register(::BalancedBackgrounds.ID, ::BalancedBackgrounds.Version, ::BalancedBackgrounds.Name);

	::BalancedBackgrounds.hasMod <- function( _modID )
	{
		return ::Hooks.hasMod(_modID);
	};

	::BalancedBackgrounds.hook <- function( _script, _fn )
	{
		::BalancedBackgrounds.HooksMod.hook(_script, _fn);
	};

	::BalancedBackgrounds.hookTree <- function( _script, _fn )
	{
		::BalancedBackgrounds.HooksMod.hookTree(_script, _fn);
	};

	::BalancedBackgrounds.HooksMod.queue(loadOrder, loadModFiles, ::Hooks.QueueBucket.Late);
}
else
{
	::mods_registerMod(::BalancedBackgrounds.ID, ::BalancedBackgrounds.Version, ::BalancedBackgrounds.Name);

	local function stripScriptsPrefix( _script )
	{
		return _script.find("scripts/") == 0 ? _script.slice(8) : _script;
	}

	local function applyLegacyHook( _target, _fn )
	{
		local proxy = {}.setdelegate({
			_get = function( _k )
			{
				return _target[_k];
			},
			_set = function( _k, _v )
			{
				if ((_k in _target) && typeof _target[_k] == "function" && typeof _v == "function")
				{
					local oldFn = _target[_k];
					local numParams = _v.getinfos().parameters.len();
					_target[_k] = numParams >= 2 ? _v(oldFn) : _v();
				}
				else
				{
					_target[_k] = _v;
				}
			},
			_newslot = function( _k, _v )
			{
				_target[_k] <- _v;
			}
		});
		_fn(proxy);
	}

	::BalancedBackgrounds.hasMod <- function( _modID )
	{
		return ::mods_getRegisteredMod(_modID) != null;
	};

	::BalancedBackgrounds.hook <- function( _script, _fn )
	{
		::mods_hookExactClass(stripScriptsPrefix(_script), function( _o )
		{
			applyLegacyHook(_o, _fn);
		});
	};

	::BalancedBackgrounds.hookTree <- function( _script, _fn )
	{
		::mods_hookBaseClass(stripScriptsPrefix(_script), function( _o )
		{
			while (!("ClassName" in _o) && _o.SuperName != null)
			{
				_o = _o[_o.SuperName];
			}
			applyLegacyHook(_o, _fn);
		});
	};

	::mods_queue(::BalancedBackgrounds.ID, ">mod_msu, >mod_modular_vanilla, >mod_dynamic_perks, >mod_reforged, >mod_hardened, >mod_backgrounds_and_events", loadModFiles);
}
