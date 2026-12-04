// =========================================================================================
// Balanced Backgrounds - Character Background Hooks
// =========================================================================================
// Hooks both the exact `character_background` base class and all background subclasses:
//   - Base class hooks:
//       * `onAdded` / `onDeserialize`: roll guaranteed pending level-ups for highborn
//         recruits (outside Day-1 Origin spawns) and remove Vanilla's hidden `DailyCost += 1`
//         bump and random `0.90..1.10` `DailyCostMult` variance.
//       * `onUpdate`: compute `DailyWage` purely from `BaseProperties` and talent stars
//         (preserving Avatar 0-wage rules, Manhunters unpaid Indebted rules, and flat
//         event wage modifiers).
//       * `adjustHiringCostBasedOnEquipment`: set stat+star-based `BaseHiringCost` and
//         20%-discounted equipped `HiringCost`.
//       * `BB_getBackgroundInfoTooltip` / `BB_stripObsoleteAttributeRangeEntries`:
//         reimplements the "Base Attribute Ranges for this Background" panel natively to
//         show each background's actual `[Min - Max]` ranges (highlighting boosted minimums
//         in green), Asymmetrical bro status, and highborn starting extra level-ups,
//         replacing both Reforged's built-in panel and any entries injected by the
//         standalone "Backgrounds and Attribute Ranges" mod if also loaded.
//   - Subclass tree hooks:
//       * `onChangeAttributes`: return `[BaseMin + MinBoost, UniformMax]` deltas for every
//         background. When `AttrOverrideDepth > 0`, calls through to the original method
//         so unlisted third-party backgrounds can derive fallback MinBoosts & Asymmetry.
//       * `getGenericTooltip` / `getTooltip`: strip obsolete attribute-range entries and
//         display our Background Ranges / Asymmetry panel across hiring and roster tooltips.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/skills/backgrounds/character_background", function( q )
{
	local attrIconList = [
		"ui/icons/health.png",
		"ui/icons/fatigue.png",
		"ui/icons/bravery.png",
		"ui/icons/initiative.png",
		"ui/icons/melee_skill.png",
		"ui/icons/ranged_skill.png",
		"ui/icons/melee_defense.png",
		"ui/icons/ranged_defense.png"
	];

	local rangeLabels = [
		"Hitpoints:",
		"Fatigue:",
		"Stamina:",
		"Resolve:",
		"Bravery:",
		"Initiative:",
		"Melee Skill:",
		"Ranged Skill:",
		"Melee Defense:",
		"Ranged Defense:"
	];

	local obsoletePhrases = [
		"Base Attribute Ranges",
		"Attribute Ranges",
		"attributePredictionHeader",
		"Cannot have talent",
		"cannot have talent",
		"Excluded talent",
		"Excluded Talent",
		"Talent exclusions",
		"Talent Exclusions"
	];

	// Strip BBCode `[...]` and HTML `<...>` tags so range detection works even when numbers
	// are individually colorized (e.g. `[color=...]45[/color] - [color=...]65[/color]`).
	local function stripMarkup( _str )
	{
		local out = "";
		local inBracket = false;
		local inAngle = false;
		local len = _str.len();

		for (local i = 0; i < len; ++i)
		{
			local ch = _str[i];

			if (ch == '[')
			{
				inBracket = true;
				continue;
			}
			else if (ch == ']' && inBracket)
			{
				inBracket = false;
				continue;
			}
			else if (ch == '<')
			{
				inAngle = true;
				continue;
			}
			else if (ch == '>' && inAngle)
			{
				inAngle = false;
				continue;
			}

			if (!inBracket && !inAngle)
			{
				out += ch.tochar();
			}
		}

		return out;
	}

	// Return true if `_str` contains a numeric min-max range pattern such as `45-65` or `0 - 8`.
	local function hasNumericRange( _str )
	{
		local plain = stripMarkup(_str);
		local len = plain.len();

		for (local i = 0; i < len; ++i)
		{
			local ch = plain[i];

			if (ch != '-' && ch != '~')
			{
				continue;
			}

			local l = i - 1;
			while (l >= 0 && plain[l] == ' ')
			{
				l--;
			}

			local r = i + 1;
			while (r < len && plain[r] == ' ')
			{
				r++;
			}

			if (l >= 0 && r < len && plain[l] >= '0' && plain[l] <= '9' && plain[r] >= '0' && plain[r] <= '9')
			{
				return true;
			}
		}

		return false;
	}

	// Build the 2-column HTML tooltip panel showing this background's `[Min - Max]` Base
	// Attribute Ranges (highlighting boosted minimums in green), Asymmetrical bro status,
	// and highborn starting extra level-ups when applicable.
	q.BB_getBackgroundInfoTooltip <- function( _hideRolledValues = true )
	{
		local p = ::BalancedBackgrounds.Params;
		local baseRanges = p.BaseAttrRanges;
		local boosts = ::BalancedBackgrounds.Economy.getMinBoostsForBackground(this);
		local hpOffset = ("HD_HitpointModifier" in this.m) ? this.m.HD_HitpointModifier : 0;
		local container = this.getContainer();
		local actor = (container != null) ? container.getActor() : null;
		local baseProps = (!_hideRolledValues && actor != null) ? actor.getBaseProperties() : null;

		local function fmtCell( _img, _attrKey )
		{
			local boost = boosts[_attrKey];
			local minVal = ::Math.min(baseRanges[_attrKey][1], baseRanges[_attrKey][0] + boost);
			local maxVal = baseRanges[_attrKey][1];

			if (_attrKey == "Hitpoints" && hpOffset != 0)
			{
				minVal += hpOffset;
				maxVal += hpOffset;
			}

			local rangeCls = boost > 0 ? "bb-range-boosted" : "bb-range-base";
			local rolledHtml = "";

			if (baseProps != null && (_attrKey in baseProps))
			{
				rolledHtml = format("<span class='bb-bg-rolled'>%i</span>", baseProps[_attrKey]);
			}

			return format("<span class='bb-bg-affinities-item'><img src='coui://%s'/>%s<span class='%s'>[%i - %i]</span></span>", _img, rolledHtml, rangeCls, minVal, maxVal);
		}

		local html = "<div class='bb-bg-affinities-header'>Base Attribute Ranges for this Background:</div>";
		html += "<div class='bb-bg-affinities-container'>";
		html += fmtCell("gfx/ui/icons/health.png", "Hitpoints");
		html += fmtCell("gfx/ui/icons/melee_skill.png", "MeleeSkill");
		html += fmtCell("gfx/ui/icons/fatigue.png", "Stamina");
		html += fmtCell("gfx/ui/icons/ranged_skill.png", "RangedSkill");
		html += fmtCell("gfx/ui/icons/bravery.png", "Bravery");
		html += fmtCell("gfx/ui/icons/melee_defense.png", "MeleeDefense");
		html += fmtCell("gfx/ui/icons/initiative.png", "Initiative");
		html += fmtCell("gfx/ui/icons/ranged_defense.png", "RangedDefense");
		html += "</div>";

		if (::BalancedBackgrounds.Economy.isAsymmetricalBackground(this))
		{
			html += "<div class='bb-bg-affinities-asym'><span class='bb-affinity-asym-tag'>Asymmetrical:</span> +1 paired talent star / red X &amp; Embrace Asymmetry perk</div>";
		}

		if (p.EnableHighbornPendingLevels && this.getID() != "background.companion")
		{
			local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(this);
			local pendingRange = entry != null ? entry.PendingLevels : null;

			if (entry == null && !this.isLowborn() && (this.isNoble() || this.m.DailyCost >= p.FallbackHighbornDailyCost || this.m.Level >= 2))
			{
				pendingRange = p.FallbackHighbornPendingRange;
			}

			if (pendingRange != null)
			{
				html += format("<div class='bb-bg-affinities-pending'>Starting Extra Level-Ups: <span class='bb-affinity-pending-val'>+%i to +%i</span></div>", pendingRange[0], pendingRange[1]);
			}
		}

		return [
			{
				id = 4,
				type = "description",
				rawHTMLInText = true,
				bbRawHTML = true,
				bbBackgroundInfo = true,
				text = html
			}
		];
	};

	// Return true if `_tooltip` already contains our Background Info panel.
	q.BB_hasBackgroundInfoEntry <- function( _tooltip )
	{
		if (_tooltip == null)
		{
			return false;
		}

		foreach (entry in _tooltip)
		{
			if (entry != null && ("bbBackgroundInfo" in entry) && entry.bbBackgroundInfo)
			{
				return true;
			}
		}

		return false;
	};

	// Strip obsolete attribute-range / excluded-talent entries added by standalone
	// "Backgrounds and Attribute Ranges" (or similar mods), while preserving title,
	// background flavor text, passive effects (e.g. Houndmaster/Witchhunter morale),
	// Reforged Level-11 projections, and our own Background Info panel.
	q.BB_stripObsoleteAttributeRangeEntries <- function( _tooltip )
	{
		if (_tooltip == null)
		{
			return;
		}

		for (local i = _tooltip.len() - 1; i >= 0; --i)
		{
			local entry = _tooltip[i];

			if (entry == null)
			{
				continue;
			}

			if (("bbBackgroundInfo" in entry) && entry.bbBackgroundInfo)
			{
				continue;
			}

			if (("id" in entry) && entry.id == 1)
			{
				continue;
			}

			local text = ("text" in entry && typeof entry.text == "string") ? entry.text : "";

			// Always preserve Reforged's Level-11 attribute projection panel.
			if (text.find("Projection of this character") != null)
			{
				continue;
			}

			local remove = false;

			foreach (phrase in obsoletePhrases)
			{
				if (text.find(phrase) != null)
				{
					remove = true;
					break;
				}
			}

			if (!remove && ("icon" in entry) && typeof entry.icon == "string")
			{
				local isAttrIcon = false;

				foreach (ic in attrIconList)
				{
					if (entry.icon.find(ic) != null)
					{
						isAttrIcon = true;
						break;
					}
				}

				if (isAttrIcon)
				{
					if (hasNumericRange(text))
					{
						remove = true;
					}
					else
					{
						foreach (lbl in rangeLabels)
						{
							if (text.find(lbl) != null)
							{
								remove = true;
								break;
							}
						}
					}
				}
			}

			if (remove)
			{
				_tooltip.remove(i);
			}
		}
	};

	// Replace Reforged's built-in "Base Attribute Ranges for this Background:" panel with
	// our enhanced version highlighting boosted minimums, Asymmetry, and Extra Level-Ups.
	if (::BalancedBackgrounds.hasMod("mod_reforged"))
	{
		q.getBaseAttributesTooltip = @() function( _hideRolledValues )
		{
			return this.BB_getBackgroundInfoTooltip(_hideRolledValues);
		};
	}

	// Roll Highborn starting pending level-ups for newly generated recruits outside Day-1
	// Origin scenario spawns, and prevent Vanilla's `onAdded` from incrementing `DailyCost`
	// or applying random `0.90..1.10` wage jitter.
	q.onAdded = @(__original) function()
	{
		local isScenarioMode = ("State" in ::Tactical) && ::Tactical.State != null && ::Tactical.State.isScenarioMode();

		if (this.m.IsNew && ::BalancedBackgrounds.Temp.ScenarioSpawnDepth == 0 && !isScenarioMode)
		{
			this.m.Level = ::BalancedBackgrounds.Economy.rollStartingLevelForBackground(this);
		}

		local savedDailyCost = this.m.DailyCost;
		__original();
		this.m.DailyCost = savedDailyCost;
		this.m.DailyCostMult = 1.0;
	};

	// Replace background preset wage compounding with pure BaseProperties + talent star wages.
	q.onUpdate = @() function( _properties )
	{
		local isManhunterOrigin = ("State" in ::World)
			&& ::World.State != null
			&& ::World.Assets.getOrigin() != null
			&& ::World.Assets.getOrigin().getID() == "scenario.manhunters";

		local isUnpaidAvatarOrManhunterSlave = this.getContainer().hasSkill("trait.player")
			|| (isManhunterOrigin && this.getID() == "background.slave");

		if (isUnpaidAvatarOrManhunterSlave)
		{
			_properties.DailyWage = 0;
		}
		else
		{
			// Use `+=` so flat wage adjustments stored on BaseProperties.DailyWage by events
			// (such as raise demands) continue to apply on top of the stat/star-based wage.
			local actor = this.getContainer().getActor();
			_properties.DailyWage += ::BalancedBackgrounds.Economy.calcStatDailyWage(actor);
		}

		// Preserve Vanilla's non-Indebted XP penalty for the Manhunters origin.
		if (isManhunterOrigin && this.getID() != "background.slave")
		{
			_properties.XPGainMult *= 0.9;
		}
	};

	// Compute both equipment-free `BaseHiringCost` and 20%-discounted equipped `HiringCost`.
	q.adjustHiringCostBasedOnEquipment = @() function()
	{
		local actor = this.getContainer().getActor();
		local baseCost = ::BalancedBackgrounds.Economy.calcBaseHiringCost(actor);
		actor.m.BaseHiringCost = baseCost;
		actor.m.HiringCost = ::BalancedBackgrounds.Economy.calcEquippedHiringCost(actor, baseCost);
	};

	// Normalize deserialized `DailyCostMult` on existing saves so wages stay deterministic.
	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);
		this.m.DailyCostMult = 1.0;
	};
});

::BalancedBackgrounds.hookTree("scripts/skills/backgrounds/character_background", function( q )
{
	// Apply uniform maximums with per-background higher minimums (`MinBoosts`).
	// When `AttrOverrideDepth > 0`, return the original unmodded modifiers so unlisted
	// third-party backgrounds can derive fallback MinBoosts & Asymmetry status.
	q.onChangeAttributes = @(__original) function()
	{
		if (::BalancedBackgrounds.Temp.AttrOverrideDepth > 0)
		{
			return __original();
		}

		return ::BalancedBackgrounds.Economy.getAttributeChangesForBackground(this);
	};

	// Hiring screen background tooltip: strip any obsolete attribute-range entries from
	// third-party mods (such as "Backgrounds and Attribute Ranges") and show our panel
	// natively when not already inserted by Reforged.
	q.getGenericTooltip = @(__original) function()
	{
		local ret = __original();

		if (ret == null)
		{
			return ret;
		}

		this.BB_stripObsoleteAttributeRangeEntries(ret);

		if (!this.BB_hasBackgroundInfoEntry(ret) && !::BalancedBackgrounds.hasMod("mod_reforged"))
		{
			ret.extend(this.BB_getBackgroundInfoTooltip(true));
		}

		return ret;
	};

	// Character screen background tooltip: strip any obsolete attribute-range entries from
	// third-party mods and show our panel natively when Reforged is absent.
	q.getTooltip = @(__original) function()
	{
		local ret = __original();

		if (ret == null)
		{
			return ret;
		}

		this.BB_stripObsoleteAttributeRangeEntries(ret);

		if (!this.BB_hasBackgroundInfoEntry(ret) && !::BalancedBackgrounds.hasMod("mod_reforged"))
		{
			ret.extend(this.BB_getBackgroundInfoTooltip(false));
		}

		return ret;
	};
});
