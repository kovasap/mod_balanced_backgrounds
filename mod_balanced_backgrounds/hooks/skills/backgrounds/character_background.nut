// =========================================================================================
// Balanced Backgrounds - Character Background Hooks
// =========================================================================================
// Hooks both the exact `character_background` base class and all background subclasses:
//   - Base class hooks:
//       * `onAdded` / `onDeserialize`: roll guaranteed pending level-ups for highborn
//         recruits (outside Day-1 Origin spawns) and normalize `DailyCostMult`.
//       * `onUpdate`: pay all brothers modest lowborn daily wages (`BaseDailyWage`, growing
//         with level via Vanilla/Hardened's standard level progression; preserving Avatar
//         0-wage rules, Manhunters unpaid Indebted rules, and flat event wage adjustments).
//       * `adjustHiringCostBasedOnEquipment`: refresh `BaseHiringCost` and 20%-discounted
//         equipped `HiringCost` from the current `BrosHired` scaling table.
//       * `BB_getBackgroundInfoTooltip` / `BB_stripObsoleteAttributeRangeEntries`:
//         reimplements "Backgrounds and Attribute Ranges" natively to show each background's
//         actual `[Min - Max]` ranges with golden star icons next to Favored (+1/+2) stats,
//         red X icons next to Disfavored (-1/-2) stats, All-Arounder badge, and Highborn
//         starting extra level-ups (replacing both Reforged's built-in panel and any entries
//         injected by standalone "Backgrounds and Attribute Ranges" if also installed).
//   - Subclass tree hooks:
//       * `onChangeAttributes`: return Favored / Disfavored / Neutral / All-Arounder ranges.
//       * `getGenericTooltip` / `getTooltip`: strip obsolete attribute-range entries and
//         ensure our panel renders cleanly across hiring and roster tooltips.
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
	// are individually colorized.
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

	// Return true if `_str` contains a numeric min-max range pattern such as `50-60` or `4 - 10`.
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
	// Attribute Ranges:
	//   - Hiring screen (`_hideRolledValues == true`): shows only the background's 1-2
	//     Guaranteed Signature stats plus how many additional favored stats roll on hire
	//     (never spoiling hidden rolled stats before hiring).
	//   - Character screen (`_hideRolledValues == false`): shows the brother's full rolled
	//     6- or 7-point profile (`BB_FavoredMask`) alongside rolled base values and a note
	//     distinguishing Signature vs Rolled favored stats.
	q.BB_getBackgroundInfoTooltip <- function( _hideRolledValues = true )
	{
		local p = ::BalancedBackgrounds.Params;
		local econ = ::BalancedBackgrounds.Economy;
		local profile = econ.getBackgroundProfile(this);
		local hpOffset = ("HD_HitpointModifier" in this.m) ? this.m.HD_HitpointModifier : 0;
		local container = this.getContainer();
		local actor = (container != null) ? container.getActor() : null;
		local baseProps = (!_hideRolledValues && actor != null) ? actor.getBaseProperties() : null;
		local hasRolledMask = (!_hideRolledValues && actor != null && ("getFlags" in actor) && actor.getFlags() != null && actor.getFlags().has("BB_FavoredMask"));
		local displayAff = _hideRolledValues
			? profile.Affinities
			: econ.getActorEffectiveAffinities(actor, this, false);

		local shortLabels = {
			Hitpoints     = "HP",
			Stamina       = "Fat",
			Bravery       = "Res",
			Initiative    = "Ini",
			MeleeSkill    = "MAtk",
			RangedSkill   = "RAtk",
			MeleeDefense  = "MDef",
			RangedDefense = "RDef"
		};

		local function fmtCell( _img, _attrKey )
		{
			local aff = displayAff[_attrKey];
			local rng = econ.getAttributeRangeForStat(_attrKey, aff, profile.IsAllArounder);
			local minVal = rng[0];
			local maxVal = rng[1];

			if (_attrKey == "Hitpoints" && hpOffset != 0)
			{
				minVal += hpOffset;
				maxVal += hpOffset;
			}

			local rangeCls = "bb-range-base";
			local talentHtml = "";

			if (profile.IsAllArounder)
			{
				rangeCls = "bb-range-allaround";
			}
			else if (aff > 0)
			{
				rangeCls = "bb-range-favored";
				local starIdx = aff >= 2 ? 2 : 1;
				talentHtml = format("<img class='bb-bg-talent' src='coui://gfx/ui/icons/talent_%i.png'/>", starIdx);
			}
			else if (aff < 0)
			{
				rangeCls = "bb-range-disfavored";
				local negIdx = aff <= -2 ? -2 : -1;
				talentHtml = format("<img class='bb-bg-talent' src='coui://gfx/ui/icons/talent_%i.png'/>", negIdx);
			}

			local rolledHtml = "";

			if (baseProps != null && (_attrKey in baseProps))
			{
				rolledHtml = format("<span class='bb-bg-rolled'>%i</span>", baseProps[_attrKey]);
			}

			return format("<span class='bb-bg-affinities-item'><img class='bb-bg-attr-icon' src='coui://%s'/>%s<span class='%s'>[%i - %i]</span>%s</span>", _img, rolledHtml, rangeCls, minVal, maxVal, talentHtml);
		}

		local headerText = _hideRolledValues
			? "Guaranteed Signature Stats:"
			: (hasRolledMask ? "Base Attribute Ranges (Rolled Profile):" : "Base Attribute Ranges for this Background:");

		local html = "<div class='bb-bg-affinities-header'>" + headerText + "</div>";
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

		if (_hideRolledValues)
		{
			local summary = econ.getSignatureSummary(this);

			if (summary.MaxRandom > 0)
			{
				local countStr = summary.MinRandom == summary.MaxRandom
					? format("+%i random favored %s", summary.MinRandom, summary.MinRandom == 1 ? "stat" : "stats")
					: format("+%i to +%i random favored stats", summary.MinRandom, summary.MaxRandom);
				local detailStr = (!summary.HasPrimaryGuaranteed && !summary.CanRollPrimary)
					? format("%i builds, non-Primary specialist", summary.OutcomeCount)
					: format("%i possible 6-7 pt builds", summary.OutcomeCount);

				html += format("<div class='bb-bg-affinities-note'><span class='bb-affinity-allaround-tag'>%s</span> on hire (%s)</div>", countStr, detailStr);
			}
		}
		else if (hasRolledMask)
		{
			local sigNames = [];
			local rolledNames = [];
			local keyOrder = [ "MeleeSkill", "MeleeDefense", "Stamina", "Bravery", "RangedSkill", "Hitpoints", "Initiative", "RangedDefense" ];

			foreach (k in keyOrder)
			{
				if (displayAff[k] > 0)
				{
					if (profile.Affinities[k] > 0)
					{
						sigNames.push(shortLabels[k]);
					}
					else
					{
						rolledNames.push(shortLabels[k]);
					}
				}
			}

			local joinNames = function( _arr )
			{
				local s = "";
				for (local i = 0; i < _arr.len(); ++i)
				{
					if (i > 0) s += ", ";
					s += _arr[i];
				}
				return s;
			};

			if (rolledNames.len() > 0 && sigNames.len() > 0)
			{
				html += format("<div class='bb-bg-affinities-note'>Signature: <span class='bb-range-favored'>%s</span> &nbsp;|&nbsp; Rolled: <span class='bb-affinity-allaround-tag'>%s</span></div>", joinNames(sigNames), joinNames(rolledNames));
			}
		}

		if (p.EnableHighbornPendingLevels && this.getID() != "background.companion" && profile.PendingLevels != null)
		{
			html += format("<div class='bb-bg-affinities-pending'>Starting Extra Level-Ups: <span class='bb-affinity-pending-val'>+%i to +%i</span></div>", profile.PendingLevels[0], profile.PendingLevels[1]);
		}

		if (p.EnableOriginRebalance)
		{
			local originID = econ.getActiveOriginID();

			if (originID == "scenario.militia")
			{
				html += "<div class='bb-bg-affinities-note'><span class='bb-range-disfavored'>Peasant Militia:</span> No random bonus talent star beyond favored stats</div>";
			}
			else if (originID == "scenario.manhunters" && this.getID() == "background.slave")
			{
				html += format("<div class='bb-bg-affinities-note'><span class='bb-range-disfavored'>Captive (Manhunters):</span> %i MAtk, %i MDef; no random bonus talent star</div>", p.ManhuntersSlaveMeleeSkillPenalty, p.ManhuntersSlaveMeleeDefensePenalty);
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
	// background flavor text, passive effects, Reforged Level-11 projections, and our panel.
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

	// Deduplicate singleton tooltip panels/lines when a subclass `getTooltip()` (such as
	// XBE 1.0's Lancer, Folk Hero, Falconer, Herbalist, Master Archer, and Paladin Commander)
	// delegates to `this.character_background.getTooltip()`, causing Modern Hooks `hookTree`
	// wrappers (Reforged, Hardened, and Balanced Backgrounds) to append their entries twice.
	// Keeping the last occurrence places the background's own passive/perk lines before the
	// stat-range and projection panels, matching native tooltip layout.
	q.BB_deduplicateTooltipEntries <- function( _tooltip )
	{
		if (_tooltip == null || _tooltip.len() <= 1)
		{
			return;
		}

		local seenBBInfo = false;
		local seenProjection = false;
		local seenPerkGroups = false;
		local seenPotions = false;

		for (local i = _tooltip.len() - 1; i >= 0; --i)
		{
			local entry = _tooltip[i];

			if (entry == null)
			{
				continue;
			}

			if (("bbBackgroundInfo" in entry) && entry.bbBackgroundInfo)
			{
				if (seenBBInfo)
				{
					_tooltip.remove(i);
					continue;
				}

				seenBBInfo = true;
				continue;
			}

			local text = ("text" in entry && typeof entry.text == "string") ? entry.text : "";

			if (text.find("Projection of this character") != null)
			{
				if (seenProjection)
				{
					_tooltip.remove(i);
					continue;
				}

				seenProjection = true;
			}
			else if (text.find("Perk Groups bought:") != null)
			{
				if (seenPerkGroups)
				{
					_tooltip.remove(i);
					continue;
				}

				seenPerkGroups = true;
			}
			else if (text.find("Overdosed on Drugs:") != null)
			{
				if (seenPotions)
				{
					_tooltip.remove(i);
					continue;
				}

				seenPotions = true;
			}
		}
	};

	// Replace Reforged's built-in "Base Attribute Ranges for this Background:" panel with
	// our Favored/Disfavored panel (including stars, red Xs, All-Arounder, and Extra Level-Ups).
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

	// Pay all brothers modest lowborn daily wages (growing naturally with level via
	// Vanilla/Hardened's standard level progression), plus origin-specific adjustments
	// (Gladiators high upkeep; Manhunters unpaid Indebted + Captive combat debuff).
	q.onUpdate = @() function( _properties )
	{
		local p = ::BalancedBackgrounds.Params;
		local originID = ::BalancedBackgrounds.Economy.getActiveOriginID();
		local isManhunterOrigin = (originID == "scenario.manhunters");
		local isGladiatorOrigin = (originID == "scenario.gladiators");
		local actor = this.getContainer().getActor();

		local isUnpaidAvatarOrManhunterSlave = this.getContainer().hasSkill("trait.player")
			|| (isManhunterOrigin && this.getID() == "background.slave");

		if (isUnpaidAvatarOrManhunterSlave)
		{
			_properties.DailyWage = 0;
		}
		else
		{
			local level = actor != null ? actor.getLevel() : 1;
			local vetMult = ("CostMultPerVeteranLevel" in this.m) ? this.m.CostMultPerVeteranLevel : 1.015;
			local wage = ::BalancedBackgrounds.Economy.calcDailyWageForLevel(level, vetMult);

			if (p.EnableOriginRebalance && isGladiatorOrigin)
			{
				local isStartingGlad = actor != null && actor.getFlags().get("IsPlayerCharacter");
				local mult = isStartingGlad ? p.GladiatorsStarterWageMult : p.GladiatorsCompanyWageMult;
				wage = ::BalancedBackgrounds.Economy.roundInt(wage * mult);
			}

			_properties.DailyWage += wage;
		}

		// Preserve Vanilla's non-Indebted XP penalty for the Manhunters origin, and apply
		// the Manhunters-only Captive debuff to Indebted so Whip remains essential.
		if (isManhunterOrigin)
		{
			if (this.getID() != "background.slave")
			{
				_properties.XPGainMult *= 0.9;
			}
			else if (p.EnableOriginRebalance)
			{
				_properties.MeleeSkill += p.ManhuntersSlaveMeleeSkillPenalty;
				_properties.MeleeDefense += p.ManhuntersSlaveMeleeDefensePenalty;
			}
		}
	};

	// Refresh both equipment-free `BaseHiringCost` and 20%-discounted equipped `HiringCost`.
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
	// Apply Favored / Disfavored / Neutral / All-Arounder attribute ranges.
	// When `AttrOverrideDepth > 0`, return the original unmodded modifiers so unlisted
	// third-party backgrounds can derive fallback affinities.
	q.onChangeAttributes = @(__original) function()
	{
		if (::BalancedBackgrounds.Temp.AttrOverrideDepth > 0)
		{
			return __original();
		}

		return ::BalancedBackgrounds.Economy.getAttributeChangesForBackground(this);
	};

	// Hiring screen background tooltip: strip any obsolete attribute-range entries from
	// third-party mods and show our panel natively when not already inserted by Reforged.
	q.getGenericTooltip = @(__original) function()
	{
		local ret = __original();

		if (ret == null)
		{
			return ret;
		}

		this.BB_stripObsoleteAttributeRangeEntries(ret);
		this.BB_deduplicateTooltipEntries(ret);

		if (!this.BB_hasBackgroundInfoEntry(ret) && !::BalancedBackgrounds.hasMod("mod_reforged"))
		{
			ret.extend(this.BB_getBackgroundInfoTooltip(true));
		}

		return ret;
	};

	// Character screen background tooltip: strip any obsolete attribute-range entries from
	// third-party mods, deduplicate entries when subclasses call `character_background.getTooltip()`,
	// and show our panel natively when Reforged is absent.
	q.getTooltip = @(__original) function()
	{
		local ret = __original();

		if (ret == null)
		{
			return ret;
		}

		this.BB_stripObsoleteAttributeRangeEntries(ret);
		this.BB_deduplicateTooltipEntries(ret);

		if (!this.BB_hasBackgroundInfoEntry(ret) && !::BalancedBackgrounds.hasMod("mod_reforged"))
		{
			ret.extend(this.BB_getBackgroundInfoTooltip(false));
		}

		return ret;
	};
});
