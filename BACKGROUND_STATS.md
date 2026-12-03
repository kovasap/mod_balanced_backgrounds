# Background Stats

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

This document lists every case-by-case background stat modifier and starting extra level-up range implemented in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut).

## Baseline (Apprentice / Human Base)

All backgrounds receive a global **`+7/+7`** bonus to **Resolve** and **Ranged Skill** relative to Vanilla Battle Brothers so that reliable bannermen and ranged brothers can be found across all backgrounds without extreme background stat gaps.

| Stat | Vanilla Min | Vanilla Max | Balanced Min | Balanced Max |
| :--- | :---: | :---: | :---: | :---: |
| **Hitpoints (HP)** | 50 | 60 | **50** | **60** |
| **Fatigue (Fat)** | 90 | 100 | **90** | **100** |
| **Resolve (Res)** | 30 | 40 | **37** | **47** |
| **Initiative (Ini)** | 100 | 110 | **100** | **110** |
| **Melee Skill (MAtk)** | 47 | 57 | **47** | **57** |
| **Ranged Skill (RAtk)** | 32 | 42 | **39** | **49** |
| **Melee Defense (MDef)** | 0 | 5 | **0** | **5** |
| **Ranged Defense (RDef)** | 0 | 5 | **0** | **5** |

### Notes

- **Sections**:
  1. [Base Stat Ranges](#base-stat-ranges) — actual in-game Level-1 Min / Max stat rolls for every background, with extra starting level-ups (`Extra Lvls`) in the final column.
  2. [Stat Deltas Relative to Apprentice](#stat-deltas-relative-to-apprentice) — exact Min / Max modifiers relative to the Balanced Backgrounds Apprentice baseline above (Apprentice = `0` across all stats), with extra starting level-ups (`Extra Lvls`) in the final column.
  3. [Changes vs. Vanilla / Mod Base](#changes-vs-vanilla--mod-base) — concise summary of each background's relative-to-Apprentice modifier changes (`old → new`, prior to the global `+7/+7` Res and `+7/+7` RAtk shift).
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's modifiers automatically.
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual.
- **Origin starts**: Day-1 Origin starting brothers keep their scenario starting levels.
- **Unknown third-party modded backgrounds**: Any background not listed below automatically has its modifiers gently clamped (`HP/MAtk: [-5, +5]`, `Fat/RAtk: [-5, +6]`, `MDef/RDef: [-4, +4]`, `Res: [-10, +12]`, `Ini: [-12, +15]`) plus the global `+7/+7` Resolve and Ranged Skill bonus.

---

## Base Stat Ranges

Actual in-game Level-1 Min and Max stat rolls (with the starting pending level-ups in the last column).

### Vanilla Backgrounds (Hireable)

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** | 48 | 58 | 90 | 102 | 47 | 57 | 100 | 110 | 51 | 61 | 35 | 45 | 2 | 7 | -6 | 0 | +2-+5 |
| **Anatomist** | 46 | 56 | 87 | 95 | 45 | 55 | 100 | 110 | 51 | 61 | 43 | 53 | 0 | 5 | 0 | 5 | 0 |
| **Apprentice *(Baseline)*** | 50 | 60 | 90 | 100 | 37 | 47 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Assassin (Event)** | 45 | 55 | 85 | 95 | 43 | 53 | 114 | 122 | 51 | 61 | 36 | 46 | 3 | 8 | 0 | 5 | +2-+5 |
| **Assassin (Southern)** | 45 | 55 | 85 | 95 | 43 | 53 | 114 | 122 | 50 | 60 | 42 | 52 | 2 | 8 | 0 | 5 | +2-+5 |
| **Barbarian** | 54 | 64 | 94 | 104 | 44 | 52 | 104 | 116 | 51 | 60 | 34 | 44 | -3 | 3 | -4 | 1 | +1-+3 |
| **Bastard** | 52 | 62 | 92 | 102 | 33 | 43 | 103 | 113 | 52 | 62 | 39 | 49 | -2 | 8 | 0 | 5 | +1-+3 |
| **Beast Slayer** | 50 | 62 | 92 | 103 | 44 | 54 | 104 | 114 | 50 | 60 | 42 | 52 | -2 | 3 | -2 | 3 | +1-+3 |
| **Beggar *(+ Southern)*** | 47 | 57 | 88 | 98 | 33 | 45 | 108 | 118 | 49 | 59 | 39 | 49 | 3 | 8 | 3 | 8 | 0 |
| **Bowyer** | 50 | 60 | 88 | 100 | 35 | 47 | 104 | 114 | 47 | 57 | 44 | 54 | 0 | 5 | 2 | 7 | 0 |
| **Brawler** | 54 | 65 | 94 | 103 | 42 | 52 | 104 | 110 | 51 | 59 | 34 | 44 | 0 | 5 | -3 | 3 | 0 |
| **Butcher *(+ Southern)*** | 50 | 64 | 90 | 104 | 44 | 52 | 100 | 110 | 50 | 59 | 36 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Caravan Hand *(+ Southern)*** | 53 | 64 | 94 | 105 | 40 | 50 | 100 | 110 | 50 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Cripple *(+ Southern)*** | 45 | 57 | 87 | 100 | 45 | 57 | 88 | 102 | 45 | 55 | 42 | 52 | 3 | 9 | 0 | 5 | 0 |
| **Cultist** | 47 | 63 | 93 | 103 | 49 | 57 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Daytaler *(+ Southern)*** | 52 | 62 | 93 | 105 | 37 | 47 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Deserter** | 50 | 60 | 90 | 100 | 27 | 39 | 103 | 113 | 51 | 61 | 42 | 49 | 2 | 8 | 2 | 8 | +0-+1 |
| **Disowned Noble** | 48 | 58 | 86 | 97 | 34 | 45 | 103 | 113 | 52 | 62 | 42 | 52 | 2 | 8 | 0 | 5 | +1-+3 |
| **Eunuch *(+ Southern)*** | 53 | 63 | 93 | 103 | 42 | 52 | 96 | 106 | 47 | 57 | 39 | 49 | 2 | 8 | 2 | 7 | 0 |
| **Executioner *(+ Southern)*** | 55 | 64 | 94 | 105 | 47 | 55 | 94 | 104 | 51 | 62 | 34 | 47 | -4 | 3 | -4 | 1 | +1-+3 |
| **Farmhand** | 55 | 65 | 95 | 106 | 34 | 44 | 97 | 107 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Fisherman *(+ Southern)*** | 54 | 60 | 94 | 104 | 41 | 47 | 100 | 115 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Flagellant** | 45 | 57 | 95 | 105 | 49 | 59 | 100 | 110 | 49 | 59 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Gambler *(+ Southern)*** | 48 | 58 | 86 | 96 | 47 | 57 | 110 | 120 | 47 | 57 | 39 | 49 | 1 | 7 | 2 | 9 | 0 |
| **Gladiator** | 50 | 60 | 85 | 95 | 42 | 52 | 104 | 114 | 52 | 62 | 41 | 51 | 2 | 7 | 2 | 7 | +2-+5 |
| **Gravedigger** | 50 | 64 | 94 | 105 | 44 | 52 | 95 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Graverobber** | 50 | 60 | 94 | 104 | 44 | 52 | 100 | 114 | 50 | 57 | 39 | 49 | 0 | 6 | 0 | 6 | 0 |
| **Hedge Knight** | 54 | 64 | 94 | 104 | 42 | 51 | 88 | 100 | 51 | 61 | 34 | 44 | 2 | 7 | -4 | 1 | +2-+5 |
| **Historian *(+ Southern)*** | 47 | 57 | 86 | 96 | 47 | 57 | 105 | 115 | 45 | 55 | 42 | 52 | 2 | 8 | 2 | 8 | 0 |
| **Houndmaster** | 54 | 60 | 94 | 100 | 42 | 52 | 105 | 110 | 47 | 57 | 39 | 49 | 2 | 7 | 0 | 5 | 0 |
| **Hunter** | 48 | 58 | 93 | 103 | 39 | 51 | 104 | 116 | 44 | 54 | 45 | 55 | -2 | 3 | 2 | 8 | +1-+3 |
| **Indebted (Northern)** | 55 | 65 | 95 | 105 | 31 | 43 | 95 | 105 | 52 | 62 | 36 | 46 | -1 | 4 | -2 | 3 | 0 |
| **Indebted (Southern)** | 46 | 56 | 95 | 105 | 31 | 43 | 104 | 114 | 50 | 60 | 39 | 49 | 2 | 7 | 0 | 5 | 0 |
| **Indebted (Standard)** | 47 | 57 | 95 | 105 | 33 | 45 | 97 | 107 | 51 | 61 | 39 | 49 | 2 | 8 | 0 | 5 | 0 |
| **Juggler *(+ Southern)*** | 47 | 57 | 90 | 100 | 37 | 47 | 112 | 122 | 47 | 57 | 43 | 54 | 2 | 7 | 2 | 8 | 0 |
| **Killer on the Run** | 50 | 60 | 92 | 102 | 33 | 43 | 106 | 116 | 51 | 60 | 41 | 52 | 0 | 5 | 0 | 5 | 0 |
| **Lumberjack** | 55 | 65 | 95 | 105 | 39 | 51 | 94 | 106 | 50 | 57 | 39 | 49 | -2 | 3 | 0 | 5 | 0 |
| **Manhunter** | 52 | 62 | 92 | 103 | 43 | 52 | 103 | 114 | 50 | 60 | 37 | 47 | 1 | 6 | -2 | 3 | 0 |
| **Mason** | 53 | 63 | 95 | 105 | 37 | 47 | 97 | 107 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Messenger** | 50 | 60 | 95 | 105 | 41 | 47 | 104 | 114 | 47 | 57 | 39 | 49 | 0 | 7 | 2 | 7 | 0 |
| **Militia** | 50 | 60 | 92 | 103 | 40 | 51 | 100 | 110 | 50 | 60 | 42 | 52 | 1 | 6 | 1 | 6 | +0-+1 |
| **Miller** | 53 | 63 | 95 | 105 | 37 | 47 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Miner** | 55 | 65 | 86 | 96 | 43 | 55 | 100 | 110 | 51 | 60 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Minstrel** | 47 | 58 | 86 | 96 | 45 | 57 | 108 | 120 | 47 | 57 | 42 | 52 | 0 | 5 | 2 | 8 | 0 |
| **Monk** | 52 | 63 | 86 | 98 | 49 | 59 | 100 | 110 | 44 | 54 | 39 | 49 | 3 | 8 | 2 | 7 | 0 |
| **Nomad (Melee)** | 50 | 60 | 92 | 100 | 33 | 43 | 103 | 113 | 52 | 62 | 41 | 49 | 2 | 8 | 2 | 8 | +1-+3 |
| **Nomad (Ranged)** | 48 | 58 | 92 | 100 | 33 | 43 | 103 | 113 | 48 | 58 | 44 | 54 | 1 | 6 | 3 | 8 | +1-+3 |
| **Oathtaker** | 52 | 62 | 86 | 96 | 47 | 57 | 108 | 118 | 51 | 61 | 34 | 44 | 2 | 7 | -6 | 0 | +2-+5 |
| **Peddler *(+ Southern)*** | 50 | 60 | 93 | 103 | 37 | 47 | 106 | 118 | 43 | 53 | 39 | 49 | 4 | 10 | 4 | 10 | 0 |
| **Pimp** | 50 | 60 | 90 | 100 | 42 | 52 | 104 | 117 | 45 | 57 | 39 | 49 | 2 | 9 | 2 | 9 | 0 |
| **Poacher** | 48 | 58 | 92 | 100 | 33 | 51 | 103 | 115 | 47 | 57 | 44 | 53 | 0 | 5 | 1 | 6 | 0 |
| **Raider** | 50 | 60 | 92 | 100 | 33 | 43 | 103 | 113 | 52 | 62 | 41 | 49 | 2 | 8 | 2 | 8 | +1-+3 |
| **Ratcatcher** | 47 | 57 | 90 | 100 | 39 | 49 | 114 | 124 | 47 | 57 | 42 | 52 | 2 | 7 | 0 | 5 | 0 |
| **Refugee** | 46 | 57 | 95 | 105 | 33 | 43 | 106 | 116 | 47 | 57 | 39 | 49 | 2 | 7 | 3 | 8 | 0 |
| **Retired Soldier** | 45 | 55 | 85 | 95 | 47 | 55 | 92 | 100 | 52 | 62 | 41 | 49 | 3 | 9 | 3 | 9 | +1-+3 |
| **Sellsword** | 48 | 58 | 90 | 100 | 41 | 51 | 100 | 110 | 51 | 61 | 43 | 53 | 2 | 7 | 2 | 7 | +2-+5 |
| **Servant *(+ Southern)*** | 47 | 57 | 87 | 97 | 34 | 44 | 108 | 118 | 47 | 57 | 42 | 52 | 3 | 8 | 3 | 8 | 0 |
| **Shepherd *(+ Southern)*** | 50 | 60 | 90 | 104 | 41 | 47 | 100 | 110 | 47 | 57 | 43 | 54 | 0 | 5 | 0 | 5 | 0 |
| **Squire** | 48 | 58 | 92 | 102 | 44 | 54 | 100 | 110 | 50 | 60 | 42 | 52 | 1 | 6 | 1 | 6 | +1-+3 |
| **Swordmaster** | 45 | 55 | 85 | 95 | 47 | 57 | 92 | 102 | 53 | 63 | 34 | 44 | 4 | 10 | 0 | 5 | +2-+5 |
| **Tailor *(+ Southern)*** | 48 | 60 | 87 | 97 | 37 | 47 | 106 | 118 | 49 | 60 | 43 | 54 | 1 | 7 | 0 | 5 | 0 |
| **Thief *(+ Southern)*** | 47 | 57 | 88 | 98 | 41 | 47 | 112 | 120 | 47 | 57 | 39 | 49 | 3 | 9 | 3 | 9 | 0 |
| **Vagabond** | 48 | 60 | 95 | 105 | 32 | 42 | 105 | 115 | 47 | 57 | 39 | 49 | 1 | 7 | 2 | 7 | 0 |
| **Wildman** | 55 | 65 | 96 | 106 | 47 | 55 | 95 | 105 | 51 | 57 | 34 | 47 | -4 | 3 | -4 | 1 | +0-+1 |
| **Witchhunter** | 48 | 58 | 90 | 100 | 47 | 57 | 100 | 110 | 47 | 57 | 44 | 53 | 0 | 5 | 0 | 5 | +1-+3 |

### Vanilla Event & Origin Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | 46 | 56 | 86 | 96 | 33 | 43 | 112 | 122 | 52 | 62 | 42 | 52 | 2 | 7 | 2 | 7 | 0 |
| **Companion (1H / Southern)** | 50 | 60 | 92 | 102 | 42 | 51 | 100 | 110 | 50 | 60 | 41 | 51 | 2 | 7 | 1 | 6 | 0 |
| **Companion (2H / Southern)** | 55 | 63 | 93 | 103 | 43 | 52 | 95 | 108 | 51 | 60 | 37 | 47 | 1 | 6 | 0 | 5 | 0 |
| **Companion (Ranged / Southern)** | 50 | 60 | 90 | 100 | 41 | 51 | 105 | 115 | 49 | 57 | 44 | 54 | 0 | 5 | 1 | 6 | 0 |
| **Converted Crusader** | 48 | 58 | 88 | 98 | 43 | 53 | 100 | 110 | 51 | 61 | 43 | 53 | 2 | 7 | 2 | 7 | +2-+5 |
| **Converted Cultist** | 50 | 60 | 90 | 100 | 45 | 55 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Crusader** | 54 | 64 | 94 | 104 | 47 | 57 | 92 | 102 | 51 | 61 | 34 | 44 | 0 | 5 | -5 | 2 | +8 |
| **Gladiator (Old)** | 50 | 60 | 85 | 95 | 42 | 52 | 104 | 114 | 52 | 62 | 41 | 51 | 2 | 7 | 2 | 7 | +2 |
| **Gladiator (Origin)** | 50 | 60 | 85 | 95 | 42 | 52 | 104 | 114 | 52 | 62 | 41 | 51 | 2 | 7 | 2 | 7 | 0 |
| **King's Guard** | 53 | 63 | 93 | 103 | 45 | 55 | 94 | 104 | 51 | 61 | 34 | 44 | 2 | 7 | -4 | 1 | 0 |
| **Lindwurm Slayer** | 52 | 62 | 92 | 102 | 44 | 54 | 104 | 115 | 50 | 60 | 41 | 51 | 0 | 5 | -5 | 0 | +1-+3 |
| **Monk Turned Flagellant** | 46 | 57 | 93 | 103 | 49 | 59 | 100 | 110 | 47 | 57 | 39 | 49 | 1 | 6 | 0 | 5 | 0 |
| **Oathtaker (Old / Origin)** | 52 | 62 | 86 | 96 | 47 | 57 | 108 | 118 | 51 | 61 | 34 | 44 | 2 | 7 | -6 | 0 | 0 |
| **Orc Slayer** | 54 | 64 | 94 | 104 | 47 | 57 | 92 | 102 | 51 | 61 | 34 | 44 | 0 | 5 | -5 | 2 | +8 |
| **Pacified Flagellant** | 47 | 58 | 93 | 103 | 47 | 57 | 100 | 110 | 47 | 57 | 39 | 49 | 1 | 6 | 0 | 5 | 0 |
| **Regent in Absentia** | 50 | 60 | 87 | 97 | 43 | 53 | 100 | 110 | 51 | 61 | 41 | 51 | 1 | 7 | 0 | 5 | 0 |

### Reforged Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | 45 | 55 | 85 | 95 | 47 | 57 | 92 | 102 | 53 | 63 | 34 | 44 | 4 | 10 | 0 | 5 | +2 |
| **Renowned Swordmaster** | 46 | 56 | 90 | 100 | 43 | 53 | 106 | 115 | 52 | 62 | 34 | 44 | 3 | 9 | -4 | 1 | +2-+5 |

### More Backgrounds & Events (XBE) Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | 47 | 60 | 93 | 103 | 37 | 47 | 100 | 110 | 47 | 57 | 44 | 55 | 0 | 5 | 0 | 7 | +1-+3 |
| **Atilliator** | 50 | 60 | 88 | 100 | 35 | 47 | 103 | 113 | 47 | 57 | 44 | 55 | 0 | 5 | 2 | 7 | 0 |
| **Barkeep** | 54 | 65 | 93 | 103 | 37 | 47 | 95 | 105 | 50 | 57 | 39 | 49 | 2 | 7 | 0 | 5 | 0 |
| **Berserker** | 55 | 65 | 95 | 106 | 49 | 57 | 95 | 105 | 52 | 60 | 34 | 44 | -3 | 2 | -5 | 0 | +1-+3 |
| **Blacksmith** | 54 | 64 | 94 | 104 | 37 | 47 | 100 | 110 | 49 | 59 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Bodyguard** | 54 | 64 | 93 | 103 | 42 | 52 | 88 | 100 | 48 | 58 | 35 | 45 | 4 | 10 | 3 | 9 | +1-+3 |
| **Bounty Hunter** | 48 | 58 | 92 | 102 | 41 | 47 | 105 | 116 | 51 | 61 | 42 | 52 | 1 | 6 | -2 | 3 | +1-+3 |
| **Carpenter** | 54 | 64 | 92 | 102 | 37 | 47 | 100 | 110 | 50 | 60 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Cartographer** | 46 | 57 | 87 | 97 | 39 | 49 | 106 | 116 | 47 | 57 | 44 | 54 | 0 | 5 | 3 | 8 | 0 |
| **Champion** | 54 | 64 | 93 | 104 | 43 | 53 | 88 | 102 | 51 | 61 | 34 | 44 | 2 | 8 | -3 | 2 | +3-+6 |
| **Cobbler** | 50 | 60 | 93 | 103 | 37 | 47 | 103 | 113 | 49 | 59 | 39 | 49 | 1 | 6 | 0 | 5 | 0 |
| **Con Artist** | 50 | 60 | 90 | 100 | 37 | 47 | 105 | 115 | 50 | 60 | 41 | 51 | 1 | 6 | 1 | 6 | 0 |
| **Cook** | 55 | 65 | 93 | 100 | 34 | 44 | 97 | 107 | 50 | 60 | 37 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Dissenter** | 50 | 60 | 90 | 100 | 49 | 59 | 100 | 110 | 47 | 57 | 39 | 49 | -2 | 3 | -1 | 6 | 0 |
| **Drifter** | 47 | 62 | 95 | 105 | 37 | 47 | 105 | 115 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 8 | 0 |
| **Druid** | 54 | 64 | 90 | 104 | 43 | 53 | 100 | 110 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | +0-+1 |
| **Falconer** | 47 | 57 | 90 | 100 | 37 | 47 | 112 | 124 | 47 | 57 | 43 | 54 | -3 | 5 | 3 | 8 | 0 |
| **Fletcher** | 47 | 60 | 90 | 100 | 33 | 47 | 105 | 118 | 47 | 57 | 44 | 54 | 0 | 5 | 0 | 5 | 0 |
| **Folk Hero** | 54 | 64 | 94 | 104 | 42 | 52 | 95 | 105 | 51 | 61 | 34 | 44 | 1 | 6 | -3 | 2 | +3-+6 |
| **Gardener** | 52 | 62 | 94 | 104 | 34 | 44 | 104 | 114 | 49 | 59 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Hangman** | 54 | 64 | 90 | 100 | 41 | 51 | 100 | 108 | 47 | 57 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Herbalist** | 55 | 65 | 90 | 100 | 41 | 51 | 103 | 113 | 45 | 55 | 42 | 52 | 0 | 5 | 0 | 5 | 0 |
| **Lancer** | 48 | 58 | 93 | 104 | 43 | 50 | 104 | 114 | 51 | 61 | 35 | 45 | 1 | 7 | 0 | 7 | +1-+3 |
| **Leper** | 55 | 65 | 86 | 96 | 47 | 57 | 92 | 104 | 45 | 57 | 34 | 44 | 3 | 8 | 0 | 5 | 0 |
| **Locksmith** | 50 | 60 | 90 | 100 | 37 | 47 | 106 | 116 | 49 | 59 | 42 | 52 | 1 | 7 | 0 | 5 | 0 |
| **Master Archer** | 48 | 58 | 88 | 98 | 42 | 52 | 110 | 120 | 42 | 52 | 45 | 56 | -2 | 3 | 4 | 9 | +2-+5 |
| **Myrmidon** | 53 | 63 | 93 | 103 | 33 | 43 | 103 | 113 | 51 | 61 | 42 | 53 | 0 | 7 | 0 | 7 | +1-+3 |
| **Outlander** | 50 | 63 | 90 | 104 | 37 | 51 | 105 | 115 | 51 | 60 | 39 | 53 | 0 | 6 | 0 | 6 | +1-+3 |
| **Painter** | 46 | 58 | 88 | 100 | 37 | 53 | 106 | 118 | 47 | 57 | 44 | 54 | 0 | 5 | 2 | 7 | 0 |
| **Paladin Commander** | 54 | 64 | 94 | 104 | 46 | 56 | 88 | 102 | 51 | 61 | 34 | 44 | 1 | 7 | -5 | 1 | +3-+6 |
| **Pirate** | 50 | 60 | 94 | 104 | 37 | 44 | 105 | 115 | 51 | 59 | 39 | 49 | 2 | 6 | 2 | 7 | +1-+3 |
| **Roofer** | 52 | 62 | 94 | 105 | 37 | 47 | 97 | 107 | 47 | 57 | 39 | 49 | 3 | 9 | 0 | 5 | 0 |
| **Skirmisher** | 46 | 60 | 94 | 105 | 33 | 47 | 108 | 118 | 50 | 60 | 44 | 52 | 0 | 6 | 0 | 7 | +0-+1 |
| **Surgeon** | 50 | 60 | 90 | 100 | 41 | 51 | 100 | 110 | 51 | 61 | 39 | 49 | 0 | 5 | 0 | 5 | 0 |
| **Torturer** | 54 | 65 | 92 | 103 | 32 | 52 | 100 | 110 | 50 | 61 | 39 | 49 | 0 | 3 | -2 | 5 | 0 |
| **Town Watchman** | 50 | 63 | 94 | 104 | 34 | 52 | 100 | 115 | 50 | 60 | 42 | 53 | 0 | 5 | 0 | 5 | 0 |

---

## Stat Deltas Relative to Apprentice

Per-background Min and Max stat modifiers relative to the Balanced Backgrounds Apprentice baseline (`HP 50–60`, `Fat 90–100`, `Res 37–47`, `Ini 100–110`, `MAtk 47–57`, `RAtk 39–49`, `MDef 0–5`, `RDef 0–5`), with starting pending level-ups in the last column.

### Vanilla Backgrounds (Hireable)

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** | -2 | -2 | 0 | +2 | +10 | +10 | 0 | 0 | +4 | +4 | -4 | -4 | +2 | +2 | -6 | -5 | +2-+5 |
| **Anatomist** | -4 | -4 | -3 | -5 | +8 | +8 | 0 | 0 | +4 | +4 | +4 | +4 | 0 | 0 | 0 | 0 | 0 |
| **Apprentice *(Baseline)*** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Assassin (Event)** | -5 | -5 | -5 | -5 | +6 | +6 | +14 | +12 | +4 | +4 | -3 | -3 | +3 | +3 | 0 | 0 | +2-+5 |
| **Assassin (Southern)** | -5 | -5 | -5 | -5 | +6 | +6 | +14 | +12 | +3 | +3 | +3 | +3 | +2 | +3 | 0 | 0 | +2-+5 |
| **Barbarian** | +4 | +4 | +4 | +4 | +7 | +5 | +4 | +6 | +4 | +3 | -5 | -5 | -3 | -2 | -4 | -4 | +1-+3 |
| **Bastard** | +2 | +2 | +2 | +2 | -4 | -4 | +3 | +3 | +5 | +5 | 0 | 0 | -2 | +3 | 0 | 0 | +1-+3 |
| **Beast Slayer** | 0 | +2 | +2 | +3 | +7 | +7 | +4 | +4 | +3 | +3 | +3 | +3 | -2 | -2 | -2 | -2 | +1-+3 |
| **Beggar *(+ Southern)*** | -3 | -3 | -2 | -2 | -4 | -2 | +8 | +8 | +2 | +2 | 0 | 0 | +3 | +3 | +3 | +3 | 0 |
| **Bowyer** | 0 | 0 | -2 | 0 | -2 | 0 | +4 | +4 | 0 | 0 | +5 | +5 | 0 | 0 | +2 | +2 | 0 |
| **Brawler** | +4 | +5 | +4 | +3 | +5 | +5 | +4 | 0 | +4 | +2 | -5 | -5 | 0 | 0 | -3 | -2 | 0 |
| **Butcher *(+ Southern)*** | 0 | +4 | 0 | +4 | +7 | +5 | 0 | 0 | +3 | +2 | -3 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Caravan Hand *(+ Southern)*** | +3 | +4 | +4 | +5 | +3 | +3 | 0 | 0 | +3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Cripple *(+ Southern)*** | -5 | -3 | -3 | 0 | +8 | +10 | -12 | -8 | -2 | -2 | +3 | +3 | +3 | +4 | 0 | 0 | 0 |
| **Cultist** | -3 | +3 | +3 | +3 | +12 | +10 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Daytaler *(+ Southern)*** | +2 | +2 | +3 | +5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Deserter** | 0 | 0 | 0 | 0 | -10 | -8 | +3 | +3 | +4 | +4 | +3 | 0 | +2 | +3 | +2 | +3 | +0-+1 |
| **Disowned Noble** | -2 | -2 | -4 | -3 | -3 | -2 | +3 | +3 | +5 | +5 | +3 | +3 | +2 | +3 | 0 | 0 | +1-+3 |
| **Eunuch *(+ Southern)*** | +3 | +3 | +3 | +3 | +5 | +5 | -4 | -4 | 0 | 0 | 0 | 0 | +2 | +3 | +2 | +2 | 0 |
| **Executioner *(+ Southern)*** | +5 | +4 | +4 | +5 | +10 | +8 | -6 | -6 | +4 | +5 | -5 | -2 | -4 | -2 | -4 | -4 | +1-+3 |
| **Farmhand** | +5 | +5 | +5 | +6 | -3 | -3 | -3 | -3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Fisherman *(+ Southern)*** | +4 | 0 | +4 | +4 | +4 | 0 | 0 | +5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Flagellant** | -5 | -3 | +5 | +5 | +12 | +12 | 0 | 0 | +2 | +2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Gambler *(+ Southern)*** | -2 | -2 | -4 | -4 | +10 | +10 | +10 | +10 | 0 | 0 | 0 | 0 | +1 | +2 | +2 | +4 | 0 |
| **Gladiator** | 0 | 0 | -5 | -5 | +5 | +5 | +4 | +4 | +5 | +5 | +2 | +2 | +2 | +2 | +2 | +2 | +2-+5 |
| **Gravedigger** | 0 | +4 | +4 | +5 | +7 | +5 | -5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Graverobber** | 0 | 0 | +4 | +4 | +7 | +5 | 0 | +4 | +3 | 0 | 0 | 0 | 0 | +1 | 0 | +1 | 0 |
| **Hedge Knight** | +4 | +4 | +4 | +4 | +5 | +4 | -12 | -10 | +4 | +4 | -5 | -5 | +2 | +2 | -4 | -4 | +2-+5 |
| **Historian *(+ Southern)*** | -3 | -3 | -4 | -4 | +10 | +10 | +5 | +5 | -2 | -2 | +3 | +3 | +2 | +3 | +2 | +3 | 0 |
| **Houndmaster** | +4 | 0 | +4 | 0 | +5 | +5 | +5 | 0 | 0 | 0 | 0 | 0 | +2 | +2 | 0 | 0 | 0 |
| **Hunter** | -2 | -2 | +3 | +3 | +2 | +4 | +4 | +6 | -3 | -3 | +6 | +6 | -2 | -2 | +2 | +3 | +1-+3 |
| **Indebted (Northern)** | +5 | +5 | +5 | +5 | -6 | -4 | -5 | -5 | +5 | +5 | -3 | -3 | -1 | -1 | -2 | -2 | 0 |
| **Indebted (Southern)** | -4 | -4 | +5 | +5 | -6 | -4 | +4 | +4 | +3 | +3 | 0 | 0 | +2 | +2 | 0 | 0 | 0 |
| **Indebted (Standard)** | -3 | -3 | +5 | +5 | -4 | -2 | -3 | -3 | +4 | +4 | 0 | 0 | +2 | +3 | 0 | 0 | 0 |
| **Juggler *(+ Southern)*** | -3 | -3 | 0 | 0 | 0 | 0 | +12 | +12 | 0 | 0 | +4 | +5 | +2 | +2 | +2 | +3 | 0 |
| **Killer on the Run** | 0 | 0 | +2 | +2 | -4 | -4 | +6 | +6 | +4 | +3 | +2 | +3 | 0 | 0 | 0 | 0 | 0 |
| **Lumberjack** | +5 | +5 | +5 | +5 | +2 | +4 | -6 | -4 | +3 | 0 | 0 | 0 | -2 | -2 | 0 | 0 | 0 |
| **Manhunter** | +2 | +2 | +2 | +3 | +6 | +5 | +3 | +4 | +3 | +3 | -2 | -2 | +1 | +1 | -2 | -2 | 0 |
| **Mason** | +3 | +3 | +5 | +5 | 0 | 0 | -3 | -3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Messenger** | 0 | 0 | +5 | +5 | +4 | 0 | +4 | +4 | 0 | 0 | 0 | 0 | 0 | +2 | +2 | +2 | 0 |
| **Militia** | 0 | 0 | +2 | +3 | +3 | +4 | 0 | 0 | +3 | +3 | +3 | +3 | +1 | +1 | +1 | +1 | +0-+1 |
| **Miller** | +3 | +3 | +5 | +5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Miner** | +5 | +5 | -4 | -4 | +6 | +8 | 0 | 0 | +4 | +3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Minstrel** | -3 | -2 | -4 | -4 | +8 | +10 | +8 | +10 | 0 | 0 | +3 | +3 | 0 | 0 | +2 | +3 | 0 |
| **Monk** | +2 | +3 | -4 | -2 | +12 | +12 | 0 | 0 | -3 | -3 | 0 | 0 | +3 | +3 | +2 | +2 | 0 |
| **Nomad (Melee)** | 0 | 0 | +2 | 0 | -4 | -4 | +3 | +3 | +5 | +5 | +2 | 0 | +2 | +3 | +2 | +3 | +1-+3 |
| **Nomad (Ranged)** | -2 | -2 | +2 | 0 | -4 | -4 | +3 | +3 | +1 | +1 | +5 | +5 | +1 | +1 | +3 | +3 | +1-+3 |
| **Oathtaker** | +2 | +2 | -4 | -4 | +10 | +10 | +8 | +8 | +4 | +4 | -5 | -5 | +2 | +2 | -6 | -5 | +2-+5 |
| **Peddler *(+ Southern)*** | 0 | 0 | +3 | +3 | 0 | 0 | +6 | +8 | -4 | -4 | 0 | 0 | +4 | +5 | +4 | +5 | 0 |
| **Pimp** | 0 | 0 | 0 | 0 | +5 | +5 | +4 | +7 | -2 | 0 | 0 | 0 | +2 | +4 | +2 | +4 | 0 |
| **Poacher** | -2 | -2 | +2 | 0 | -4 | +4 | +3 | +5 | 0 | 0 | +5 | +4 | 0 | 0 | +1 | +1 | 0 |
| **Raider** | 0 | 0 | +2 | 0 | -4 | -4 | +3 | +3 | +5 | +5 | +2 | 0 | +2 | +3 | +2 | +3 | +1-+3 |
| **Ratcatcher** | -3 | -3 | 0 | 0 | +2 | +2 | +14 | +14 | 0 | 0 | +3 | +3 | +2 | +2 | 0 | 0 | 0 |
| **Refugee** | -4 | -3 | +5 | +5 | -4 | -4 | +6 | +6 | 0 | 0 | 0 | 0 | +2 | +2 | +3 | +3 | 0 |
| **Retired Soldier** | -5 | -5 | -5 | -5 | +10 | +8 | -8 | -10 | +5 | +5 | +2 | 0 | +3 | +4 | +3 | +4 | +1-+3 |
| **Sellsword** | -2 | -2 | 0 | 0 | +4 | +4 | 0 | 0 | +4 | +4 | +4 | +4 | +2 | +2 | +2 | +2 | +2-+5 |
| **Servant *(+ Southern)*** | -3 | -3 | -3 | -3 | -3 | -3 | +8 | +8 | 0 | 0 | +3 | +3 | +3 | +3 | +3 | +3 | 0 |
| **Shepherd *(+ Southern)*** | 0 | 0 | 0 | +4 | +4 | 0 | 0 | 0 | 0 | 0 | +4 | +5 | 0 | 0 | 0 | 0 | 0 |
| **Squire** | -2 | -2 | +2 | +2 | +7 | +7 | 0 | 0 | +3 | +3 | +3 | +3 | +1 | +1 | +1 | +1 | +1-+3 |
| **Swordmaster** | -5 | -5 | -5 | -5 | +10 | +10 | -8 | -8 | +6 | +6 | -5 | -5 | +4 | +5 | 0 | 0 | +2-+5 |
| **Tailor *(+ Southern)*** | -2 | 0 | -3 | -3 | 0 | 0 | +6 | +8 | +2 | +3 | +4 | +5 | +1 | +2 | 0 | 0 | 0 |
| **Thief *(+ Southern)*** | -3 | -3 | -2 | -2 | +4 | 0 | +12 | +10 | 0 | 0 | 0 | 0 | +3 | +4 | +3 | +4 | 0 |
| **Vagabond** | -2 | 0 | +5 | +5 | -5 | -5 | +5 | +5 | 0 | 0 | 0 | 0 | +1 | +2 | +2 | +2 | 0 |
| **Wildman** | +5 | +5 | +6 | +6 | +10 | +8 | -5 | -5 | +4 | 0 | -5 | -2 | -4 | -2 | -4 | -4 | +0-+1 |
| **Witchhunter** | -2 | -2 | 0 | 0 | +10 | +10 | 0 | 0 | 0 | 0 | +5 | +4 | 0 | 0 | 0 | 0 | +1-+3 |

### Vanilla Event & Origin Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | -4 | -4 | -4 | -4 | -4 | -4 | +12 | +12 | +5 | +5 | +3 | +3 | +2 | +2 | +2 | +2 | 0 |
| **Companion (1H / Southern)** | 0 | 0 | +2 | +2 | +5 | +4 | 0 | 0 | +3 | +3 | +2 | +2 | +2 | +2 | +1 | +1 | 0 |
| **Companion (2H / Southern)** | +5 | +3 | +3 | +3 | +6 | +5 | -5 | -2 | +4 | +3 | -2 | -2 | +1 | +1 | 0 | 0 | 0 |
| **Companion (Ranged / Southern)** | 0 | 0 | 0 | 0 | +4 | +4 | +5 | +5 | +2 | 0 | +5 | +5 | 0 | 0 | +1 | +1 | 0 |
| **Converted Crusader** | -2 | -2 | -2 | -2 | +6 | +6 | 0 | 0 | +4 | +4 | +4 | +4 | +2 | +2 | +2 | +2 | +2-+5 |
| **Converted Cultist** | 0 | 0 | 0 | 0 | +8 | +8 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Crusader** | +4 | +4 | +4 | +4 | +10 | +10 | -8 | -8 | +4 | +4 | -5 | -5 | 0 | 0 | -5 | -3 | +8 |
| **Gladiator (Old)** | 0 | 0 | -5 | -5 | +5 | +5 | +4 | +4 | +5 | +5 | +2 | +2 | +2 | +2 | +2 | +2 | +2 |
| **Gladiator (Origin)** | 0 | 0 | -5 | -5 | +5 | +5 | +4 | +4 | +5 | +5 | +2 | +2 | +2 | +2 | +2 | +2 | 0 |
| **King's Guard** | +3 | +3 | +3 | +3 | +8 | +8 | -6 | -6 | +4 | +4 | -5 | -5 | +2 | +2 | -4 | -4 | 0 |
| **Lindwurm Slayer** | +2 | +2 | +2 | +2 | +7 | +7 | +4 | +5 | +3 | +3 | +2 | +2 | 0 | 0 | -5 | -5 | +1-+3 |
| **Monk Turned Flagellant** | -4 | -3 | +3 | +3 | +12 | +12 | 0 | 0 | 0 | 0 | 0 | 0 | +1 | +1 | 0 | 0 | 0 |
| **Oathtaker (Old / Origin)** | +2 | +2 | -4 | -4 | +10 | +10 | +8 | +8 | +4 | +4 | -5 | -5 | +2 | +2 | -6 | -5 | 0 |
| **Orc Slayer** | +4 | +4 | +4 | +4 | +10 | +10 | -8 | -8 | +4 | +4 | -5 | -5 | 0 | 0 | -5 | -3 | +8 |
| **Pacified Flagellant** | -3 | -2 | +3 | +3 | +10 | +10 | 0 | 0 | 0 | 0 | 0 | 0 | +1 | +1 | 0 | 0 | 0 |
| **Regent in Absentia** | 0 | 0 | -3 | -3 | +6 | +6 | 0 | 0 | +4 | +4 | +2 | +2 | +1 | +2 | 0 | 0 | 0 |

### Reforged Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | -5 | -5 | -5 | -5 | +10 | +10 | -8 | -8 | +6 | +6 | -5 | -5 | +4 | +5 | 0 | 0 | +2 |
| **Renowned Swordmaster** | -4 | -4 | 0 | 0 | +6 | +6 | +6 | +5 | +5 | +5 | -5 | -5 | +3 | +4 | -4 | -4 | +2-+5 |

### More Backgrounds & Events (XBE) Backgrounds

| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | -3 | 0 | +3 | +3 | 0 | 0 | 0 | 0 | 0 | 0 | +5 | +6 | 0 | 0 | 0 | +2 | +1-+3 |
| **Atilliator** | 0 | 0 | -2 | 0 | -2 | 0 | +3 | +3 | 0 | 0 | +5 | +6 | 0 | 0 | +2 | +2 | 0 |
| **Barkeep** | +4 | +5 | +3 | +3 | 0 | 0 | -5 | -5 | +3 | 0 | 0 | 0 | +2 | +2 | 0 | 0 | 0 |
| **Berserker** | +5 | +5 | +5 | +6 | +12 | +10 | -5 | -5 | +5 | +3 | -5 | -5 | -3 | -3 | -5 | -5 | +1-+3 |
| **Blacksmith** | +4 | +4 | +4 | +4 | 0 | 0 | 0 | 0 | +2 | +2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Bodyguard** | +4 | +4 | +3 | +3 | +5 | +5 | -12 | -10 | +1 | +1 | -4 | -4 | +4 | +5 | +3 | +4 | +1-+3 |
| **Bounty Hunter** | -2 | -2 | +2 | +2 | +4 | 0 | +5 | +6 | +4 | +4 | +3 | +3 | +1 | +1 | -2 | -2 | +1-+3 |
| **Carpenter** | +4 | +4 | +2 | +2 | 0 | 0 | 0 | 0 | +3 | +3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Cartographer** | -4 | -3 | -3 | -3 | +2 | +2 | +6 | +6 | 0 | 0 | +5 | +5 | 0 | 0 | +3 | +3 | 0 |
| **Champion** | +4 | +4 | +3 | +4 | +6 | +6 | -12 | -8 | +4 | +4 | -5 | -5 | +2 | +3 | -3 | -3 | +3-+6 |
| **Cobbler** | 0 | 0 | +3 | +3 | 0 | 0 | +3 | +3 | +2 | +2 | 0 | 0 | +1 | +1 | 0 | 0 | 0 |
| **Con Artist** | 0 | 0 | 0 | 0 | 0 | 0 | +5 | +5 | +3 | +3 | +2 | +2 | +1 | +1 | +1 | +1 | 0 |
| **Cook** | +5 | +5 | +3 | 0 | -3 | -3 | -3 | -3 | +3 | +3 | -2 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Dissenter** | 0 | 0 | 0 | 0 | +12 | +12 | 0 | 0 | 0 | 0 | 0 | 0 | -2 | -2 | -1 | +1 | 0 |
| **Drifter** | -3 | +2 | +5 | +5 | 0 | 0 | +5 | +5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | +3 | 0 |
| **Druid** | +4 | +4 | 0 | +4 | +6 | +6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | +0-+1 |
| **Falconer** | -3 | -3 | 0 | 0 | 0 | 0 | +12 | +14 | 0 | 0 | +4 | +5 | -3 | 0 | +3 | +3 | 0 |
| **Fletcher** | -3 | 0 | 0 | 0 | -4 | 0 | +5 | +8 | 0 | 0 | +5 | +5 | 0 | 0 | 0 | 0 | 0 |
| **Folk Hero** | +4 | +4 | +4 | +4 | +5 | +5 | -5 | -5 | +4 | +4 | -5 | -5 | +1 | +1 | -3 | -3 | +3-+6 |
| **Gardener** | +2 | +2 | +4 | +4 | -3 | -3 | +4 | +4 | +2 | +2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Hangman** | +4 | +4 | 0 | 0 | +4 | +4 | 0 | -2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Herbalist** | +5 | +5 | 0 | 0 | +4 | +4 | +3 | +3 | -2 | -2 | +3 | +3 | 0 | 0 | 0 | 0 | 0 |
| **Lancer** | -2 | -2 | +3 | +4 | +6 | +3 | +4 | +4 | +4 | +4 | -4 | -4 | +1 | +2 | 0 | +2 | +1-+3 |
| **Leper** | +5 | +5 | -4 | -4 | +10 | +10 | -8 | -6 | -2 | 0 | -5 | -5 | +3 | +3 | 0 | 0 | 0 |
| **Locksmith** | 0 | 0 | 0 | 0 | 0 | 0 | +6 | +6 | +2 | +2 | +3 | +3 | +1 | +2 | 0 | 0 | 0 |
| **Master Archer** | -2 | -2 | -2 | -2 | +5 | +5 | +10 | +10 | -5 | -5 | +6 | +7 | -2 | -2 | +4 | +4 | +2-+5 |
| **Myrmidon** | +3 | +3 | +3 | +3 | -4 | -4 | +3 | +3 | +4 | +4 | +3 | +4 | 0 | +2 | 0 | +2 | +1-+3 |
| **Outlander** | 0 | +3 | 0 | +4 | 0 | +4 | +5 | +5 | +4 | +3 | 0 | +4 | 0 | +1 | 0 | +1 | +1-+3 |
| **Painter** | -4 | -2 | -2 | 0 | 0 | +6 | +6 | +8 | 0 | 0 | +5 | +5 | 0 | 0 | +2 | +2 | 0 |
| **Paladin Commander** | +4 | +4 | +4 | +4 | +9 | +9 | -12 | -8 | +4 | +4 | -5 | -5 | +1 | +2 | -5 | -4 | +3-+6 |
| **Pirate** | 0 | 0 | +4 | +4 | 0 | -3 | +5 | +5 | +4 | +2 | 0 | 0 | +2 | +1 | +2 | +2 | +1-+3 |
| **Roofer** | +2 | +2 | +4 | +5 | 0 | 0 | -3 | -3 | 0 | 0 | 0 | 0 | +3 | +4 | 0 | 0 | 0 |
| **Skirmisher** | -4 | 0 | +4 | +5 | -4 | 0 | +8 | +8 | +3 | +3 | +5 | +3 | 0 | +1 | 0 | +2 | +0-+1 |
| **Surgeon** | 0 | 0 | 0 | 0 | +4 | +4 | 0 | 0 | +4 | +4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Torturer** | +4 | +5 | +2 | +3 | -5 | +5 | 0 | 0 | +3 | +4 | 0 | 0 | 0 | -2 | -2 | 0 | 0 |
| **Town Watchman** | 0 | +3 | +4 | +4 | -3 | +5 | 0 | +5 | +3 | +3 | +3 | +4 | 0 | 0 | 0 | 0 | 0 |

---

## Changes vs. Vanilla / Mod Base

Summary of how each background's relative-to-Apprentice stat modifiers were trimmed or buffed compared to its original Vanilla / Reforged / XBE definition (before adding the global `+7/+7` Resolve and Ranged Skill bonus).

### Vanilla Backgrounds (Hireable)

| Background | Relative-to-Baseline Modifier Changes (Before Global +7/+7 Res & RAtk) |
| :--- | :--- |
| **Adventurous Noble** | HP 0→-2, Fat +0/+5→+0/+2, Res +15/+20→+10, MAtk +10→+4, RAtk 0→-4, MDef +5/+8→+2, RDef -10/-5→-6/-5 |
| **Anatomist** | Fat +0/-5→-3/-5, Res +10→+8, MAtk +7→+4, RAtk +9→+4, MDef +1/+0→0, RDef +1/+0→0 |
| **Apprentice *(Baseline)*** | Unchanged relative to baseline (+7/+7 Res & RAtk global only) |
| **Assassin (Event)** | Res +10→+6, Ini +20/+15→+14/+12, MAtk +12/+10→+4, RAtk 0→-3, MDef +5/+8→+3 |
| **Assassin (Southern)** | Res +10→+6, Ini +20/+15→+14/+12, MAtk +10→+3, RAtk 0→+3, MDef +5/+8→+2/+3 |
| **Barbarian** | HP +10/+5→+4, Fat +10/+5→+4, Res +10/+5→+7/+5, Ini +5/+10→+4/+6, MAtk +10/+5→+4/+3, RAtk 0→-5, MDef 0→-3/-2, RDef 0→-4 |
| **Bastard** | HP 0→+2, Fat 0→+2, Res -5→-4, Ini 0→+3, MAtk +5/+10→+5, MDef -5/+5→-2/+3 |
| **Beast Slayer** | HP +0/+3→+0/+2, Fat +5/+7→+2/+3, Res +13/+10→+7, Ini +7/+5→+4, MAtk +5→+3, RAtk +11/+7→+3, MDef 0→-2, RDef 0→-2 |
| **Beggar *(+ Southern)*** | HP -10→-3, Fat -10→-2, Res -10/-5→-4/-2, Ini 0→+8, MAtk 0→+2, MDef 0→+3, RDef 0→+3 |
| **Bowyer** | Fat -5/+0→-2/+0, Res -5/+0→-2/+0, Ini 0→+4, RAtk +10→+5, RDef 0→+2 |
| **Brawler** | HP +5/+10→+4/+5, Fat +10/+5→+4/+3, Res +7/+5→+5, Ini +5/+0→+4/+0, MAtk +5/+0→+4/+2, RAtk 0→-5, RDef 0→-3/-2 |
| **Butcher *(+ Southern)*** | Unchanged relative to baseline (+7/+7 Res & RAtk global only) |
| **Caravan Hand *(+ Southern)*** | HP +3/+5→+3/+4, Fat +5/+7→+4/+5, MAtk +4/+0→+3/+0 |
| **Cripple *(+ Southern)*** | HP -20/-10→-5/-3, Fat -10/+0→-3/+0, Res 0→+8/+10, Ini -25/-10→-12/-8, MAtk -5→-2, RAtk -5/+0→+3, MDef 0→+3/+4 |
| **Cultist** | HP -5/+5→-3/+3, Res +15/+10→+12/+10 |
| **Daytaler *(+ Southern)*** | HP 0→+2, Fat +0/+3→+3/+5 |
| **Deserter** | Res -15/-10→-10/-8, Ini 0→+3, MAtk +5→+4, RAtk +7/+0→+3/+0, MDef +3/+5→+2/+3, RDef +3/+5→+2/+3 |
| **Disowned Noble** | HP 0→-2, Fat -10/-5→-4/-3, Res -5/-2→-3/-2, Ini 0→+3, MAtk +8/+10→+5, RAtk +3/+6→+3, MDef +0/+3→+2/+3 |
| **Eunuch *(+ Southern)*** | HP 0→+3, Fat 0→+3, Res -5→+5, Ini -5→-4, MDef 0→+2/+3, RDef 0→+2 |
| **Executioner *(+ Southern)*** | HP +10/+7→+5/+4, Fat +9/+14→+4/+5, Res +12/+10→+10/+8, Ini -5→-6, MAtk +6/+8→+4/+5, RAtk -5/+0→-5/-2, MDef -5/+0→-4/-2, RDef -5→-4 |
| **Farmhand** | HP +12/+10→+5, Fat +10/+20→+5/+6, Res -2/-3→-3, Ini 0→-3 |
| **Fisherman *(+ Southern)*** | HP +5/+0→+4/+0, Fat +5→+4, Res +5/+0→+4/+0 |
| **Flagellant** | HP -10/-5→-5/-3, Fat +5/+10→+5, MAtk 0→+2 |
| **Gambler *(+ Southern)*** | Fat -6/-5→-4, Res +12→+10, Ini +12/+10→+10, MDef +0/+2→+1/+2, RDef +2/+8→+2/+4 |
| **Gladiator** | Fat 0→-5, Ini 0→+4, MAtk +13/+10→+5, RAtk +8/+6→+2, MDef +5/+8→+2, RDef +5/+8→+2 |
| **Gravedigger** | Fat +5/+7→+4/+5 |
| **Graverobber** | Fat +5→+4, Res +8/+5→+7/+5 |
| **Hedge Knight** | HP +12/+13→+4, Fat +15/+10→+4, Res +9/+4→+5/+4, Ini -14/-7→-12/-10, MAtk +11/+10→+4, RAtk 0→-5, MDef +6/+5→+2, RDef 0→-4 |
| **Historian *(+ Southern)*** | HP -2/-5→-3, Fat -5→-4, Res 0→+10, Ini 0→+5, MAtk -5→-2, RAtk -3/-2→+3, MDef 0→+2/+3, RDef 0→+2/+3 |
| **Houndmaster** | HP +5/+0→+4/+0, Fat +5/+0→+4/+0, MDef +3→+2 |
| **Hunter** | HP 0→-2, Fat +7/+5→+3, Res +0/+5→+2/+4, Ini +0/+5→+4/+6, MAtk 0→-3, RAtk +20/+17→+6, MDef 0→-2, RDef +0/+3→+2/+3 |
| **Indebted (Northern)** | HP 0→+5, Res -10/-5→-6/-4, MAtk 0→+5, RAtk 0→-3, MDef -2/-1→-1, RDef -2/-1→-2 |
| **Indebted (Southern)** | HP -10→-4, Res -10/-5→-6/-4, Ini -5→+4, MAtk 0→+3, MDef 0→+2 |
| **Indebted (Standard)** | HP -10→-3, Fat 0→+5, Res -5/+0→-4/-2, Ini -5→-3, MAtk 0→+4, MDef 0→+2/+3 |
| **Juggler *(+ Southern)*** | HP -5→-3, Ini +12/+10→+12, RAtk +3→+4/+5, MDef 0→+2, RDef 0→+2/+3 |
| **Killer on the Run** | Fat 0→+2, Res -5→-4, Ini +0/+5→+6, MAtk +4/+0→+4/+3 |
| **Lumberjack** | HP +10→+5, Fat +10/+15→+5, Res +0/+5→+2/+4, Ini -5/+0→-6/-4, MAtk +5/+0→+3/+0, MDef 0→-2 |
| **Manhunter** | HP +2/+3→+2, Fat +3/+5→+2/+3, Res +7/+5→+6/+5, Ini +3/+5→+3/+4, MAtk +5→+3, RAtk 0→-2, MDef +2→+1, RDef -1→-2 |
| **Mason** | HP 0→+3, Ini 0→-3 |
| **Messenger** | Fat +15/+10→+5, Res +5/+0→+4/+0, Ini 0→+4, RDef +3→+2 |
| **Militia** | Fat +3/+5→+2/+3, Res +3/+5→+3/+4, MAtk +5→+3, RAtk +6/+5→+3, MDef +2→+1, RDef +2→+1 |
| **Miller** | HP +3/+0→+3, Fat +8/+5→+5 |
| **Miner** | HP +10→+5, Fat -10→-4, Res +5/+8→+6/+8, MAtk +5/+0→+4/+3 |
| **Minstrel** | HP -5/-3→-3/-2, Fat -10→-4, Res +5/+10→+8/+10, Ini +0/+5→+8/+10, RAtk 0→+3, RDef 0→+2/+3 |
| **Monk** | HP 0→+2/+3, Fat -10/+0→-4/-2, Res +11→+12, MAtk -5→-3, MDef 0→+3, RDef 0→+2 |
| **Nomad (Melee)** | Res +0/-3→-4, Ini 0→+3, MAtk +12/+10→+5, RAtk +5/+0→+2/+0, MDef +6/+5→+2/+3, RDef +6/+5→+2/+3 |
| **Nomad (Ranged)** | HP 0→-2, Res +0/-3→-4, Ini 0→+3, MAtk +5/+3→+1, RAtk +15/+14→+5, MDef +5/+3→+1, RDef +6/+5→+3 |
| **Oathtaker** | HP +10/+6→+2, Fat +0/-4→-4, Res +13/+16→+10, Ini +13/+12→+8, MAtk +13/+10→+4, RAtk -2/-3→-5, MDef +4/+5→+2, RDef -10/-5→-6/-5 |
| **Peddler *(+ Southern)*** | Fat 0→+3, Ini +0/+7→+6/+8, MAtk -10/-9→-4, MDef +2/+7→+4/+5, RDef +2/+7→+4/+5 |
| **Pimp** | Ini +0/+7→+4/+7, MAtk -5→-2/+0, MDef +2/+7→+2/+4, RDef +2/+7→+2/+4 |
| **Poacher** | HP 0→-2, Fat +3/+0→+2/+0, Res -5/+5→-4/+4, Ini +0/+4→+3/+5, MAtk +2/+0→0, RAtk +15/+7→+5/+4, RDef 0→+1 |
| **Raider** | Res +0/-3→-4, Ini 0→+3, MAtk +12/+10→+5, RAtk +5/+0→+2/+0, MDef +6/+5→+2/+3, RDef +6/+5→+2/+3 |
| **Ratcatcher** | HP -5→-3, Res 0→+2, Ini +18/+15→+14, RAtk 0→+3, MDef 0→+2 |
| **Refugee** | HP -8/-5→-4/-3, Fat +7/+5→+5, Res -5→-4, Ini 0→+6, MDef 0→+2, RDef +1/+0→+3 |
| **Retired Soldier** | HP -10/-15→-5, Fat -10→-5, Res +13/+10→+10/+8, Ini -5/-10→-8/-10, MAtk +13/+10→+5, RAtk +5/+0→+2/+0, MDef +5/+8→+3/+4, RDef +5/+8→+3/+4 |
| **Sellsword** | HP 0→-2, Res +5→+4, MAtk +13/+10→+4, RAtk +12/+10→+4, MDef +5/+8→+2, RDef +5/+8→+2 |
| **Servant *(+ Southern)*** | HP -5→-3, Fat -5→-3, Res -5→-3, Ini +5/+0→+8, RAtk 0→+3, MDef 0→+3, RDef +2/+0→+3 |
| **Shepherd *(+ Southern)*** | Fat +0/+5→+0/+4, Res +5/+0→+4/+0, RAtk +5/+7→+4/+5 |
| **Squire** | HP 0→-2, Fat +7/+5→+2, Res +12→+7, MAtk +7/+5→+3, RAtk +7/+8→+3, MDef +1/+3→+1, RDef +1/+3→+1 |
| **Swordmaster** | HP -12→-5, Fat -15/-10→-5, Res +12/+10→+10, Ini -10→-8, MAtk +25/+20→+6, MDef +10/+15→+4/+5 |
| **Tailor *(+ Southern)*** | HP -3/+0→-2/+0, Fat -5→-3, Ini +0/+5→+6/+8, MAtk 0→+2/+3, RAtk 0→+4/+5, MDef 0→+1/+2 |
| **Thief *(+ Southern)*** | HP 0→-3, Fat 0→-2, Res +5/+0→+4/+0, MDef +5/+8→+3/+4, RDef +5/+8→+3/+4 |
| **Vagabond** | HP -3/+0→-2/+0, Fat +10/+15→+5, Res -5/-7→-5, Ini 0→+5, MDef 0→+1/+2, RDef 0→+2 |
| **Wildman** | HP +12/+10→+5, Fat +18/+23→+6, Res +12/+10→+10/+8, MAtk +6/+0→+4/+0, RAtk -5/+0→-5/-2, MDef -5/+0→-4/-2, RDef -5→-4 |
| **Witchhunter** | HP 0→-2, Res +12/+10→+10, RAtk +15/+8→+5/+4 |

### Vanilla Event & Origin Backgrounds

| Background | Relative-to-Baseline Modifier Changes (Before Global +7/+7 Res & RAtk) |
| :--- | :--- |
| **Belly Dancer** | HP -5→-4, Fat -5→-4, Res -5→-4, Ini +10→+12, MAtk +10→+5, RAtk +5→+3, MDef 0→+2, RDef 0→+2 |
| **Companion (1H / Southern)** | Fat +5→+2, Res +10/+5→+5/+4, MAtk +10/+5→+3, RAtk +5→+2, MDef +5→+2, RDef +5→+1 |
| **Companion (2H / Southern)** | HP +10/+5→+5/+3, Fat +5→+3, Res +10/+5→+6/+5, Ini -5/+0→-5/-2, MAtk +10/+5→+4/+3, RAtk 0→-2, MDef +2/+0→+1, RDef +2/+0→0 |
| **Companion (Ranged / Southern)** | Res +5→+4, MAtk +5/+0→+2/+0, RAtk +16/+10→+5, RDef 0→+1 |
| **Converted Crusader** | HP 0→-2, Fat 0→-2, Res +5→+6, MAtk +13/+10→+4, RAtk +12/+10→+4, MDef +5/+8→+2, RDef +5/+8→+2 |
| **Converted Cultist** | Res 0→+8 |
| **Crusader** | HP +10→+4, Fat +10→+4, Res +15/+20→+10, Ini 0→-8, MAtk +10→+4, RAtk -10/-5→-5, RDef -5/+0→-5/-3 |
| **Gladiator (Old)** | Fat 0→-5, Ini 0→+4, MAtk +13/+10→+5, RAtk +8/+6→+2, MDef +5/+8→+2, RDef +5/+8→+2 |
| **Gladiator (Origin)** | Fat 0→-5, Ini 0→+4, MAtk +13/+10→+5, RAtk +8/+6→+2, MDef +5/+8→+2, RDef +5/+8→+2 |
| **King's Guard** | HP 0→+3, Fat 0→+3, Res 0→+8, Ini 0→-6, MAtk 0→+4, RAtk 0→-5, MDef 0→+2, RDef 0→-4 |
| **Lindwurm Slayer** | HP +6/+3→+2, Fat +5→+2, Res +12/+10→+7, Ini +8/+12→+4/+5, MAtk +8→+3, RAtk +10/+8→+2, MDef +5/+4→0, RDef -3→-5 |
| **Monk Turned Flagellant** | HP 0→-4/-3, Fat 0→+3, Res 0→+12, MDef 0→+1 |
| **Oathtaker (Old / Origin)** | HP +10/+6→+2, Fat +0/-4→-4, Res +13/+16→+10, Ini +13/+12→+8, MAtk +13/+10→+4, RAtk -2/-3→-5, MDef +4/+5→+2, RDef -10/-5→-6/-5 |
| **Orc Slayer** | HP +10→+4, Fat +10→+4, Res +15/+20→+10, Ini 0→-8, MAtk +10→+4, RAtk -10/-5→-5, RDef -5/+0→-5/-3 |
| **Pacified Flagellant** | HP 0→-3/-2, Fat 0→+3, Res 0→+10, MDef 0→+1 |
| **Regent in Absentia** | Fat 0→-3, Res 0→+6, MAtk 0→+4, RAtk 0→+2, MDef 0→+1/+2 |

### Reforged Backgrounds

| Background | Relative-to-Baseline Modifier Changes (Before Global +7/+7 Res & RAtk) |
| :--- | :--- |
| **Old Swordmaster** | HP -12→-5, Fat -15/-10→-5, Res +12/+10→+10, Ini -10→-8, MAtk +25/+20→+6, MDef +10/+15→+4/+5 |
| **Renowned Swordmaster** | HP 0→-4, Fat +10/+5→0, Res +12/+10→+6, Ini +20/+10→+6/+5, MAtk +25/+20→+5, MDef +10/+15→+3/+4, RDef 0→-4 |

### More Backgrounds & Events (XBE) Backgrounds

| Background | Relative-to-Baseline Modifier Changes (Before Global +7/+7 Res & RAtk) |
| :--- | :--- |
| **Arbalester** | HP -5/+0→-3/+0, Fat +4→+3, RAtk +13/+15→+5/+6, RDef +0/+3→+0/+2 |
| **Atilliator** | Fat -5/+0→-2/+0, Res -5/+0→-2/+0, Ini 0→+3, RAtk +10/+13→+5/+6, RDef 0→+2 |
| **Barkeep** | HP +5/+10→+4/+5, Fat +4→+3, MAtk +4/+0→+3/+0 |
| **Berserker** | HP +12→+5, Fat +14/+25→+5/+6, Res +15/+10→+12/+10, MAtk +6/+2→+5/+3, RAtk -6→-5, MDef -2→-3, RDef -10/-8→-5 |
| **Blacksmith** | Unchanged relative to baseline (+7/+7 Res & RAtk global only) |
| **Bodyguard** | HP +8→+4, Fat +5→+3, Ini -15→-12/-10, MAtk +2→+1, MDef +13/+15→+4/+5, RDef +6/+9→+3/+4 |
| **Bounty Hunter** | HP 0→-2, Fat +4/+2→+2, Res +6/+0→+4/+0, Ini +8/+10→+5/+6, MAtk +9/+12→+4, RAtk +8→+3, MDef +4/+2→+1, RDef 0→-2 |
| **Carpenter** | Fat -2→+2 |
| **Cartographer** | HP -10/-5→-4/-3, Res -2→+2, Ini 0→+6, RAtk 0→+5, RDef 0→+3 |
| **Champion** | HP +12/+18→+4, Fat +10/+12→+3/+4, Res +10→+6, Ini -18/-10→-12/-8, MAtk +14→+4, RAtk 0→-5, MDef +8→+2/+3, RDef +4→-3 |
| **Cobbler** | Fat 0→+3, Ini 0→+3, MDef 0→+1 |
| **Con Artist** | MAtk +4→+3, MDef +2→+1, RDef +2→+1 |
| **Cook** | HP +8/+14→+5, Fat +2/-5→+3/+0, Res -5→-3, Ini -4→-3, MAtk 0→+3, RAtk -4/+0→-2/+0 |
| **Dissenter** | Res +15/+23→+12, MDef -3→-2 |
| **Drifter** | HP -4/+2→-3/+2, Fat +6/+8→+5 |
| **Druid** | HP +5→+4, Fat +0/+5→+0/+4 |
| **Falconer** | Ini +14/+20→+12/+14, RAtk +8/+10→+4/+5, MDef -5/+0→-3/+0, RDef +4→+3 |
| **Fletcher** | HP -4/+0→-3/+0, Ini +5/+10→+5/+8, RAtk +10/+13→+5 |
| **Folk Hero** | HP +14/+16→+4, Fat +15→+4, Ini 0→-5, MAtk +10/+18→+4, RAtk 0→-5, MDef +2/+6→+1, RDef +2→-3 |
| **Gardener** | HP 0→+2, MAtk +0/+2→+2 |
| **Hangman** | Unchanged relative to baseline (+7/+7 Res & RAtk global only) |
| **Herbalist** | HP 0→+5, Fat -2/+0→0, Res -2/+0→+4, Ini 0→+3, RAtk 0→+3 |
| **Lancer** | HP 0→-2, Fat +4/+8→+3/+4, Res +10/+3→+6/+3, Ini +5→+4, MAtk +13/+10→+4, RAtk 0→-4, MDef +2/+4→+1/+2, RDef +0/+4→+0/+2 |
| **Leper** | HP +8/+13→+5, Fat -8→-4, Res +0/+5→+10, Ini -10/-6→-8/-6, MAtk -6/+0→-2/+0, RAtk -12→-5, MDef +0/+2→+3 |
| **Locksmith** | Ini +4→+6, MAtk +0/+2→+2, RAtk 0→+3, MDef 0→+1/+2 |
| **Master Archer** | HP -16→-2, Fat -12/-5→-2, Res +4→+5, MAtk -12/-7→-5, RAtk +30→+6/+7, MDef -5→-2, RDef +5/+8→+4 |
| **Myrmidon** | HP +4→+3, Fat +4→+3, MAtk +5→+4, RAtk +6/+8→+3/+4, MDef +0/+3→+0/+2, RDef +0/+3→+0/+2 |
| **Outlander** | HP +0/+6→+0/+3, Fat +0/+10→+0/+4, Res +0/+10→+0/+4, Ini +10→+5, MAtk +13/+7→+4/+3, RAtk +0/+13→+0/+4, MDef +0/+3→+0/+1, RDef +0/+3→+0/+1 |
| **Painter** | HP -8/-4→-4/-2, Res -5/+5→+0/+6, Ini +0/+5→+6/+8, RAtk 0→+5, RDef 0→+2 |
| **Paladin Commander** | HP +14/+20→+4, Fat +14/+18→+4, Res +15/+23→+9, Ini -8/+0→-12/-8, MAtk +14→+4, RAtk 0→-5, MDef +8→+1/+2, RDef -4/+0→-5/-4 |
| **Pirate** | Fat +5→+4, MAtk +6/+3→+4/+2, MDef +4/+2→+2/+1, RDef +4→+2 |
| **Roofer** | Fat +5/+10→+4/+5, MDef +4/+6→+3/+4 |
| **Skirmisher** | HP -5/+0→-4/+0, Fat +6/+8→+4/+5, Ini +10→+8, MAtk +5→+3, RAtk +15/+7→+5/+3, MDef +0/+2→+0/+1, RDef +0/+3→+0/+2 |
| **Surgeon** | Unchanged relative to baseline (+7/+7 Res & RAtk global only) |
| **Torturer** | HP +5/+10→+4/+5, MDef +0/-3→+0/-2, RDef -3/+0→-2/+0 |
| **Town Watchman** | Fat +5→+4, MAtk +5→+3, RAtk +6/+7→+3/+4 |
