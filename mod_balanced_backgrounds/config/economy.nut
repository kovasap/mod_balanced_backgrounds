// =========================================================================================
// Balanced Backgrounds - Stat Resolution, Pending Levels & Stat-Based Economy
// =========================================================================================
// Replaces the old formulaic star-redistribution solver with:
//   1. Case-by-case per-background attribute lookup (`BackgroundStats`) plus the global
//      `+7/+7` Resolve and Ranged Skill baseline bonus (and a gentle clamp fallback for
//      unlisted third-party modded backgrounds).
//   2. Guaranteed starting pending level-ups for highborn / veteran backgrounds.
//   3. Pure `BaseProperties`-driven daily wages, equipment-free signing costs, and
//      20%-discounted equipped hiring costs.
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

	// Base human Level-1 midpoints prior to GlobalBraveryBonus / GlobalRangedSkillBonus.
	BaseHumanMidpoint = {
		Hitpoints = 55.0,
		Bravery = 35.0,
		Stamina = 95.0,
		Initiative = 105.0,
		MeleeSkill = 52.0,
		RangedSkill = 37.0,
		MeleeDefense = 2.5,
		RangedDefense = 2.5
	},

	// Symmetric round-half-away-from-zero helper.
	function roundInt( _x )
	{
		return _x >= 0.0 ? ::Math.floor(_x + 0.5).tointeger() : (-::Math.floor(-_x + 0.5)).tointeger();
	},

	// Clamp an integer _v into [_lo, _hi] using Vanilla-native ::Math.min / ::Math.max.
	function clampInt( _v, _lo, _hi )
	{
		return ::Math.max(_lo, ::Math.min(_hi, _v));
	},

	// Resolve `onChangeAttributes()` for `_bg`:
	//   - If `_bg` has an explicit handcrafted entry in `BackgroundStats`, use its modifiers.
	//   - Otherwise (unknown third-party modded background), clamp `_rawAttrs` to `FallbackClamp`.
	//   - Always add `GlobalBraveryBonus` (+7/+7) and `GlobalRangedSkillBonus` (+7/+7).
	function getAttributeChangesForBackground( _bg, _rawAttrs )
	{
		local p = ::BalancedBackgrounds.Params;
		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);
		local out = {};

		if (entry != null)
		{
			foreach (k in this.AttrKeys)
			{
				local pair = entry.Attrs[k];
				out[k] <- [ pair[0], pair[1] ];
			}
		}
		else
		{
			foreach (k in this.AttrKeys)
			{
				local lim = p.FallbackClamp[k];
				local raw = (_rawAttrs != null && (k in _rawAttrs)) ? _rawAttrs[k] : [ 0, 0 ];
				local lo = this.clampInt(raw[0], lim[0], lim[1]);
				local hi = this.clampInt(raw[1], lim[0], lim[1]);
				out[k] <- [ lo, hi ];
			}
		}

		out.Bravery[0] += p.GlobalBraveryBonus;
		out.Bravery[1] += p.GlobalBraveryBonus;
		out.RangedSkill[0] += p.GlobalRangedSkillBonus;
		out.RangedSkill[1] += p.GlobalRangedSkillBonus;

		return out;
	},

	// Roll the starting character level (`1 + pendingLevelUps`) for `_bg`.
	// Highborn & veteran backgrounds with `PendingLevels = [min, max]` always start with
	// pending level-ups to spend; Origin Companions and Crisis Level-9 recruits keep theirs.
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
	// the new Apprentice baseline (Base Human + GlobalBraveryBonus + GlobalRangedSkillBonus).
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

	// Compute an individual character's BaseProperties SSP relative to the new Apprentice
	// baseline. Subtracts Hardened's global +5 HP modifier when present so wages stay neutral.
	function computeActorBaseSSP( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local b = _actor.getBaseProperties();
		local bg = _actor.getBackground();
		local hpOffset = (bg != null && ("HD_HitpointModifier" in bg.m)) ? bg.m.HD_HitpointModifier : 0;

		local deltas = {
			Hitpoints = (b.Hitpoints - hpOffset) - this.BaseHumanMidpoint.Hitpoints,
			Bravery = b.Bravery - (this.BaseHumanMidpoint.Bravery + p.GlobalBraveryBonus),
			Stamina = b.Stamina - this.BaseHumanMidpoint.Stamina,
			Initiative = b.Initiative - this.BaseHumanMidpoint.Initiative,
			MeleeSkill = b.MeleeSkill - this.BaseHumanMidpoint.MeleeSkill,
			RangedSkill = b.RangedSkill - (this.BaseHumanMidpoint.RangedSkill + p.GlobalRangedSkillBonus),
			MeleeDefense = b.MeleeDefense - this.BaseHumanMidpoint.MeleeDefense,
			RangedDefense = b.RangedDefense - this.BaseHumanMidpoint.RangedDefense
		};

		return this.computeSSPFromDeltas(deltas);
	},

	// Compute daily wage (crowns/day) purely from current BaseProperties using `Params`.
	function calcStatDailyWage( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local bActor = this.computeActorBaseSSP(_actor);
		return ::Math.max(p.MinDailyWage, this.roundInt(p.DailyWageBase + p.DailyWagePerSSP * bActor));
	},

	// Compute equipment-free signing cost (crowns) from Level-1 BaseProperties plus Vanilla's
	// power-law surcharge `floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)`.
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
