// =========================================================================================
// Balanced Backgrounds - Native UI Element Tooltip Hook
// =========================================================================================
// Provides:
//   1. Native Battle Brothers `ui-element` tooltip for the "Include Equipment" toggle
//      in the Town Hire Screen (works with or without MSU).
//   2. Negative talent (`-1`, red minus sign) breakdown line on Character Screen attribute
//      tooltips showing the exact reduced level-up gain range.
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

		if (ret != null && _entityId != null && (_elementId in statElementToAttr))
		{
			local entity = ::Tactical.getEntityByID(_entityId);

			if (entity != null && ("getTalents" in entity))
			{
				local attrIdx = statElementToAttr[_elementId];
				local talents = entity.getTalents();

				if (talents != null && attrIdx < talents.len() && talents[attrIdx] < 0)
				{
					local lvlCfg = ::Const.AttributesLevelUp[attrIdx];
					local negMin = lvlCfg.Min;
					local negMax = ::Math.max(negMin, lvlCfg.Max - 1);

					ret.push({
						id = 90,
						type = "text",
						icon = "ui/tooltips/negative.png",
						text = "Negative Talent: Gains [color=" + ::Const.UI.Color.NegativeValue + "]" + negMin + "-" + negMax + "[/color] instead of " + lvlCfg.Min + "-" + lvlCfg.Max + " on level-up"
					});
				}
			}
		}

		return ret;
	};
});
