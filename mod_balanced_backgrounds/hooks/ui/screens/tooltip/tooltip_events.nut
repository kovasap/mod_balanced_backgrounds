// =========================================================================================
// Balanced Backgrounds - Native UI Element Tooltip Hook
// =========================================================================================
// Provides:
//   1. Native Battle Brothers `ui-element` tooltips for:
//        - Town Hire Screen "Include Equipment" checkbox
//        - Town Hire Screen "Bros Hired" counter badge
//        - Character Screen "Endgame Potential" checkbox
//   2. Strips Hardened's Cart-for-Formation-Size tooltip lines from `stash.ActiveRoster`
//      and `world-campfire-screen.Cart` when `RevertHardenedCartRosterLimit` is active.
//   3. Overwrites any obsolete attribute-range entries on `character-backgrounds.generic`
//      (e.g. from standalone "Backgrounds and Attribute Ranges") with our Favored/Disfavored
//      attribute ranges panel (stars & red Xs).
//   4. Uniform `Level-Up Gain: +min-max` line on Character Screen attribute tooltips for
//      all 8 stats (including Hardened's `character-stats.MaximumFatigue`).
// =========================================================================================

::BalancedBackgrounds.hook("scripts/ui/screens/tooltip/tooltip_events", function( q )
{
	local statElementToAttr = {
		["character-stats.Hitpoints"] = ::Const.Attributes.Hitpoints,
		["character-stats.Fatigue"] = ::Const.Attributes.Fatigue,
		["character-stats.MaximumFatigue"] = ::Const.Attributes.Fatigue,
		["character-stats.Bravery"] = ::Const.Attributes.Bravery,
		["character-stats.Initiative"] = ::Const.Attributes.Initiative,
		["character-stats.MeleeSkill"] = ::Const.Attributes.MeleeSkill,
		["character-stats.RangeSkill"] = ::Const.Attributes.RangedSkill,
		["character-stats.MeleeDefense"] = ::Const.Attributes.MeleeDefense,
		["character-stats.RangeDefense"] = ::Const.Attributes.RangedDefense
	};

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

		if (_elementId == "world-town-screen.hire-dialog-module.BrosHiredCounter")
		{
			local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
			local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
			local curBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
			local nextBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired + 1) * mult).tointeger();
			local firstCost = ::BalancedBackgrounds.Params.HiringCostByBrosHired[0];
			local capCost = ::BalancedBackgrounds.Params.HiringCostByBrosHired[::BalancedBackgrounds.Params.HiringCostByBrosHired.len() - 1];

			local refundLvl = ::BalancedBackgrounds.Params.VeteranDeathRefundMinLevel;

			return [
				{
					id = 1,
					type = "title",
					text = "Brothers Hired This Run"
				},
				{
					id = 2,
					type = "description",
					text = format("Effective brothers hired this campaign: [color=#1e468f]%i[/color] (includes dismissed brothers and early deaths; whenever a brother of Level %i+ dies permanently, this count decreases by 1).\n\nBase Level-1 signing costs scale with this count — from %i crowns for your 1st hire up to %i crowns for your 12th+ hire. Highborn backgrounds also add a surcharge for their starting pending level-ups.", brosHired, refundLvl, firstCost, capCost)
				},
				{
					id = 3,
					type = "text",
					icon = "ui/icons/asset_money.png",
					text = format("Current Level-1 base signing cost: [color=#1e468f]%i[/color] crowns", curBase)
				},
				{
					id = 4,
					type = "text",
					icon = "ui/icons/asset_money.png",
					text = format("Next hire Level-1 base signing cost: [color=#8f1e1e]%i[/color] crowns", nextBase)
				}
			];
		}

		if (_elementId == "character-screen.stats-module.EndgamePotentialCheckbox")
		{
			return [
				{
					id = 1,
					type = "title",
					text = "Endgame Potential"
				},
				{
					id = 2,
					type = "description",
					text = "Display each attribute's expected value at Level 11 if chosen on every remaining level-up (including traits, permanent injuries, and talent stars/Xs, while ignoring armor, weapons, and temporary injuries)."
				}
			];
		}

		local ret = __original(_entityId, _elementId, _elementOwner);

		if (ret == null)
		{
			return ret;
		}

		// Clean up Hardened's Cart-for-Formation-Size tooltip hints when reverted.
		if (::BalancedBackgrounds.hasMod("mod_hardened") && ::BalancedBackgrounds.Params.RevertHardenedCartRosterLimit)
		{
			if (_elementId == "stash.ActiveRoster")
			{
				local cartHint = "\n\nYou can increase your Formation Size by upgrading your Cart.";

				foreach (entry in ret)
				{
					if (entry != null && ("text" in entry) && typeof entry.text == "string")
					{
						local idx = entry.text.find(cartHint);

						if (idx != null)
						{
							entry.text = entry.text.slice(0, idx) + entry.text.slice(idx + cartHint.len());
						}
					}
				}
			}
			else if (_elementId == "world-campfire-screen.Cart")
			{
				for (local i = ret.len() - 1; i >= 0; --i)
				{
					local entry = ret[i];

					if (entry != null && ("text" in entry) && typeof entry.text == "string" && entry.text.find("Formation Size") != null)
					{
						ret.remove(i);
					}
				}
			}
		}

		if (_entityId == null)
		{
			return ret;
		}

		// Ensure standalone "Backgrounds and Attribute Ranges" (if it hooks tooltip_events
		// directly) cannot append obsolete stat ranges on hiring background icons.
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
					local exp = ::BalancedBackgrounds.Economy.getLevelUpExpectation(attrIdx, tVal);
					local rangeStr = exp.Min == exp.Max ? format("+%i", exp.Min) : format("+%i-%i", exp.Min, exp.Max);
					local icon = "ui/icons/xp_received.png";
					local valueText = rangeStr;

					if (tVal > 0)
					{
						icon = "ui/tooltips/positive.png";
						valueText = "[color=" + ::Const.UI.Color.PositiveValue + "]" + rangeStr + "[/color]";
					}
					else if (tVal < 0)
					{
						icon = "ui/tooltips/negative.png";
						valueText = "[color=" + ::Const.UI.Color.NegativeValue + "]" + rangeStr + "[/color]";
					}

					ret.push({
						id = 90,
						type = "text",
						icon = icon,
						text = "Level-Up Gain: " + valueText
					});
				}
			}
		}

		return ret;
	};
});
