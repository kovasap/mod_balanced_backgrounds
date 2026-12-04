# Technical Details

## How It Works

1. **Uniform Maximum Attributes & Per-Background Higher Minimums ([`params.nut`](mod_balanced_backgrounds/config/params.nut), [`background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut) & [`character_background.nut`](mod_balanced_backgrounds/hooks/skills/backgrounds/character_background.nut))**:
   - Hooks `onChangeAttributes()` across the `character_background` class tree so every background shares the exact same Level-1 **Maximum** attribute ceiling (`HP 65`, `Fat 110`, `Res 50`, `Ini 120`, `MAtk 62`, `RAtk 55`, `MDef 8`, `RDef 10`), while specializing backgrounds via higher **Minimums** (`MinBoosts`, e.g., Farmhand `+15` Fatigue → `100–110`, `+10` HP → `55–65`).
   - Unknown third-party modded backgrounds automatically derive higher minimums from their positive unmodded `onChangeAttributes()` modifiers (keeping the same uniform Max) and are flagged as Asymmetrical if their unmodded modifier sum is below `-3.0`.
   - Under Hardened, Hardened's global `+5` HP modifier applies on top as usual.
   - **Background Tooltip Panel ([`character_background.nut`](mod_balanced_backgrounds/hooks/skills/backgrounds/character_background.nut), [`background_tooltip.js`](ui/mods/mod_balanced_backgrounds/js/background_tooltip.js), [`background_tooltip.css`](ui/mods/mod_balanced_backgrounds/css/background_tooltip.css))**: Natively displays each background's `[Min - Max]` Base Attribute Ranges (highlighting boosted minimums in green), Asymmetrical Bro status, and Starting Extra Level-Ups across both Hiring (`getGenericTooltip()`) and Character (`getTooltip()`) tooltips — replacing Reforged's built-in `getBaseAttributesTooltip` panel (preserving MSU toggles & Level-11 projections) and stripping obsolete entries if standalone *"Backgrounds and Attribute Ranges"* is also installed.

2. **Standard Talent Stars, Asymmetrical Bros & "Embrace Asymmetry" ([`economy.nut`](mod_balanced_backgrounds/config/economy.nut), [`player.nut`](mod_balanced_backgrounds/hooks/entity/tactical/player.nut) & [`perk_embrace_asymmetry.nut`](mod_balanced_backgrounds/hooks/mods/mod_reforged/perk_embrace_asymmetry.nut))**:
   - **Normal Backgrounds**: Keep standard random talent star distribution (3 random positive talented stats, preserving pre-assigned Companion stars on `isUntalented()` origins).
   - **Asymmetrical Bros (Weakest Vanilla & XBE Backgrounds)**: Start with `+1` additional positive talent star paired with `-1` negative talent star (red `X`) using the paired table (`HP→MDef`, `MAtk→Fat`, `MDef→Res`, `RAtk→Fat`, `RDef→Ini`, `Fat→HP`, `Res→RDef`, `Ini→HP`).
   - **Embrace Asymmetry Perk**: In Reforged / Hardened, reworks `perk.rf_promised_potential` into **"Embrace Asymmetry"** (granted at Tier 1 to all Asymmetrical backgrounds via `onBuildPerkTree()`). Pickable only **before spending any level-ups** (`LevelUpsSpent == 0`), it immediately grants `+2` random positive talent stars and their `2` corresponding negative stars (removing a positive star if a negative star hits a positively-starred stat), recalculating pending level-up rolls immediately.
   - **Negative Talent Icons (`-1` Red `X`, `-2` Red `XX`)**:
     - On level-up (`player.fillAttributeLevelUpValues()`), `-1` rolls `[Min, max(Min, Max - 1)]` (`-0.5/level`) and `-2` rolls `[Min, max(Min, Max - 2)]` (`-1.0/level`, always `>= 1`).
     - Rendered using native 36×18 PNG icons ([`talent_-1.png`](gfx/ui/icons/talent_-1.png) and [`talent_-2.png`](gfx/ui/icons/talent_-2.png)) in both the Character Screen ([`negative_talent.js`](ui/mods/mod_balanced_backgrounds/js/negative_talent.js)) and Clever Recruiter's Town Hire Screen ([`hire_dialog_module.js`](ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js)).
     - Hovering any attribute on the Character Screen displays the exact expected level-up gain and roll range (`Expected Level-Up: +X.X (min-max)`) via [`tooltip_events.nut`](mod_balanced_backgrounds/hooks/ui/screens/tooltip/tooltip_events.nut).
     - Encoded in Vanilla's existing `U8` talent slots as `256 + t` (`255` for `-1`, `254` for `-2`) during `onSerialize` and restored during `onDeserialize` (zero extra save bytes).
     - Reforged Compatibility: Hooks `player.getProjectedAttributes()` for accurate Level-11 projections, clamps `getSelfMultiplier()` to `>= 0` on `pg_special_rf_man_of_steel` / `pg_special_rf_marksmanship` ([`perk_groups.nut`](mod_balanced_backgrounds/hooks/mods/mod_reforged/perk_groups.nut)), and preserves negative talents in `rf_random_solo` / `rf_random_trio` ([`scenarios.nut`](mod_balanced_backgrounds/hooks/mods/mod_reforged/scenarios.nut)).

3. **Guaranteed Highborn Pending Level-Ups**:
   - In `character_background.onAdded()`, newly generated recruits from highborn / veteran backgrounds with a `PendingLevels = [min, max]` tier roll guaranteed pending level-ups (`+1–3`, `+2–5`, or `+3–6`, using tapering weights from `PendingLevelWeights` in [`params.nut`](mod_balanced_backgrounds/config/params.nut)).
   - Day-1 Origin starting brothers (guarded by `ScenarioSpawnDepth` in [`starting_scenario.nut`](mod_balanced_backgrounds/hooks/scenarios/world/starting_scenario.nut)), Companions, and fixed Level-8+ Crisis event recruits keep their original starting levels.

4. **Stat & Star-Based Economy + 20% Equipment Discount ([`economy.nut`](mod_balanced_backgrounds/config/economy.nut))**:
   - **Daily Wage**: Calculated purely from each brother's current `BaseProperties` + talent stars relative to the base midpoint (subtracting Hardened's global `+5` HP modifier when present), preserving Avatar 0-wage rules, Manhunters Indebted rules, and flat event wage adjustments.
   - **Hiring Cost**: Equipment-free `BaseHiringCost` combines Level-1 `BaseProperties` + talent star SSP cost with Vanilla's power-law surcharge `floor(500 * (Level - 1)^1.5)` for pending level-ups, refreshed after `fillTalentValues()` so rolled stars are priced in.
   - **20% Equipment Discount & Include Equipment Toggle**: Equipment adds `0.80 * item.getValue()` (`EquipmentHiringMult = 0.80`), and the Town Hire Screen **"Include Equipment"** checkbox ([`hire_dialog_module.js`](ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js) / [`town_hire_dialog_module.nut`](mod_balanced_backgrounds/hooks/ui/screens/world/modules/world_town_screen/town_hire_dialog_module.nut)) lets you hire any recruit without their gear for `BaseHiringCost` alone. Tryout fees scale from `BaseHiringCost`.

5. **Hardened Perk Rework — Keep it Simple ([`perk_hd_keep_it_simple.nut`](mod_balanced_backgrounds/hooks/mods/mod_hardened/perk_hd_keep_it_simple.nut))**:
   - When Hardened (`mod_hardened`) is installed, replaces `perk.hd_keep_it_simple`'s flat stat modifiers with `+10%` damage on all basic attacks (primary/first attack skill of an equipped weapon, or unarmed Hand to Hand) and `-10%` accuracy and `-20%` damage on all non-basic attacks, including updated perk description and hit-chance factor breakdown.

## Simulating Recruits (`simulate_bros.py`)

[`simulate_bros.py`](simulate_bros.py) is a standalone Python 3 CLI tool that generates $N$ random recruits of a specified background side-by-side in **Vanilla** and **Balanced Backgrounds**, reading base ranges, higher minimums, asymmetry flags, and economy parameters directly from [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) and [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut).

> **Prerequisite:** Clone [`Battle-Brothers-Scripts`](https://github.com/ninkjin/Battle-Brothers-Scripts) into the repository root so the script can read Vanilla background definitions (and optionally [`mod-reforged`](https://github.com/Battle-Modders/mod-reforged) or [`battle-brothers-xbe`](https://github.com/Suor/battle-brothers-xbe) to simulate their custom backgrounds as well).

### Basic Usage

```bash
# Generate 8 random recruits of a background side-by-side (default N = 8)
./simulate_bros.py farmhand 8 --seed 42
./simulate_bros.py hedge_knight 8 --seed 42
./simulate_bros.py beggar 8 --seed 42
./simulate_bros.py beggar 8 --seed 42 --embrace   # simulate picking Embrace Asymmetry

# List all discovered Vanilla / Reforged / XBE backgrounds and their higher minimums
./simulate_bros.py --list
```
