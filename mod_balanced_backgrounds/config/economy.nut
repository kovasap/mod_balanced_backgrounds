// =========================================================================================
// Balanced Backgrounds - Uniform Stats, Weighted Talent Rolling & Stat/Star Economy
// =========================================================================================
// Core logic for Balanced Backgrounds v3:
//   1. Uniform Level-1 attribute ranges across EVERY background (via `UniformAttrRanges`).
//   2. Background-weighted talent star rolling:
//        - +30% more positive talent stars (mean 3.90 vs. Vanilla 3.00).
//        - 50% of positive slots draw from the background's `Favored` stats (when open);
//          50% draw uniformly across all remaining open stats.
//        - Negative talent stars (`-1`, displayed as a red minus sign) reduce level-up
//          rolls to `[Min, Max - 1]`, weighted toward the background's `Disfavored` stats.
//        - Unknown third-party modded backgrounds automatically derive `Favored` /
//          `Disfavored` stats from their raw `onChangeAttributes()` modifiers.
//   3. Guaranteed starting pending level-ups for highborn / veteran backgrounds.
//   4. Pure `BaseProperties` + talent star SSP daily wages, equipment-free signing costs,
//      and 20%-discounted equipped hiring costs.
//
// Note: Uses only Vanilla-native ::Math methods so MSU is optional rather than required.
// =========================================================================================

::BalancedBackgrounds.Economy <- {
	EulerE = 2.718281828,

	AttrKeys = [
		"Hitpoints",
		"Bravery",
		"Stamina",
		"Initiative",
		"MeleeSkill",
		"RangedSkill",
		"MeleeDefense",
		"RangedDefense"
	],

	// Indexed 0..7 matching ::Const.Attributes enum order.
	AttrIndexToKey = [
		"Hitpoints",
		"Bravery",
		"Stamina",
		"Initiative",
		"MeleeSkill",
		"RangedSkill",
		"MeleeDefense",
		"RangedDefense"
	],

	// Vanilla base human Level-1 attribute ranges before background `onChangeAttributes()`.
	VanillaBaseHumanRanges = {
		Hitpoints = [ 50, 60 ],
		Bravery = [ 30, 40 ],
		Stamina = [ 90, 100 ],
		Initiative = [ 100, 110 ],
		MeleeSkill = [ 47, 57 ],
		RangedSkill = [ 32, 42 ],
		MeleeDefense = [ 0, 5 ],
		RangedDefense = [ 0, 5 ]
	},

	// Symmetric round-half-away-from-zero helper.
	function roundInt( _x )
	{
		return _x >= 0.0 ? ::Math.floor(_x + 0.5).tointeger() : (-::Math.floor(-_x + 0.5)).tointeger();
	},

	// Clamp an integer `_v` into `[_lo, _hi]` using Vanilla-native ::Math.min / ::Math.max.
	function clampInt( _v, _lo, _hi )
	{
		return ::Math.max(_lo, ::Math.min(_hi, _v));
	},

	// Normalize a raw talent value (handling unsigned U8 `255` encoding for `-1` during
	// mid-deserialization callbacks before `player.onDeserialize` finishes).
	function normalizeTalentValue( _t )
	{
		return _t >= 128 ? -1 : _t;
	},

	// Return a fresh `onChangeAttributes()` delta table mapping Vanilla's human base ranges
	// to `Params.UniformAttrRanges`.
	function getUniformAttributeChanges()
	{
		local uniform = ::BalancedBackgrounds.Params.UniformAttrRanges;
		local out = {};

		foreach (k in this.AttrKeys)
		{
			local u = uniform[k];
			local v = this.VanillaBaseHumanRanges[k];
			out[k] <- [ u[0] - v[0], u[1] - v[1] ];
		}

		return out;
	},

	// Roll an integer value from a weighted pair table `[ [value, weight], ... ]`.
	function rollWeightedValue( _pairs )
	{
		local total = 0;

		foreach (pair in _pairs)
		{
			total += ::Math.max(0, pair[1]);
		}

		if (total <= 0)
		{
			return _pairs.len() > 0 ? _pairs[0][0] : 0;
		}

		local r = ::Math.rand(1, total);
		local acc = 0;

		foreach (pair in _pairs)
		{
			acc += ::Math.max(0, pair[1]);

			if (r <= acc)
			{
				return pair[0];
			}
		}

		return _pairs[_pairs.len() - 1][0];
	},

	// Roll a positive talent star tier (1, 2, or 3) using `Params.PositiveTalentTierWeights`.
	function rollPositiveStarTier()
	{
		local w = ::BalancedBackgrounds.Params.PositiveTalentTierWeights;
		local w1 = ::Math.max(0, w[0]);
		local w2 = ::Math.max(0, w[1]);
		local w3 = ::Math.max(0, w[2]);
		local total = w1 + w2 + w3;

		if (total <= 0)
		{
			return 1;
		}

		local r = ::Math.rand(1, total);

		if (r <= w1)
		{
			return 1;
		}

		if (r <= w1 + w2)
		{
			return 2;
		}

		return 3;
	},

	// Derive fallback `Favored` and `Disfavored` attribute indices for unlisted third-party
	// modded backgrounds by inspecting their original `onChangeAttributes()` modifiers.
	function deriveFallbackAffinities( _bg )
	{
		local favored = [];
		local disfavored = [];

		if (_bg == null)
		{
			return { Favored = favored, Disfavored = disfavored };
		}

		::BalancedBackgrounds.Temp.AttrOverrideDepth++;
		local rawAttrs = _bg.onChangeAttributes();
		::BalancedBackgrounds.Temp.AttrOverrideDepth--;

		if (rawAttrs == null)
		{
			return { Favored = favored, Disfavored = disfavored };
		}

		for (local idx = 0; idx < ::Const.Attributes.COUNT; ++idx)
		{
			local key = this.AttrIndexToKey[idx];

			if (!(key in rawAttrs) || rawAttrs[key] == null || rawAttrs[key].len() < 2)
			{
				continue;
			}

			local mid = 0.5 * (rawAttrs[key][0] + rawAttrs[key][1]);
			local thresh = (key == "MeleeDefense" || key == "RangedDefense") ? 2.0 : 3.0;

			if (mid >= thresh)
			{
				favored.push(idx);
			}
			else if (mid <= -thresh)
			{
				disfavored.push(idx);
			}
		}

		return {
			Favored = favored,
			Disfavored = disfavored
		};
	},

	// Resolve `{ Favored = [...], Disfavored = [...] }` for a background instance.
	function getTalentAffinitiesForBackground( _bg )
	{
		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);

		if (entry != null)
		{
			return entry;
		}

		return this.deriveFallbackAffinities(_bg);
	},

	// Roll positive (`1..3`) and negative (`-1`) talent stars for `_actor`.
	function rollTalentsForActor( _actor )
	{
		local count = ::Const.Attributes.COUNT;
		local talents = array(count, 0);
		local bg = _actor != null ? _actor.getBackground() : null;

		if (bg != null && bg.isUntalented())
		{
			return talents;
		}

		local p = ::BalancedBackgrounds.Params;
		local affinities = this.getTalentAffinitiesForBackground(bg);
		local favored = affinities.Favored;
		local disfavored = affinities.Disfavored;

		// Track remaining unassigned attribute indices (0..7).
		local open = [];

		for (local i = 0; i < count; ++i)
		{
			open.push(i);
		}

		// 1. Roll positive talent stars (50% favored pool, 50% totally random across open stats).
		local maxPos = p.LeaveAtLeastOneNonPositiveAttr ? (count - 1) : count;
		local numPos = this.clampInt(this.rollWeightedValue(p.PositiveTalentCountWeights), 0, maxPos);

		for (local s = 0; s < numPos && open.len() > 0; ++s)
		{
			local chosen = -1;
			local favOpen = [];

			foreach (attrIdx in favored)
			{
				if (open.find(attrIdx) != null)
				{
					favOpen.push(attrIdx);
				}
			}

			if (favOpen.len() > 0 && ::Math.rand(1, 100) <= p.FavoredTalentChancePct)
			{
				chosen = favOpen[::Math.rand(0, favOpen.len() - 1)];
			}
			else
			{
				chosen = open[::Math.rand(0, open.len() - 1)];
			}

			local openPos = open.find(chosen);

			if (openPos != null)
			{
				open.remove(openPos);
			}

			talents[chosen] = this.rollPositiveStarTier();
		}

		// 2. Roll negative talent stars (`-1`, red minus sign) among remaining 0-star stats,
		//    weighted toward `Disfavored` stats.
		local numNeg = this.clampInt(this.rollWeightedValue(p.NegativeTalentCountWeights), 0, open.len());

		for (local s = 0; s < numNeg && open.len() > 0; ++s)
		{
			local chosen = -1;
			local disOpen = [];

			foreach (attrIdx in disfavored)
			{
				if (open.find(attrIdx) != null)
				{
					disOpen.push(attrIdx);
				}
			}

			if (disOpen.len() > 0 && ::Math.rand(1, 100) <= p.DisfavoredTalentChancePct)
			{
				chosen = disOpen[::Math.rand(0, disOpen.len() - 1)];
			}
			else
			{
				chosen = open[::Math.rand(0, open.len() - 1)];
			}

			local openPos = open.find(chosen);

			if (openPos != null)
			{
				open.remove(openPos);
			}

			talents[chosen] = -1;
		}

		return talents;
	},

	// Roll the starting character level (`1 + pendingLevelUps`) for `_bg`.
	// Highborn & veteran backgrounds with `PendingLevels = [min, max]` always start with
	// pending level-ups to spend; Origin Companions and Crisis Level-8+ recruits keep theirs.
	function rollStartingLevelForBackground( _bg )
	{
		if (_bg == null)
		{
			return 1;
		}

		local p = ::BalancedBackgrounds.Params;

		if (!p.EnableHighbornPendingLevels)
		{
			return _bg.m.Level;
		}

		// Preserve Day-1 Companions and fixed Level-8+ special/Crisis event recruits.
		if (_bg.getID() == "background.companion" || _bg.m.Level >= 8)
		{
			return _bg.m.Level;
		}

		local pendingRange = null;
		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);

		if (entry != null)
		{
			pendingRange = entry.PendingLevels;
		}
		else if (!_bg.isLowborn() && (_bg.isNoble() || _bg.m.DailyCost >= p.FallbackHighbornDailyCost || _bg.m.Level >= 2))
		{
			pendingRange = p.FallbackHighbornPendingRange;
		}

		if (pendingRange == null)
		{
			return _bg.m.Level;
		}

		local minPending = this.clampInt(pendingRange[0], 1, 6);
		local maxPending = this.clampInt(pendingRange[1], minPending, 6);
		local weights = p.PendingLevelWeights;
		local totalWeight = 0;

		for (local n = minPending; n <= maxPending; ++n)
		{
			local w = (n - 1 < weights.len()) ? ::Math.max(0, weights[n - 1]) : 1;
			totalWeight += w;
		}

		if (totalWeight <= 0)
		{
			return 1 + minPending;
		}

		local r = ::Math.rand(1, totalWeight);
		local cumulative = 0;

		for (local n = minPending; n <= maxPending; ++n)
		{
			local w = (n - 1 < weights.len()) ? ::Math.max(0, weights[n - 1]) : 1;
			cumulative += w;

			if (r <= cumulative)
			{
				return 1 + n;
			}
		}

		return 1 + maxPending;
	},

	// Compute the Standard Stat Point (SSP) value of an 8-attribute delta table relative to
	// the uniform midpoint.
	function computeSSPFromDeltas( _d )
	{
		local p = ::BalancedBackgrounds.Params;
		local weights = p.SSPWeights;
		local isDedicatedRanged = _d.RangedSkill >= 10.0 && _d.MeleeSkill <= 0.0;
		local isGlassArcher = _d.RangedSkill >= 20.0 && _d.MeleeSkill < 0.0;
		local totalSSP = 0.0;

		foreach (k in this.AttrKeys)
		{
			local val = _d[k];
			local w = weights[k];

			if (val < 0.0)
			{
				if (k == "Initiative" || k == "RangedDefense")
				{
					val *= p.SecondaryNegDiscount;
				}
				else if (k == "RangedSkill" && _d.MeleeSkill >= 5.0)
				{
					val *= p.OffRoleAttackNegDiscount;
				}
				else if ((k == "MeleeSkill" || k == "MeleeDefense") && isDedicatedRanged)
				{
					val *= p.OffRoleAttackNegDiscount;
				}
				else if ((k == "Hitpoints" || k == "Stamina") && isGlassArcher)
				{
					val *= p.GlassArcherBodyNegDiscount;
				}
			}

			totalSSP += val * w;
		}

		local posMeleeSSP = ::Math.maxf(0.0, _d.MeleeSkill * weights.MeleeSkill);
		local posRangedSSP = ::Math.maxf(0.0, _d.RangedSkill * weights.RangedSkill);

		if (posMeleeSSP > 0.0 && posRangedSSP > 0.0)
		{
			totalSSP -= p.DualOffenseDiscount * ::Math.minf(posMeleeSSP, posRangedSSP);
		}

		return totalSSP;
	},

	// Compute an individual character's combined BaseProperties + talent star SSP relative
	// to the uniform Level-1 midpoint. Subtracts Hardened's global +5 HP bonus when present.
	function computeActorBaseSSP( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local u = p.UniformAttrRanges;
		local b = _actor.getBaseProperties();
		local bg = _actor.getBackground();
		local hpOffset = (bg != null && ("HD_HitpointModifier" in bg.m)) ? bg.m.HD_HitpointModifier : 0;

		local deltas = {
			Hitpoints = (b.Hitpoints - hpOffset) - 0.5 * (u.Hitpoints[0] + u.Hitpoints[1]),
			Bravery = b.Bravery - 0.5 * (u.Bravery[0] + u.Bravery[1]),
			Stamina = b.Stamina - 0.5 * (u.Stamina[0] + u.Stamina[1]),
			Initiative = b.Initiative - 0.5 * (u.Initiative[0] + u.Initiative[1]),
			MeleeSkill = b.MeleeSkill - 0.5 * (u.MeleeSkill[0] + u.MeleeSkill[1]),
			RangedSkill = b.RangedSkill - 0.5 * (u.RangedSkill[0] + u.RangedSkill[1]),
			MeleeDefense = b.MeleeDefense - 0.5 * (u.MeleeDefense[0] + u.MeleeDefense[1]),
			RangedDefense = b.RangedDefense - 0.5 * (u.RangedDefense[0] + u.RangedDefense[1])
		};

		local totalSSP = this.computeSSPFromDeltas(deltas);

		// Add talent star economy contribution (both positive stars and negative `-1` stars).
		local talents = _actor.getTalents();

		if (talents != null && talents.len() >= ::Const.Attributes.COUNT)
		{
			local weights = p.SSPWeights;

			for (local i = 0; i < ::Const.Attributes.COUNT; ++i)
			{
				local t = this.normalizeTalentValue(talents[i]);

				if (t == 0)
				{
					continue;
				}

				local w = weights[this.AttrIndexToKey[i]];

				if (t > 0)
				{
					totalSSP += t * p.PositiveStarEconomyMult * w;
				}
				else
				{
					totalSSP -= p.NegativeStarEconomyMult * w;
				}
			}
		}

		return totalSSP;
	},

	// Compute daily wage (crowns/day) purely from current BaseProperties and talent stars.
	function calcStatDailyWage( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local bActor = this.computeActorBaseSSP(_actor);
		return ::Math.max(p.MinDailyWage, this.roundInt(p.DailyWageBase + p.DailyWagePerSSP * bActor));
	},

	// Compute equipment-free signing cost (crowns) from Level-1 BaseProperties + talent stars
	// plus Vanilla's power-law pending level-up surcharge `floor(500 * (Level - 1)^1.5)`.
	function calcBaseHiringCost( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local bActor = this.computeActorBaseSSP(_actor);
		local pendingLevels = ::Math.max(0, _actor.getLevel() - 1);
		local level1Cost = ::Math.maxf(20.0, p.HiringCostBaseMult * 10.0 * ::Math.pow(this.EulerE, p.HiringCostExpSlope * bActor));
		local pendingCost = pendingLevels > 0
			? ::Math.floor(p.PendingLevelCostMult * ::Math.pow(pendingLevels, p.PendingLevelCostExp))
			: 0.0;
		return 10 * ::Math.ceil((level1Cost + pendingCost) * 0.1).tointeger();
	},

	// Compute equipped signing cost (crowns): BaseHiringCost + 0.80 * item value (20% discount),
	// rounded up to the nearest 10 crowns.
	function calcEquippedHiringCost( _actor, _baseHiringCost )
	{
		local items = _actor.getItems().getAllItems();
		local equipCost = 0.0;

		foreach (item in items)
		{
			equipCost += item.getValue();
		}

		equipCost *= ::BalancedBackgrounds.Params.EquipmentHiringMult;
		return 10 * ::Math.ceil((_baseHiringCost + equipCost) * 0.1).tointeger();
	}
};
