# Background Favored Stat Profiles

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

Every background uses the attribute ranges defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) according to its favored attributes in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut):

| Stat | Tier (Point Cost) | Neutral (Vanilla) | Favored (`★`) |
| :--- | :---: | :---: | :---: |
| **Hitpoints (HP)** | **Tertiary** (`1 pt`) | `50–60` | `66–68` |
| **Fatigue (Fat)** | **Secondary** (`2 pts`) | `90–100` | `116–118` |
| **Resolve (Res)** | **Secondary** (`2 pts`) | `30–40` | `53–55` |
| **Initiative (Ini)** | **Tertiary** (`1 pt`) | `100–110` | `118–120` |
| **Melee Skill (MAtk)** | **Primary** (`4 pts`) | `47–57` | `63–65` |
| **Ranged Skill (RAtk)** | **Secondary** (`2 pts`) | `32–42` | `52–54` |
| **Melee Defense (MDef)** | **Primary** (`4 pts`) | `0–5` | `8–10` |
| **Ranged Defense (RDef)** | **Tertiary** (`1 pt`) | `0–5` | `6–8` |

### Point Budget & Stat Assignment Rules

Every background is assigned favored stats under a **7-point maximum budget** across three stat tiers:

- **Primary stats (`4 points` each)**: **Melee Skill (`MAtk`)**, **Melee Defense (`MDef`)**
- **Secondary stats (`2 points` each)**: **Fatigue (`Fat`)**, **Resolve (`Res`)**, **Ranged Skill (`RAtk`)**
- **Tertiary stats (`1 point` each)**: **Hitpoints (`HP`)**, **Initiative (`Ini`)**, **Ranged Defense (`RDef`)**

Strict constraints enforced across every background:
- **Max budget of `7` points** and **no full stat tier** (cannot favor all 2 Primary, all 3 Secondary, or all 3 Tertiary stats).
- Every background uses one of the **33 maximal non-dominated profiles** (`18` of `4+2+1 = 7`, `6` of `4+1+1 = 6`, and `9` of `2+2+1+1 = 6`), guaranteeing **no background is strictly better than any other**.
- **Never disfavor stats** — no negative base ranges or red `X`/`XX` penalties.
- **Never highly favor stats** — favored stats are capped at `★` (`+1` guaranteed star + tight Favored base range); no `★★` guarantees.
- **No All-Arounder backgrounds** — every background has a defined favored profile, with **random talent stars rolled on top**.

### Legend & Mechanics

- **`★` (Favored)**: Rolls the tight **Favored** range (`3` points, `±1`) and receives **1 guaranteed talent star**.
- *(Blank — Neutral)*: Rolls standard Vanilla human variance.
- **Random Bonus Stars**: On top of favored stats, every brother rolls **1** additional random attribute (with a **10%** chance for **2**) for `+1` (70%) or `+2` (30%) bonus stars (capped at `★★★`).
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats.
- **Hiring Cost Scaling (by effective `BrosHired` in run)**: #1: 400c, #2: 400c, #3: 400c, #4: 550c, #5: 750c, #6: 1,000c, #7: 1,300c, #8: 1,700c, #9: 2,200c, #10: 2,850c, #11: 3,700c, #12: 4,800c, #13: 6,200c, #14: 8,000c *(first 3 hires stay flat at 400c on a 3-bro origin, auto-offset by starting roster size so all non-Militia origins reach a 6-bro core at 400c; plus Highborn pending level surcharge and 20%-discounted gear; whenever a brother of Level 4+ dies permanently or is dismissed, `BrosHired` decreases by `1`)*. All brothers share the same level-scaled daily wage curve (`8c/day` at L1 → `46c/day` at L11 via `1.19×/level`, between Vanilla Lowborn ~21c and Highborn ~62c).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's profile automatically.

---

## All 33 Valid Non-Dominated Profiles (Hireable Distribution)

| Favored Profile | Shape | Pts | Count | Hireable Backgrounds *(**bold** = Highborn / Extra Lvls)* |
| :--- | :---: | :---: | :---: | :--- |
| MAtk★, Fat★, HP★ | `4+2+1` | `7` | 5 | Blacksmith, Lumberjack, Miner, **Berserker**, **Hedge Knight** |
| MAtk★, Fat★, Ini★ | `4+2+1` | `7` | 4 | Fisherman *(+ Southern)*, Servant *(+ Southern)*, **Bastard**, **Raider** |
| MAtk★, Fat★, RDef★ | `4+2+1` | `7` | 2 | Manhunter, **Retired Soldier** |
| MAtk★, Res★, HP★ | `4+2+1` | `7` | 6 | Butcher *(+ Southern)*, Carpenter, Flagellant, **Executioner *(+ Southern)***, **Folk Hero**, **Oathtaker** |
| MAtk★, Res★, Ini★ | `4+2+1` | `7` | 5 | Dissenter, Minstrel, Surgeon, **Adventurous Noble**, **Outlander** |
| MAtk★, Res★, RDef★ | `4+2+1` | `7` | 2 | Hangman, **Paladin Commander** |
| MAtk★, RAtk★, HP★ | `4+2+1` | `7` | 4 | Militia, Skirmisher, **Myrmidon**, **Sellsword** |
| MAtk★, RAtk★, Ini★ | `4+2+1` | `7` | 2 | Falconer, **Bounty Hunter** |
| MAtk★, RAtk★, RDef★ | `4+2+1` | `7` | 1 | Town Watchman |
| MDef★, Fat★, HP★ | `4+2+1` | `7` | 4 | Apprentice, Mason, Miller, **Squire** |
| MDef★, Fat★, Ini★ | `4+2+1` | `7` | 2 | Cobbler, Roofer |
| MDef★, Fat★, RDef★ | `4+2+1` | `7` | 1 | Eunuch *(+ Southern)* |
| MDef★, Res★, HP★ | `4+2+1` | `7` | 3 | Barkeep, Leper, **Bodyguard** |
| MDef★, Res★, Ini★ | `4+2+1` | `7` | 2 | Gambler *(+ Southern)*, Historian *(+ Southern)* |
| MDef★, Res★, RDef★ | `4+2+1` | `7` | 2 | Cartographer, Herbalist |
| MDef★, RAtk★, HP★ | `4+2+1` | `7` | 1 | Shepherd *(+ Southern)* |
| MDef★, RAtk★, Ini★ | `4+2+1` | `7` | 2 | Juggler *(+ Southern)*, **Nomad (Ranged)** |
| MDef★, RAtk★, RDef★ | `4+2+1` | `7` | 2 | Atilliator, **Arbalester** |
| MAtk★, HP★, Ini★ | `4+1+1` | `6` | 12 | Brawler, Con Artist, Drifter, Indebted (Standard), Pimp, Torturer, **Barbarian**, **Champion**, **Disowned Noble**, **Gladiator**, **Lancer**, **Pirate** |
| MAtk★, HP★, RDef★ | `4+1+1` | `6` | 1 | Graverobber |
| MAtk★, Ini★, RDef★ | `4+1+1` | `6` | 4 | Cripple *(+ Southern)*, Killer on the Run, **Assassin *(+ Southern)***, **Swordmaster** |
| MDef★, HP★, Ini★ | `4+1+1` | `6` | 2 | Locksmith, Thief *(+ Southern)* |
| MDef★, HP★, RDef★ | `4+1+1` | `6` | 2 | Vagabond, **Nomad (Melee)** |
| MDef★, Ini★, RDef★ | `4+1+1` | `6` | 3 | Beggar *(+ Southern)*, Deserter, Peddler *(+ Southern)* |
| Fat★, Res★, HP★, Ini★ | `2+2+1+1` | `6` | 6 | Caravan Hand *(+ Southern)*, Cook, Daytaler *(+ Southern)*, Indebted (Northern), Indebted (Southern), Wildman |
| Fat★, Res★, HP★, RDef★ | `2+2+1+1` | `6` | 6 | Cultist, Druid, Farmhand, Gardener, Gravedigger, Monk |
| Fat★, Res★, Ini★, RDef★ | `2+2+1+1` | `6` | 2 | Messenger, Refugee |
| Fat★, RAtk★, HP★, Ini★ | `2+2+1+1` | `6` | 3 | Houndmaster, Tailor *(+ Southern)*, **Beast Slayer** |
| Fat★, RAtk★, HP★, RDef★ | `2+2+1+1` | `6` | 1 | Ratcatcher |
| Fat★, RAtk★, Ini★, RDef★ | `2+2+1+1` | `6` | 4 | Fletcher, Poacher, **Hunter**, **Master Archer** |
| Res★, RAtk★, HP★, Ini★ | `2+2+1+1` | `6` | 1 | Bowyer |
| Res★, RAtk★, HP★, RDef★ | `2+2+1+1` | `6` | 2 | Anatomist, **Witchhunter** |
| Res★, RAtk★, Ini★, RDef★ | `2+2+1+1` | `6` | 1 | Painter |

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Pts | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Adventurous Noble** |  |  | ★ | ★ | ★ |  |  |  | 7 | +4-+5 | Dashing noble swordsman fighting with poise, speed, and courage |
| **Anatomist** | ★ |  | ★ |  |  | ★ |  | ★ | 6 | 0 | Fearless, clinical scholar steady under dark magic and arrow fire |
| **Apprentice** | ★ | ★ |  |  |  |  | ★ |  | 7 | 0 | Eager trainee drilled in shieldwork and carrying heavy gear |
| **Assassin *(+ Southern)*** |  |  |  | ★ | ★ |  |  | ★ | 6 | +4-+5 | Lightning-fast shadow killer slipping past ranged fire |
| **Barbarian** | ★ |  |  | ★ | ★ |  |  |  | 6 | +3-+4 | Tough-as-nails melee scrapper rushing headlong into brawls |
| **Bastard** |  | ★ |  | ★ | ★ |  |  |  | 7 | +3-+4 | Fiercely aggressive household fighter lunging fast with heavy blades |
| **Beast Slayer** | ★ | ★ |  | ★ |  | ★ |  |  | 6 | +3-+4 | Hardy, swift beast tracker built for long hunts and steady fire |
| **Beggar *(+ Southern)*** |  |  |  | ★ |  |  | ★ | ★ | 6 | 0 | Dodgy street survivor used to ducking blows and stones |
| **Bowyer** | ★ |  | ★ | ★ |  | ★ |  |  | 6 | 0 | Steady-nerved bow-maker with crisp, quick ranged draw |
| **Brawler** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Tough-as-nails melee scrapper rushing headlong into brawls |
| **Butcher *(+ Southern)*** | ★ |  | ★ |  | ★ |  |  |  | 7 | 0 | Cold-blooded, hardy chopper unfazed by gore and carnage |
| **Caravan Hand *(+ Southern)*** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Sturdy road escort used to long marches and sudden ambushes |
| **Cripple *(+ Southern)*** |  |  |  | ★ | ★ |  |  | ★ | 6 | 0 | Cunning, low-profile scrapper relying on sharp timing and strikes |
| **Cultist** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Fanatical, pain-hardened Davkul devotee marching through fire |
| **Daytaler *(+ Southern)*** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Hard-working commoner with well-rounded grit and endurance |
| **Deserter** |  |  |  | ★ |  |  | ★ | ★ | 6 | +0-+1 | Cautious former soldier skilled at staying alive and slipping away |
| **Disowned Noble** | ★ |  |  | ★ | ★ |  |  |  | 6 | +3-+4 | Slick noble bladesman favoring quick footwork and sharp strikes |
| **Eunuch *(+ Southern)*** |  | ★ |  |  |  |  | ★ | ★ | 7 | 0 | Composed palace guard skilled at enduring both blades and arrows |
| **Executioner *(+ Southern)*** | ★ |  | ★ |  | ★ |  |  |  | 7 | +3-+4 | Cold-blooded, hardy chopper unfazed by gore and carnage |
| **Farmhand** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Tireless, sturdy field laborer built for heavy gear and hard slog |
| **Fisherman *(+ Southern)*** |  | ★ |  | ★ | ★ |  |  |  | 7 | 0 | Quick, hard-working coastal fighter swinging heavy tools all day |
| **Flagellant** | ★ |  | ★ |  | ★ |  |  |  | 7 | 0 | Fanatical, pain-hardened zealot driven by iron faith and fury |
| **Gambler *(+ Southern)*** |  |  | ★ | ★ |  |  | ★ |  | 7 | 0 | Quick-witted risk-taker with cool nerves and lucky footwork |
| **Gladiator** | ★ |  |  | ★ | ★ |  |  |  | 6 | +4-+5 | Arena-hardened duelist relying on lethal speed and athletic grit |
| **Gravedigger** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Stoic, tireless laborer unfazed by the dead and rough weather |
| **Graverobber** | ★ |  |  |  | ★ |  |  | ★ | 6 | 0 | Wiry tomb raider fighting dirty while keeping low under fire |
| **Hedge Knight** | ★ | ★ |  |  | ★ |  |  |  | 7 | +4-+5 | Heavy-handed powerhouse swinging massive weapons in full plate |
| **Historian *(+ Southern)*** |  |  | ★ | ★ |  |  | ★ |  | 7 | 0 | Cautious, quick-thinking scholar keeping a cool head behind a shield |
| **Houndmaster** | ★ | ★ |  | ★ |  | ★ |  |  | 6 | 0 | Hardy, swift beast tracker built for long hunts and steady fire |
| **Hunter** |  | ★ |  | ★ |  | ★ |  | ★ | 6 | +3-+4 | Dead-eye woodsman with swift draw, endurance, and forest cover |
| **Indebted (Northern)** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Hardy, fierce northern captive hardened by harsh wilds |
| **Indebted (Southern)** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Enduring, agile southern laborer hardened by scorching toil |
| **Indebted (Standard)** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Arena-hardened duelist relying on lethal speed and athletic grit |
| **Juggler *(+ Southern)*** |  |  |  | ★ |  | ★ | ★ |  | 7 | 0 | Agile skirmisher weaving past blows while loosing quick throws |
| **Killer on the Run** |  |  |  | ★ | ★ |  |  | ★ | 6 | 0 | Lightning-fast shadow killer slipping past ranged fire |
| **Lumberjack** | ★ | ★ |  |  | ★ |  |  |  | 7 | 0 | Heavy-handed, sturdy woodsman swinging massive axes without tiring |
| **Manhunter** |  | ★ |  |  | ★ |  |  | ★ | 7 | 0 | Hardened captor pushing through fire with relentless stamina |
| **Mason** | ★ | ★ |  |  |  |  | ★ |  | 7 | 0 | Rock-solid stoneworker holding the line like a fortress wall |
| **Messenger** |  | ★ | ★ | ★ |  |  |  | ★ | 6 | 0 | Long-distance courier braving ambushes and arrows on the road |
| **Militia** | ★ |  |  |  | ★ | ★ |  |  | 7 | +0-+1 | Hardy levy drilled in spear, halberd, and ranged fire |
| **Miller** | ★ | ★ |  |  |  |  | ★ |  | 7 | 0 | Broad-shouldered flour-hauler built tough to weather long brawls |
| **Miner** | ★ | ★ |  |  | ★ |  |  |  | 7 | 0 | Hard-muscled pickaxe digger swinging heavy blows without tiring |
| **Minstrel** |  |  | ★ | ★ | ★ |  |  |  | 7 | 0 | Dashing, poised entertainer fighting with flair, speed, and nerve |
| **Monk** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Serene, steadfast ascetic of unwavering resolve and endurance |
| **Nomad (Melee)** | ★ |  |  |  |  |  | ★ | ★ | 6 | +3-+4 | Wiry desert wanderer adept at surviving blade and arrow alike |
| **Nomad (Ranged)** |  |  |  | ★ |  | ★ | ★ |  | 7 | +3-+4 | Agile skirmisher weaving past blows while loosing quick, accurate throws |
| **Oathtaker** | ★ |  | ★ |  | ★ |  |  |  | 7 | +4-+5 | Fanatical, pain-hardened zealot driven by iron faith and fury |
| **Peddler *(+ Southern)*** |  |  |  | ★ |  |  | ★ | ★ | 6 | 0 | Slippery merchant adept at ducking every blow and arrow |
| **Pimp** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Slick street bladesman relying on quick footwork and sharp strikes |
| **Poacher** |  | ★ |  | ★ |  | ★ |  | ★ | 6 | 0 | Dead-eye woodsman with swift draw, endurance, and forest cover |
| **Raider** |  | ★ |  | ★ | ★ |  |  |  | 7 | +3-+4 | Quick, hard-working coastal fighter swinging heavy weapons all day |
| **Ratcatcher** | ★ | ★ |  |  |  | ★ |  | ★ | 6 | 0 | Tough, evasive sewer hunter snapping steady shots from cover |
| **Refugee** |  | ★ | ★ | ★ |  |  |  | ★ | 6 | 0 | Hardened runaway with strong legs, survival nerve, and evasion |
| **Retired Soldier** |  | ★ |  |  | ★ |  |  | ★ | 7 | +3-+4 | Drilled line veteran marching tirelessly through blades and volleys |
| **Sellsword** | ★ |  |  |  | ★ | ★ |  |  | 7 | +4-+5 | Hardy, versatile mercenary skilled with blade, polearm, and crossbow |
| **Servant *(+ Southern)*** |  | ★ |  | ★ | ★ |  |  |  | 7 | 0 | Fiercely aggressive household fighter lunging fast with heavy weapons |
| **Shepherd *(+ Southern)*** | ★ |  |  |  |  | ★ | ★ |  | 7 | 0 | Hardy hill-walking herder defending the flock with sling and crook |
| **Squire** | ★ | ★ |  |  |  |  | ★ |  | 7 | +3-+4 | Eager noble trainee drilled in shieldwork and carrying heavy gear |
| **Swordmaster** |  |  |  | ★ | ★ |  |  | ★ | 6 | +4-+5 | Peerless swift bladesman reading blows before they land |
| **Tailor *(+ Southern)*** | ★ | ★ |  | ★ |  | ★ |  |  | 6 | 0 | Patient, steady-handed craftsperson with enduring nimble precision |
| **Thief *(+ Southern)*** | ★ |  |  | ★ |  |  | ★ |  | 6 | 0 | Slippery cutpurse weaving effortlessly through close melee |
| **Vagabond** | ★ |  |  |  |  |  | ★ | ★ | 6 | 0 | Wiry wanderer adept at surviving blade and arrow alike |
| **Wildman** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | +0-+1 | Untamed powerhouse of monstrous stamina, vigor, and raw fury |
| **Witchhunter** | ★ |  | ★ |  |  | ★ |  | ★ | 6 | +3-+4 | Fearless, clinical hunter of horrors steady under fire |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Pts | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Belly Dancer** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Graceful, razor-quick dancer deadly with light blades |
| **Companion (1H / Southern)** | ★ | ★ |  |  |  |  | ★ |  | 7 | 0 | Dependable shield-bearing veteran built to hold the line |
| **Companion (2H / Southern)** | ★ | ★ |  |  | ★ |  |  |  | 7 | 0 | Stout frontline companion swinging heavy two-handed weapons |
| **Companion (Ranged / Southern)** | ★ | ★ |  | ★ |  | ★ |  |  | 6 | 0 | Quick-eyed ranged companion built for sustained volleys |
| **Converted Crusader** |  |  | ★ |  | ★ |  |  | ★ | 7 | +4-+5 | Shattered, fanatical crusader marching unyielding through fire |
| **Converted Cultist** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Newly indoctrinated zealot hardened in body, stamina, and faith |
| **Crusader** | ★ |  | ★ |  | ★ |  |  |  | 7 | +8 | Holy knight of towering faith, vigor, and relentless strikes |
| **Gladiator (Old)** | ★ |  |  | ★ | ★ |  |  |  | 6 | +2 | Aging pit fighter relying on swift strikes and grit |
| **Gladiator (Origin)** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Flashy arena fighter built for swift, hardy melee duels |
| **King's Guard** | ★ | ★ |  |  | ★ |  |  |  | 7 | 0 | Elite royal bodyguard forged for heavy melee combat |
| **Lindwurm Slayer** |  |  |  | ★ | ★ | ★ |  |  | 7 | +3-+4 | Daring, quick-reacting dragon-hunter versatile in every weapon |
| **Monk Turned Flagellant** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Broken ascetic channeling faith into raw endurance |
| **Oathtaker (Old / Origin)** | ★ |  | ★ |  | ★ |  |  |  | 7 | 0 | Aging oathbound zealot driven by iron faith and martial conviction |
| **Orc Slayer** | ★ |  | ★ |  | ★ |  |  |  | 7 | +8 | Grim greenskin-hunter built for fearless frontline slugfests |
| **Pacified Flagellant** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Calmed penitent retaining iron willpower and stamina |
| **Regent in Absentia** |  |  | ★ | ★ | ★ |  |  |  | 7 | 0 | Commanding noble officer with crisp, poised martial training |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Pts | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Old Swordmaster** |  |  |  | ★ | ★ |  |  | ★ | 6 | +2 | Aging master duelist with sharp timing and technique |
| **Renowned Swordmaster** |  |  |  | ★ | ★ |  |  | ★ | 6 | +4-+5 | Legendary swift duelist of unmatched blade artistry |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Pts | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Arbalester** |  |  |  |  |  | ★ | ★ | ★ | 7 | +3-+4 | Disciplined pavise crossbowman trading shots behind heavy cover |
| **Atilliator** |  |  |  |  |  | ★ | ★ | ★ | 7 | 0 | Disciplined pavise crossbowman trading shots behind heavy cover |
| **Barkeep** | ★ |  | ★ |  |  |  | ★ |  | 7 | 0 | Stout, cool-headed protector built to weather brawls and hold the door |
| **Berserker** | ★ | ★ |  |  | ★ |  |  |  | 7 | +3-+4 | Raw-strength powerhouse swinging heavy weapons relentlessly |
| **Blacksmith** | ★ | ★ |  |  | ★ |  |  |  | 7 | 0 | Raw-strength powerhouse swinging heavy weapons relentlessly |
| **Bodyguard** | ★ |  | ★ |  |  |  | ★ |  | 7 | +3-+4 | Stout, cool-headed protector built to weather brawls and hold the door |
| **Bounty Hunter** |  |  |  | ★ | ★ | ★ |  |  | 7 | +3-+4 | Quick-draw hunter-tracker lethal up close or at range |
| **Carpenter** | ★ |  | ★ |  | ★ |  |  |  | 7 | 0 | Stout-hearted commoner giant charging boldly into melee |
| **Cartographer** |  |  | ★ |  |  |  | ★ | ★ | 7 | 0 | Keen-eyed scout reading terrain to avoid blows and enemy fire |
| **Champion** | ★ |  |  | ★ | ★ |  |  |  | 6 | +5-+6 | Towering melee brute dominating close-quarters exchanges |
| **Cobbler** |  | ★ |  | ★ |  |  | ★ |  | 7 | 0 | Tireless tradesman light on their feet in prolonged defense |
| **Con Artist** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Aggressive quick-striker lunging first with ruthless accuracy |
| **Cook** | ★ | ★ | ★ | ★ |  |  |  |  | 6 | 0 | Hearty, quick-handed camp cook built for long campaigns |
| **Dissenter** |  |  | ★ | ★ | ★ |  |  |  | 7 | 0 | Bold, defiant fighter relying on speed and nerve |
| **Drifter** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Agile, opportunistic fighter darting in for fast strikes |
| **Druid** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | +0-+1 | Wilderness mystic of deep vitality, stamina, and unshakable spirit |
| **Falconer** |  |  |  | ★ | ★ | ★ |  |  | 7 | 0 | Quick-draw hunter-tracker lethal up close or at range |
| **Fletcher** |  | ★ |  | ★ |  | ★ |  | ★ | 6 | 0 | Peerless longbow specialist dueling archers from afar |
| **Folk Hero** | ★ |  | ★ |  | ★ |  |  |  | 7 | +5-+6 | Stout-hearted commoner giant charging boldly into melee |
| **Gardener** | ★ | ★ | ★ |  |  |  |  | ★ | 6 | 0 | Hardy outdoor tender used to rough weather and taking cover |
| **Hangman** |  |  | ★ |  | ★ |  |  | ★ | 7 | 0 | Grim, iron-willed authority standing steady under fire |
| **Herbalist** |  |  | ★ |  |  |  | ★ | ★ | 7 | 0 | Composed wilderness gatherer calm and evasive under ambush |
| **Lancer** | ★ |  |  | ★ | ★ |  |  |  | 6 | +3-+4 | Aggressive quick-striker lunging first with ruthless accuracy |
| **Leper** | ★ |  | ★ |  |  |  | ★ |  | 7 | 0 | Numb, fearless outcast shrugging off blows and panic |
| **Locksmith** | ★ |  |  | ★ |  |  | ★ |  | 6 | 0 | Deft, quick-fingered craftsman slipping past grabs |
| **Master Archer** |  | ★ |  | ★ |  | ★ |  | ★ | 6 | +4-+5 | Peerless longbow specialist dueling archers from afar |
| **Myrmidon** | ★ |  |  |  | ★ | ★ |  |  | 7 | +3-+4 | Hardy spear-and-javelin skirmisher dangerous at any range |
| **Outlander** |  |  | ★ | ★ | ★ |  |  |  | 7 | +3-+4 | Bold, defiant fighter relying on speed and nerve |
| **Painter** |  |  | ★ | ★ |  | ★ |  | ★ | 6 | 0 | Keen-eyed, nimble artist with composed ranged precision |
| **Paladin Commander** |  |  | ★ |  | ★ |  |  | ★ | 7 | +5-+6 | Grim, iron-willed authority standing steady under fire |
| **Pirate** | ★ |  |  | ★ | ★ |  |  |  | 6 | +3-+4 | Agile, opportunistic fighter darting in for fast strikes |
| **Roofer** |  | ★ |  | ★ |  |  | ★ |  | 7 | 0 | Sure-footed acrobat with uncanny balance and endurance |
| **Skirmisher** | ★ |  |  |  | ★ | ★ |  |  | 7 | +0-+1 | Hardy spear-and-javelin skirmisher dangerous at any range |
| **Surgeon** |  |  | ★ | ★ | ★ |  |  |  | 7 | 0 | Cool-headed battlefield sawbones with swift, precise bladework |
| **Torturer** | ★ |  |  | ★ | ★ |  |  |  | 6 | 0 | Towering melee brute dominating close-quarters exchanges |
| **Town Watchman** |  |  |  |  | ★ | ★ |  | ★ | 7 | 0 | City levy drilled in halberd, crossbow, and taking cover |

---

## Expected Average Level 11 Stats (Leveled Every Time)

Each value below is the **expected average Level 11 stat** for a newly recruited brother assuming that attribute is leveled on all **10** level-ups (`L1 → L11`), excluding traits/gear/perks and **including** the expected contribution of random bonus talent stars across all 8 attributes. **Bold** values mark Favored (`★`) stats. Under **Hardened**, add `+5` to HP.

### Baseline Level 11 Averages by Tier *(before random bonus stars)*

| Stat | Tier (Pts) | Neutral (0) | Favored (`★`) |
| :--- | :---: | :---: | :---: |
| **Hitpoints (HP)** | **Tertiary** (`1`) | `85.0` | `102.0` |
| **Fatigue (Fat)** | **Secondary** (`2`) | `125.0` | `152.0` |
| **Resolve (Res)** | **Secondary** (`2`) | `65.0` | `89.0` |
| **Initiative (Ini)** | **Tertiary** (`1`) | `145.0` | `164.0` |
| **Melee Skill (MAtk)** | **Primary** (`4`) | `72.0` | `89.0` |
| **Ranged Skill (RAtk)** | **Secondary** (`2`) | `67.0` | `88.0` |
| **Melee Defense (MDef)** | **Primary** (`4`) | `22.5` | `34.0` |
| **Ranged Defense (RDef)** | **Tertiary** (`1`) | `32.5` | `42.0` |

### Vanilla Specialized Level 11 Comparison *(Best Stat-Max Background per Class)*

For comparison, each row below picks the Vanilla hireable Lowborn and Highborn background with the highest Vanilla maximum roll in that stat (tie-breaking on highest minimum and talent eligibility) and computes its exact Vanilla Level 11 **Average** and **Top 10%** (90th percentile) assuming that stat is leveled all 10 times under Vanilla's 3-random-star talent distribution (including each background's Vanilla `ExcludedTalents`).

| Stat | Specialized Lowborn | Avg Lowborn (Vanilla) | Top 10% Lowborn (Vanilla) | Specialized Highborn | Avg Highborn (Vanilla) | Top 10% Highborn (Vanilla) |
| :--- | :--- | :---: | :---: | :--- | :---: | :---: |
| **Hitpoints (HP)** | Farmhand / Wildman | `98.8` | `106` | Hedge Knight | `101.2` | `109` |
| **Fatigue (Fat)** | Wildman | `148.3` | `157` | Hedge Knight | `141.2` | `148` |
| **Resolve (Res)** | Flagellant / Gambler | `79.8` | `87` | Adventurous Noble | `85.3` | `94` |
| **Initiative (Ini)** | Ratcatcher | `164.3` | `171` | Assassin | `166.2` | `173` |
| **Melee Skill (MAtk)** | Anatomist | `81.8` | `89` | Swordmaster | `97.7` | `105` |
| **Ranged Skill (RAtk)** | Bowyer | `80.2` | `88` | Hunter | `88.3` | `95` |
| **Melee Defense (MDef)** | Thief | `31.8` | `39` | Swordmaster | `38.2` | `46` |
| **Ranged Defense (RDef)** | Thief | `41.8` | `49` | Gladiator / Retired Soldier / Sellsword | `41.8` | `49` |

### Vanilla Backgrounds (Hireable) — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Adventurous Noble** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Anatomist** | **102.9** | 125.9 | **89.9** | 145.9 | 72.9 | **88.9** | 23.4 | **42.9** |
| **Apprentice** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Assassin *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |
| **Barbarian** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Bastard** | 85.9 | **152.9** | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Beast Slayer** | **102.9** | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Beggar *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | **42.9** |
| **Bowyer** | **102.9** | 125.9 | **89.9** | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Brawler** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Butcher *(+ Southern)*** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Caravan Hand *(+ Southern)*** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Cripple *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |
| **Cultist** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Daytaler *(+ Southern)*** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Deserter** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | **42.9** |
| **Disowned Noble** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Eunuch *(+ Southern)*** | 85.9 | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Executioner *(+ Southern)*** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Farmhand** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Fisherman *(+ Southern)*** | 85.9 | **152.9** | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Flagellant** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Gambler *(+ Southern)*** | 85.9 | 125.9 | **89.9** | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Gladiator** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Gravedigger** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Graverobber** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Hedge Knight** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Historian *(+ Southern)*** | 85.9 | 125.9 | **89.9** | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Houndmaster** | **102.9** | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Hunter** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | **42.9** |
| **Indebted (Northern)** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Indebted (Southern)** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Indebted (Standard)** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Juggler *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | **88.9** | **34.9** | 33.4 |
| **Killer on the Run** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |
| **Lumberjack** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Manhunter** | 85.9 | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Mason** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Messenger** | 85.9 | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | **42.9** |
| **Militia** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | **88.9** | 23.4 | 33.4 |
| **Miller** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Miner** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Minstrel** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Monk** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Nomad (Melee)** | **102.9** | 125.9 | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Nomad (Ranged)** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | **88.9** | **34.9** | 33.4 |
| **Oathtaker** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Peddler *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | **42.9** |
| **Pimp** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Poacher** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | **42.9** |
| **Raider** | 85.9 | **152.9** | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Ratcatcher** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | **88.9** | 23.4 | **42.9** |
| **Refugee** | 85.9 | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | **42.9** |
| **Retired Soldier** | 85.9 | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Sellsword** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | **88.9** | 23.4 | 33.4 |
| **Servant *(+ Southern)*** | 85.9 | **152.9** | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Shepherd *(+ Southern)*** | **102.9** | 125.9 | 65.9 | 145.9 | 72.9 | **88.9** | **34.9** | 33.4 |
| **Squire** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Swordmaster** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |
| **Tailor *(+ Southern)*** | **102.9** | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Thief *(+ Southern)*** | **102.9** | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Vagabond** | **102.9** | 125.9 | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Wildman** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Witchhunter** | **102.9** | 125.9 | **89.9** | 145.9 | 72.9 | **88.9** | 23.4 | **42.9** |

### Vanilla Event & Origin Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Companion (1H / Southern)** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Companion (2H / Southern)** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Companion (Ranged / Southern)** | **102.9** | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Converted Crusader** | 85.9 | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Converted Cultist** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Crusader** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Gladiator (Old)** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Gladiator (Origin)** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **King's Guard** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Lindwurm Slayer** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | **88.9** | 23.4 | 33.4 |
| **Monk Turned Flagellant** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Oathtaker (Old / Origin)** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Orc Slayer** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Pacified Flagellant** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Regent in Absentia** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |

### Reforged Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |
| **Renowned Swordmaster** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | **42.9** |

### More Backgrounds & Events (XBE) Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | 85.9 | 125.9 | 65.9 | 145.9 | 72.9 | **88.9** | **34.9** | **42.9** |
| **Atilliator** | 85.9 | 125.9 | 65.9 | 145.9 | 72.9 | **88.9** | **34.9** | **42.9** |
| **Barkeep** | **102.9** | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Berserker** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Blacksmith** | **102.9** | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Bodyguard** | **102.9** | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Bounty Hunter** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | **88.9** | 23.4 | 33.4 |
| **Carpenter** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Cartographer** | 85.9 | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Champion** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Cobbler** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Con Artist** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Cook** | **102.9** | **152.9** | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Dissenter** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Drifter** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Druid** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Falconer** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | **88.9** | 23.4 | 33.4 |
| **Fletcher** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | **42.9** |
| **Folk Hero** | **102.9** | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Gardener** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Hangman** | 85.9 | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Herbalist** | 85.9 | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Lancer** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Leper** | **102.9** | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Locksmith** | **102.9** | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Master Archer** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | **42.9** |
| **Myrmidon** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | **88.9** | 23.4 | 33.4 |
| **Outlander** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Painter** | 85.9 | 125.9 | **89.9** | **164.9** | 72.9 | **88.9** | 23.4 | **42.9** |
| **Paladin Commander** | 85.9 | 125.9 | **89.9** | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Pirate** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Roofer** | 85.9 | **152.9** | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Skirmisher** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | **88.9** | 23.4 | 33.4 |
| **Surgeon** | 85.9 | 125.9 | **89.9** | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Torturer** | **102.9** | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Town Watchman** | 85.9 | 125.9 | 65.9 | 145.9 | **89.9** | **88.9** | 23.4 | **42.9** |

---

## Holistic Endgame Bro Comparison (Vanilla vs Balanced Backgrounds)

Unlike the per-stat ceilings above (which assume one stat is leveled all 10 times), the tables below simulate full **30-pick Level 11 builds** (3 attribute picks per level-up across 10 levels, deterministic Monte Carlo with `2,000` recruits per background) comparing **Vanilla** (`V:`) against **Balanced Backgrounds** (`BB:`). Under **Hardened**, add `+5` HP to every HP figure below.

### Holistic Level-1 Stat Budget (All 8 Stats & Net Talent Stars)

| Group | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum | Core-6 Melee | Avg Net ★ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Vanilla Lowborn** *(45 bgs)* | 54.5 | 97.0 | 36.6 | 105.8 | 52.3 | 37.9 | 3.1 | 3.0 | **390.2** | 349.3 | +4.50 |
| **Vanilla Highborn** *(19 bgs)* | 55.0 | 95.4 | 41.1 | 106.0 | 60.3 | 40.6 | 6.2 | 3.5 | **407.9** | 363.8 | +4.50 |
| **BB All Hireables** *(100 bgs)* | 62.1 | 103.8 | 42.2 | 112.7 | 57.8 | 40.9 | 4.2 | 4.1 | **427.7** | 382.8 | +4.70 |
| ├─ **BB 4+2+1** *(Primary + Secondary + Tertiary, 50)* | 60.5 | 103.0 | 42.6 | 109.8 | 59.5 | 40.9 | 5.0 | 3.4 | **424.6** | 380.3 | +4.43 |
| ├─ **BB 4+1+1** *(Primary + 2 Tertiary, 24)* | 63.5 | 95.0 | 35.0 | 117.3 | 60.5 | 37.0 | 4.4 | 4.4 | **417.1** | 375.7 | +4.44 |
| └─ **BB 2+2+1+1** *(2 Secondary + 2 Tertiary, 26)* | 63.8 | 113.6 | 48.2 | 114.2 | 52.0 | 44.4 | 2.5 | 5.3 | **443.9** | 394.2 | +5.42 |

### Battleforged Fat-Neutral 2H *(MAtk×10, MDef×10, remaining 10 picks → Res/HP/Fat)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / HP |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Hedge Knight** *(Highborn)* | 90.4 | 107.5 | 54.7 | 94.5 | 86.3 | 31.7 | **465.1** | 92.0 / 38.6 / 91.4 |
| **V: Oathtaker** *(Highborn)* | 84.6 | 100.2 | 56.0 | 117.6 | 87.3 | 30.8 | **476.6** | 92.0 / 39.1 / 86.1 |
| **V: Farmhand** *(Best Lowborn)* | 82.4 | 110.0 | 52.0 | 105.1 | 74.7 | 24.9 | **449.2** | 80.2 / 32.3 / 83.3 |
| **BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★, HP★)* | 87.7 | 117.0 | 50.8 | 104.9 | 89.9 | 23.4 | **473.7** | 91.7 / 30.0 / 88.6 |
| **BB: Oathtaker / Butcher** *(MAtk★, Res★, HP★)* | 97.6 | 98.9 | 56.6 | 105.0 | 89.9 | 23.3 | **471.3** | 91.6 / 29.7 / 99.1 |
| **BB: Brawler / Gladiator** *(MAtk★, HP★, Ini★)* | 86.9 | 96.2 | 50.6 | 119.1 | 89.9 | 23.5 | **466.2** | 91.9 / 30.1 / 87.5 |
| **BB: Mason / Squire** *(MDef★, Fat★, HP★)* | 87.7 | 117.0 | 50.8 | 105.0 | 72.9 | 34.9 | **468.3** | 77.5 / 39.4 / 88.7 |
| **BB: Bodyguard / Barkeep** *(MDef★, Res★, HP★)* | 97.5 | 99.0 | 56.6 | 105.0 | 72.7 | 34.9 | **465.7** | 77.6 / 39.3 / 97.4 |
| **BB: Thief / Locksmith** *(MDef★, HP★, Ini★)* | 86.8 | 96.4 | 50.6 | 119.0 | 72.8 | 34.9 | **460.6** | 77.5 / 39.6 / 88.0 |
| **BB: Farmhand / Gravedigger** *(Fat★, Res★, HP★, RDef★)* | 100.8 | 117.0 | 56.6 | 105.1 | 72.7 | 23.4 | **475.7** | 77.3 / 29.3 / 100.8 |

### Battleforged Berserker 2H *(MAtk×10, MDef×10, remaining 10 picks → Fat/HP/Res)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / Fat |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Hedge Knight** *(Highborn)* | 79.4 | 125.9 | 49.7 | 94.6 | 86.3 | 31.6 | **467.5** | 91.6 / 39.1 / 128.3 |
| **V: Wildman** *(Lowborn)* | 80.0 | 134.4 | 50.8 | 100.0 | 77.9 | 22.8 | **465.8** | 82.1 / 31.1 / 138.0 |
| **BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★, HP★)* | 77.8 | 133.2 | 46.8 | 104.9 | 89.9 | 23.3 | **476.0** | 92.7 / 29.3 / 135.5 |
| **BB: Fisherman / Raider** *(MAtk★, Fat★, Ini★)* | 68.3 | 130.4 | 46.5 | 119.0 | 89.9 | 23.4 | **477.5** | 92.5 / 29.1 / 133.0 |
| **BB: Mason / Squire** *(MDef★, Fat★, HP★)* | 77.9 | 133.3 | 46.7 | 105.0 | 72.9 | 34.8 | **470.5** | 78.2 / 38.5 / 135.2 |
| **BB: Wildman / Caravan Hand** *(Fat★, Res★, HP★, Ini★)* | 80.8 | 141.5 | 54.0 | 119.0 | 72.9 | 23.5 | **491.6** | 78.1 / 28.4 / 143.2 |

### Nimble Dodge Duelist *(MAtk×10, MDef×10, remaining 10 picks → HP/Ini/Res)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / HP / Ini |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Assassin** *(Highborn)* | 73.5 | 90.0 | 47.4 | 134.6 | 85.7 | 32.7 | **464.0** | 91.3 / 40.5 / 74.5 / 135.2 |
| **V: Gladiator** *(Highborn)* | 81.4 | 95.0 | 45.0 | 111.3 | 86.2 | 31.8 | **450.7** | 91.5 / 39.3 / 82.6 / 113.4 |
| **V: Thief** *(Lowborn)* | 79.6 | 95.0 | 44.8 | 121.8 | 74.6 | 31.8 | **447.6** | 79.6 / 39.6 / 80.2 / 123.5 |
| **BB: Gladiator / Brawler** *(MAtk★, HP★, Ini★)* | 92.7 | 95.1 | 43.9 | 122.4 | 89.9 | 23.4 | **467.4** | 92.1 / 29.6 / 93.7 / 122.7 |
| **BB: Assassin / Swordmaster** *(MAtk★, Ini★, RDef★)* | 75.0 | 95.1 | 44.4 | 127.4 | 89.8 | 23.5 | **455.2** | 92.2 / 29.4 / 76.4 / 128.7 |
| **BB: Adv. Noble / Surgeon** *(MAtk★, Res★, Ini★)* | 79.5 | 94.9 | 54.0 | 133.3 | 89.9 | 23.4 | **475.1** | 91.8 / 29.6 / 80.1 / 134.3 |
| **BB: Thief / Locksmith** *(MDef★, HP★, Ini★)* | 92.6 | 94.9 | 43.8 | 122.5 | 72.9 | 34.9 | **461.6** | 79.0 / 38.7 / 93.2 / 123.0 |
| **BB: Peddler / Deserter** *(MDef★, Ini★, RDef★)* | 75.1 | 95.0 | 44.3 | 127.5 | 72.9 | 35.0 | **449.7** | 77.6 / 39.9 / 75.7 / 128.9 |

### Non-`MAtk+MDef` Specialists *(Archers, Hybrids, Bannermen, Megatanks)*

| Archetype & Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Archer — V: Hunter** *(Highborn)* | 79.6 | 124.3 | 46.1 | 116.2 | 51.9 | 88.4 | 2.5 | 14.4 | **523.4** |
| **Archer — V: Poacher** *(Lowborn)* | 78.7 | 121.3 | 45.5 | 113.8 | 52.9 | 80.9 | 2.5 | 11.6 | **507.2** |
| **Archer — BB: Hunter / Poacher** *(Fat★, RAtk★, Ini★, RDef★)* | 78.5 | 129.0 | 46.2 | 132.1 | 52.0 | 89.0 | 2.5 | 23.8 | **553.1** |
| **Archer — BB: Tailor / Beast Slayer** *(Fat★, RAtk★, HP★, Ini★)* | 86.3 | 130.6 | 46.3 | 140.1 | 52.1 | 88.8 | 2.5 | 15.9 | **562.6** |
| **Archer — BB: Witchhunter / Anatomist** *(Res★, RAtk★, HP★, RDef★)* | 86.1 | 120.2 | 54.0 | 114.0 | 52.0 | 88.9 | 2.5 | 28.3 | **546.0** |
| **Archer — BB: Bowyer** *(Res★, RAtk★, HP★, Ini★)* | 86.1 | 120.5 | 54.0 | 137.2 | 52.0 | 88.9 | 2.5 | 16.2 | **557.3** |
| **Hybrid — V: Sellsword** *(Highborn)* | 72.6 | 104.3 | 45.6 | 104.9 | 86.5 | 80.8 | 13.9 | 8.9 | **517.5** |
| **Hybrid — BB: Militia / Sellsword** *(MAtk★, RAtk★, HP★)* | 80.0 | 104.4 | 45.0 | 105.0 | 89.9 | 88.9 | 7.1 | 2.5 | **522.7** |
| **Hybrid — BB: Juggler / Nomad (Ranged)** *(MDef★, RAtk★, Ini★)* | 70.3 | 102.3 | 43.2 | 119.0 | 72.8 | 88.8 | 15.2 | 2.4 | **514.1** |
| **Banner — V: Adv. Noble** *(Highborn)* | 69.8 | 118.1 | 85.3 | 105.0 | 84.9 | 37.0 | 10.4 | -5.0 | **505.5** |
| **Banner — V: Cultist** *(Lowborn)* | 69.7 | 118.8 | 80.2 | 105.1 | 74.7 | 37.0 | 3.8 | 2.5 | **491.7** |
| **Banner — BB: Oathtaker / Butcher** *(MAtk★, Res★, HP★)* | 82.2 | 115.3 | 89.9 | 105.0 | 89.9 | 37.0 | 3.5 | 2.4 | **525.2** |
| **Banner — BB: Adv. Noble / Surgeon** *(MAtk★, Res★, Ini★)* | 68.4 | 116.1 | 89.9 | 119.0 | 89.8 | 37.1 | 3.6 | 2.5 | **526.3** |
| **Banner — BB: Cultist / Monk** *(Fat★, Res★, HP★, RDef★)* | 85.0 | 129.9 | 90.0 | 105.1 | 73.0 | 36.9 | 7.8 | 7.0 | **534.7** |
| **Tank — V: Hedge Knight** *(Highborn)* | 97.1 | 130.8 | 62.1 | 94.6 | 62.5 | 36.9 | 31.8 | 2.5 | **518.2** |
| **Tank — V: Thief** *(Lowborn)* | 83.7 | 120.3 | 56.1 | 116.0 | 52.1 | 37.0 | 31.9 | 9.0 | **506.0** |
| **Tank — BB: Mason / Squire** *(MDef★, Fat★, HP★)* | 101.3 | 135.4 | 55.1 | 105.0 | 52.0 | 36.9 | 34.9 | 2.5 | **523.0** |
| **Tank — BB: Bodyguard / Barkeep** *(MDef★, Res★, HP★)* | 101.3 | 118.0 | 69.4 | 105.0 | 52.1 | 37.0 | 34.9 | 2.5 | **520.1** |
| **Tank — BB: Thief / Locksmith** *(MDef★, HP★, Ini★)* | 100.2 | 117.5 | 50.9 | 119.0 | 52.0 | 37.0 | 34.9 | 2.5 | **514.1** |
| **Tank — BB: Farmhand / Gravedigger** *(Fat★, Res★, HP★, RDef★)* | 101.2 | 143.2 | 67.9 | 105.1 | 52.0 | 37.0 | 23.5 | 7.0 | **536.8** |
