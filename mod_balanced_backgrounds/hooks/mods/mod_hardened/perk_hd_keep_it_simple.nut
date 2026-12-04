// =========================================================================================
// Balanced Backgrounds - Hardened Perk Rework: Keep it Simple
// =========================================================================================
// Reworks Hardened's `perk.hd_keep_it_simple` (when Hardened is installed):
//   - +10% damage to all basic attacks (the primary/first attack skill of any equipped
//     weapon, plus unarmed Hand to Hand).
//   - -10% accuracy and -20% damage to all non-basic attacks.
// =========================================================================================

if (::BalancedBackgrounds.hasMod("mod_hardened"))
{
	::BalancedBackgrounds.hook("scripts/skills/perks/perk_hd_keep_it_simple", function( q )
	{
		q.m.BasicDamageMult <- 1.10;
		q.m.NonBasicDamageMult <- 0.80;
		q.m.NonBasicAccuracyPenalty <- -10;

		// Remove Hardened's old flat +10 MAtk/RAtk, -5 MDef/RDef modifiers.
		q.onUpdate = @() function( _properties )
		{
		};

		// Determine whether `_skill` is a basic attack: unarmed `actives.hand_to_hand` or
		// the primary (first) attack skill granted by an equipped Weapon item.
		q.BB_isBasicAttack <- function( _skill )
		{
			if (_skill == null || !_skill.isAttack())
			{
				return false;
			}

			if (_skill.getID() == "actives.hand_to_hand")
			{
				return true;
			}

			local item = _skill.getItem();

			if (item == null || !item.isItemType(::Const.Items.ItemType.Weapon))
			{
				return false;
			}

			if (!("m" in item) || !("SkillPtrs" in item.m) || item.m.SkillPtrs == null)
			{
				return false;
			}

			foreach (s in item.m.SkillPtrs)
			{
				if (s != null && s.isAttack())
				{
					return s == _skill || s.getID() == _skill.getID();
				}
			}

			return false;
		};

		// Apply +10% damage to basic attacks, or -10% accuracy and -20% damage to non-basic attacks.
		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			__original(_skill, _targetEntity, _properties);

			if (_skill == null || !_skill.isAttack())
			{
				return;
			}

			if (this.BB_isBasicAttack(_skill))
			{
				_properties.DamageTotalMult *= this.m.BasicDamageMult;
			}
			else
			{
				_properties.DamageTotalMult *= this.m.NonBasicDamageMult;
				_properties.MeleeSkill += this.m.NonBasicAccuracyPenalty;
				_properties.RangedSkill += this.m.NonBasicAccuracyPenalty;
			}
		};

		// Show the -10% accuracy penalty in combat hit-chance factor breakdowns.
		q.onGetHitFactors = @(__original) function( _skill, _targetTile, _tooltip )
		{
			__original(_skill, _targetTile, _tooltip);

			if (_skill == null || !_skill.isAttack() || this.BB_isBasicAttack(_skill))
			{
				return;
			}

			if (_targetTile == null || !_targetTile.IsOccupiedByActor)
			{
				return;
			}

			local perkLabel = ("Reforged" in ::getroottable())
				? ::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedPerkName(this))
				: this.getName();

			_tooltip.push({
				icon = "ui/tooltips/negative.png",
				text = ::MSU.Text.colorNegative(this.m.NonBasicAccuracyPenalty + "% ") + perkLabel
			});
		};
	});

	// Update the perk description string and perk definition tooltip.
	local newDesc = ("UPD" in ::getroottable())
		? ::UPD.getDescription({
			Fluff = "Not every problem needs a clever solution.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						::MSU.Text.colorPositive("+10%") + " damage with basic attacks",
						::MSU.Text.colorNegative("-10%") + " [Hitchance|Concept.Hitchance] and " + ::MSU.Text.colorNegative("-20%") + " damage with non-basic attacks",
					],
				},
			],
		})
		: "Not every problem needs a clever solution.\n\nGrants [color=#1e861e]+10%[/color] damage to all basic attacks, and [color=#8f1e1e]-10%[/color] accuracy and [color=#8f1e1e]-20%[/color] damage to all non-basic attacks.";

	if ("Strings" in ::Const && "PerkDescription" in ::Const.Strings)
	{
		::Const.Strings.PerkDescription.HD_KeepItSimple <- newDesc;
	}

	if ("Perks" in ::Const && "findById" in ::Const.Perks)
	{
		local perkDef = ::Const.Perks.findById("perk.hd_keep_it_simple");

		if (perkDef != null)
		{
			perkDef.Tooltip = newDesc;
		}
	}
}
