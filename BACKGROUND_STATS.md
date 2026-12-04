# Background Higher Minimums & Asymmetrical Bros

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

Every background shares the exact same **Maximum** Level-1 attributes (defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut)):

| Stat | Base Min | Uniform Max |
| :--- | :---: | :---: |
| **Hitpoints (HP)** | 45 | 65 |
| **Fatigue (Fat)** | 85 | 110 |
| **Resolve (Res)** | 30 | 50 |
| **Initiative (Ini)** | 95 | 120 |
| **Melee Skill (MAtk)** | 47 | 62 |
| **Ranged Skill (RAtk)** | 32 | 55 |
| **Melee Defense (MDef)** | 0 | 8 |
| **Ranged Defense (RDef)** | 0 | 10 |

Backgrounds are differentiated by **higher minimum stat rolls** (`+N` added to Base Min while Max stays unchanged, defined in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut)), **Asymmetrical Bro** talent pairing (`Asym`), base Reforged/Hardened perk group weights, and highborn starting extra level-ups (`Extra Lvls`).

### Legend & Rules

- **`+N` cells**: Bonus added to that stat's minimum Level-1 roll (e.g. Farmhand `+15` Fat rolls `100–110` instead of `85–110`, `+10` HP rolls `55–65` instead of `45–65`). *(Blank = base minimum.)*
- **`Asym` (`Yes`)**: Asymmetrical Bro (weakest vanilla/XBE backgrounds). Starts with `+1` additional positive talent star paired with `-1` negative talent star (red `X`), and has Tier-1 access to the **"Embrace Asymmetry"** perk (pickable only before spending any level-ups; grants `+2` more random positive stars and their `2` paired negative stars).
- **`Extra Lvls`**: Guaranteed extra starting level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`). Day-1 Origin starting brothers keep their scenario starting levels.
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's minimums and asymmetry automatically.
- **Unknown third-party modded backgrounds**: Any unlisted background automatically derives higher minimums from its positive unmodded `onChangeAttributes()` modifiers (keeping the same uniform Max) and becomes Asymmetrical if its unmodded modifier total is below `-3.0`.

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Asym | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** |  | +3 | +15 |  | +10 |  | +5 |  |  | +2-+5 |
| **Anatomist** |  |  | +10 |  | +7 | +9 |  |  |  | 0 |
| **Apprentice** |  |  |  |  |  |  |  |  |  | 0 |
| **Assassin (Event)** |  |  | +10 | +16 | +10 |  | +5 |  |  | +2-+5 |
| **Assassin (Southern)** |  |  | +10 | +16 | +10 |  | +5 |  |  | +2-+5 |
| **Barbarian** | +8 | +8 | +8 | +8 | +8 |  |  |  |  | +1-+3 |
| **Bastard** |  |  |  |  | +7 |  |  |  |  | +1-+3 |
| **Beast Slayer** |  | +6 | +11 | +6 | +5 | +9 |  |  |  | +1-+3 |
| **Beggar *(+ Southern)*** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Bowyer** |  |  |  |  |  | +10 |  |  |  | 0 |
| **Brawler** | +8 | +8 | +6 | +3 | +3 |  |  |  |  | 0 |
| **Butcher *(+ Southern)*** | +2 | +2 | +6 |  | +3 |  |  |  |  | 0 |
| **Caravan Hand *(+ Southern)*** | +4 | +6 | +3 |  | +2 |  |  |  |  | 0 |
| **Cripple *(+ Southern)*** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Cultist** |  | +3 | +12 |  |  |  |  |  |  | 0 |
| **Daytaler *(+ Southern)*** |  | +3 |  |  |  |  |  |  |  | 0 |
| **Deserter** |  |  |  |  | +5 | +4 | +4 | +4 |  | +0-+1 |
| **Disowned Noble** |  |  |  |  | +9 | +5 | +2 |  |  | +1-+3 |
| **Eunuch *(+ Southern)*** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Executioner *(+ Southern)*** | +8 | +11 | +11 |  | +7 |  |  |  |  | +1-+3 |
| **Farmhand** | +10 | +15 |  |  |  |  |  |  |  | 0 |
| **Fisherman *(+ Southern)*** | +3 | +5 | +3 | +3 |  |  |  |  |  | 0 |
| **Flagellant** |  | +8 | +12 |  |  |  |  |  |  | 0 |
| **Gambler *(+ Southern)*** |  |  | +12 | +11 |  |  |  | +5 |  | 0 |
| **Gladiator** |  |  | +5 |  | +10 | +7 | +5 | +5 |  | +2-+5 |
| **Gravedigger** | +2 | +6 | +6 |  |  |  |  |  |  | 0 |
| **Graverobber** |  | +5 | +6 | +2 | +2 |  |  |  |  | 0 |
| **Hedge Knight** | +12 | +12 | +7 |  | +10 |  | +5 |  |  | +2-+5 |
| **Historian *(+ Southern)*** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Houndmaster** | +3 | +3 | +5 | +3 |  |  | +3 |  |  | 0 |
| **Hunter** |  | +6 | +3 | +3 |  | +17 |  | +2 |  | +1-+3 |
| **Indebted (Northern)** |  | +5 |  |  |  |  |  |  | Yes | 0 |
| **Indebted (Southern)** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Indebted (Standard)** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Juggler *(+ Southern)*** |  |  |  | +11 |  | +3 |  |  |  | 0 |
| **Killer on the Run** |  |  |  | +3 | +2 | +3 |  |  |  | 0 |
| **Lumberjack** | +10 | +12 | +3 |  | +3 |  |  |  |  | 0 |
| **Manhunter** | +3 | +4 | +6 | +4 | +5 |  | +2 |  |  | 0 |
| **Mason** |  | +5 |  |  |  |  |  |  |  | 0 |
| **Messenger** |  | +12 | +3 |  |  |  |  | +3 |  | 0 |
| **Militia** |  | +4 | +4 |  | +5 | +5 | +2 | +2 |  | +0-+1 |
| **Miller** | +2 | +7 |  |  |  |  |  |  |  | 0 |
| **Miner** | +10 |  | +6 |  | +3 |  |  |  |  | 0 |
| **Minstrel** |  |  | +7 | +3 |  |  |  |  | Yes | 0 |
| **Monk** |  |  | +11 |  |  |  |  |  |  | 0 |
| **Nomad (Melee)** |  |  |  |  | +10 | +3 | +5 | +5 |  | +1-+3 |
| **Nomad (Ranged)** |  |  |  |  | +4 | +14 | +4 | +5 |  | +1-+3 |
| **Oathtaker** | +8 |  | +14 | +12 | +10 |  | +4 |  |  | +2-+5 |
| **Peddler *(+ Southern)*** |  |  |  | +4 |  |  | +4 | +4 |  | 0 |
| **Pimp** |  |  | +5 | +4 |  |  | +4 | +4 |  | 0 |
| **Poacher** |  | +2 |  | +2 |  | +11 |  |  |  | 0 |
| **Raider** |  |  |  |  | +10 | +3 | +5 | +5 |  | +1-+3 |
| **Ratcatcher** |  |  |  | +15 |  |  |  |  |  | 0 |
| **Refugee** |  | +5 |  |  |  |  |  |  | Yes | 0 |
| **Retired Soldier** |  |  | +11 |  | +10 | +3 | +5 | +5 |  | +1-+3 |
| **Sellsword** |  |  | +5 |  | +10 | +11 | +5 | +5 |  | +2-+5 |
| **Servant *(+ Southern)*** |  |  |  | +3 |  |  |  |  | Yes | 0 |
| **Shepherd *(+ Southern)*** |  | +3 | +3 |  |  | +6 |  |  |  | 0 |
| **Squire** |  | +6 | +12 |  | +6 | +7 | +2 | +2 |  | +1-+3 |
| **Swordmaster** |  |  | +11 |  | +12 |  | +6 |  |  | +2-+5 |
| **Tailor *(+ Southern)*** |  |  |  | +3 |  |  |  |  | Yes | 0 |
| **Thief *(+ Southern)*** |  |  | +3 | +11 |  |  | +5 | +5 |  | 0 |
| **Vagabond** |  | +12 |  |  |  |  |  |  |  | 0 |
| **Wildman** | +11 | +18 | +11 |  | +3 |  |  |  |  | +0-+1 |
| **Witchhunter** |  |  | +11 |  |  | +11 |  |  |  | +1-+3 |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Asym | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** |  |  |  | +10 | +10 | +5 |  |  |  | 0 |
| **Companion (1H / Southern)** |  | +5 | +8 |  | +8 | +5 | +5 | +5 |  | 0 |
| **Companion (2H / Southern)** | +8 | +5 | +8 |  | +8 |  |  |  |  | 0 |
| **Companion (Ranged / Southern)** |  |  | +5 | +5 | +3 | +13 |  |  |  | 0 |
| **Converted Crusader** |  |  | +5 |  | +10 | +11 | +5 | +5 |  | +2-+5 |
| **Converted Cultist** |  |  | +6 |  |  |  |  |  |  | 0 |
| **Crusader** | +10 | +10 | +15 |  | +10 |  |  |  |  | +8 |
| **Gladiator (Old)** |  |  | +5 |  | +10 | +7 | +5 | +5 |  | +2 |
| **Gladiator (Origin)** |  |  | +5 |  | +10 | +7 | +5 | +5 |  | 0 |
| **King's Guard** | +10 | +10 | +12 |  | +10 |  | +5 |  |  | 0 |
| **Lindwurm Slayer** | +5 | +5 | +11 | +10 | +8 | +9 | +4 |  |  | +1-+3 |
| **Monk Turned Flagellant** |  | +6 | +12 |  |  |  |  |  |  | 0 |
| **Oathtaker (Old / Origin)** | +8 |  | +14 | +12 | +10 |  | +4 |  |  | 0 |
| **Orc Slayer** | +10 | +10 | +15 |  | +10 |  |  |  |  | +8 |
| **Pacified Flagellant** |  | +6 | +10 |  |  |  |  |  |  | 0 |
| **Regent in Absentia** |  |  | +8 |  | +6 |  |  |  |  | 0 |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Asym | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** |  |  | +11 |  | +12 |  | +6 |  |  | +2 |
| **Renowned Swordmaster** |  | +8 | +11 | +15 | +12 |  | +6 |  |  | +2-+5 |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Asym | Extra Lvls |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** |  | +4 |  |  |  | +14 |  | +2 |  | +1-+3 |
| **Atilliator** |  |  |  |  |  | +11 |  |  |  | 0 |
| **Barkeep** | +8 | +4 |  |  | +2 |  | +2 |  |  | 0 |
| **Berserker** | +12 | +18 | +12 |  | +4 |  |  |  |  | +1-+3 |
| **Blacksmith** | +4 | +4 |  |  | +2 |  |  |  |  | 0 |
| **Bodyguard** | +8 | +5 | +5 |  | +2 |  | +6 | +6 |  | +1-+3 |
| **Bounty Hunter** |  | +3 | +3 | +9 | +10 | +8 | +3 |  |  | +1-+3 |
| **Carpenter** | +4 |  |  |  | +3 |  |  |  |  | 0 |
| **Cartographer** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Champion** | +14 | +11 | +10 |  | +12 |  | +6 | +4 |  | +3-+6 |
| **Cobbler** |  |  |  |  | +2 |  |  |  |  | 0 |
| **Con Artist** |  |  |  | +5 | +4 | +2 | +2 | +2 |  | 0 |
| **Cook** | +10 |  |  |  |  |  |  |  | Yes | 0 |
| **Dissenter** |  |  | +15 |  |  |  |  |  |  | 0 |
| **Drifter** |  | +7 |  | +5 |  |  |  | +2 |  | 0 |
| **Druid** | +5 | +3 | +6 |  |  |  |  |  |  | +0-+1 |
| **Falconer** |  |  |  | +16 |  | +9 |  | +4 |  | 0 |
| **Fletcher** |  |  |  | +8 |  | +11 |  |  |  | 0 |
| **Folk Hero** | +14 | +15 | +5 |  | +12 |  | +4 | +2 |  | +3-+6 |
| **Gardener** |  | +4 |  | +4 |  |  |  |  |  | 0 |
| **Hangman** | +4 |  | +4 |  |  |  |  |  |  | 0 |
| **Herbalist** |  |  |  |  |  |  |  |  | Yes | 0 |
| **Lancer** |  | +6 | +6 | +5 | +10 |  | +3 | +2 |  | +1-+3 |
| **Leper** | +10 |  | +3 |  |  |  |  |  | Yes | 0 |
| **Locksmith** |  |  |  | +4 |  |  |  |  |  | 0 |
| **Master Archer** |  |  | +4 | +10 |  | +18 |  | +6 |  | +2-+5 |
| **Myrmidon** | +4 | +4 |  | +3 | +5 | +7 | +2 | +2 |  | +1-+3 |
| **Outlander** | +3 | +5 | +5 | +10 | +10 | +6 | +2 | +2 |  | +1-+3 |
| **Painter** |  |  |  | +3 |  |  |  |  | Yes | 0 |
| **Paladin Commander** | +15 | +16 | +15 |  | +12 |  | +6 |  |  | +3-+6 |
| **Pirate** |  | +5 |  | +5 | +5 |  | +3 | +4 |  | +1-+3 |
| **Roofer** | +2 | +8 |  |  |  |  | +5 |  |  | 0 |
| **Skirmisher** |  | +7 |  | +10 | +5 | +11 |  | +2 |  | +0-+1 |
| **Surgeon** |  |  | +4 |  | +4 |  |  |  |  | 0 |
| **Torturer** | +8 | +3 |  |  | +4 |  |  |  |  | 0 |
| **Town Watchman** |  | +5 |  | +3 | +5 | +6 |  |  |  | 0 |
