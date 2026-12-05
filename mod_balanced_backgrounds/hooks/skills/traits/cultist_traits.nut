// =========================================================================================
// Balanced Backgrounds - Davkul Cultist Top-Tier Trait Rebalance
// =========================================================================================
// Because Balanced Backgrounds gives every Highborn a stat-identical Lowborn twin, Cultists
// can convert endgame-caliber Lowborn brothers (e.g. Cripple, Lumberjack, Killer on the Run,
// Militia). To keep Chosen of Davkul and Prophet of Davkul balanced without breaking their
// iconic flavor, we tone down their raw HP (+20 -> +10) and Defense (+5/+5 -> +3/+3) bonuses
// while preserving +10 Resolve, +2 Fatigue Recovery/turn, and all morale/injury immunities.
// =========================================================================================

local function hookCultistBlessingTrait( _scriptPath )
{
	::BalancedBackgrounds.hook(_scriptPath, function( q )
	{
		q.onUpdate = @(__original) function( _properties )
		{
			__original(_properties);

			local p = ::BalancedBackgrounds.Params;

			if (!p.EnableOriginRebalance)
			{
				return;
			}

			// Adjust Vanilla's +20 HP, +5 MDef, +5 RDef to configured values.
			_properties.Hitpoints += (p.CultistBlessingHitpoints - 20);
			_properties.MeleeDefense += (p.CultistBlessingMeleeDefense - 5);
			_properties.RangedDefense += (p.CultistBlessingRangedDefense - 5);
		};

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local p = ::BalancedBackgrounds.Params;

			if (!p.EnableOriginRebalance || ret == null)
			{
				return ret;
			}

			foreach (entry in ret)
			{
				if (entry == null || !("icon" in entry) || !("text" in entry) || typeof entry.text != "string")
				{
					continue;
				}

				if (entry.icon == "ui/icons/melee_defense.png")
				{
					entry.text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + p.CultistBlessingMeleeDefense + "[/color] Melee Defense";
				}
				else if (entry.icon == "ui/icons/ranged_defense.png")
				{
					entry.text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + p.CultistBlessingRangedDefense + "[/color] Ranged Defense";
				}
				else if (entry.icon == "ui/icons/health.png")
				{
					entry.text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + p.CultistBlessingHitpoints + "[/color] Hitpoints";
				}
			}

			return ret;
		};
	});
}

hookCultistBlessingTrait("scripts/skills/traits/cultist_chosen_trait");
hookCultistBlessingTrait("scripts/skills/traits/cultist_prophet_trait");
