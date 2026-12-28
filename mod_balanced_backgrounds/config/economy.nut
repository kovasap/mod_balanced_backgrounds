// =========================================================================================
// Balanced Backgrounds - Favored/Disfavored Stats, Talents, Scaling Hire Costs & Projections
// =========================================================================================
// Core logic for Balanced Backgrounds v5:
//   1. Favored (+1/+2) stats roll a tight high spread (`FavoredAttrRanges`) and receive
//      +1 or +2 guaranteed talent stars; Disfavored (-1/-2) stats roll a tight low spread
//      (`DisfavoredAttrRanges`) and receive -1 (red X) or -2 (red XX) negative stars;
//      Neutral stats keep Vanilla base human variance; All-Arounders get slightly elevated
//      Vanilla-variance rolls across all 8 stats with full 3-stat random talents.
//   2. Remaining positive talent stars are randomly distributed across non-disfavored stats;
//      negative talent stars ONLY ever appear on disfavored stats.
//   3. Highborn & veteran backgrounds start with guaranteed pending level-ups (`PendingLevels`)
//      instead of inflated Level-1 stats, with a power-law crown surcharge.
//   4. Hiring cost scales cleanly with effective brothers hired in the run (`BrosHired`,
//      anchored to a 3-brother origin baseline and minus refunded Level 4+ deaths/dismissals):
//      flat 400c for the first 3 hires (reaching 6 bros), then 550c (4th) up to 8,000c
//      (14th+), plus Highborn pending level-ups and 20%-discounted equipment.
//   5. All brothers receive modest lowborn daily wages (`BaseDailyWage` at L1, growing with
//      level via Vanilla/Hardened's standard progression).
// =========================================================================================

::BalancedBackgrounds.Economy <- {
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
		Hitpoints     = [ 50, 60 ],
		Bravery       = [ 30, 40 ],
		Stamina       = [ 90, 100 ],
		Initiative    = [ 100, 110 ],
		MeleeSkill    = [ 47, 57 ],
		RangedSkill   = [ 32, 42 ],
		MeleeDefense  = [ 0, 5 ],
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

	// Point costs for the 7-point favored-stat budget:
	//   Primary (4): MeleeSkill, MeleeDefense
	//   Secondary (2): Stamina, Bravery, RangedSkill
	//   Tertiary (1): Hitpoints, Initiative, RangedDefense
	StatPointCosts = {
		Hitpoints     = 1,
		Stamina       = 2,
		Bravery       = 2,
		Initiative    = 1,
		MeleeSkill    = 4,
		RangedSkill   = 2,
		MeleeDefense  = 4,
		RangedDefense = 1
	},

	// Cached array of all 33 maximal valid 6- and 7-point favored-stat bitmasks
	// (bits 0..7 match `AttrIndexToKey`: 4+2+1=7 [18], 4+1+1=6 [6], 2+2+1+1=6 [9]).
	MaximalProfileMasks = null,

	function getMaximalProfileMasks()
	{
		if (this.MaximalProfileMasks != null)
		{
			return this.MaximalProfileMasks;
		}

		// Bit indices in `AttrIndexToKey`:
		//   Primary (4):   4 = MeleeSkill, 6 = MeleeDefense
		//   Secondary (2): 1 = Bravery, 2 = Stamina, 5 = RangedSkill
		//   Tertiary (1):  0 = Hitpoints, 3 = Initiative, 7 = RangedDefense
		local prim = [ 4, 6 ];
		local sec  = [ 1, 2, 5 ];
		local tert = [ 0, 3, 7 ];
		local masks = [];

		// 18 profiles of 4+2+1 = 7 pts (1 Primary + 1 Secondary + 1 Tertiary)
		foreach (p in prim)
		{
			foreach (s in sec)
			{
				foreach (t in tert)
				{
					masks.push((1 << p) | (1 << s) | (1 << t));
				}
			}
		}

		// 6 profiles of 4+1+1 = 6 pts (1 Primary + 2 Tertiary)
		foreach (p in prim)
		{
			for (local i = 0; i < tert.len(); ++i)
			{
				for (local j = i + 1; j < tert.len(); ++j)
				{
					masks.push((1 << p) | (1 << tert[i]) | (1 << tert[j]));
				}
			}
		}

		// 9 profiles of 2+2+1+1 = 6 pts (2 Secondary + 2 Tertiary, no Primary)
		for (local si = 0; si < sec.len(); ++si)
		{
			for (local sj = si + 1; sj < sec.len(); ++sj)
			{
				for (local ti = 0; ti < tert.len(); ++ti)
				{
					for (local tj = ti + 1; tj < tert.len(); ++tj)
					{
						masks.push((1 << sec[si]) | (1 << sec[sj]) | (1 << tert[ti]) | (1 << tert[tj]));
					}
				}
			}
		}

		this.MaximalProfileMasks = masks;
		return masks;
	},

	// Convert an affinities table (`{ Hitpoints = 0/1, ... }`) into an 8-bit bitmask.
	function affinitiesToMask( _aff )
	{
		local mask = 0;

		if (_aff == null)
		{
			return mask;
		}

		for (local i = 0; i < this.AttrIndexToKey.len(); ++i)
		{
			local k = this.AttrIndexToKey[i];
			if ((k in _aff) && _aff[k] > 0)
			{
				mask = mask | (1 << i);
			}
		}

		return mask;
	},

	// Convert an 8-bit bitmask back into an affinities table (`{ Hitpoints = 0/1, ... }`).
	function maskToAffinities( _mask )
	{
		local aff = {};

		for (local i = 0; i < this.AttrIndexToKey.len(); ++i)
		{
			local k = this.AttrIndexToKey[i];
			aff[k] <- ((_mask & (1 << i)) != 0) ? 1 : 0;
		}

		return aff;
	},

	// Count set bits in an 8-bit mask.
	function countMaskBits( _mask )
	{
		local c = 0;
		for (local i = 0; i < 8; ++i)
		{
			if ((_mask & (1 << i)) != 0)
			{
				c++;
			}
		}
		return c;
	},

	// Return all maximal 6- or 7-point profile bitmasks containing `_sigAff`'s guaranteed stats.
	function getMatchingMaximalMasks( _sigAff )
	{
		local sigMask = this.affinitiesToMask(_sigAff);
		local allMasks = this.getMaximalProfileMasks();
		local matches = [];

		foreach (m in allMasks)
		{
			if ((m & sigMask) == sigMask)
			{
				matches.push(m);
			}
		}

		return matches;
	},

	// Summarize a background's guaranteed signature for Hiring Screen UI & tooltips:
	// how many additional favored stats will be rolled, total possible builds, and whether
	// any outcome can roll a Primary (`MAtk` / `MDef`) stat.
	function getSignatureSummary( _bg )
	{
		local profile = this.getBackgroundProfile(_bg);
		local sigMask = this.affinitiesToMask(profile.Affinities);
		local sigBits = this.countMaskBits(sigMask);
		local matches = this.getMatchingMaximalMasks(profile.Affinities);
		local minRand = 99;
		local maxRand = 0;
		local canRollPrimary = false;
		local hasPrimaryGuaranteed = ((sigMask & ((1 << 4) | (1 << 6))) != 0);
		local eligibleExtraMask = 0;

		foreach (m in matches)
		{
			local extra = this.countMaskBits(m) - sigBits;
			if (extra < minRand) minRand = extra;
			if (extra > maxRand) maxRand = extra;
			eligibleExtraMask = eligibleExtraMask | (m & ~sigMask);
			if (!hasPrimaryGuaranteed && ((m & ((1 << 4) | (1 << 6))) != 0))
			{
				canRollPrimary = true;
			}
		}

		if (matches.len() == 0)
		{
			minRand = 0;
			maxRand = 0;
		}

		return {
			SigMask = sigMask,
			MinRandom = minRand,
			MaxRandom = maxRand,
			OutcomeCount = matches.len(),
			HasPrimaryGuaranteed = hasPrimaryGuaranteed,
			CanRollPrimary = canRollPrimary,
			EligibleExtraMask = eligibleExtraMask
		};
	},

	// Resolve `{ Affinities, PendingLevels, IsAllArounder }` for `_bg`'s Guaranteed Signature:
	//   - Handcrafted 1- or 2-stat signature in `BackgroundStats` when present.
	//   - Fallback for unlisted third-party backgrounds: top 1-2 highest-scoring non-conflicting
	//     stats from unmodded `onChangeAttributes()` (never both Primaries).
	function getBackgroundProfile( _bg )
	{
		local entry = ::BalancedBackgrounds.BackgroundStats.getEntry(_bg);

		if (entry != null)
		{
			return entry;
		}

		local rawAttrs = this.getRawAttributeChanges(_bg);
		local aff = {};
		local scored = [];

		foreach (k in this.AttrKeys)
		{
			aff[k] <- 0;
			local mid = 0.0;

			if (rawAttrs != null && (k in rawAttrs) && rawAttrs[k] != null && rawAttrs[k].len() >= 2)
			{
				mid = 0.5 * (rawAttrs[k][0] + rawAttrs[k][1]);
			}

			local scale = (k == "MeleeDefense" || k == "RangedDefense") ? 2.5 : 1.0;
			scored.push({ Key = k, Score = mid * scale, Cost = this.StatPointCosts[k] });
		}

		scored.sort(function( _a, _b )
		{
			if (_a.Score > _b.Score) return -1;
			if (_a.Score < _b.Score) return 1;
			return 0;
		});

		local picked = 0;
		local hasPrimary = false;

		foreach (item in scored)
		{
			if (picked >= 2)
			{
				break;
			}

			if (picked == 1 && item.Score <= 0.0)
			{
				break;
			}

			if (item.Cost == 4 && hasPrimary)
			{
				continue;
			}

			aff[item.Key] = 1;
			if (item.Cost == 4) hasPrimary = true;
			picked++;
		}

		if (picked == 0)
		{
			aff["Hitpoints"] = 1;
		}

		local p = ::BalancedBackgrounds.Params;
		local pending = null;

		if (_bg != null && !_bg.isLowborn() && (_bg.isNoble() || _bg.m.DailyCost >= p.FallbackHighbornDailyCost || _bg.m.Level >= 2))
		{
			pending = p.FallbackHighbornPendingRange;
		}

		return {
			Affinities = aff,
			PendingLevels = pending,
			IsAllArounder = false
		};
	},

	// Return `_actor`'s effective full favored-stat affinities (stored in `BB_FavoredMask`).
	// When `_allowRoll` is true and `_actor` has not yet rolled a profile, uniformly picks
	// one of the 33 maximal valid 6- or 7-point profiles extending the background's signature
	// and persists it in `_actor.getFlags()` (auto-saved by Vanilla's tag collection).
	function getActorEffectiveAffinities( _actor, _bg = null, _allowRoll = false )
	{
		local bg = _bg != null ? _bg : (_actor != null ? _actor.getBackground() : null);

		if (_actor != null && ("getFlags" in _actor) && _actor.getFlags() != null)
		{
			local flags = _actor.getFlags();

			if (flags.has("BB_FavoredMask"))
			{
				return this.maskToAffinities(flags.getAsInt("BB_FavoredMask"));
			}

			if (_allowRoll && bg != null)
			{
				local sigProfile = this.getBackgroundProfile(bg);
				local matches = this.getMatchingMaximalMasks(sigProfile.Affinities);
				local chosenMask = matches.len() > 0
					? matches[::Math.rand(0, matches.len() - 1)]
					: this.affinitiesToMask(sigProfile.Affinities);

				flags.set("BB_FavoredMask", chosenMask);
				return this.maskToAffinities(chosenMask);
			}
		}

		return bg != null ? this.getBackgroundProfile(bg).Affinities : this.maskToAffinities(0);
	},

	// Compute the `[min, max]` Level-1 range (before Hardened's global +5 HP) for one stat.
	function getAttributeRangeForStat( _attrKey, _affinity, _isAllArounder )
	{
		local p = ::BalancedBackgrounds.Params;
		local v = this.VanillaBaseHumanRanges[_attrKey];

		if (_isAllArounder)
		{
			local bonus = p.AllArounderBonus[_attrKey];
			return [ v[0] + bonus, v[1] + bonus ];
		}

		if (_affinity > 0)
		{
			return p.FavoredAttrRanges[_attrKey];
		}

		if (_affinity < 0)
		{
			return p.DisfavoredAttrRanges[_attrKey];
		}

		return v;
	},

	// Return a fresh `onChangeAttributes()` delta table mapping Vanilla's human base ranges
	// to this recruit's rolled (or background's signature) Favored / Neutral ranges.
	function getAttributeChangesForBackground( _bg )
	{
		local profile = this.getBackgroundProfile(_bg);
		local container = (_bg != null && ("getContainer" in _bg)) ? _bg.getContainer() : null;
		local actor = (container != null) ? container.getActor() : null;
		local aff = (actor != null) ? this.getActorEffectiveAffinities(actor, _bg, true) : profile.Affinities;
		local out = {};

		foreach (k in this.AttrKeys)
		{
			local v = this.VanillaBaseHumanRanges[k];
			local r = this.getAttributeRangeForStat(k, aff[k], profile.IsAllArounder);
			out[k] <- [ r[0] - v[0], r[1] - v[1] ];
		}

		return out;
	},

	// Safely return the active campaign origin ID (or "" outside a campaign).
	function getActiveOriginID()
	{
		if (("State" in ::World) && ::World.State != null && ::World.Assets != null && ::World.Assets.getOrigin() != null)
		{
			return ::World.Assets.getOrigin().getID();
		}

		return "";
	},

	// Populate `_actor.m.Talents` according to Favored/Disfavored rules:
	//   - Favored (+1) -> 1 star; Highly Favored (+2) -> 2 stars.
	//   - Disfavored (-1) -> -1 (red X); Highly Disfavored (-2) -> -2 (red XX).
	//   - Negative talent stars ONLY appear on disfavored stats.
	//   - All-Arounder (0 favored stats) rolls standard Vanilla 3-stat talents (60/30/10%).
	//   - Specialized backgrounds (>= 1 favored stat) roll `BonusRandomTalentSlots` distinct
	//     non-disfavored stats, adding +1 or +2 stars (capped at 3).
	//   - Origin rebalancing: Peasant Militia and Manhunters Indebted cap favored stars at
	//     1* and omit the specialized bonus star slot (Militia All-Arounders roll 2 slots).
	function rollTalentsForActor( _actor, _overrideProfile = null )
	{
		if (_actor == null)
		{
			return;
		}

		local bg = _actor.getBackground();

		if (bg == null && _overrideProfile == null)
		{
			return;
		}

		local p = ::BalancedBackgrounds.Params;
		local profile = _overrideProfile != null ? _overrideProfile : this.getBackgroundProfile(bg);
		local effAff = _overrideProfile != null ? _overrideProfile.Affinities : this.getActorEffectiveAffinities(_actor, bg, true);
		local originID = p.EnableOriginRebalance ? this.getActiveOriginID() : "";
		local isMilitia = (originID == "scenario.militia") && (_overrideProfile == null);
		local isManhunterSlave = (originID == "scenario.manhunters") && (bg != null && bg.getID() == "background.slave") && (_overrideProfile == null);
		local capFavoredAtOne = isMilitia || isManhunterSlave;
		local maxNeg = ::Math.max(1, p.MaxNegativeTalentDepth);
		local talents = array(::Const.Attributes.COUNT, 0);
		local numFavored = 0;

		for (local i = 0; i < ::Const.Attributes.COUNT; ++i)
		{
			local k = this.AttrIndexToKey[i];
			local aff = (k in effAff) ? effAff[k] : 0;

			if (aff > 0)
			{
				talents[i] = capFavoredAtOne ? 1 : this.clampInt(aff, 1, 3);
				numFavored++;
			}
			else if (aff < 0)
			{
				talents[i] = this.clampInt(aff, -maxNeg, -1);
			}
		}

		if (profile.IsAllArounder || numFavored == 0)
		{
			// Standard Vanilla 3-stat random distribution on non-disfavored attributes
			// (reduced to 2 slots in Peasant Militia).
			local candidates = [];

			for (local i = 0; i < ::Const.Attributes.COUNT; ++i)
			{
				if (talents[i] >= 0)
				{
					candidates.push(i);
				}
			}

			local aaSlotLimit = isMilitia ? p.MilitiaAllArounderTalentSlots : p.AllArounderRandomTalentSlots;
			local slots = ::Math.min(aaSlotLimit, candidates.len());

			for (local s = 0; s < slots; ++s)
			{
				local pickIdx = ::Math.rand(0, candidates.len() - 1);
				local attrIdx = candidates[pickIdx];
				candidates.remove(pickIdx);

				local r = ::Math.rand(1, 100);
				talents[attrIdx] = r <= 60 ? 1 : (r <= 90 ? 2 : 3);
			}
		}
		else if (!capFavoredAtOne)
		{
			// Distribute remaining positive stars randomly among non-disfavored stats (< 3 stars):
			// normally `BonusRandomTalentSlots` (1), with a rare `BonusExtraSlotChance`% chance for +1 slot (2).
			local candidates = [];

			for (local i = 0; i < ::Const.Attributes.COUNT; ++i)
			{
				local k = this.AttrIndexToKey[i];
				local aff = (k in effAff) ? effAff[k] : 0;

				if (aff >= 0 && talents[i] < 3)
				{
					candidates.push(i);
				}
			}

			local desiredSlots = p.BonusRandomTalentSlots;
			if (p.BonusExtraSlotChance > 0 && ::Math.rand(1, 100) <= p.BonusExtraSlotChance)
			{
				desiredSlots += 1;
			}

			local slots = ::Math.min(desiredSlots, candidates.len());

			for (local s = 0; s < slots; ++s)
			{
				local pickIdx = ::Math.rand(0, candidates.len() - 1);
				local attrIdx = candidates[pickIdx];
				candidates.remove(pickIdx);

				local addStars = ::Math.rand(1, 100) <= p.BonusTwoStarChance ? 2 : 1;
				talents[attrIdx] = ::Math.min(3, talents[attrIdx] + addStars);
			}
		}

		_actor.m.Talents = talents;
	},

	// Re-apply our standard Favored/Disfavored + random talent generation to `_actor`,
	// rebuilding its pending/future level-up attribute rolls and refreshing costs/skills.
	// Used after origin scenario spawns so origin brothers use the exact same talent rules
	// as hired and event brothers.
	function applyStandardTalentsToActor( _actor )
	{
		if (_actor == null || _actor.getBackground() == null)
		{
			return;
		}

		this.rollTalentsForActor(_actor);
		_actor.m.BB_RolledTalents = clone _actor.m.Talents;
		_actor.m.Attributes = [];
		_actor.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);
		_actor.getBackground().adjustHiringCostBasedOnEquipment();

		if (_actor.getSkills() != null)
		{
			_actor.getSkills().update();
		}
	},

	// Apply a bespoke Favored/Disfavored profile (attributes + talents + level-up rolls) to
	// an origin starting character (Lone Wolf avatar, Gladiator Lion/Bear/Viper, Anatomists).
	function applyBespokeProfileToActor( _actor, _affinities, _isAllArounder = false )
	{
		if (_actor == null || _actor.getBackground() == null)
		{
			return;
		}

		local fullAff = {};
		foreach (k in this.AttrKeys)
		{
			fullAff[k] <- (k in _affinities) ? _affinities[k] : 0;
		}

		local profile = {
			Affinities = fullAff,
			PendingLevels = null,
			IsAllArounder = _isAllArounder
		};

		if (("getFlags" in _actor) && _actor.getFlags() != null)
		{
			_actor.getFlags().set("BB_FavoredMask", this.affinitiesToMask(fullAff));
		}

		local bg = _actor.getBackground();
		local hpOffset = ("HD_HitpointModifier" in bg.m) ? bg.m.HD_HitpointModifier : 0;
		local props = _actor.getBaseProperties();

		foreach (k in this.AttrKeys)
		{
			local rng = this.getAttributeRangeForStat(k, fullAff[k], _isAllArounder);
			local rolled = ::Math.rand(rng[0], rng[1]);
			if (k == "Hitpoints" && hpOffset != 0)
			{
				rolled += hpOffset;
			}
			props[k] = rolled;
		}

		this.rollTalentsForActor(_actor, profile);
		_actor.m.BB_RolledTalents = clone _actor.m.Talents;
		_actor.m.Attributes = [];
		_actor.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);
		bg.adjustHiringCostBasedOnEquipment();

		if (_actor.getSkills() != null)
		{
			_actor.getSkills().update();
		}

		_actor.setHitpoints(_actor.getHitpointsMax());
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

		local profile = this.getBackgroundProfile(_bg);
		local pendingRange = profile.PendingLevels;

		if (pendingRange == null)
		{
			return _bg.m.Level;
		}

		// Clamp hired pending level-ups to +3..+6 (starting Level 4..7).
		local maxPendingCap = ::Math.min(6, ::Const.XP.MaxLevelWithPerkpoints - 1);
		local minPending = this.clampInt(pendingRange[0], 3, maxPendingCap);
		local maxPending = this.clampInt(pendingRange[1], minPending, maxPendingCap);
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

	// Return the total number of brothers hired so far in this run (minus refunded veteran
	// deaths and dismissals).
	function getBrosHiredCount()
	{
		if (("State" in ::World) && ::World.State != null && ("Statistics" in ::World) && ::World.Statistics != null)
		{
			return ::Math.max(0, ::World.Statistics.getFlags().getAsInt("BrosHired"));
		}

		return 0;
	},

	// Decrement `BrosHired` by 1 (down to 0) when a non-guest brother of Level >= `_minLevel`
	// leaves via permanent death or dismissal. Guarded per-actor via `BB_DeathRefunded` so a
	// single brother can never refund more than once across hooks.
	function refundBrosHiredForVeteran( _actor, _minLevel )
	{
		if (_actor == null)
		{
			return false;
		}

		if (_minLevel <= 0 || !("getLevel" in _actor) || _actor.getLevel() < _minLevel)
		{
			return false;
		}

		if (("isGuest" in _actor) && _actor.isGuest())
		{
			return false;
		}

		if (("getFlags" in _actor) && _actor.getFlags() != null)
		{
			if (_actor.getFlags().get("BB_DeathRefunded"))
			{
				return false;
			}

			_actor.getFlags().set("BB_DeathRefunded", true);
		}

		if (("State" in ::World) && ::World.State != null && ("Statistics" in ::World) && ::World.Statistics != null)
		{
			local flags = ::World.Statistics.getFlags();
			local cur = flags.getAsInt("BrosHired");

			if (cur > 0)
			{
				flags.set("BrosHired", cur - 1);
				return true;
			}
		}

		return false;
	},

	// Refund 1 `BrosHired` when a brother of Level >= `VeteranDeathRefundMinLevel` dies permanently.
	function onVeteranBrotherDied( _actor )
	{
		return this.refundBrosHiredForVeteran(_actor, ::BalancedBackgrounds.Params.VeteranDeathRefundMinLevel);
	},

	// Refund 1 `BrosHired` when a brother of Level >= `VeteranDismissRefundMinLevel` is dismissed.
	function onVeteranBrotherDismissed( _actor )
	{
		return this.refundBrosHiredForVeteran(_actor, ::BalancedBackgrounds.Params.VeteranDismissRefundMinLevel);
	},

	// Return the number of extra flat-cost grace hires granted to origins that begin with
	// fewer than `OriginBaselineStartingBros` (3) brothers (e.g. +2 for 1-bro starts, +1
	// for 2-bro starts) so every non-Militia origin reaches a 6-brother core at flat 400c.
	function getOriginHireGrace()
	{
		if (!::BalancedBackgrounds.Params.EnableOriginRebalance)
		{
			return 0;
		}

		if (("State" in ::World) && ::World.State != null && ("Statistics" in ::World) && ::World.Statistics != null)
		{
			local flags = ::World.Statistics.getFlags();

			if (flags.has("BB_OriginHireGrace"))
			{
				return ::Math.max(0, flags.getAsInt("BB_OriginHireGrace"));
			}
		}

		// Fallback for existing saves created before `BB_OriginHireGrace` was stored.
		local originID = this.getActiveOriginID();

		if (originID == "scenario.lone_wolf" || originID == "scenario.rf_old_swordmaster" || originID == "scenario.rf_random_solo")
		{
			return 2;
		}

		if (originID == "scenario.trader" || originID == "scenario.paladins")
		{
			return 1;
		}

		return 0;
	},

	// Return the Level-1 base hiring cost (crowns, before Highborn pending levels & gear)
	// for the next hire given `_brosHired` brothers hired so far (adjusted for origin grace).
	function getBrosHiredBaseCost( _brosHired = null )
	{
		local h = (_brosHired != null) ? _brosHired : this.getBrosHiredCount();
		local grace = this.getOriginHireGrace();
		local table = ::BalancedBackgrounds.Params.HiringCostByBrosHired;

		if (table == null || table.len() == 0)
		{
			return 400;
		}

		local idx = this.clampInt(h - grace, 0, table.len() - 1);
		return table[idx];
	},

	// Compute equipment-free signing cost (crowns):
	//   `(HiringCostByBrosHired[BrosHired] + floor(PendingLevelCostMult * (Level - 1)^PendingLevelCostExp)) * noiseMult`
	// rounded up to the nearest 10 crowns. Does not depend on hidden rolled stats/stars.
	function calcBaseHiringCost( _actor, _brosHired = null )
	{
		local p = ::BalancedBackgrounds.Params;
		local baseCost = this.getBrosHiredBaseCost(_brosHired).tofloat();
		local pendingLevels = (_actor != null) ? ::Math.max(0, _actor.getLevel() - 1) : 0;
		local pendingCost = pendingLevels > 0
			? ::Math.floor(p.PendingLevelCostMult * ::Math.pow(pendingLevels, p.PendingLevelCostExp))
			: 0.0;

		if (p.EnableOriginRebalance && pendingCost > 0 && this.getActiveOriginID() == "scenario.lone_wolf")
		{
			pendingCost = ::Math.floor(pendingCost * p.LoneWolfPendingLevelCostMult);
		}
		local noiseMult = (_actor != null && ("getHiringCostNoiseMult" in _actor))
			? _actor.getHiringCostNoiseMult()
			: 1.0;
		return 10 * ::Math.ceil((baseCost + pendingCost) * noiseMult * 0.1).tointeger();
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
	},

	// Compute tryout cost from equipment-free base hiring cost, capped at `TryoutMaxCost`.
	function calcTryoutCost( _actor )
	{
		local p = ::BalancedBackgrounds.Params;
		local baseCost = this.calcBaseHiringCost(_actor);
		local mult = (("State" in ::World) && ::World.State != null && ::World.Assets != null) ? ::World.Assets.m.TryoutPriceMult : 1.0;
		local raw = ::Math.minf(p.TryoutMaxCost.tofloat(), p.TryoutBaseCost + baseCost * p.TryoutCostPct) * mult;
		return ::Math.ceil(::Math.maxf(10.0, ::Math.minf(baseCost - 25.0, raw))).tointeger();
	},

	// Compute level-scaled daily wage for `_level` (8c at L1 -> ~46c at L11 via
	// `DailyWageMultPerLevel`, then standard `_vetMult` for veteran levels 12+).
	function calcDailyWageForLevel( _level, _vetMult = 1.015 )
	{
		local p = ::BalancedBackgrounds.Params;
		local baseWage = p.BaseDailyWage.tofloat();
		local lvl = ::Math.max(1, _level);
		local regularLevels = ::Math.min(10, lvl - 1);
		local wage = baseWage * ::Math.pow(p.DailyWageMultPerLevel, regularLevels);

		if (lvl > 11)
		{
			wage *= ::Math.pow(_vetMult, lvl - 11);
		}

		return this.roundInt(wage);
	},

	// Compute per-level-up `[Min, Max, Avg]` expectation for `_attrIdx` and `_talent`.
	function getLevelUpExpectation( _attrIdx, _talent )
	{
		local lvlCfg = ::Const.AttributesLevelUp[_attrIdx];
		local baseMin = lvlCfg.Min;
		local baseMax = lvlCfg.Max;
		local minGain = baseMin;
		local maxGain = baseMax;
		local avgGain = 0.5 * (baseMin + baseMax);

		if (_talent < 0)
		{
			minGain = baseMin;
			maxGain = ::Math.max(baseMin, baseMax + _talent);
			avgGain = 0.5 * (minGain + maxGain);
		}
		else if (_talent == 1)
		{
			minGain = baseMin + 1;
			maxGain = baseMax;
			avgGain = 0.5 * (minGain + maxGain);
		}
		else if (_talent == 2)
		{
			if (::BalancedBackgrounds.hasMod("mod_hardened"))
			{
				minGain = baseMin + 1;
				maxGain = baseMax + 1;
				avgGain = 0.5 * (minGain + maxGain);
			}
			else if (::BalancedBackgrounds.hasMod("mod_reforged"))
			{
				minGain = baseMax - 1;
				maxGain = baseMax + 1;
				avgGain = baseMax.tofloat();
			}
			else
			{
				minGain = baseMax;
				maxGain = baseMax;
				avgGain = baseMax.tofloat();
			}
		}
		else if (_talent >= 3)
		{
			minGain = baseMin + 2;
			maxGain = baseMax + 1;
			avgGain = 0.5 * (minGain + maxGain);
		}

		return {
			Min = minGain,
			Max = maxGain,
			Avg = avgGain
		};
	},

	// Compute expected Level-11 Endgame Potential for all 8 attributes (including traits,
	// permanent injuries, and talent stars/Xs, while excluding gear/weapons/temporary effects).
	function computeExpectedProjectedStats( _actor )
	{
		if (_actor == null || !("getTalents" in _actor))
		{
			return null;
		}

		if ("getProjectedAttributes" in _actor)
		{
			local proj = _actor.getProjectedAttributes();

			if (proj != null && proj.len() >= ::Const.Attributes.COUNT)
			{
				local function midAt( _idx )
				{
					local pair = proj[_idx];
					return (pair != null && pair.len() >= 2) ? this.roundInt(0.5 * (pair[0] + pair[1])) : 0;
				}

				return {
					Hitpoints    = midAt(::Const.Attributes.Hitpoints),
					Fatigue      = midAt(::Const.Attributes.Fatigue),
					Bravery      = midAt(::Const.Attributes.Bravery),
					Initiative   = midAt(::Const.Attributes.Initiative),
					MeleeSkill   = midAt(::Const.Attributes.MeleeSkill),
					RangeSkill   = midAt(::Const.Attributes.RangedSkill),
					MeleeDefense = midAt(::Const.Attributes.MeleeDefense),
					RangeDefense = midAt(::Const.Attributes.RangedDefense)
				};
			}
		}

		// Standalone fallback without Reforged's `getProjectedAttributes()`.
		local baseProps = _actor.getBaseProperties().getClone();
		local skills = _actor.getSkills();

		if (skills != null)
		{
			local wasUpdating = skills.m.IsUpdating;
			skills.m.IsUpdating = true;

			foreach (s in skills.getSkillsByFunction(@( _skill ) _skill.isType(::Const.SkillType.Trait) || _skill.isType(::Const.SkillType.PermanentInjury)))
			{
				s.onUpdate(baseProps);
			}

			skills.m.IsUpdating = wasUpdating;
		}

		local remaining = ::Math.max(0, ::Const.XP.MaxLevelWithPerkpoints - _actor.getLevel() + _actor.getLevelUps());
		local talents = _actor.getTalents();

		local function projVal( _attrIdx, _baseVal )
		{
			local t = (talents != null && _attrIdx < talents.len()) ? this.normalizeTalentValue(talents[_attrIdx]) : 0;
			local exp = this.getLevelUpExpectation(_attrIdx, t);
			return this.roundInt(_baseVal + remaining * exp.Avg);
		}

		return {
			Hitpoints    = projVal(::Const.Attributes.Hitpoints, baseProps.getHitpoints()),
			Fatigue      = projVal(::Const.Attributes.Fatigue, baseProps.getStamina()),
			Bravery      = projVal(::Const.Attributes.Bravery, baseProps.getBravery()),
			Initiative   = projVal(::Const.Attributes.Initiative, baseProps.getInitiative()),
			MeleeSkill   = projVal(::Const.Attributes.MeleeSkill, baseProps.getMeleeSkill()),
			RangeSkill   = projVal(::Const.Attributes.RangedSkill, baseProps.getRangedSkill()),
			MeleeDefense = projVal(::Const.Attributes.MeleeDefense, baseProps.getMeleeDefense()),
			RangeDefense = projVal(::Const.Attributes.RangedDefense, baseProps.getRangedDefense())
		};
	}
};
