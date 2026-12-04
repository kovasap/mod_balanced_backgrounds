# Technical Details

## How It Works

1. **Uniform Base Attribute Ranges ([`params.nut`](mod_balanced_backgrounds/config/params.nut) & [`character_background.nut`](mod_balanced_backgrounds/hooks/skills/backgrounds/character_background.nut))**:
   - Hooks `onChangeAttributes()` across the `character_background` class tree so every background rolls within the exact same Level-1 attribute ranges (`HP 45–65`, `Fat 85–110`, `Res 30–50`, `Ini 95–120`, `MAtk 47–62`, `RAtk 32–55`, `MDef 0–8`, `RDef 0–10`). This automatically updates both rolled `BaseProperties` and Reforged's base attribute range tooltips.
   - Under Hardened, Hardened's global `+5` HP modifier still applies on top as usual.

2. **Background-Weighted Positive & Negative Talent Stars ([`background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut), [`economy.nut`](mod_balanced_backgrounds/config/economy.nut) & [`player.nut`](mod_balanced_backgrounds/hooks/entity/tactical/player.nut))**:
   - **Positive Stars (+30% more common)**: Replaces `player.fillTalentValues()` so recruits roll `3`, `4`, or `5` positive talented stats (`25% / 60% / 15%`, mean `3.90` vs. Vanilla `3.00`, keeping Vanilla's `60% / 30% / 10%` 1★/2★/3★ tier weights). For each positive slot, `50%` draw from the background's `Favored` stats (when open) and `50%` draw uniformly across all open stats.
   - **Negative Talent Star (Red Minus Sign, `-1`)**: Recruits roll `0`, `1`, or `2` negative talents (`20% / 60% / 20%`, mean `1.00`) on stats without positive stars, with `65%` targeting the background's `Disfavored` stats (when open) and `35%` targeting remaining neutral stats.
     - On level-up (`player.fillAttributeLevelUpValues()`), a negative talent rolls `[Min, max(Min, Max - 1)]` (`1–2` for MAtk/MDef, `2–3` for HP/Fat/Res/RAtk/RDef, `3–4` for Ini — `-0.5/level`, the exact inverse of a 1★ talent).
     - Rendered in the Character Screen as a crisp crimson minus sign via [`negative_talent.js`](ui/mods/mod_balanced_backgrounds/js/negative_talent.js) and [`negative_talent.css`](ui/mods/mod_balanced_backgrounds/css/negative_talent.css), with a tooltip breakdown line in [`tooltip_events.nut`](mod_balanced_backgrounds/hooks/ui/screens/tooltip/tooltip_events.nut).
     - Encoded in Vanilla's existing `U8` talent slots as `255` during `onSerialize` and restored to `-1` during `onDeserialize` (zero extra save bytes).
   - **Unknown Third-Party Modded Backgrounds**: Any background not listed in `background_stats.nut` automatically derives its `Favored` / `Disfavored` stats from its original unmodded `onChangeAttributes()` modifiers at runtime.
   - **Reforged Compatibility**: Hooks `player.getProjectedAttributes()` so Level-11 projections reflect negative talents accurately, and clamps `getSelfMultiplier()` to `>= 0` on `pg_special_rf_man_of_steel` and `pg_special_rf_marksmanship` ([`perk_groups.nut`](mod_balanced_backgrounds/hooks/mods/mod_reforged/perk_groups.nut)) so `-1` talents do not trigger Dynamic Perks' guaranteed-spawn sentinel.

3. **Guaranteed Highborn Pending Level-Ups**:
   - In `character_background.onAdded()`, newly generated recruits from highborn / veteran backgrounds with a `PendingLevels = [min, max]` tier roll guaranteed pending level-ups (`+1–3`, `+2–5`, or `+3–6`, using tapering weights from `PendingLevelWeights` in [`params.nut`](mod_balanced_backgrounds/config/params.nut)).
   - Day-1 Origin starting brothers (guarded by `ScenarioSpawnDepth` in [`starting_scenario.nut`](mod_balanced_backgrounds/hooks/scenarios/world/starting_scenario.nut)), Companions, and fixed Level-8+ Crisis event recruits keep their original starting levels.

4. **Stat & Star-Based Economy + 20% Equipment Discount ([`economy.nut`](mod_balanced_backgrounds/config/economy.nut))**:
   - **Daily Wage**: Calculated purely from each brother's current `BaseProperties` + talent stars (`PositiveStarEconomyMult`, `NegativeStarEconomyMult`) relative to the uniform midpoint (subtracting Hardened's global `+5` HP modifier when present), preserving Avatar 0-wage rules, Manhunters Indebted rules, and flat event wage adjustments.
   - **Hiring Cost**: Equipment-free `BaseHiringCost` combines Level-1 `BaseProperties` + talent star SSP cost with Vanilla's power-law surcharge `floor(500 * (Level - 1)^1.5)` for pending level-ups, refreshed after `fillTalentValues()` so rolled stars are priced in.
   - **20% Equipment Discount & Include Equipment Toggle**: Equipment adds `0.80 * item.getValue()` (`EquipmentHiringMult = 0.80`), and the Town Hire Screen **"Include Equipment"** checkbox ([`hire_dialog_module.js`](ui/mods/mod_balanced_backgrounds/js/hire_dialog_module.js) / [`town_hire_dialog_module.nut`](mod_balanced_backgrounds/hooks/ui/screens/world/modules/world_town_screen/town_hire_dialog_module.nut)) lets you hire any recruit without their gear for `BaseHiringCost` alone. Tryout fees scale from `BaseHiringCost`.

5. **Hardened Perk Rework — Keep it Simple ([`perk_hd_keep_it_simple.nut`](mod_balanced_backgrounds/hooks/mods/mod_hardened/perk_hd_keep_it_simple.nut))**:
   - When Hardened (`mod_hardened`) is installed, replaces `perk.hd_keep_it_simple`'s flat stat modifiers with `+10%` damage on all basic attacks (primary/first attack skill of an equipped weapon, or unarmed Hand to Hand) and `-10%` accuracy and `-20%` damage on all non-basic attacks, including updated perk description and hit-chance factor breakdown.

## Simulating Recruits (`simulate_bros.py`)

[`simulate_bros.py`](simulate_bros.py) is a standalone Python 3 CLI tool that generates $N$ random recruits of a specified background side-by-side in **Vanilla** and **Balanced Backgrounds**, reading uniform base ranges, talent star probabilities, and per-background favored/disfavored stats directly from [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) and [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut).

> **Prerequisite:** Clone [`Battle-Brothers-Scripts`](https://github.com/ninkjin/Battle-Brothers-Scripts) into the repository root so the script can read Vanilla background definitions (and optionally [`mod-reforged`](https://github.com/Battle-Modders/mod-reforged) or [`battle-brothers-xbe`](https://github.com/Suor/battle-brothers-xbe) to simulate their custom backgrounds as well).

### Basic Usage

```bash
# Generate 8 random recruits of a background side-by-side (default N = 8)
./simulate_bros.py beggar
./simulate_bros.py hedge_knight 10 --seed 42
./simulate_bros.py farmhand 8

# List all discovered Vanilla / Reforged / XBE backgrounds and their favored/disfavored stats
./simulate_bros.py --list
```
