# Technical Details

## How It Works

1. **Case-by-Case Background Stat Overrides ([`background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut))**:
   - Hooks `onChangeAttributes()` across the `character_background` class tree (updating both rolled starting `BaseProperties` and Reforged's base attribute range tooltips).
   - Every Vanilla, Reforged, and More Backgrounds & Events (XBE) background has its own handcrafted per-attribute `[min, max]` modifier entry relative to the Apprentice baseline, keeping physical/combat stats around thematic `±5` while allowing wider thematic differences on Resolve and Initiative.
   - Adds a global **`+7/+7`** bonus to **Resolve** (`Bravery`) and **Ranged Skill** (`RangedSkill`) across all backgrounds.
   - Unknown third-party modded backgrounds not listed in `background_stats.nut` automatically have their raw modifiers gently clamped (`FallbackClamp` in [`params.nut`](mod_balanced_backgrounds/config/params.nut)) plus the global `+7/+7` Resolve and Ranged Skill bonus.
   - Talent star rolling and excluded talents are left untouched (Vanilla / Reforged / Hardened rules apply normally).

2. **Guaranteed Highborn Pending Level-Ups**:
   - In `character_background.onAdded()`, newly generated recruits from highborn / veteran backgrounds listed with a `PendingLevels = [min, max]` tier roll guaranteed pending level-ups (`+1–3`, `+2–5`, or `+3–6`, using tapering weights from `PendingLevelWeights` in [`params.nut`](mod_balanced_backgrounds/config/params.nut)).
   - Day-1 Origin starting brothers (guarded by `ScenarioSpawnDepth` in [`starting_scenario.nut`](mod_balanced_backgrounds/hooks/scenarios/world/starting_scenario.nut)), Companions, and fixed Level-8+ Crisis event recruits keep their original starting levels.

3. **Pure Stat-Based Economy & 20% Equipment Discount ([`economy.nut`](mod_balanced_backgrounds/config/economy.nut))**:
   - **Daily Wage**: Calculated purely from each brother's current `BaseProperties` SSP relative to the new Apprentice baseline (subtracting Hardened's global `+5` HP bonus when present so wages remain neutral), preserving Avatar 0-wage rules, Manhunters Indebted rules, and flat event wage adjustments.
   - **Hiring Cost**: Equipment-free `BaseHiringCost` combines Level-1 `BaseProperties` SSP cost with Vanilla's power-law surcharge `floor(500 * (Level - 1)^1.5)` for pending level-ups.
   - **20% Equipment Discount**: Equipment carried by a recruit adds `0.80 * item.getValue()` (`EquipmentHiringMult = 0.80`, down from Vanilla's `1.25` markup).
   - **Include Equipment Toggle**: The Town Hire Screen adds an **"Include Equipment"** checkbox (`hire_dialog_module.js` / `town_hire_dialog_module.nut`) allowing you to hire any recruit without their gear for `BaseHiringCost` alone. Tryout fees always scale from `BaseHiringCost` rather than equipped cost.
   - Zero custom save-file serialization is used, so the mod can be added or removed mid-campaign safely.

## Simulating Recruits (`simulate_bros.py`)

[`simulate_bros.py`](simulate_bros.py) is a standalone Python 3 CLI tool that generates $N$ random recruits of a specified background side-by-side in **Vanilla** and **Balanced Backgrounds**, reading per-background modifiers and tunable constants directly from [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut) and [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut).

> **Prerequisite:** Clone [`Battle-Brothers-Scripts`](https://github.com/ninkjin/Battle-Brothers-Scripts) into the repository root so the script can read Vanilla background definitions (and optionally [`mod-reforged`](https://github.com/Battle-Modders/mod-reforged) or [`battle-brothers-xbe`](https://github.com/Suor/battle-brothers-xbe) to simulate their custom backgrounds as well).

### Basic Usage

```bash
# Generate 8 random recruits of a background side-by-side (default N = 8)
./simulate_bros.py beggar
./simulate_bros.py hedge_knight 10 --seed 42
./simulate_bros.py hunter 8

# List all discovered Vanilla / Reforged / XBE backgrounds and their rebalanced stats
./simulate_bros.py --list
```
