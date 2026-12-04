// =========================================================================================
// Balanced Backgrounds - Player Entity Hooks
// =========================================================================================
// Hooks `scripts/entity/tactical/player` to:
//   1. Store and lazily compute equipment-free `BaseHiringCost`, and scale `getTryoutCost()`
//      from `BaseHiringCost` rather than equipped `HiringCost`.
//   2. Replace `fillTalentValues()` with background-weighted positive (+30% more common) and
//      negative (`-1`, red minus sign) talent star rolling, then refresh `BaseHiringCost`,
//      `HiringCost`, and `DailyWage` so costs reflect rolled stars.
//   3. Hook `fillAttributeLevelUpValues()` so negative (`-1`) talents roll `[Min, Max - 1]`
//      on each regular level-up (`-0.5/level`, always `>= 1`), without interfering with
//      Vanilla, Reforged, or Hardened positive-star logic.
//   4. Safely serialize and deserialize `-1` talents inside Vanilla's existing `U8` talent
//      slots using sentinel `255` (zero extra save bytes, safe mid-campaign add/remove).
//   5. Hook Reforged's `getProjectedAttributes()` (when Reforged is loaded) so Level-11
//      attribute projections accurately reflect negative talents.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/entity/tactical/player", function( q )
{
	q.m.BaseHiringCost <- 0;

	// Return the recruit's equipment-free signing cost, computing it lazily if loaded from a save.
	q.getBaseHiringCost <- function()
	{
		if (this.m.BaseHiringCost <= 0)
		{
			this.m.BaseHiringCost = ::BalancedBackgrounds.Economy.calcBaseHiringCost(this);
		}

		return this.m.BaseHiringCost;
	};

	// Calculate tryout cost from equipment-free `BaseHiringCost`, respecting Hardened's
	// `TryoutCostPct` when present or Vanilla's 10% rate otherwise.
	q.getTryoutCost = @() function()
	{
		local baseCost = this.getBaseHiringCost();
		local pct = ("TryoutCostPct" in ::Const.World.Assets) ? ::Const.World.Assets.TryoutCostPct : 0.1;
		local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.TryoutPriceMult : 1.0;
		local tryoutCost = (25.0 + baseCost * pct) * mult;
		return ::Math.ceil(::Math.maxf(10.0, ::Math.minf(baseCost - 25.0, tryoutCost))).tointeger();
	};

	// Roll background-weighted positive and negative talent stars, then refresh hiring costs
	// and daily wage (since Vanilla's `setStartValuesEx` calls `addEquipment` and `Skills.update`
	// before `fillTalentValues`).
	q.fillTalentValues = @() function()
	{
		this.m.Talents = ::BalancedBackgrounds.Economy.rollTalentsForActor(this);

		if (this.getBackground() != null)
		{
			this.getBackground().adjustHiringCostBasedOnEquipment();
		}

		if (this.getSkills() != null)
		{
			this.getSkills().update();
		}
	};

	// Apply negative (`-1`) talent level-up roll range `[Min, max(Min, Max - 1)]`.
	// Temporarily masks `< 0` talents as `0` during `__original()` so Vanilla/Reforged/Hardened
	// do not subtract from `Min` (which could roll 0 on MeleeSkill/MeleeDefense).
	q.fillAttributeLevelUpValues = @(__original) function( _amount, _maxOnly = false, _minOnly = false )
	{
		local negIndices = [];

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] < 0)
			{
				negIndices.push(i);
				this.m.Talents[i] = 0;
			}
		}

		__original(_amount, _maxOnly, _minOnly);

		foreach (idx in negIndices)
		{
			this.m.Talents[idx] = -1;
		}

		if (_amount <= 0 || _maxOnly || _minOnly || negIndices.len() == 0)
		{
			return;
		}

		foreach (idx in negIndices)
		{
			local lvlCfg = ::Const.AttributesLevelUp[idx];
			local minGain = lvlCfg.Min;
			local maxGain = ::Math.max(minGain, lvlCfg.Max - 1);

			for (local j = 0; j < _amount && j < this.m.Attributes[idx].len(); ++j)
			{
				this.m.Attributes[idx][j] = ::Math.rand(minGain, maxGain);
			}
		}
	};

	// Encode `-1` talents as `255` before Vanilla's `writeU8(this.m.Talents[i])`, then restore.
	q.onSerialize = @(__original) function( _out )
	{
		local negIndices = [];

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] < 0)
			{
				negIndices.push(i);
				this.m.Talents[i] = 255;
			}
		}

		__original(_out);

		foreach (idx in negIndices)
		{
			this.m.Talents[idx] = -1;
		}
	};

	// Decode `255` (or any `>= 128`) U8 talent byte back to `-1` after Vanilla's `onDeserialize`.
	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);

		local converted = false;

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] >= 128)
			{
				this.m.Talents[i] = -1;
				converted = true;
			}
		}

		if (converted)
		{
			if (this.m.Background != null)
			{
				this.m.Background.adjustHiringCostBasedOnEquipment();
			}

			if (this.m.Skills != null)
			{
				this.m.Skills.update();
			}
		}
	};

	// Adjust Reforged's Level-11 attribute projections for any attribute with a negative talent.
	if (::BalancedBackgrounds.hasMod("mod_reforged"))
	{
		q.getProjectedAttributes = @(__original) function()
		{
			local ret = __original();
			local hasNeg = false;

			for (local i = 0; i < this.m.Talents.len(); ++i)
			{
				if (this.m.Talents[i] < 0)
				{
					hasNeg = true;
					break;
				}
			}

			if (!hasNeg)
			{
				return ret;
			}

			local properties = this.getBaseProperties().getClone();
			local wasUpdating = this.getSkills().m.IsUpdating;
			this.getSkills().m.IsUpdating = true;

			foreach (s in this.getSkills().getSkillsByFunction(@( _skill ) _skill.isType(::Const.SkillType.Trait) || _skill.isType(::Const.SkillType.PermanentInjury)))
			{
				s.onUpdate(properties);
			}

			this.getSkills().m.IsUpdating = wasUpdating;

			local levelUpsRemaining = ::Math.max(::Const.XP.MaxLevelWithPerkpoints - this.getLevel() + this.getLevelUps(), 0);
			local originalCurrent = this.m.CurrentProperties;
			this.m.CurrentProperties = properties;

			foreach (attributeName, attribute in ::Const.Attributes)
			{
				if (attribute == ::Const.Attributes.COUNT)
				{
					continue;
				}

				if (attribute >= this.m.Talents.len() || this.m.Talents[attribute] >= 0)
				{
					continue;
				}

				local lvlCfg = ::Const.AttributesLevelUp[attribute];
				local minGain = lvlCfg.Min;
				local maxGain = ::Math.max(minGain, lvlCfg.Max - 1);
				local propName = attributeName == "Fatigue" ? "Stamina" : attributeName;

				local minChange = minGain * levelUpsRemaining;
				local maxChange = maxGain * levelUpsRemaining;
				local minProj = 0;
				local maxProj = 0;

				properties[propName] += minChange;
				if (attributeName == "Fatigue")
				{
					minProj = ::BalancedBackgrounds.hasMod("mod_hardened") ? properties.getStamina() : this.getFatigueMax();
				}
				else if (attributeName == "Hitpoints")
				{
					minProj = this.getHitpointsMax();
				}
				else
				{
					minProj = properties["get" + attributeName]();
				}
				properties[propName] -= minChange;

				properties[propName] += maxChange;
				if (attributeName == "Fatigue")
				{
					maxProj = ::BalancedBackgrounds.hasMod("mod_hardened") ? properties.getStamina() : this.getFatigueMax();
				}
				else if (attributeName == "Hitpoints")
				{
					maxProj = this.getHitpointsMax();
				}
				else
				{
					maxProj = properties["get" + attributeName]();
				}
				properties[propName] -= maxChange;

				ret[attribute] = [ minProj, maxProj ];
			}

			this.m.CurrentProperties = originalCurrent;
			return ret;
		};
	}
});
