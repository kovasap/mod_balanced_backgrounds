// =========================================================================================
// Balanced Backgrounds - Town Hire Dialog Backend Handler
// =========================================================================================
// 1. Exposes `BrosHired` and `NextBaseHiringCost` in `queryHireInformation()` so the Town
//    Hire Screen clearly displays how many brothers have been hired so far this run and why
//    signing costs have scaled up.
// 2. Hooks `onHireRosterEntry()` and adds `onHireRosterEntryWithoutEquipment(_entityID)`
//    (affecting only town recruits, never Campfire Retinue followers) so hiring a recruit
//    immediately returns updated `BrosHired`, `NextBaseHiringCost`, and refreshed
//    `RosterCosts` for all remaining recruits in the settlement roster.
// =========================================================================================

::BalancedBackgrounds.hook("scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module", function( q )
{
	// Build a map of `{ [entityID] = { FullMoneyCost, NoEquipMoneyCost, TryoutCost } }`
	// for every recruit still present in this town's hire roster after a hire completes.
	q.BB_buildUpdatedRosterCosts <- function()
	{
		local out = {};
		local roster = ::World.getRoster(this.m.RosterID);

		if (roster == null)
		{
			return out;
		}

		local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;

		foreach (e in roster.getAll())
		{
			if (e == null)
			{
				continue;
			}

			local fullCost = ::Math.ceil(e.getHiringCost() * mult).tointeger();
			local noEquipCost = ::Math.ceil(e.getBaseHiringCost() * mult).tointeger();
			out[e.getID()] <- {
				FullMoneyCost = fullCost,
				NoEquipMoneyCost = noEquipCost,
				TryoutCost = e.getTryoutCost()
			};
		}

		return out;
	};

	// Attach `BrosHired` and `NextBaseHiringCost` to the initial Hire Screen payload.
	q.queryHireInformation = @(__original) function()
	{
		local ret = __original();

		if (ret != null)
		{
			local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
			local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
			ret.BrosHired <- brosHired;
			ret.NextBaseHiringCost <- ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
			ret.HasCleverRecruiter <- ::BalancedBackgrounds.hasMod("mod_clever_recruiter") || ::BalancedBackgrounds.hasMod("clever_recruiter");
		}

		return ret;
	};

	// After a standard equipped hire succeeds, return updated BrosHired and remaining prices.
	q.onHireRosterEntry = @(__original) function( _entityID )
	{
		local ret = __original(_entityID);

		if (ret != null && ("Result" in ret) && ret.Result == 0)
		{
			local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
			local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.HiringCostMult : 1.0;
			ret.BrosHired <- brosHired;
			ret.NextBaseHiringCost <- ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger();
			ret.HasCleverRecruiter <- ::BalancedBackgrounds.hasMod("mod_clever_recruiter") || ::BalancedBackgrounds.hasMod("clever_recruiter");
			ret.RosterCosts <- this.BB_buildUpdatedRosterCosts();
		}

		return ret;
	};

	// Hire a settlement recruit without their starting equipment for their base signing cost.
	q.onHireRosterEntryWithoutEquipment <- function( _entityID )
	{
		local entity = this.findEntityWithinRoster(_entityID);

		if (entity == null)
		{
			return {
				Result = ::Const.UI.Error.RosterEntryNotFound,
				Assets = null
			};
		}

		local hiringCost = ::Math.ceil(entity.getBaseHiringCost() * ::World.Assets.m.HiringCostMult).tointeger();

		if (::World.Assets.getMoney() < hiringCost)
		{
			return {
				Result = ::Const.UI.Error.NotEnoughMoney,
				Assets = null
			};
		}

		if (::World.getPlayerRoster().getAll().len() + 1 > ::World.Assets.getBrothersMax())
		{
			return {
				Result = ::Const.UI.Error.NotEnoughRosterSpace,
				Assets = null
			};
		}

		// Unequip and remove all starting gear & bag items, then refresh character sprites.
		entity.getItems().clear();
		entity.getItems().updateAppearance();

		::World.getPlayerRoster().add(entity);
		::World.getRoster(this.m.RosterID).remove(entity);
		entity.onHired();
		entity.getSkills().update();

		::World.Assets.addMoney(-hiringCost);
		::World.Statistics.getFlags().increment("BrosHired");

		if (::World.getRoster(this.m.RosterID).getSize() == 0)
		{
			this.m.Parent.getMainDialogModule().reload();
		}

		local brosHired = ::BalancedBackgrounds.Economy.getBrosHiredCount();
		local mult = ::World.Assets.m.HiringCostMult;

		return {
			Result = 0,
			Assets = this.m.Parent.queryAssetsInformation(),
			BrosHired = brosHired,
			NextBaseHiringCost = ::Math.ceil(::BalancedBackgrounds.Economy.getBrosHiredBaseCost(brosHired) * mult).tointeger(),
			RosterCosts = this.BB_buildUpdatedRosterCosts()
		};
	};
});
