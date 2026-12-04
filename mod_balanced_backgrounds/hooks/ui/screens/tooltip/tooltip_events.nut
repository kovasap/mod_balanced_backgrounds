// =========================================================================================
// Balanced Backgrounds - Native UI Element Tooltip Hook
// =========================================================================================
// Provides:
//   1. Native Battle Brothers `ui-element` tooltip for the "Include Equipment" toggle
//      in the Town Hire Screen (works with or without MSU).
//   2. Overwrites any obsolete attribute-range tooltip entries injected on
//      `character-backgrounds.generic` (e.g. by standalone "Backgrounds and Attribute
//      Ranges") with our Favored / Disfavored Talent Affinities panel.
//   3. Expected level-up increase line on Character Screen attribute tooltips, accounting
//      for positive talent stars (`1..3`), neutral (`0`), and negative (`-1` / `-2`) stats
//      across Vanilla, Reforged, and Hardened.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/ui/screens/tooltip/tooltip_events", function( q )
{
	local statElementToAttr = {
		["character-stats.Hitpoints"] = ::Const.Attributes.Hitpoints,
		["character-stats.Fatigue"] = ::Const.Attributes.Fatigue,
		["character-stats.Bravery"] = ::Const.Attributes.Bravery,
		["character-stats.Initiative"] = ::Const.Attributes.Initiative,
		["character-stats.MeleeSkill"] = ::Const.Attributes.MeleeSkill,
		["character-stats.RangeSkill"] = ::Const.Attributes.RangedSkill,
		["character-stats.MeleeDefense"] = ::Const.Attributes.MeleeDefense,
		["character-stats.RangeDefense"] = ::Const.Attributes.RangedDefense
	};

	// Compute [minGain, maxGain, expectedAvg] per regular level-up for `_attrIdx` and `_talent`.
	local function getLevelUpExpectation( _attrIdx, _talent )
	{
		local lvlCfg = ::Const.AttributesLevelUp[_attrIdx];
		local baseMin = lvlCfg.Min;
		local baseMax = lvlCfg.Max;
		local minGain = baseMin;
		local maxGain = baseMax;
		local avgGain = 0.5 * (baseMin + baseMax);

		if (_talent < 0)
		{
			minGain = baseMin;
			maxGain = ::Math.max(baseMin, baseMax + _talent);
			avgGain = 0.5 * (minGain + maxGain);
		}
		else if (_talent == 1)
		{
			minGain = baseMin + 1;
			maxGain = baseMax;
			avgGain = 0.5 * (minGain + maxGain);
		}
		else if (_talent == 2)
		{
			if (::BalancedBackgrounds.hasMod("mod_hardened"))
			{
				minGain = baseMin + 1;
				maxGain = baseMax + 1;
				avgGain = 0.5 * (minGain + maxGain);
			}
			else if (::BalancedBackgrounds.hasMod("mod_reforged"))
			{
				// Reforged randomizes half of 2-star level-ups by +/-1 around Max.
				minGain = baseMax - 1;
				maxGain = baseMax + 1;
				avgGain = baseMax.tofloat();
			}
			else
			{
				minGain = baseMax;
				maxGain = baseMax;
				avgGain = baseMax.tofloat();
			}
		}
		else if (_talent >= 3)
		{
			minGain = baseMin + 2;
			maxGain = baseMax + 1;
			avgGain = 0.5 * (minGain + maxGain);
		}

		return {
			Min = minGain,
			Max = maxGain,
			Avg = avgGain
		};
	}

	q.general_queryUIElementTooltipData = @(__original) function( _entityId, _elementId, _elementOwner )
	{
		if (_elementId == "world-town-screen.hire-dialog-module.IncludeEquipmentCheckbox")
		{
			return [
				{
					id = 1,
					type = "title",
					text = "Include Equipment"
				},
				{
					id = 2,
					type = "description",
					text = "Hire recruits together with their starting weapons and armor (at a 20% discount off base value). Uncheck to let the recruit sell their own gear and join for their base signing cost alone."
				}
			];
		}

		local ret = __original(_entityId, _elementId, _elementOwner);

		if (ret == null || _entityId == null)
		{
			return ret;
		}

		// Ensure standalone "Backgrounds and Attribute Ranges" (if it hooks tooltip_events
		// directly) cannot append obsolete uniform stat ranges on hiring background icons.
		if (_elementId == "character-backgrounds.generic")
		{
			local entity = ::Tactical.getEntityByID(_entityId);

			if (entity != null && ("getBackground" in entity) && entity.getBackground() != null)
			{
				local bg = entity.getBackground();
				bg.BB_stripObsoleteAttributeRangeEntries(ret);

				if (!bg.BB_hasBackgroundInfoEntry(ret) && !::BalancedBackgrounds.hasMod("mod_reforged"))
				{
					ret.extend(bg.BB_getBackgroundInfoTooltip(true));
				}
			}

			return ret;
		}

		if (_elementId in statElementToAttr)
		{
			local entity = ::Tactical.getEntityByID(_entityId);

			if (entity != null && ("getTalents" in entity))
			{
				local attrIdx = statElementToAttr[_elementId];
				local talents = entity.getTalents();

				if (talents != null && attrIdx < talents.len())
				{
					local tVal = ::BalancedBackgrounds.Economy.normalizeTalentValue(talents[attrIdx]);
					local exp = getLevelUpExpectation(attrIdx, tVal);
					local avgStr = format("+%.1f", exp.Avg);
					local rangeStr = exp.Min == exp.Max ? format("%i", exp.Min) : format("%i-%i", exp.Min, exp.Max);
					local icon = "ui/icons/xp_received.png";
					local valueText = avgStr + " (" + rangeStr + ")";
					local suffix = "";

					if (tVal > 0)
					{
						icon = "ui/tooltips/positive.png";
						valueText = "[color=" + ::Const.UI.Color.PositiveValue + "]" + avgStr + "[/color] (" + rangeStr + ")";
					}
					else if (tVal < 0)
					{
						icon = "ui/tooltips/negative.png";
						valueText = "[color=" + ::Const.UI.Color.NegativeValue + "]" + avgStr + "[/color] (" + rangeStr + ")";
						suffix = tVal <= -2 ? " (Double Negative)" : " (Negative Talent)";
					}

					ret.push({
						id = 90,
						type = "text",
						icon = icon,
						text = "Expected Level-Up: " + valueText + suffix
					});
				}
			}
		}

		return ret;
	};
});
