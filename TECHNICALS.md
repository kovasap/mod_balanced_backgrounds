# Technical Architecture (Balanced Backgrounds v5.0)

This document summarizes the implementation layout and mechanics corresponding to [`GOALS.md`](GOALS.md).

## Single Sources of Truth

- **`mod_balanced_backgrounds/config/params.nut`**:
  - Tight `3`-point (`±1`) **Favored** (`FavoredAttrRanges`) and **Disfavored** (`DisfavoredAttrRanges`) stat spreads, plus **All-Arounder** bonuses (`AllArounderBonus`).
  - Talent star distribution constants (`BonusRandomTalentSlots = 1`, `BonusExtraSlotChance = 10`, `BonusTwoStarChance = 30`, `AllArounderRandomTalentSlots = 3`, `MaxNegativeTalentDepth = 2`).
  - Highborn starting pending level-up weights (`PendingLevelWeights`).
  - Run-wide `BrosHired` hiring cost curve (`HiringCostByBrosHired`, scaling from `500c` for 1st hire to `10,000c` for 12th+ hire), per-recruit `±5%` random cost noise (`HiringCostNoisePct`), Highborn pending level surcharge (`PendingLevelCostMult`, `PendingLevelCostExp`), `0.80` equipment discount (`EquipmentHiringMult`), tryout cap (`TryoutMaxCost`), modest lowborn `BaseDailyWage` (`8c/day` at L1), and Hardened cart-slot reversion flag (`RevertHardenedCartRosterLimit`).
- **`mod_balanced_backgrounds/config/background_stats.nut`**:
  - Per-background `Affinities` (`+2` Highly Favored, `+1` Favored, `0` Neutral, `-1` Disfavored, `-2` Highly Disfavored), `PendingLevels` (`[min, max]` for Highborn/veterans), and `IsAllArounder` flags across Vanilla, Reforged, and all 36 XBE backgrounds.
  - Regenerate [`BACKGROUND_STATS.md`](BACKGROUND_STATS.md) after any edit with `python3 generate_background_stats.py`.

## Core Hooks

- **`mod_balanced_backgrounds/config/economy.nut`**: Attribute range resolution, guaranteed+random talent rolling (negative stars strictly limited to disfavored stats), Highborn pending level rolling, `BrosHired`-based dynamic signing costs, lowborn level-scaled daily wages, and expected Level-11 Endgame Potential calculations.
- **`mod_balanced_backgrounds/hooks/skills/backgrounds/character_background.nut`**: Applies Favored/Disfavored/Neutral/All-Arounder ranges (`onChangeAttributes`), modest lowborn wages (`onUpdate`), Highborn pending level-ups (`onAdded`), and native re-implementation of the "Base Attribute Ranges for this Background" tooltip with golden stars & red Xs (replacing Reforged's panel and stripping standalone "Backgrounds and Attribute Ranges" entries).
- **`mod_balanced_backgrounds/hooks/entity/tactical/player.nut`**: Live `BrosHired`-scaled `getBaseHiringCost()`, `getHiringCost()`, and `getTryoutCost()`; Favored/Disfavored + random `fillTalentValues()`; negative talent level-up rolls; zero-extra-byte `U8` save serialization (`255`/`254` for `-1`/`-2`); and Reforged `getProjectedAttributes()` negative-talent hook.
- **`mod_balanced_backgrounds/hooks/ui/screens/world/modules/world_town_screen/town_hire_dialog_module.nut`** & **`ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js`**: Town Hire Screen "Bros Hired: N" footer badge + tooltip, "Include Equipment" toggle + `onHireRosterEntryWithoutEquipment`, and live price refreshes for remaining recruits after each hire.
- **`mod_balanced_backgrounds/hooks/mods/mod_hardened/asset_manager.nut`**: Reverts Hardened's Cart Upgrade requirement for the 11th & 12th frontline combat slots (with matching tooltip cleanup in `tooltip_events.nut`).
- **`mod_balanced_backgrounds/hooks/mods/mod_hardened/perk_hd_keep_it_simple.nut`**: Reworks Keep it Simple to `+10%` basic attack damage and `-10%` accuracy / `-20%` damage on non-basic attacks.
- **`ui/mods/mod_balanced_backgrounds/js/negative_talent.js`** & **`mod_balanced_backgrounds/hooks/ui/global/data_helper.nut`**: Character Screen red `X`/`XX` icon rendering and the "Endgame Potential" checkbox toggle (shrinking stat bars to show expected Level-11 values to the right).

## CLI Tools

```bash
# Regenerate BACKGROUND_STATS.md after editing config files
python3 generate_background_stats.py

# Simulate 20 random recruits from random hireable backgrounds
python3 simulate_bros.py --random 20 --seed 42

# Simulate 8 recruits of a specific background at hire #6
python3 simulate_bros.py retired_soldier 8 --bros-hired 5 --seed 42

# Build release zip
./zip_mod.sh
```
