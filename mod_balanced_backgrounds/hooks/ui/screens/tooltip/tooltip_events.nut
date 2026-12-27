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
//   5. Character Screen Dismiss button tooltip (`character-screen.left-panel-header-module.Dismiss`):
//      clearly shows whether dismissing the selected brother will refund `-1` Brothers Hired.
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
			local grace = ::BalancedBackgrounds.Economy.getOriginHireGrace();
			local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
			local curBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
			local nextBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired + 1) * mult).tointeger();
			local hireTable = ::BalancedBackgrounds.Params.HiringCostByBrosHired;
			local firstCost = hireTable[0];
			local capCost = hireTable[hireTable.len() - 1];
			local flatCount = 0;

			while (flatCount < hireTable.len() && hireTable[flatCount] == firstCost)
			{
				flatCount++;
			}

			local totalFlatHires = flatCount + grace;
			local capHireNum = hireTable.len() + grace;
			local nextColor = nextBase > curBase ? "#8f1e1e" : "#1e468f";
			local scaleText = grace > 0
				? format("Base Level-1 signing costs stay flat at %i crowns for your first %i hires (includes +%i origin grace for starting under 3 brothers), then scale up to %i crowns for your %ith+ hire.", firstCost, totalFlatHires, grace, capCost, capHireNum)
				: format("Base Level-1 signing costs stay flat at %i crowns for your first %i hires (anchored to a 3-brother start), then scale up to %i crowns for your %ith+ hire.", firstCost, flatCount, capCost, capHireNum);

			local deathLvl = ::BalancedBackgrounds.Params.VeteranDeathRefundMinLevel;
			local dismissLvl = ::BalancedBackgrounds.Params.VeteranDismissRefundMinLevel;
			local posColor = ::Const.UI.Color.PositiveValue;
			local refundText = "";

			if (deathLvl == dismissLvl)
			{
				refundText = format("Includes early-level losses and dismissals (Level 1-%i). Whenever a brother of [color=%s]Level %i+[/color] dies permanently or is dismissed, this count decreases by [color=%s]1[/color] (lowering future signing costs).", dismissLvl - 1, posColor, dismissLvl, posColor);
			}
			else
			{
				refundText = format("Whenever a brother of [color=%s]Level %i+[/color] dies permanently or a brother of [color=%s]Level %i+[/color] is dismissed, this count decreases by [color=%s]1[/color] (lowering future signing costs; earlier losses and dismissals still count).", posColor, deathLvl, posColor, dismissLvl, posColor);
			}

			return [
				{
					id = 1,
					type = "title",
					text = "Brothers Hired This Run"
				},
				{
					id = 2,
					type = "description",
					text = format("Effective brothers hired this campaign: [color=#1e468f]%i[/color].\n\n%s\n\n%s Highborn backgrounds also add a surcharge for their starting pending level-ups.", brosHired, refundText, scaleText)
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
					text = format("Next hire Level-1 base signing cost: [color=%s]%i[/color] crowns", nextColor, nextBase)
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

		// Clearly explain the veteran `BrosHired` refund rule on the Character Screen Dismiss button.
		if (_elementId == "character-screen.left-panel-header-module.Dismiss")
		{
			local minLvl = ::BalancedBackgrounds.Params.VeteranDismissRefundMinLevel;

			if (minLvl > 0)
			{
				local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
				local entity = (_entityId != null) ? ::Tactical.getEntityByID(_entityId) : null;
				local posColor = ::Const.UI.Color.PositiveValue;
				local negColor = ::Const.UI.Color.NegativeValue;

				if (entity != null && ("getLevel" in entity))
				{
					local lvl = entity.getLevel();

					if (lvl >= minLvl)
					{
						if (brosHired > 0)
						{
							local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
							local curBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
							local nextBase = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired - 1) * mult).tointeger();
							local costNote = (nextBase < curBase)
								? format(", lowering next Level-1 base signing cost from %i to [color=%s]%i[/color] crowns", curBase, posColor, nextBase)
								: "";

							ret.push({
								id = 90,
								type = "text",
								icon = "ui/tooltips/positive.png",
								text = format("[color=%s]Brothers Hired Refund:[/color] Level %i (requires Level %i+) — dismissing reduces Brothers Hired by [color=%s]-1[/color] (%i -> %i)%s.", posColor, lvl, minLvl, posColor, brosHired, brosHired - 1, costNote)
							});
						}
						else
						{
							ret.push({
								id = 90,
								type = "text",
								icon = "ui/icons/asset_brothers.png",
								text = format("[color=%s]Brothers Hired Refund:[/color] Level %i (requires Level %i+) qualifies for a -1 refund, though Brothers Hired is already 0.", posColor, lvl, minLvl)
							});
						}
					}
					else
					{
						ret.push({
							id = 90,
							type = "text",
							icon = "ui/tooltips/negative.png",
							text = format("[color=%s]No Brothers Hired Refund:[/color] Level %i (requires Level %i+) — dismissing will [color=%s]not[/color] reduce Brothers Hired (remains %i).", negColor, lvl, minLvl, negColor, brosHired)
						});
					}
				}
				else
				{
					ret.push({
						id = 90,
						type = "text",
						icon = "ui/icons/asset_brothers.png",
						text = format("Dismissing a brother of [color=%s]Level %i+[/color] reduces Brothers Hired by [color=%s]-1[/color], lowering future signing costs. Dismissing Level 1-%i brothers does not refund Brothers Hired.", posColor, minLvl, posColor, minLvl - 1)
					});
				}
			}

			return ret;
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
