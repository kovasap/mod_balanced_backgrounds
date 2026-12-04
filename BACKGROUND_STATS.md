# Background Favored & Disfavored Stats

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

All backgrounds share the exact same Level-1 base attribute ranges, defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut):

| Stat | Min | Max |
| :--- | :---: | :---: |
| **Hitpoints (HP)** | 45 | 65 |
| **Fatigue (Fat)** | 85 | 110 |
| **Resolve (Res)** | 30 | 50 |
| **Initiative (Ini)** | 95 | 120 |
| **Melee Skill (MAtk)** | 47 | 62 |
| **Ranged Skill (RAtk)** | 32 | 55 |
| **Melee Defense (MDef)** | 0 | 8 |
| **Ranged Defense (RDef)** | 0 | 10 |

Backgrounds are differentiated by their **Favored** (`+`) and **Disfavored** (`-`) stats (defined in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut)), along with their base Reforged/Hardened perk group weights and highborn starting extra level-ups (`Extra Lvls`).

### Legend & Talent Rules

- **`+` (Favored)**: `50%` of each recruit's positive talent star slots target that background's favored stats (when open); the remaining `50%` roll uniformly across all open stats. Recruits average **`3.90`** positive talented stats (`+30%` over Vanilla's `3.00`).
- **`-` (Disfavored)**: `65%` of each recruit's negative talent slots (displayed as a red minus sign, reducing level-up rolls from `[Min, Max]` to `[Min, Max - 1]`) target that background's disfavored stats (when open); the remaining `35%` roll uniformly across remaining neutral stats. Recruits average **`1.00`** negative talented stat.
- *(Blank)* = Neutral stat (standard random odds).
- **`Extra Lvls`**: Guaranteed extra starting level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`). Day-1 Origin starting brothers keep their scenario starting levels.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's favored/disfavored stats automatically.
- **Unknown third-party modded backgrounds**: Any unlisted background automatically derives its favored/disfavored stats from its original `onChangeAttributes()` modifiers at runtime.

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** |  |  | + |  | + |  | + | - | +2-+5 |
| **Anatomist** | - | - | + |  | + | + |  |  | 0 |
| **Apprentice** |  |  |  |  |  |  |  |  | 0 |
| **Assassin (Event)** | - | - | + | + | + |  | + |  | +2-+5 |
| **Assassin (Southern)** | - | - | + | + | + |  | + |  | +2-+5 |
| **Barbarian** | + | + | + | + | + |  |  |  | +1-+3 |
| **Bastard** |  |  | - |  | + |  |  |  | +1-+3 |
| **Beast Slayer** |  | + | + | + | + | + |  |  | +1-+3 |
| **Beggar *(+ Southern)*** | - | - | - | + |  |  | + | + | 0 |
| **Bowyer** |  | - | - |  |  | + |  |  | 0 |
| **Brawler** | + | + | + |  | + |  |  |  | 0 |
| **Butcher *(+ Southern)*** |  |  | + |  | + | - |  |  | 0 |
| **Caravan Hand *(+ Southern)*** | + | + | + |  |  |  |  |  | 0 |
| **Cripple *(+ Southern)*** | - | - | + | - | - |  | + |  | 0 |
| **Cultist** |  | + | + |  |  |  |  |  | 0 |
| **Daytaler *(+ Southern)*** |  | + |  |  |  |  |  |  | 0 |
| **Deserter** |  |  | - |  | + |  | + | + | +0-+1 |
| **Disowned Noble** |  | - | - |  | + | + |  |  | +1-+3 |
| **Eunuch *(+ Southern)*** |  |  | - | - |  |  | + | + | 0 |
| **Executioner *(+ Southern)*** | + | + | + | - | + | - | - | - | +1-+3 |
| **Farmhand** | + | + | - |  |  |  |  |  | 0 |
| **Fisherman *(+ Southern)*** | + | + |  | + |  |  |  |  | 0 |
| **Flagellant** | - | + | + |  |  |  |  |  | 0 |
| **Gambler *(+ Southern)*** | - | - | + | + |  |  |  | + | 0 |
| **Gladiator** |  |  | + |  | + | + | + | + | +2-+5 |
| **Gravedigger** |  | + | + | - |  |  |  |  | 0 |
| **Graverobber** |  | + | + |  |  |  |  |  | 0 |
| **Hedge Knight** | + | + | + | - | + |  | + |  | +2-+5 |
| **Historian *(+ Southern)*** | - | - | + |  | - | - |  |  | 0 |
| **Houndmaster** |  |  | + |  |  |  | + |  | 0 |
| **Hunter** |  | + |  |  |  | + |  |  | +1-+3 |
| **Indebted (Northern)** |  | + | - | - |  |  | - | - | 0 |
| **Indebted (Southern)** | - | + | - | - |  |  |  |  | 0 |
| **Indebted (Standard)** | - | + | - | - |  |  |  |  | 0 |
| **Juggler *(+ Southern)*** | - |  |  | + |  | + |  |  | 0 |
| **Killer on the Run** |  |  | - | + | + | + |  |  | 0 |
| **Lumberjack** | + | + |  | - |  |  |  |  | 0 |
| **Manhunter** |  | + | + | + | + |  |  | - | 0 |
| **Mason** |  | + |  |  |  |  |  |  | 0 |
| **Messenger** |  | + |  |  |  |  |  | + | 0 |
| **Militia** |  | + | + |  | + | + |  |  | +0-+1 |
| **Miller** |  | + |  |  |  |  |  |  | 0 |
| **Miner** | + | - | + |  |  |  |  |  | 0 |
| **Minstrel** | - | - | + | + |  |  |  |  | 0 |
| **Monk** |  | - | + |  | - |  |  |  | 0 |
| **Nomad (Melee)** |  |  | - |  | + |  | + | + | +1-+3 |
| **Nomad (Ranged)** |  |  | - |  |  | + | + | + | +1-+3 |
| **Oathtaker** | + | - | + | + | + | - | + | - | +2-+5 |
| **Peddler *(+ Southern)*** |  |  |  | + | - |  | + | + | 0 |
| **Pimp** |  |  | + | + | - |  | + | + | 0 |
| **Poacher** |  |  |  |  |  | + |  |  | 0 |
| **Raider** |  |  | - |  | + |  | + | + | +1-+3 |
| **Ratcatcher** | - |  |  | + |  |  |  |  | 0 |
| **Refugee** | - | + | - |  |  |  |  |  | 0 |
| **Retired Soldier** | - | - | + | - | + |  | + | + | +1-+3 |
| **Sellsword** |  |  | + |  | + | + | + | + | +2-+5 |
| **Servant *(+ Southern)*** | - | - | - | + |  |  |  |  | 0 |
| **Shepherd *(+ Southern)*** |  |  |  |  |  | + |  |  | 0 |
| **Squire** |  | + | + |  | + | + |  |  | +1-+3 |
| **Swordmaster** | - | - | + | - | + | - | + |  | +2-+5 |
| **Tailor *(+ Southern)*** | - | - |  | + |  |  |  |  | 0 |
| **Thief *(+ Southern)*** |  |  |  | + |  |  | + | + | 0 |
| **Vagabond** | - | + | - |  |  |  |  |  | 0 |
| **Wildman** | + | + | + | - |  | - | - | - | +0-+1 |
| **Witchhunter** |  |  | + |  |  | + |  |  | +1-+3 |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | - | - | - | + | + | + |  |  | 0 |
| **Companion (1H / Southern)** |  | + | + |  | + |  | + | + | 0 |
| **Companion (2H / Southern)** | + | + | + | - | + |  |  |  | 0 |
| **Companion (Ranged / Southern)** |  |  | + | + |  | + |  |  | 0 |
| **Converted Crusader** |  |  | + |  | + | + | + | + | +2-+5 |
| **Converted Cultist** |  |  | + |  |  |  |  |  | 0 |
| **Crusader** | + | + | + |  | + | - |  | - | +8 |
| **Gladiator (Old)** |  |  | + |  | + | + | + | + | +2 |
| **Gladiator (Origin)** |  |  | + |  | + | + | + | + | 0 |
| **King's Guard** | + | + | + |  | + |  | + |  | 0 |
| **Lindwurm Slayer** | + | + | + | + | + | + | + | - | +1-+3 |
| **Monk Turned Flagellant** | - | + | + |  |  |  |  |  | 0 |
| **Oathtaker (Old / Origin)** | + | - | + | + | + | - | + | - | 0 |
| **Orc Slayer** | + | + | + |  | + | - |  | - | +8 |
| **Pacified Flagellant** | - | + | + |  |  |  |  |  | 0 |
| **Regent in Absentia** |  | - | + |  | + |  |  |  | 0 |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | - | - | + | - | + | - | + |  | +2 |
| **Renowned Swordmaster** |  | + | + | + | + | - | + |  | +2-+5 |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | - | + |  |  |  | + |  |  | +1-+3 |
| **Atilliator** |  | - | - |  |  | + |  |  | 0 |
| **Barkeep** | + | + |  | - |  |  | + |  | 0 |
| **Berserker** | + | + | + | - | + | - | - | - | +1-+3 |
| **Blacksmith** | + | + |  |  |  |  |  |  | 0 |
| **Bodyguard** | + | + | + | - |  | - | + | + | +1-+3 |
| **Bounty Hunter** |  |  |  | + | + | + | + |  | +1-+3 |
| **Carpenter** | + | - |  |  | + |  |  |  | 0 |
| **Cartographer** | - | - | - | + |  | + |  |  | 0 |
| **Champion** | + | + | + | - | + |  | + | + | +3-+6 |
| **Cobbler** |  |  |  |  | + |  |  |  | 0 |
| **Con Artist** |  |  |  | + | + |  | + | + | 0 |
| **Cook** | + |  | - | - |  | - |  |  | 0 |
| **Dissenter** |  |  | + |  |  |  | - |  | 0 |
| **Drifter** |  | + |  | + |  |  |  |  | 0 |
| **Druid** | + |  | + |  |  |  |  |  | +0-+1 |
| **Falconer** | - |  |  | + |  | + | - | + | 0 |
| **Fletcher** | - |  | - | + |  | + |  |  | 0 |
| **Folk Hero** | + | + | + |  | + |  | + |  | +3-+6 |
| **Gardener** |  | + | - | + |  |  |  |  | 0 |
| **Hangman** | + |  | + |  |  |  |  |  | 0 |
| **Herbalist** | + | - | - |  | - |  |  |  | 0 |
| **Lancer** |  | + | + | + | + |  | + |  | +1-+3 |
| **Leper** | + | - | + | - | - | - |  |  | 0 |
| **Locksmith** |  |  |  | + |  |  |  |  | 0 |
| **Master Archer** | - | - | + | + | - | + | - | + | +2-+5 |
| **Myrmidon** | + | + | - | + | + | + |  |  | +1-+3 |
| **Outlander** |  | + | + | + | + | + |  |  | +1-+3 |
| **Painter** | - | - |  | + |  | + |  |  | 0 |
| **Paladin Commander** | + | + | + | - | + |  | + | - | +3-+6 |
| **Pirate** |  | + | - | + | + |  | + | + | +1-+3 |
| **Roofer** |  | + |  | - |  |  | + |  | 0 |
| **Skirmisher** | - | + | - | + | + | + |  |  | +0-+1 |
| **Surgeon** |  |  | + |  | + |  |  |  | 0 |
| **Torturer** | + |  |  |  | + |  | - | - | 0 |
| **Town Watchman** |  | + |  |  | + | + |  |  | 0 |
