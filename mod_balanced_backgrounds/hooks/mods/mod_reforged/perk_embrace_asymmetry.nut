// =========================================================================================
// Balanced Backgrounds - "Embrace Asymmetry" Perk (Reworked Promised Potential)
// =========================================================================================
// When Reforged (and/or Hardened) is loaded:
//   1. Reworks `perk.rf_promised_potential` into "Embrace Asymmetry":
//        - Only pickable BEFORE spending any attribute level-ups (`LevelUpsSpent == 0`).
//        - Immediately grants 2 additional positive talent stars in random stats along
//          with their 2 corresponding negative stars (removing a star if a negative star
//          lands on a stat that already has positive stars), then recalculates all
//          pending level-up rolls and refreshes stat/star-based wages & hiring costs.
//   2. Grants Tier-1 access to "Embrace Asymmetry" (`perk.rf_promised_potential`) on ALL
//      Asymmetrical backgrounds via `character_background.onBuildPerkTree()`.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_reforged"))
{
	::BalancedBackgrounds.hook("scripts/skills/perks/perk_rf_promised_potential", function( q )
	{
		q.create = @(__original) function()
		{
			__original();
			this.m.Name = "Embrace Asymmetry";
			this.m.Description = "Lean into your lopsided gifts and flaws before your training hardens.";
			this.m.Type = ::Const.SkillType.Perk;
			this.m.IsHidden = true;
			this.m.IsRefundable = false;
		};

		q.onAdded = @() function()
		{
			if (!this.m.IsNew)
			{
				return;
			}

			local actor = this.getContainer().getActor();

			if (actor == null)
			{
				return;
			}

			::BalancedBackgrounds.Economy.applyAsymmetryPairs(actor, ::BalancedBackgrounds.Params.EmbraceAsymmetryPairs, false);

			local remaining = ::Math.max(1, ::Const.XP.MaxLevelWithPerkpoints - actor.getLevel() + actor.m.LevelUps);
			actor.m.Attributes.clear();
			actor.fillAttributeLevelUpValues(remaining);

			if (actor.getBackground() != null)
			{
				actor.getBackground().adjustHiringCostBasedOnEquipment();
			}

			if (actor.getSkills() != null)
			{
				actor.getSkills().update();
			}
		};

		// Remove Reforged/Hardened's old Realized/Failed Potential level-up transformations.
		q.onUpdateLevel = @() function()
		{
		};

		// Restore standard perk tooltip (clearing Hardened's old 4-level countdown tooltip).
		q.getTooltip = @() function()
		{
			return this.skill.getTooltip();
		};
	});

	// Grant Tier-1 access to "Embrace Asymmetry" on every Asymmetrical background.
	::BalancedBackgrounds.hookTree("scripts/skills/backgrounds/character_background", function( q )
	{
		q.onBuildPerkTree = @(__original) function()
		{
			__original();

			if (::BalancedBackgrounds.Economy.isAsymmetricalBackground(this))
			{
				local actor = this.getContainer().getActor();

				if (actor != null)
				{
					local perkTree = actor.getPerkTree();

					if (perkTree != null && !perkTree.hasPerk("perk.rf_promised_potential"))
					{
						perkTree.addPerk("perk.rf_promised_potential", 1);
					}
				}
			}
		};
	});

	// Apply name, description, and before-level-up prerequisite to `perk.rf_promised_potential`.
	// Called both in QueueBucket.Late and again in QueueBucket.FirstWorldInit so Hardened's
	// `hooks_first_world_init/perks_adjusted.nut` cannot overwrite our description.
	::BalancedBackgrounds.applyEmbraceAsymmetryPerkDef <- function( _parseTooltips = false )
	{
		local name = "Embrace Asymmetry";
		local desc = ("UPD" in ::getroottable())
			? ::UPD.getDescription({
				Fluff = "Lean into your lopsided gifts and flaws before your training hardens.",
				Requirement = "Before spending any level-ups",
				Effects = [
					{
						Type = ::UPD.EffectType.OneTimeEffect,
						Description = [
							"Gain " + ::MSU.Text.colorPositive("+2") + " additional positive talent stars in random attributes, along with their " + ::MSU.Text.colorNegative("2") + " paired negative stars (red X)",
							"Pairs: HP/MDef, MAtk/Fat, MDef/Res, RAtk/Fat, RDef/Ini, Fat/HP, Res/RDef, Ini/HP",
							"If a negative star lands on an attribute with positive talent stars, a positive star is removed instead",
						],
					},
				],
			})
			: "Lean into your lopsided gifts and flaws before your training hardens.\n\nCan only be chosen before spending any level-ups. Grants [color=#1e861e]+2[/color] additional positive talent stars in random attributes along with their [color=#8f1e1e]2[/color] paired negative stars (removing a star if a negative star lands on a starred attribute).";

		if (_parseTooltips && ("Reforged" in ::getroottable()) && ("Mod" in ::Reforged) && ("Tooltips" in ::Reforged.Mod))
		{
			desc = ::Reforged.Mod.Tooltips.parseString(desc);
		}

		if ("Strings" in ::Const)
		{
			if ("PerkName" in ::Const.Strings)
			{
				::Const.Strings.PerkName.RF_PromisedPotential <- name;
			}
			if ("PerkDescription" in ::Const.Strings)
			{
				::Const.Strings.PerkDescription.RF_PromisedPotential <- desc;
			}
		}

		if ("Perks" in ::Const && "findById" in ::Const.Perks)
		{
			local perkDef = ::Const.Perks.findById("perk.rf_promised_potential");

			if (perkDef != null)
			{
				perkDef.Name = name;
				perkDef.Tooltip = desc;
				perkDef.verifyPrerequisites <- function( _player, _tooltip )
				{
					local spent = ("LevelUpsSpent" in _player.m)
						? _player.m.LevelUpsSpent
						: (_player.getLevel() - _player.getLevelUps() - 1);

					if (spent > 0)
					{
						_tooltip.push({
							id = 3,
							type = "hint",
							icon = "ui/icons/icon_locked.png",
							text = "Locked because this character has already spent a level-up"
						});
						return false;
					}

					return true;
				};
			}
		}
	};

	::BalancedBackgrounds.applyEmbraceAsymmetryPerkDef(false);
}
