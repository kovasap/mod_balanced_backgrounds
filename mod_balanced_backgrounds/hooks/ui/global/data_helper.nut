// =========================================================================================
// Balanced Backgrounds - UI Data Helper Hook
// =========================================================================================
// 1. Extends each settlement recruit's hire payload with live `FullMoneyCost`,
//    `NoEquipMoneyCost`, `TryoutCost`, and `HasEquipment` computed from the current
//    run-wide `BrosHired` counter, enabling live toggling of "Include Equipment".
// 2. Attaches expected Level-11 Endgame Potential values (`bbProj*`, including traits,
//    permanent injuries, and talent stars/Xs while excluding gear and temporary effects)
//    to Character Screen stat payloads for the "Endgame Potential" checkbox.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/ui/global/data_helper", function( q )
{
	// Extend the recruit UI payload with live BrosHired-scaled equipped and unequipped prices.
	q.convertEntityHireInformationToUIData = @(__original) function( _entity )
	{
		local ret = __original(_entity);

		if (ret == null || _entity == null || _entity.getBackground() == null)
		{
			return ret;
		}

		local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
		local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
		local fullCost = ::Math.ceil(_entity.getHiringCost() * mult).tointeger();
		local noEquipCost = ::Math.ceil(_entity.getBaseHiringCost() * mult).tointeger();

		ret.InitialMoneyCost = fullCost;
		ret.FullMoneyCost <- fullCost;
		ret.NoEquipMoneyCost <- noEquipCost;
		ret.TryoutCost = _entity.getTryoutCost();
		ret.HasEquipment <- _entity.getItems().getAllItems().len() > 0;
		ret.BB_BrosHired <- brosHired;
		ret.BB_NextBaseHiringCost <- ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
		ret.BB_HasCleverRecruiter <- ::BalancedBackgrounds.hasMod("mod_clever_recruiter") || ::BalancedBackgrounds.hasMod("clever_recruiter");

		local bg = _entity.getBackground();
		local profile = ::BalancedBackgrounds.Economy.getBackgroundProfile(bg);
		local summary = ::BalancedBackgrounds.Economy.getSignatureSummary(bg);
		ret.BB_BackgroundAffinities <- {
			IsAllArounder = profile.IsAllArounder,
			Hitpoints     = profile.Affinities.Hitpoints,
			Stamina       = profile.Affinities.Stamina,
			Bravery       = profile.Affinities.Bravery,
			Initiative    = profile.Affinities.Initiative,
			MeleeSkill    = profile.Affinities.MeleeSkill,
			RangedSkill   = profile.Affinities.RangedSkill,
			MeleeDefense  = profile.Affinities.MeleeDefense,
			RangedDefense = profile.Affinities.RangedDefense,
			MinRandom     = summary.MinRandom,
			MaxRandom     = summary.MaxRandom
		};

		return ret;
	};

	// Attach expected Level-11 Endgame Potential (traits + permanent injuries only) to
	// Character Screen stat payloads for the "Endgame Potential" toggle.
	q.addStatsToUIData = @(__original) function( _entity, _target )
	{
		__original(_entity, _target);

		local proj = ::BalancedBackgrounds.Economy.computeExpectedProjectedStats(_entity);

		if (proj != null)
		{
			_target.bbProjHitpoints    <- proj.Hitpoints;
			_target.bbProjFatigue      <- proj.Fatigue;
			_target.bbProjBravery      <- proj.Bravery;
			_target.bbProjInitiative   <- proj.Initiative;
			_target.bbProjMeleeSkill   <- proj.MeleeSkill;
			_target.bbProjRangeSkill   <- proj.RangeSkill;
			_target.bbProjMeleeDefense <- proj.MeleeDefense;
			_target.bbProjRangeDefense <- proj.RangeDefense;
		}
	};
});
