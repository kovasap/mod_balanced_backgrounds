// =========================================================================================
// Balanced Backgrounds - Player Entity Hooks
// =========================================================================================
// Hooks `scripts/entity/tactical/player` to:
//   1. Dynamically compute `getBaseHiringCost()`, `getHiringCost()`, and `getTryoutCost()`
//      from the current run-wide `BrosHired` counter (plus Highborn pending level-ups and
//      20%-discounted gear), so town recruits always reflect the current hire tier even
//      after hiring another recruit in the same visit.
//   2. Populate `m.Talents` in `fillTalentValues()` using each background's Favored (+1/+2)
//      and Disfavored (-1/-2) stat affinities plus random positive stars on non-disfavored
//      stats (preserving pre-assigned Companion stars on `isUntalented()` origins).
//   3. Hook `fillAttributeLevelUpValues()` so negative talents roll `[Min, max(Min, Max + t)]`
//      on each regular level-up (`-1` -> `-0.5/level`, `-2` -> `-1.0/level`, always `>= 1`).
//   4. Safely serialize and deserialize negative talents (`-1`, `-2`) inside Vanilla's
//      existing `U8` talent slots using `256 + t` (`255`, `254` — zero extra save bytes).
//   5. Hook Reforged's `getProjectedAttributes()` so Level-11 attribute projections
//      accurately reflect `-1` and `-2` negative talents.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/entity/tactical/player", function( q )
{
	q.m.BaseHiringCost <- 0;
	q.m.BB_RolledTalents <- null;
	q.m.BB_HiringCostNoiseMult <- null;

	// Return this recruit's cached per-brother +/- random signing cost multiplier (e.g. 0.95..1.05).
	q.getHiringCostNoiseMult <- function()
	{
		if (this.m.BB_HiringCostNoiseMult == null)
		{
			local pct = ::Math.max(0, ::BalancedBackgrounds.Params.HiringCostNoisePct);
			this.m.BB_HiringCostNoiseMult = pct > 0
				? (::Math.rand(100 - pct, 100 + pct) * 0.01)
				: 1.0;
		}

		return this.m.BB_HiringCostNoiseMult;
	};

	// Dynamically compute equipment-free signing cost using current `BrosHired` + pending levels.
	q.getBaseHiringCost <- function()
	{
		local cost = ::BalancedBackgrounds.Economy.calcBaseHiringCost(this);
		this.m.BaseHiringCost = cost;
		return cost;
	};

	// Dynamically compute equipped signing cost (`BaseHiringCost + 0.80 * gear value`).
	q.getHiringCost = @() function()
	{
		local baseCost = this.getBaseHiringCost();
		local fullCost = ::BalancedBackgrounds.Economy.calcEquippedHiringCost(this, baseCost);
		this.m.HiringCost = fullCost;
		return fullCost;
	};

	// Compute tryout cost from equipment-free `BaseHiringCost` (capped at `TryoutMaxCost`).
	q.getTryoutCost = @() function()
	{
		return ::BalancedBackgrounds.Economy.calcTryoutCost(this);
	};

	// Assign guaranteed Favored/Disfavored talent stars plus random positive stars on
	// non-disfavored attributes for all brothers (including Companions and event recruits),
	// then refresh hiring costs & skills.
	q.fillTalentValues = @(__original) function()
	{
		local bg = this.getBackground();

		if (bg != null)
		{
			::BalancedBackgrounds.Economy.rollTalentsForActor(this);
		}
		else
		{
			__original();
		}

		this.m.BB_RolledTalents = clone this.m.Talents;

		if (bg != null)
		{
			bg.adjustHiringCostBasedOnEquipment();
		}

		if (this.getSkills() != null)
		{
			this.getSkills().update();
		}
	};

	// Ensure event recruits whose scripts overwrite `m.Talents` after `setStartValuesEx()`
	// (such as King's Guard or Anatomist Blighted Guy) keep our standard Favored/Disfavored
	// + random talents when joining the company.
	q.onHired = @(__original) function()
	{
		if (this.m.BB_RolledTalents != null && this.m.Talents != null)
		{
			local overwritten = this.m.Talents.len() != this.m.BB_RolledTalents.len();

			if (!overwritten)
			{
				for (local i = 0; i < this.m.Talents.len(); ++i)
				{
					if (this.m.Talents[i] != this.m.BB_RolledTalents[i])
					{
						overwritten = true;
						break;
					}
				}
			}

			if (overwritten)
			{
				this.m.Talents = clone this.m.BB_RolledTalents;
				this.m.Attributes = [];
				this.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);

				if (this.getSkills() != null)
				{
					this.getSkills().update();
				}
			}
		}

		__original();
	};

	// When a player brother of Level >= VeteranDeathRefundMinLevel (4) dies permanently
	// in combat (not merely knocked unconscious into the survivor roster), decrement
	// `BrosHired` by 1 so natural veteran losses do not inflate future hiring costs.
	q.onDeath = @(__original) function( _killer, _skill, _tile, _fatalityType )
	{
		__original(_killer, _skill, _tile, _fatalityType);

		if (!this.m.IsGuest && !this.Tactical.State.isScenarioMode() && _fatalityType != ::Const.FatalityType.Unconscious)
		{
			::BalancedBackgrounds.Economy.onVeteranBrotherDied(this);
		}
	};

	// Apply negative talent level-up roll ranges:
	//   -1 (red X)  : [Min, max(Min, Max - 1)] (-0.5/level)
	//   -2 (red XX) : [Min, max(Min, Max - 2)] (-1.0/level)
	// Temporarily masks `< 0` talents as `0` during `__original()` so Vanilla/Reforged/Hardened
	// do not subtract from `Min` (which could roll 0 on MeleeSkill/MeleeDefense).
	q.fillAttributeLevelUpValues = @(__original) function( _amount, _maxOnly = false, _minOnly = false )
	{
		local negEntries = [];

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] < 0)
			{
				negEntries.push([ i, this.m.Talents[i] ]);
				this.m.Talents[i] = 0;
			}
		}

		__original(_amount, _maxOnly, _minOnly);

		foreach (pair in negEntries)
		{
			this.m.Talents[pair[0]] = pair[1];
		}

		if (_amount <= 0 || _maxOnly || _minOnly || negEntries.len() == 0)
		{
			return;
		}

		foreach (pair in negEntries)
		{
			local idx = pair[0];
			local tVal = pair[1];
			local lvlCfg = ::Const.AttributesLevelUp[idx];
			local minGain = lvlCfg.Min;
			local maxGain = ::Math.max(minGain, lvlCfg.Max + tVal);

			for (local j = 0; j < _amount && j < this.m.Attributes[idx].len(); ++j)
			{
				this.m.Attributes[idx][j] = ::Math.rand(minGain, maxGain);
			}
		}
	};

	// Encode negative talents (`-1` -> 255, `-2` -> 254) before Vanilla's `writeU8`, then restore.
	q.onSerialize = @(__original) function( _out )
	{
		local negEntries = [];

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] < 0)
			{
				negEntries.push([ i, this.m.Talents[i] ]);
				this.m.Talents[i] = 256 + this.m.Talents[i];
			}
		}

		__original(_out);

		foreach (pair in negEntries)
		{
			this.m.Talents[pair[0]] = pair[1];
		}
	};

	// Decode unsigned `>= 128` U8 talent bytes (`255` -> -1, `254` -> -2) after `onDeserialize`.
	q.onDeserialize = @(__original) function( _in )
	{
		__original(_in);

		local converted = false;

		for (local i = 0; i < this.m.Talents.len(); ++i)
		{
			if (this.m.Talents[i] >= 128)
			{
				this.m.Talents[i] = this.m.Talents[i] - 256;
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

				local tVal = this.m.Talents[attribute];
				local lvlCfg = ::Const.AttributesLevelUp[attribute];
				local minGain = lvlCfg.Min;
				local maxGain = ::Math.max(minGain, lvlCfg.Max + tVal);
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
