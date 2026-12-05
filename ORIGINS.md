# Origin Rebalancing

In **Balanced Backgrounds**, every Highborn/veteran background shares its exact statline with a Lowborn twin, all brothers pay modest lowborn daily wages (`8c` at Level 1), and recruitment costs scale run-wide via `BrosHired` (`400c` → `8,000c`, plus pre-leveled surcharges for `+3` to `+6` Highborn hires, Level 4–7).

Several Vanilla and Reforged starting origins were originally balanced around weak Lowborn base stats, punishing Highborn daily wages, or bespoke overpowered starting avatars. To preserve each origin's identity and difficulty under Balanced Backgrounds, this mod applies targeted origin adjustments (all tunable via `EnableOriginRebalance` and section 5 of [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut)).

---

## Summary of Modified Origins

| Origin | Starting `BrosHired` | Starting Bros / Level Changes | Mechanical Adjustments |
| :--- | :---: | :--- | :--- |
| **Peasant Militia** | `6` | 12 starters (standard rules) | Favored talents capped at `★` (`★★ → ★`); no random bonus star on specialized recruits; All-Arounders roll `2` slots instead of `3`. |
| **Lone Wolf** | `0` | **Level 5** Heroic Champion Avatar (`HP★, Fat★★, MAtk★★, MDef★★, Ini XX`) | Avatar exempt from standard Hedge Knight spread; **20% discount** on Highborn pre-leveled surcharges. |
| **Gladiators** | `0` | **Level 4** bespoke **Lion / Bear / Viper** profiles | Restores high upkeep: **2.0×** daily wages on the 3 starting Gladiators, **1.25×** company-wide daily wages. |
| **Manhunters** | `3` | 6 starters (2 Manhunters + 4 Indebted) | **Captive** debuff on Indebted (Manhunters origin only): **`-4` MAtk, `-2` MDef**, favored talents capped at `★`, no bonus random star — making Whip essential. |
| **Davkul Cultists** | `1` | 4 starters (standard Cultists) | **`+15%` hiring cost** (`HiringCostMult × 1.15`); **Chosen / Prophet of Davkul** raw stat bonuses toned down to `+10 HP`, `+3 MDef`, `+3 RDef` (all morale/injury immunities & fatigue recovery kept). |
| **Anatomists** | `0` | 3 starters with mixed roles (Scholar, Dissector, Field Guard) | Gives the Day-1 trio distinct ranged, nimble-dagger, and frontline-spear statlines matching their starting gear. |
| **Old Swordmaster** *(Reforged)* | `0` | Standard Reforged avatar | *Young Blood* naturally and explicitly excludes all **`MAtk`-favored** backgrounds (including Lowborn twins), preserving the Teacher-training challenge. |

---

## Detailed Origin Breakdown

### 1. Peasant Militia (`scenario.militia`)
- **Problem without rebalancing:** Peasant Militia's Vanilla downside (*"Lowborn only"*) disappears once every Highborn has a stat-identical Lowborn twin. Starting with 12 free brothers at `BrosHired = 0` while fielding 16 endgame-caliber brothers in combat would make Militia strictly dominant.
- **Changes:**
  - **Starting `BrosHired` = `6`** (`MilitiaStartingBrosHired`): Since you already begin with 12 brothers (9 more than a standard 3-bro origin), your first tavern hire starts at the `#7` tier (`2,200c`) instead of `400c`.
  - **Peasant Talent Ceiling:** All recruits in Peasant Militia have Favored talents capped at **`1★`** (`★★` becomes `★`), and specialized recruits do **not** roll a random bonus star slot. All-Arounders (`Apprentice`, `Daytaler`) roll **`2`** random Vanilla talent slots instead of `3` (`MilitiaAllArounderTalentSlots`). Disfavored stats (`X` / `XX`) still apply normally.
- **Result:** Every peasant retains clear build direction from their Favored stats, but individual brothers sit roughly 5–10 endgame stat points below a 12-man mercenary band — making the 16-man frontline a true numbers-vs-quality tradeoff.

### 2. Lone Wolf (`scenario.lone_wolf`)
- **Problem without rebalancing:** Applying standard Hedge Knight stats (`HP★, Fat★★, MAtk★, Res X, Ini XX`) to the Lone Wolf avatar makes him statistically identical to a `400c` Lumberjack (with 0-star MDef and disfavored Resolve), which cannot justify starting solo with a 12/13-man cap and Game Over on death.
- **Changes:**
  - **Level 5 Heroic Champion Avatar** (`LoneWolfStartingLevel = 5`): Starts with 4 pending level-ups and a bespoke heroic profile exempt from normal background caps:
    - **Favored ranges & stars:** `HP★` (`66–68`), `Fat★★` (`116–118`), `MAtk★★` (`63–65`), `MDef★★` (`8–10`)
    - **Neutral:** `Res` (`30–40`), `RAtk`, `RDef` (no `Res X` penalty)
    - **Disfavored:** `Ini XX` (`78–80`)
    - Still rolls the standard random bonus star slot (allowing a `★★★` roll in a signature stat).
  - **Elite Recruitment Discount** (`LoneWolfPendingLevelCostMult = 0.80`): **20% off** Highborn pre-leveled surcharges, reinforcing Lone Wolf's identity as a small, elite band of seasoned veterans.

### 3. Gladiators (`scenario.gladiators`)
- **Problem without rebalancing:** Flat `8c` lowborn daily wages completely erased Gladiators' signature economic downside (crushing wages), and forcing all three starters onto the base Gladiator spread (`Ini★, MAtk★, MDef★, HP X, Fat X, Res X`) gave *The Bear* disfavored HP and Fatigue despite his endurance trait and heavy shield/mace gear.
- **Changes:**
  - **Level 4 Bespoke Trio** (`GladiatorsStartingLevel = 4`): Each starting Gladiator rolls a custom profile matching their trait, lore, and starting equipment (plus the standard random bonus star roll):
    - **The Lion** *(Glorious Resolve)*: `Res★★, MAtk★, MDef★, Fat XX, Ini XX`
    - **The Bear** *(Glorious Endurance)*: `HP★★, MAtk★, MDef★, Fat X, Res X, Ini XX`
    - **The Viper** *(Glorious Quickness)*: `Ini★★, MAtk★, MDef★, HP XX, Fat X`
  - **Restored High Upkeep:** The 3 starting Gladiators pay **`2.0×`** daily wages (`GladiatorsStarterWageMult`), and all other hired brothers in the origin pay **`1.25×`** daily wages (`GladiatorsCompanyWageMult`).

### 4. Manhunters (`scenario.manhunters`)
- **Problem without rebalancing:** Under Balanced Backgrounds, `Indebted (Standard)` shares the Gladiator statline (`Ini★, MAtk★, MDef★`), `Indebted (Southern)` has `Fat★, Ini★★`, and `Indebted (Northern)` has `HP★, Res★, Ini★`. Combined with 16 combat slots, free post-battle captives, and Whip buffs, Indebted became elite fighters even with their Level 7 cap.
- **Changes (Manhunters Origin Only — Indebted in other origins are unaffected):**
  - **Starting `BrosHired` = `3`** (`ManhuntersStartingBrosHired`): Accounts for starting with 6 brothers instead of 3 (first hire starts at `1,000c`).
  - **Captive Debuff on Indebted:** Indebted in Manhunters suffer **`-4` Melee Skill** (`ManhuntersSlaveMeleeSkillPenalty`) and **`-2` Melee Defense** (`ManhuntersSlaveMeleeDefensePenalty`), cap Favored talents at **`1★`**, and do not roll a random bonus star slot. Whipping Indebted in combat (`+10%` MAtk/MDef/Ini/Res) is once again essential to bring them up to full fighting strength.

### 5. Davkul Cultists (`scenario.cultists`)
- **Problem without rebalancing:** Cultists' restriction to converting non-Bright Lowborn used to limit them to weak Vanilla backgrounds. Now Cultists can convert endgame Lowborn twins (e.g., `Cripple`, `Lumberjack`, `Killer on the Run`, `Militia`) and stack full Davkul blessings on top.
- **Changes:**
  - **Starting `BrosHired` = `1`** (`CultistsStartingBrosHired`): Accounts for starting with 4 Cultists instead of 3.
  - **Outsider Hiring Friction** (`CultistsHiringCostMult = 1.15`): **`+15%`** hiring cost (`World.Assets.m.HiringCostMult × 1.15`) reflecting outsiders' reluctance to join a blood cult.
  - **Toned-Down Top-Tier Blessings** (`cultist_chosen_trait` & `cultist_prophet_trait`):
    - Hitpoints: `+20` → **`+10`** (`CultistBlessingHitpoints`)
    - Melee Defense: `+5` → **`+3`** (`CultistBlessingMeleeDefense`)
    - Ranged Defense: `+5` → **`+3`** (`CultistBlessingRangedDefense`)
    - *Unchanged:* `+10` Resolve, `+2` Fatigue Recovery per turn, and full immunity to ally-death morale checks, HP-loss morale checks, and fresh injuries.

### 6. Anatomists (`scenario.anatomists`)
- **Problem without rebalancing:** Hireable `Anatomist` is twinned with `Witchhunter` (`Res★★, RAtk★, HP X, MDef X`), which made all 3 starting Anatomists lean ranged even though two of them spawn in melee gear (dagger and militia spear).
- **Changes:**
  - The 3 Day-1 Anatomists keep their `Anatomist` background and standard bonus star roll, with distinct roles matching their starting equipment:
    - **Scholar** *(Undertaker hat & apron)*: Standard Anatomist (`Res★★, RAtk★, HP X, MDef X`)
    - **Dissector** *(Physician mask, coat & dagger)*: `Res★, Ini★, MAtk★, HP X, Fat X`
    - **Field Guard** *(Kettle helm & militia spear)*: `Res★, MAtk★, MDef★, HP X, Fat X, RDef XX`

### 7. Old Swordmaster *(Reforged — `scenario.rf_old_swordmaster`)*
- **How it works under Balanced Backgrounds:** Reforged's *Young Blood* restriction (`isRecruitValid`) checks `onChangeAttributes().MeleeSkill[0] < 8`. Because every `MAtk`-favored background in Balanced Backgrounds rolls `[63–65]` (`+16` over Vanilla base `47`), **every `MAtk`-favored Lowborn twin is automatically excluded** from taverns.
- **Defensive hook:** [`mod_balanced_backgrounds/hooks/mods/mod_reforged/scenarios.nut`](mod_balanced_backgrounds/hooks/mods/mod_reforged/scenarios.nut) also explicitly filters `profile.Affinities.MeleeSkill > 0` so *Young Blood* remains intact even if `FavoredAttrRanges.MeleeSkill` is customized. Players must rely on All-Arounders, defensive, physical, and ranged recruits trained via the Teacher perk mechanic.

---

## Other Origins (Unchanged & Working Cleanly)

- **A New Company / Rebuilding a Company, Poachers, Northern Raiders, Deserters, Beast Slayers, Oathtakers, Reforged Random Solo & Random Trio:** Start with 1–3 brothers at `BrosHired = 0` and use standard Favored/Disfavored + bonus star rules verbatim.
- **Trading Caravan (`scenario.trader`):** Works particularly well alongside Hardened (`-34%` Renown slows contract scaling) and our `+3` to `+6` Highborn prices — strong trade profits give Traders a natural niche for affording pre-leveled Highborn veterans earlier than combat-focused origins.
