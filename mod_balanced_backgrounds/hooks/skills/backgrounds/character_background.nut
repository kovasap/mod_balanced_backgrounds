// =========================================================================================
// Balanced Backgrounds - Character Background Hooks
// =========================================================================================
// Hooks both the exact `character_background` base class and all background subclasses:
//   - Base class hooks:
//       * `onAdded` / `onDeserialize`: roll guaranteed pending level-ups for highborn
//         recruits (outside Day-1 Origin spawns) and remove Vanilla's hidden `DailyCost += 1`
//         bump and random `0.90..1.10` `DailyCostMult` variance.
//       * `onUpdate`: compute `DailyWage` purely from `BaseProperties` (preserving Avatar
//         0-wage rules, Manhunters unpaid Indebted rules, and flat event wage modifiers).
//       * `adjustHiringCostBasedOnEquipment`: set stat-based `BaseHiringCost` and
//         20%-discounted equipped `HiringCost`.
//   - Subclass tree hooks:
//       * `onChangeAttributes`: return each background's handcrafted case-by-case stat
//         modifiers plus the global `+7/+7` Resolve and Ranged Skill baseline bonus
//         (automatically updating Reforged's base attribute range tooltips as well).
// =========================================================================================

::BalancedBackgrounds.hook("scripts/skills/backgrounds/character_background", function( q )
{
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

	// Replace background preset wage compounding with pure BaseProperties-driven daily wages.
	q.onUpdate = @() function( _properties )
	{
		local isManhunterOrigin = ("State" in ::World)
			&& ::World.State != null
			&& ::World.Assets.getOrigin() != null
			&& ::World.Assets.getOrigin().getID() == "scenario.manhunters";

		local isUnpaidAvatarOrManhunterSlave = this.getContainer().hasSkill("trait.player")
			|| (isManhunterOrigin && this.getID() == "background.slave");

		if (isUnpaidAvatarOrManhunterSlave)
		{
			_properties.DailyWage = 0;
		}
		else
		{
			// Use `+=` so flat wage adjustments stored on BaseProperties.DailyWage by events
			// (such as raise demands) continue to apply on top of the stat-based wage.
			local actor = this.getContainer().getActor();
			_properties.DailyWage += ::BalancedBackgrounds.Economy.calcStatDailyWage(actor);
		}

		// Preserve Vanilla's non-Indebted XP penalty for the Manhunters origin.
		if (isManhunterOrigin && this.getID() != "background.slave")
		{
			_properties.XPGainMult *= 0.9;
		}
	};

	// Compute both equipment-free `BaseHiringCost` and 20%-discounted equipped `HiringCost`.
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
	// Apply case-by-case background stat modifiers + global +7/+7 Resolve & Ranged Skill
	// once at the outermost `onChangeAttributes()` call.
	q.onChangeAttributes = @(__original) function()
	{
		if (::BalancedBackgrounds.Temp.AttrOverrideDepth > 0)
		{
			return __original();
		}

		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(this);

		if (entry != null)
		{
			return ::BalancedBackgrounds.Economy.getAttributeChangesForBackground(this, null);
		}

		::BalancedBackgrounds.Temp.AttrOverrideDepth++;
		local rawDeltas = __original();
		::BalancedBackgrounds.Temp.AttrOverrideDepth--;

		return ::BalancedBackgrounds.Economy.getAttributeChangesForBackground(this, rawDeltas);
	};
});
