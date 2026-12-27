# Technical Architecture (Balanced Backgrounds v5.0)

This document summarizes the implementation layout and mechanics corresponding to [`GOALS.md`](GOALS.md).

## Single Sources of Truth

- **`mod_balanced_backgrounds/config/params.nut`**:
  - Tight `3`-point (`±1`) **Favored** (`FavoredAttrRanges`) stat spreads.
  - Talent star distribution constants (`BonusRandomTalentSlots = 1`, `BonusExtraSlotChance = 10`, `BonusTwoStarChance = 30`).
  - Highborn starting pending level-up weights (`PendingLevelWeights`).
  - Run-wide `BrosHired` hiring cost curve (`HiringCostByBrosHired`, flat `400c` for the first 3 hires on a 3-bro baseline — auto-offset via `OriginBaselineStartingBros = 3` and `BB_OriginHireGrace` so 1-bro starts get 5 flat hires, 2-bro starts get 4, 4-bro starts begin at `BrosHired = 1`, etc. — then scaling from `550c` up to `8,000c`, with `-1` refund whenever a Level 4+ brother dies permanently via `VeteranDeathRefundMinLevel` or is dismissed via `VeteranDismissRefundMinLevel`), per-recruit `±5%` random cost noise (`HiringCostNoisePct`), Highborn pending level surcharge (`PendingLevelCostMult`, `PendingLevelCostExp`), `0.80` equipment discount (`EquipmentHiringMult`), tryout cap (`TryoutMaxCost`), shared level-scaled daily wages (`BaseDailyWage = 8`, `DailyWageMultPerLevel = 1.19` → `46c/day` at L11), and Hardened cart-slot reversion flag (`RevertHardenedCartRosterLimit`).
- **`mod_balanced_backgrounds/config/background_stats.nut`**:
  - Per-background favored stats (`+1` = `★`) assigned across all 33 non-dominated 7-point profiles (`Primary` `MAtk`/`MDef` = 4 pts, `Secondary` `Fat`/`Res`/`RAtk` = 2 pts, `Tertiary` `HP`/`Ini`/`RDef` = 1 pt; max 7 pts, no full tier, no disfavors, no `★★`, no All-Arounders), plus `PendingLevels` (`[min, max]` for Highborn/veterans) across Vanilla, Reforged, and all 36 XBE backgrounds.
  - Regenerate [`BACKGROUND_STATS.md`](BACKGROUND_STATS.md) after any edit with `python3 generate_background_stats.py` (which also enforces all budget/non-dominance rules).

## Core Hooks

- **`mod_balanced_backgrounds/config/economy.nut`**: Attribute range resolution, guaranteed+random talent rolling (negative stars strictly limited to disfavored stats), Highborn pending level rolling, `BrosHired`-based dynamic signing costs, lowborn level-scaled daily wages, and expected Level-11 Endgame Potential calculations.
- **`mod_balanced_backgrounds/hooks/skills/backgrounds/character_background.nut`**: Applies Favored/Disfavored/Neutral/All-Arounder ranges (`onChangeAttributes`), modest lowborn wages (`onUpdate`), Highborn pending level-ups (`onAdded`), and native re-implementation of the "Base Attribute Ranges for this Background" tooltip with golden stars & red Xs (replacing Reforged's panel and stripping standalone "Backgrounds and Attribute Ranges" entries).
- **`mod_balanced_backgrounds/hooks/entity/tactical/player.nut`** & **`mod_balanced_backgrounds/hooks/states/death_refund.nut`**: Live `BrosHired`-scaled `getBaseHiringCost()`, `getHiringCost()`, and `getTryoutCost()`; Favored + random `fillTalentValues()`; Level 4+ `BrosHired` `-1` refund on permanent death (combat, retreat, world events) and roster dismissal (`character_screen.onDismissCharacter`, with live per-brother refund status on the Dismiss button tooltip); and Reforged `getProjectedAttributes()` hook.
- **`mod_balanced_backgrounds/hooks/ui/screens/world/modules/world_town_screen/town_hire_dialog_module.nut`** & **`ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js`**: Town Hire Screen "Bros Hired: N" footer badge + tooltip, "Include Equipment" toggle + `onHireRosterEntryWithoutEquipment`, and live price refreshes for remaining recruits after each hire.
- **`mod_balanced_backgrounds/hooks/mods/mod_hardened/asset_manager.nut`**: Reverts Hardened's Cart Upgrade requirement for the 11th & 12th frontline combat slots (with matching tooltip cleanup in `tooltip_events.nut`).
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
