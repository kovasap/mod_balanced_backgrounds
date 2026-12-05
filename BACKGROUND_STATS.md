# Background Favored & Disfavored Stat Profiles

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

Every background uses the attribute ranges defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) according to its per-attribute affinity tier in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut):

| Stat | Disfavored (`X` / `XX`) | Neutral (Vanilla) | All-Arounder | Favored (`★` / `★★`) |
| :--- | :---: | :---: | :---: | :---: |
| **Hitpoints (HP)** | `33–35` | `50–60` | `54–64` | `66–68` |
| **Fatigue (Fat)** | `78–80` | `90–100` | `94–104` | `116–118` |
| **Resolve (Res)** | `18–20` | `30–40` | `34–44` | `53–55` |
| **Initiative (Ini)** | `78–80` | `100–110` | `104–114` | `118–120` |
| **Melee Skill (MAtk)** | `40–42` | `47–57` | `51–61` | `63–65` |
| **Ranged Skill (RAtk)** | `30–32` | `32–42` | `36–46` | `52–54` |
| **Melee Defense (MDef)** | `-2–0` | `0–5` | `3–8` | `8–10` |
| **Ranged Defense (RDef)** | `-7–-5` | `0–5` | `3–8` | `6–8` |

### Legend & Rules

- **`★★` (Highly Favored)**: Rolls the tight **Favored** range (`3` points, `±1`) and receives **2 guaranteed talent stars**.
- **`★` (Favored)**: Rolls the tight **Favored** range (`3` points, `±1`) and receives **1 guaranteed talent star**.
- *(Blank — Neutral)*: Rolls standard Vanilla human variance.
- **`X` (Disfavored)**: Rolls the tight **Disfavored** range (`3` points, `±1`) and receives **1 negative talent star** (red `X`, `-0.5/level`).
- **`XX` (Highly Disfavored)**: Rolls the tight **Disfavored** range (`3` points, `±1`) and receives **2 negative talent stars** (double red `XX`, `-1.0/level`).
- **Random Bonus Stars**: Specialized backgrounds normally roll **1** additional non-disfavored attribute (with a rare **10%** chance for **2**) for `+1` (70%) or `+2` (30%) bonus stars (capped at `★★★`). Negative stars **only** appear on disfavored stats.
- **`All-Around` (`Yes`)**: Slightly elevated Vanilla-variance rolls across all 8 stats, no favored/disfavored stats, and standard Vanilla 3-stat random talents.
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats.
- **Hiring Cost Scaling (by total `BrosHired` in run)**: #1: 500c, #2: 650c, #3: 850c, #4: 1,150c, #5: 1,500c, #6: 1,950c, #7: 2,550c, #8: 3,350c, #9: 4,400c, #10: 5,800c, #11: 7,600c, #12: 10,000c *(plus Highborn pending level surcharge and 20%-discounted gear)*. All brothers receive modest lowborn daily wages (`8c/day` at L1, scaling gently with level).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's profile automatically.

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** | X | X | ★ |  | ★ |  | ★ | XX |  | +2-+5 |
| **Anatomist** | X | X | ★ |  | ★ | ★ |  |  |  | 0 |
| **Apprentice** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Assassin (Event)** | XX | X |  | ★★ | ★ |  | ★ |  |  | +2-+5 |
| **Assassin (Southern)** | XX | X |  | ★★ | ★ |  | ★ |  |  | +2-+5 |
| **Barbarian** | ★ | ★ |  |  | ★ |  | X | X |  | +1-+3 |
| **Bastard** |  |  | X |  | ★★ |  | X |  |  | +1-+3 |
| **Beast Slayer** |  | ★ |  |  |  | ★ | X |  |  | +1-+3 |
| **Beggar *(+ Southern)*** | X |  |  | ★ |  |  | ★ |  |  | 0 |
| **Bowyer** |  |  | X |  |  | ★★ |  |  |  | 0 |
| **Brawler** | ★★ |  | X |  | ★ |  | X |  |  | 0 |
| **Butcher *(+ Southern)*** |  |  | ★ |  | ★ |  | X |  |  | 0 |
| **Caravan Hand *(+ Southern)*** | ★ | ★ | ★ |  |  |  |  |  |  | 0 |
| **Cripple *(+ Southern)*** | XX |  | ★★ | X | ★ |  |  |  |  | 0 |
| **Cultist** | ★ |  | ★★ | X |  |  |  |  |  | 0 |
| **Daytaler *(+ Southern)*** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Deserter** |  |  | XX |  | ★ |  | ★ |  |  | +0-+1 |
| **Disowned Noble** |  | X | X |  | ★★ |  |  |  |  | +1-+3 |
| **Eunuch *(+ Southern)*** |  | ★ | X | X |  |  | ★ | ★ |  | 0 |
| **Executioner *(+ Southern)*** | ★ | ★ | X | X | ★★ |  | XX |  |  | +1-+3 |
| **Farmhand** | ★ | ★★ |  |  |  |  |  |  |  | 0 |
| **Fisherman *(+ Southern)*** | ★ | ★ |  | ★ |  |  |  |  |  | 0 |
| **Flagellant** | X | ★ | ★★ |  |  |  |  |  |  | 0 |
| **Gambler *(+ Southern)*** |  |  | ★ | ★★ |  |  |  |  |  | 0 |
| **Gladiator** | X | X | X | ★ | ★ |  | ★ |  |  | +2-+5 |
| **Gravedigger** |  | ★★ | ★ |  |  |  |  |  |  | 0 |
| **Graverobber** | X | ★ | ★ |  | ★ |  | X |  |  | 0 |
| **Hedge Knight** | ★ | ★ | X | XX | ★ |  |  | XX |  | +2-+5 |
| **Historian *(+ Southern)*** | X | X | ★ |  |  |  | ★ |  |  | 0 |
| **Houndmaster** |  |  | ★ |  | X |  | ★ |  |  | 0 |
| **Hunter** | X |  |  | ★ |  | ★★ | X |  |  | +1-+3 |
| **Indebted (Northern)** | ★ |  | ★ | ★ |  |  |  |  |  | 0 |
| **Indebted (Southern)** |  | ★ |  | ★★ |  |  |  |  |  | 0 |
| **Indebted (Standard)** |  |  | X | ★ |  |  | ★ |  |  | 0 |
| **Juggler *(+ Southern)*** | X |  | X | ★★ |  | ★ |  |  |  | 0 |
| **Killer on the Run** |  |  | X | ★ | ★ |  |  |  |  | 0 |
| **Lumberjack** |  | ★★ |  | X | ★ |  | X |  |  | 0 |
| **Manhunter** | X | ★ | ★ | X | ★ |  |  |  |  | 0 |
| **Mason** | ★ | ★ | X |  | X |  | ★ |  |  | 0 |
| **Messenger** |  | ★★ |  |  |  |  |  | ★ |  | 0 |
| **Militia** |  |  | X |  | ★ | ★ |  |  |  | +0-+1 |
| **Miller** | ★★ | ★ |  |  |  |  |  |  |  | 0 |
| **Miner** | ★★ |  | ★ |  |  |  |  |  |  | 0 |
| **Minstrel** |  | X | ★★ | ★ |  |  |  |  |  | 0 |
| **Monk** |  |  | ★★ |  |  |  |  |  |  | 0 |
| **Nomad (Melee)** | X |  | X |  | ★ |  | ★ | ★ |  | +1-+3 |
| **Nomad (Ranged)** | X | X |  |  |  | ★ | ★ | ★ |  | +1-+3 |
| **Oathtaker** | X | X | ★★ | ★ | ★ |  |  | X |  | +2-+5 |
| **Peddler *(+ Southern)*** |  |  |  |  | XX |  | ★★ | ★ |  | 0 |
| **Pimp** |  | X | ★ |  | X |  | ★ | ★ |  | 0 |
| **Poacher** | X |  |  | ★ |  | ★ |  |  |  | 0 |
| **Raider** |  | ★ | X |  | ★ |  |  | X |  | +1-+3 |
| **Ratcatcher** |  |  |  | ★★ |  |  |  | ★ |  | 0 |
| **Refugee** | X | ★★ | X |  |  |  | ★ |  |  | 0 |
| **Retired Soldier** | X | X |  | X | ★ |  | ★ |  |  | +1-+3 |
| **Sellsword** | X | X | X |  | ★ | ★ | ★ |  |  | +2-+5 |
| **Servant *(+ Southern)*** |  | X |  | ★ |  |  | ★ |  |  | 0 |
| **Shepherd *(+ Southern)*** |  | ★ |  |  |  | ★ | X |  |  | 0 |
| **Squire** |  |  |  |  |  |  |  |  | Yes | +1-+3 |
| **Swordmaster** | XX | X |  | X | ★★ |  | ★ |  |  | +2-+5 |
| **Tailor *(+ Southern)*** |  | X |  | ★ |  | ★ |  |  |  | 0 |
| **Thief *(+ Southern)*** | X | X |  | ★ | X |  | ★★ |  |  | 0 |
| **Vagabond** |  | ★★ |  | ★ |  |  |  |  |  | 0 |
| **Wildman** | ★★ | ★★ | ★ |  |  |  | X | XX |  | +0-+1 |
| **Witchhunter** | X |  | ★★ |  |  | ★ | X |  |  | +1-+3 |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | X | X |  | ★★ | ★ |  |  |  |  | 0 |
| **Companion (1H / Southern)** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Companion (2H / Southern)** | ★ |  |  | X | ★ |  |  |  |  | 0 |
| **Companion (Ranged / Southern)** | X |  |  | ★ |  | ★ |  |  |  | 0 |
| **Converted Crusader** | XX | X | ★★ |  | ★ |  | ★ |  |  | +2-+5 |
| **Converted Cultist** | ★ |  | ★★ | X |  |  |  |  |  | 0 |
| **Crusader** | ★ | X | ★★ | XX | ★ |  |  | X |  | +8 |
| **Gladiator (Old)** | X | X | X | ★ | ★ |  | ★ |  |  | +2 |
| **Gladiator (Origin)** | X | X | X | ★ | ★ |  | ★ |  |  | 0 |
| **King's Guard** | ★ | ★ | X | XX | ★ |  | ★ | XX |  | 0 |
| **Lindwurm Slayer** | X | X | ★ | ★ | ★ | ★ |  | X |  | +1-+3 |
| **Monk Turned Flagellant** | X | ★ | ★★ |  |  |  |  |  |  | 0 |
| **Oathtaker (Old / Origin)** | X | X | ★★ | ★ | ★ |  |  | X |  | 0 |
| **Orc Slayer** | ★ | ★ | ★ | XX | ★ |  | X | X |  | +8 |
| **Pacified Flagellant** |  | ★ | ★★ |  | X |  |  |  |  | 0 |
| **Regent in Absentia** |  | X | ★ |  | ★ |  |  |  |  | 0 |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | XX | X |  | X | ★★ |  | ★ |  |  | +2 |
| **Renowned Swordmaster** | XX | XX |  | ★ | ★★ |  | ★ | X |  | +2-+5 |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | X |  |  | X |  | ★★ |  | ★ |  | +1-+3 |
| **Atilliator** |  | X |  |  |  | ★★ |  |  |  | 0 |
| **Barkeep** | ★★ | X |  | XX |  |  | ★ |  |  | 0 |
| **Berserker** | ★★ | ★ |  |  | ★ |  | XX | XX |  | +1-+3 |
| **Blacksmith** | ★ | ★ |  | X | ★ |  | X |  |  | 0 |
| **Bodyguard** | ★ |  |  | XX | X |  | ★★ | ★ |  | +1-+3 |
| **Bounty Hunter** | X | X |  | ★ | ★ | ★ |  |  |  | +1-+3 |
| **Carpenter** | ★ | X |  |  | ★ |  |  |  |  | 0 |
| **Cartographer** |  |  | ★ | ★ |  |  |  | ★★ |  | 0 |
| **Champion** | ★★ | X | X | XX | ★ |  | ★ |  |  | +3-+6 |
| **Cobbler** |  | ★ | X |  |  |  | ★ |  |  | 0 |
| **Con Artist** | X |  | X | ★ | ★ |  |  | ★ |  | 0 |
| **Cook** | ★★ |  |  | ★ |  |  |  |  |  | 0 |
| **Dissenter** |  |  | ★★ | ★ |  |  | X |  |  | 0 |
| **Drifter** |  | ★ |  | ★ |  |  |  | ★ |  | 0 |
| **Druid** | ★ |  | ★★ |  | X |  |  |  |  | +0-+1 |
| **Falconer** | X |  |  | ★★ |  | ★ | X | ★ |  | 0 |
| **Fletcher** | X |  | X | ★ |  | ★★ |  |  |  | 0 |
| **Folk Hero** | ★★ |  | ★ | X | ★ |  | XX | X |  | +3-+6 |
| **Gardener** | ★ | ★ |  |  |  |  |  | ★ |  | 0 |
| **Hangman** | ★ | X | ★★ |  |  |  |  |  |  | 0 |
| **Herbalist** | ★ |  | ★ |  |  |  |  | ★ |  | 0 |
| **Lancer** | X |  |  | ★ | ★★ |  | X |  |  | +1-+3 |
| **Leper** | ★★ | XX | ★★ |  |  |  |  |  |  | 0 |
| **Locksmith** | X |  |  | ★★ | X |  | ★ |  |  | 0 |
| **Master Archer** | XX |  |  | ★ |  | ★★ | X | ★ |  | +2-+5 |
| **Myrmidon** | ★ |  | XX |  | ★ | ★ | X |  |  | +1-+3 |
| **Outlander** | X | X | ★ | ★ | ★ |  |  |  |  | +1-+3 |
| **Painter** | X | X |  | ★ |  | ★ |  | ★ |  | 0 |
| **Paladin Commander** |  | XX | ★★ | XX | ★ |  | ★ |  |  | +3-+6 |
| **Pirate** | X | ★ | X | ★ | ★ |  |  |  |  | +1-+3 |
| **Roofer** | X | ★ |  | X | X |  | ★★ |  |  | 0 |
| **Skirmisher** | X | ★ | X | ★ |  | ★ |  |  |  | +0-+1 |
| **Surgeon** |  | X | ★ |  | ★ |  |  |  |  | 0 |
| **Torturer** | ★ |  | ★ | X | ★ |  | X |  |  | 0 |
| **Town Watchman** |  | ★ |  | X | ★ | ★ | X |  |  | 0 |
