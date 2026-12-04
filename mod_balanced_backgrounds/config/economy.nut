// =========================================================================================
// Balanced Backgrounds - Uniform-Max Min-Boosts, Asymmetry Pairing & Stat/Star Economy
// =========================================================================================
// Core logic for Balanced Backgrounds v4:
//   1. Uniform Maximum Level-1 attributes across EVERY background (`BaseAttrRanges`),
//      with per-background higher minimums (`MinBoosts` in `background_stats.nut`)
//      reflecting Vanilla/mod specializations.
//   2. Standard random talent stars for all backgrounds, PLUS Asymmetrical Bros (the
//      weakest backgrounds) receive +1 paired positive/negative star on spawn and Tier-1
//      access to the reworked "Embrace Asymmetry" perk (+2 more paired stars before
//      spending any level-ups).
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

	// Normalize a raw talent value (handling unsigned U8 encoding `256 + t` for negative
	// talents `-1` -> 255, `-2` -> 254 during mid-deserialization callbacks).
	function normalizeTalentValue( _t )
	{
		return _t >= 128 ? (_t - 256) : _t;
	},

	// Query a background's original unmodded `onChangeAttributes()` safely via re-entrancy guard.
	function getRawAttributeChanges( _bg )
	{
		if (_bg == null)
		{
			return null;
		}

		::BalancedBackgrounds.Temp.AttrOverrideDepth++;
		local rawAttrs = _bg.onChangeAttributes();
		::BalancedBackgrounds.Temp.AttrOverrideDepth--;
		return rawAttrs;
	},

	// Resolve per-attribute `MinBoosts` table for `_bg`:
	//   - Handcrafted entry in `BackgroundStats` if present.
	//   - Otherwise (unlisted third-party background), derive positive boosts from original
	//     `onChangeAttributes()` midpoints, clamped to keep at least `FallbackMinRollSpan`.
	function getMinBoostsForBackground( _bg )
	{
		local p = ::BalancedBackgrounds.Params;
		local baseRanges = p.BaseAttrRanges;
		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);
		local boosts = {};

		if (entry != null)
		{
			foreach (k in this.AttrKeys)
			{
				local maxBoost = ::Math.max(0, baseRanges[k][1] - baseRanges[k][0]);
				boosts[k] <- this.clampInt(entry.MinBoosts[k], 0, maxBoost);
			}

			return boosts;
		}

		local rawAttrs = this.getRawAttributeChanges(_bg);

		foreach (k in this.AttrKeys)
		{
			local boost = 0;

			if (rawAttrs != null && (k in rawAttrs) && rawAttrs[k] != null && rawAttrs[k].len() >= 2)
			{
				local mid = 0.5 * (rawAttrs[k][0] + rawAttrs[k][1]);

				if (mid > 0.0)
				{
					local span = p.FallbackMinRollSpan[k];
					local maxBoost = ::Math.max(0, (baseRanges[k][1] - baseRanges[k][0]) - span);
					boost = this.clampInt(this.roundInt(mid), 0, maxBoost);
				}
			}

			boosts[k] <- boost;
		}

		return boosts;
	},

	// Return a fresh `onChangeAttributes()` delta table mapping Vanilla's human base ranges
	// to `[BaseMin + MinBoost, UniformMax]` for `_bg`.
	function getAttributeChangesForBackground( _bg )
	{
		local baseRanges = ::BalancedBackgrounds.Params.BaseAttrRanges;
		local boosts = this.getMinBoostsForBackground(_bg);
		local out = {};

		foreach (k in this.AttrKeys)
		{
			local b = baseRanges[k];
			local v = this.VanillaBaseHumanRanges[k];
			local minVal = ::Math.min(b[1], b[0] + boosts[k]);
			local maxVal = b[1];
			out[k] <- [ minVal - v[0], maxVal - v[1] ];
		}

		return out;
	},

	// Return true if `_bg` is classified as an Asymmetrical background (weakest vanilla/mod
	// backgrounds that receive +1 paired star/red X and "Embrace Asymmetry").
	function isAsymmetricalBackground( _bg )
	{
		if (_bg == null)
		{
			return false;
		}

		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);

		if (entry != null)
		{
			return entry.IsAsymmetrical;
		}

		// Fallback for unlisted third-party backgrounds: negative unmodded stat sum.
		local rawAttrs = this.getRawAttributeChanges(_bg);

		if (rawAttrs == null)
		{
			return false;
		}

		local sum = 0.0;

		foreach (k in this.AttrKeys)
		{
			if ((k in rawAttrs) && rawAttrs[k] != null && rawAttrs[k].len() >= 2)
			{
				sum += 0.5 * (rawAttrs[k][0] + rawAttrs[k][1]);
			}
		}

		return sum < ::BalancedBackgrounds.Params.FallbackAsymmetryStatSumThreshold;
	},

	// Apply `_numPairs` paired (+1 positive star, -1 paired negative star) trades onto
	// `_actor.m.Talents` using `Params.AsymmetryNegPair`.
	//   - Positive star increments a random eligible stat (`< 3`).
	//   - Negative star decrements its paired stat (`> -MaxNegativeTalentDepth`); if that
	//     stat already has positive stars, a positive star is removed.
	//   - When `_preferCleanNeg` is true (used on spawn), prefers pairs whose negative stat
	//     currently has `<= 0` stars so asymmetrical recruits reliably spawn with a red X.
	function applyAsymmetryPairs( _actor, _numPairs, _preferCleanNeg = false )
	{
		if (_actor == null || _numPairs <= 0)
		{
			return;
		}

		local p = ::BalancedBackgrounds.Params;
		local pairMap = p.AsymmetryNegPair;
		local maxNegDepth = ::Math.max(1, p.MaxNegativeTalentDepth);
		local talents = _actor.getTalents();

		if (talents == null || talents.len() < ::Const.Attributes.COUNT)
		{
			return;
		}

		for (local step = 0; step < _numPairs; ++step)
		{
			local nonNegCandidates = [];
			local cleanNegCandidates = [];
			local anyCandidates = [];

			for (local posAttr = 0; posAttr < ::Const.Attributes.COUNT; ++posAttr)
			{
				local negAttr = pairMap[posAttr];
				local posVal = this.normalizeTalentValue(talents[posAttr]);
				local negVal = this.normalizeTalentValue(talents[negAttr]);

				if (posVal < 3 && negVal > -maxNegDepth)
				{
					anyCandidates.push(posAttr);

					if (posVal >= 0)
					{
						nonNegCandidates.push(posAttr);

						if (negVal <= 0)
						{
							cleanNegCandidates.push(posAttr);
						}
					}
				}
			}

			local pool = null;

			if (_preferCleanNeg && cleanNegCandidates.len() > 0)
			{
				pool = cleanNegCandidates;
			}
			else if (nonNegCandidates.len() > 0)
			{
				pool = nonNegCandidates;
			}
			else if (anyCandidates.len() > 0)
			{
				pool = anyCandidates;
			}

			if (pool == null)
			{
				break;
			}

			local chosenPos = pool[::Math.rand(0, pool.len() - 1)];
			local chosenNeg = pairMap[chosenPos];
			talents[chosenPos] = this.normalizeTalentValue(talents[chosenPos]) + 1;
			talents[chosenNeg] = this.normalizeTalentValue(talents[chosenNeg]) - 1;
		}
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
	// the base uniform midpoint.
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
	// to the base Level-1 midpoint. Subtracts Hardened's global +5 HP bonus when present.
	function computeActorBaseSSP( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local u = p.BaseAttrRanges;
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

		// Add talent star economy contribution (both positive stars and negative red X / XX).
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
					totalSSP += t * p.NegativeStarEconomyMult * w;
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
