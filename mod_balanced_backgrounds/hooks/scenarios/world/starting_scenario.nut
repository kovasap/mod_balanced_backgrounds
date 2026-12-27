// =========================================================================================
// Balanced Backgrounds - Starting Origin Scenario Hooks & Rebalancing
// =========================================================================================
// Wraps `starting_scenario` across all Vanilla, DLC, and Reforged origins so:
//   1. Day-1 Origin starting brothers preserve scenario-defined starting levels rather than
//      rolling tavern Highborn pending level-ups (`ScenarioSpawnDepth`).
//   2. Standard origin brothers use our Favored/Disfavored + random talent system, while
//      origins that depended on unbalanced backgrounds receive targeted rebalancing:
//        - Peasant Militia : BrosHired starts at 6; favored stars capped at 1* (no bonus
//                            star on specialized recruits; 2 slots for All-Arounders).
//        - Lone Wolf       : Level 5 Heroic Avatar (`HP*, Fat**, MAtk**, MDef**, Ini XX`)
//                            and 20% discount on Highborn pending-level surcharges.
//        - Gladiators      : Level 4 bespoke Lion / Bear / Viper archetypes plus restored
//                            high daily wages (2.0x starters, 1.25x company-wide).
//        - Manhunters      : BrosHired starts at 3; origin-only Captive debuff on Indebted
//                            (-4 MAtk, -2 MDef, favored stars capped at 1*, no bonus star).
//        - Davkul Cultists : BrosHired starts at 1; +15% hiring cost; rebalanced top-tier
//                            Chosen/Prophet raw stat bonuses (+10 HP, +3 MDef, +3 RDef).
//        - Anatomists      : Mixed starting trio roles (Scholar, Dissector, Field Guard)
//                            matching their Day-1 gear.
//   3. Because Reforged rebuilds dynamic perk trees in `onSpawnPlayer()` immediately after
//      `onSpawnAssets()`, all bespoke origin profiles align cleanly with their perk trees.
// =========================================================================================

// Append concise Balanced Backgrounds notes to modified origin descriptions on the
// New Campaign selection screen via `getDescription()` on the base class (since the
// base `starting_scenario` class does not define `create()`, and hooking `getDescription()`
// ensures our note appears cleanly after other mods' `create()` hooks).
::BalancedBackgrounds.hook("scripts/scenarios/world/starting_scenario", function( q )
{
	q.getDescription = @(__original) function()
	{
		local desc = __original();

		if (!::BalancedBackgrounds.Params.EnableOriginRebalance || typeof desc != "string")
		{
			return desc;
		}

		local id = this.getID();
		local note = null;

		if (id == "scenario.militia")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starts at 6 Bros Hired. Militia recruits do not roll random bonus stars beyond their background's favored stats.";
		}
		else if (id == "scenario.lone_wolf")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starts at Level 5 as a Heroic Champion (Favored MAtk/MDef/Fat/HP), +2 flat-cost grace hires (5 hires at 400c), and 20% off pre-leveled Highborn surcharges.";
		}
		else if (id == "scenario.rf_old_swordmaster" || id == "scenario.rf_random_solo")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] +2 flat-cost grace hires (first 5 hires stay at 400c base so solo origins reach a 6-man core before costs rise).";
		}
		else if (id == "scenario.trader" || id == "scenario.paladins")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] +1 flat-cost grace hire (first 4 hires stay at 400c base to reach a 6-man core before costs rise).";
		}
		else if (id == "scenario.raiders")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starts at 1 Bro Hired (4 starters; next 2 hires stay at 400c base to reach a 6-man core).";
		}
		else if (id == "scenario.gladiators")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Trio starts at Level 4 with bespoke Lion/Bear/Viper profiles, paying 2x daily wages (1.25x company-wide).";
		}
		else if (id == "scenario.manhunters")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starts at 3 Bros Hired. Indebted suffer -4 MAtk, -2 MDef, and no random bonus stars until whipped.";
		}
		else if (id == "scenario.cultists")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starts at 1 Bro Hired, +15% hiring cost, and toned-down Chosen/Prophet HP & Defense bonuses.";
		}
		else if (id == "scenario.anatomists")
		{
			note = "\n[color=#bcad8c]Balanced Backgrounds:[/color] Starting trio uses mixed Scholar, Dissector, and Field Guard stat profiles matching their gear.";
		}

		if (note != null && desc.find("Balanced Backgrounds:") == null)
		{
			local closeIdx = desc.find("[/p]");
			if (closeIdx != null)
			{
				local lastIdx = closeIdx;
				while (true)
				{
					local nextIdx = desc.find("[/p]", lastIdx + 4);
					if (nextIdx == null) break;
					lastIdx = nextIdx;
				}
				return desc.slice(0, lastIdx) + note + desc.slice(lastIdx);
			}
			return desc + note;
		}

		return desc;
	};
});

::BalancedBackgrounds.hookTree("scripts/scenarios/world/starting_scenario", function( q )
{
	// Apply origin-wide World.Assets modifiers (e.g. Cultists hiring friction).
	q.onInit = @(__original) function()
	{
		__original();

		local p = ::BalancedBackgrounds.Params;

		if (p.EnableOriginRebalance && this.getID() == "scenario.cultists" && ("State" in ::World) && ::World.State != null && ::World.Assets != null)
		{
			::World.Assets.m.HiringCostMult *= p.CultistsHiringCostMult;
		}
	};

	q.onSpawnAssets = @(__original) function()
	{
		::BalancedBackgrounds.Temp.ScenarioSpawnDepth++;

		try
		{
			__original();
			::BalancedBackgrounds.Temp.ScenarioSpawnDepth--;
		}
		catch (_err)
		{
			::BalancedBackgrounds.Temp.ScenarioSpawnDepth--;
			throw _err;
		}

		if (::BalancedBackgrounds.Temp.ScenarioSpawnDepth != 0 || !("State" in ::World) || ::World.State == null)
		{
			return;
		}

		local p = ::BalancedBackgrounds.Params;
		local econ = ::BalancedBackgrounds.Economy;
		local id = this.getID();
		local bros = ::World.getPlayerRoster().getAll();

		// Anchor early hiring costs to a 3-brother starting baseline across all origins
		// (including modded origins):
		//   - < 3 starting bros: grant `3 - startCount` extra flat-cost grace hires
		//     (`BB_OriginHireGrace`) so 1-bro starts get +2 and 2-bro starts get +1.
		//   - > 3 starting bros: initialize `BrosHired` to `min(6, startCount - 3)`
		//     (with explicit per-origin overrides for Militia, Manhunters, and Cultists).
		if (p.EnableOriginRebalance && ::World.Statistics != null)
		{
			local flags = ::World.Statistics.getFlags();
			local baseline = p.OriginBaselineStartingBros;
			local startCount = bros.len();
			local startHired = 0;
			local hireGrace = 0;

			if (id == "scenario.militia")
			{
				startHired = p.MilitiaStartingBrosHired;
			}
			else if (id == "scenario.manhunters")
			{
				startHired = p.ManhuntersStartingBrosHired;
			}
			else if (id == "scenario.cultists")
			{
				startHired = p.CultistsStartingBrosHired;
			}
			else if (startCount > baseline)
			{
				startHired = ::Math.min(p.MilitiaStartingBrosHired, startCount - baseline);
			}
			else if (startCount > 0 && startCount < baseline)
			{
				hireGrace = baseline - startCount;
			}

			flags.set("BB_OriginHireGrace", hireGrace);

			if (startHired > 0)
			{
				flags.set("BrosHired", startHired);
			}
		}

		for (local i = 0; i < bros.len(); ++i)
		{
			local bro = bros[i];

			if (bro == null || bro.getBackground() == null)
			{
				continue;
			}

			// 1. Lone Wolf: Heroic Level-5 Champion Avatar (exempt from single-Primary limit)
			if (p.EnableOriginRebalance && id == "scenario.lone_wolf" && bro.getFlags().get("IsPlayerCharacter"))
			{
				local targetLvl = ::Math.max(bro.getLevel(), p.LoneWolfStartingLevel);
				bro.m.Level = targetLvl;
				bro.m.LevelUps = targetLvl - 1;
				bro.m.PerkPoints = targetLvl - 1;

				econ.applyBespokeProfileToActor(bro, {
					Hitpoints    = 1,
					Stamina      = 1,
					MeleeSkill   = 1,
					MeleeDefense = 1
				});
				continue;
			}

			// 2. Gladiators: Bespoke Level-4 Lion / Bear / Viper archetypes matching traits & gear
			if (p.EnableOriginRebalance && id == "scenario.gladiators" && bro.getFlags().get("IsPlayerCharacter"))
			{
				local targetLvl = ::Math.max(bro.getLevel(), p.GladiatorsStartingLevel);
				bro.m.Level = targetLvl;
				bro.m.LevelUps = targetLvl - 1;
				bro.m.PerkPoints = targetLvl - 1;

				local skills = bro.getSkills();
				if (skills.hasSkill("trait.glorious_resolve"))
				{
					// The Lion: commanding, poised arena leader (4+2+1 = 7 pts)
					econ.applyBespokeProfileToActor(bro, {
						Bravery    = 1,
						Initiative = 1,
						MeleeSkill = 1
					});
				}
				else if (skills.hasSkill("trait.glorious_endurance"))
				{
					// The Bear: towering heavy brawler (4+2+1 = 7 pts)
					econ.applyBespokeProfileToActor(bro, {
						Hitpoints  = 1,
						Stamina    = 1,
						MeleeSkill = 1
					});
				}
				else
				{
					// The Viper: lightning-fast quickness duelist (4+1+1 = 6 pts)
					econ.applyBespokeProfileToActor(bro, {
						Hitpoints  = 1,
						Initiative = 1,
						MeleeSkill = 1
					});
				}
				continue;
			}

			// 3. Anatomists: Mixed Day-1 trio roles (Scholar, Dissector, Field Guard)
			if (p.EnableOriginRebalance && id == "scenario.anatomists")
			{
				if (i == 1)
				{
					// Dissector (dagger & wanderer's coat): nimble blade-surgeon (4+2+1 = 7 pts)
					econ.applyBespokeProfileToActor(bro, {
						Bravery    = 1,
						Initiative = 1,
						MeleeSkill = 1
					});
					continue;
				}
				else if (i == 2)
				{
					// Field Guard (kettle helm & spear): steady frontline protector (4+2+1 = 7 pts)
					econ.applyBespokeProfileToActor(bro, {
						Hitpoints    = 1,
						Bravery      = 1,
						MeleeDefense = 1
					});
					continue;
				}
				// i == 0 keeps standard Anatomist (Res*, RAtk*, HP*, RDef*)
			}

			if (id == "scenario.lone_wolf")
			{
				// Fallback when origin rebalance is disabled: undo Vanilla -2 MDef tweak.
				bro.getBaseProperties().MeleeDefense += 2;
			}

			econ.applyStandardTalentsToActor(bro);
		}
	};
});
