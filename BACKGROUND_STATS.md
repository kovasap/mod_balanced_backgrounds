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

### Signature + Random Completion Rules

Every background defines **1 or 2 Guaranteed ("Signature") Favored Stats** (visible on the Hiring Screen), and each individual recruit then **randomly completes** their remaining points (uniformly) into one of the **33 maximal valid 6- or 7-point profiles** across three stat tiers:

- **Primary stats (`4 points` each)**: **Melee Skill (`MAtk`)**, **Melee Defense (`MDef`)** *(max 1)*
- **Secondary stats (`2 points` each)**: **Fatigue (`Fat`)**, **Resolve (`Res`)**, **Ranged Skill (`RAtk`)** *(max 2)*
- **Tertiary stats (`1 point` each)**: **Hitpoints (`HP`)**, **Initiative (`Ini`)**, **Ranged Defense (`RDef`)** *(max 2)*

Strict constraints enforced across every recruit:
- **Max budget of `7` points** and **no full stat tier** (never both Primaries, all 3 Secondaries, or all 3 Tertiaries).
- Every recruit rolls into one of the **33 maximal profiles** (`18` of `4+2+1 = 7`, `6` of `4+1+1 = 6`, or `9` of `2+2+1+1 = 6`).
- **Never disfavor stats** — no negative base ranges or red `X`/`XX` penalties.
- **Never highly favor stats** — favored stats receive `★` (`+1` guaranteed star + tight Favored base range); no `★★` guarantees.
- **Highborn parity** — every Highborn background shares its exact 1- or 2-stat signature with at least one Lowborn background; Highborn are distinguished solely by starting with `+3` to `+6` extra level-ups and starting gear.

### Legend & Mechanics

- **`★` (Signature Favored)**: Guaranteed on every recruit of this background (tight Favored base roll + `★` star), visible before hiring.
- **`+Rnd (Builds)`**: Number of additional favored stats rolled randomly on hire (hidden until hired) and total possible 6–7 pt maximal builds for this signature.
- **Random Bonus Stars**: On top of the recruit's 3–4 rolled favored stats, every brother rolls **1** additional random attribute (with a **10%** chance for **2**) for `+1` (70%) or `+2` (30%) bonus stars (capped at `★★★`).
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats.
- **Hiring Cost Scaling (by effective `BrosHired` in run)**: #1: 400c, #2: 400c, #3: 400c, #4: 550c, #5: 750c, #6: 1,000c, #7: 1,300c, #8: 1,700c, #9: 2,200c, #10: 2,850c, #11: 3,700c, #12: 4,800c, #13: 6,200c, #14: 8,000c *(first 3 hires stay flat at 400c on a 3-bro origin, auto-offset by starting roster size so all non-Militia origins reach a 6-bro core at 400c; plus Highborn pending level surcharge and 20%-discounted gear; whenever a brother of Level 4+ dies permanently or is dismissed, `BrosHired` decreases by `1`)*. All brothers share the same level-scaled daily wage curve (`8c/day` at L1 → `46c/day` at L11 via `1.19×/level`, between Vanilla Lowborn ~21c and Highborn ~62c).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's signature automatically.

---

## All 35 Guaranteed 1- & 2-Stat Signatures (Hireable Distribution)

| Guaranteed Signature | Shape (Pts) | +Rnd (Builds) | Primary % | Count | Hireable Backgrounds *(**bold** = Highborn / Extra Lvls)* |
| :--- | :---: | :---: | :---: | :---: | :--- |
| MAtk★, Fat★ | `4+2` (`6`) | `+1` (3) | 100% | 5 | Blacksmith, Lumberjack, Miner, **Berserker**, **Hedge Knight** |
| MAtk★, Res★ | `4+2` (`6`) | `+1` (3) | 100% | 6 | Butcher *(+ Southern)*, Carpenter, Flagellant, **Executioner *(+ Southern)***, **Folk Hero**, **Oathtaker** |
| MAtk★, RAtk★ | `4+2` (`6`) | `+1` (3) | 100% | 6 | Falconer, Militia, Skirmisher, **Bounty Hunter**, **Myrmidon**, **Sellsword** |
| MDef★, Fat★ | `4+2` (`6`) | `+1` (3) | 100% | 4 | Cobbler, Mason, Miller, **Squire** |
| MDef★, Res★ | `4+2` (`6`) | `+1` (3) | 100% | 4 | Barkeep, Eunuch *(+ Southern)*, Leper, **Bodyguard** |
| MDef★, RAtk★ | `4+2` (`6`) | `+1` (3) | 100% | 4 | Atilliator, Shepherd *(+ Southern)*, **Arbalester**, **Nomad (Ranged)** |
| MAtk★, HP★ | `4+1` (`5`) | `+1` (5) | 100% | 7 | Brawler, Indebted (Standard), Torturer, **Barbarian**, **Champion**, **Gladiator**, **Pirate** |
| MAtk★, Ini★ | `4+1` (`5`) | `+1` (5) | 100% | 6 | Con Artist, Killer on the Run, **Assassin *(+ Southern)***, **Disowned Noble**, **Lancer**, **Swordmaster** |
| MAtk★, RDef★ | `4+1` (`5`) | `+1` (5) | 100% | 5 | Graverobber, Hangman, Manhunter, **Paladin Commander**, **Retired Soldier** |
| MDef★, HP★ | `4+1` (`5`) | `+1` (5) | 100% | 2 | Vagabond, **Nomad (Melee)** |
| MDef★, Ini★ | `4+1` (`5`) | `+1` (5) | 100% | 3 | Locksmith, Roofer, Thief *(+ Southern)* |
| MDef★, RDef★ | `4+1` (`5`) | `+1` (5) | 100% | 2 | Deserter, Town Watchman |
| Fat★, Res★ | `2+2` (`4`) | `+2` (3) | 0% | 4 | Cultist, Druid, Minstrel, Monk |
| Fat★, RAtk★ | `2+2` (`4`) | `+2` (3) | 0% | 4 | Fletcher, Poacher, **Hunter**, **Master Archer** |
| Res★, RAtk★ | `2+2` (`4`) | `+2` (3) | 0% | 3 | Anatomist, Bowyer, **Witchhunter** |
| Fat★, HP★ | `2+1` (`3`) | `+1–2` (6) | 33% | 5 | Caravan Hand *(+ Southern)*, Farmhand, Indebted (Northern), Indebted (Southern), Wildman |
| Fat★, Ini★ | `2+1` (`3`) | `+1–2` (6) | 33% | 1 | Messenger |
| Fat★, RDef★ | `2+1` (`3`) | `+1–2` (6) | 33% | 1 | Refugee |
| Res★, HP★ | `2+1` (`3`) | `+1–2` (6) | 33% | 1 | Gravedigger |
| Res★, Ini★ | `2+1` (`3`) | `+1–2` (6) | 33% | 2 | Gambler *(+ Southern)*, Surgeon |
| Res★, RDef★ | `2+1` (`3`) | `+1–2` (6) | 33% | 2 | Cartographer, Herbalist |
| RAtk★, HP★ | `2+1` (`3`) | `+1–2` (6) | 33% | 2 | Houndmaster, **Beast Slayer** |
| RAtk★, Ini★ | `2+1` (`3`) | `+1–2` (6) | 33% | 2 | Juggler *(+ Southern)*, Painter |
| RAtk★, RDef★ | `2+1` (`3`) | `+1–2` (6) | 33% | 1 | Ratcatcher |
| HP★, Ini★ | `1+1` (`2`) | `+1–2` (5) | 40% | 2 | Cook, Pimp |
| HP★, RDef★ | `1+1` (`2`) | `+1–2` (5) | 40% | 2 | Drifter, Gardener |
| Ini★, RDef★ | `1+1` (`2`) | `+1–2` (5) | 40% | 1 | Cripple *(+ Southern)* |
| MAtk★ | `4` (`4`) | `+2` (12) | 100% | 6 | Dissenter, Fisherman *(+ Southern)*, **Adventurous Noble**, **Bastard**, **Outlander**, **Raider** |
| MDef★ | `4` (`4`) | `+2` (12) | 100% | 1 | Peddler *(+ Southern)* |
| Fat★ | `2` (`2`) | `+2–3` (12) | 50% | 1 | Apprentice |
| Res★ | `2` (`2`) | `+2–3` (12) | 50% | 1 | Historian *(+ Southern)* |
| RAtk★ | `2` (`2`) | `+2–3` (12) | 50% | 1 | Tailor *(+ Southern)* |
| HP★ | `1` (`1`) | `+2–3` (16) | 62% | 1 | Daytaler *(+ Southern)* |
| Ini★ | `1` (`1`) | `+2–3` (16) | 62% | 1 | Servant *(+ Southern)* |
| RDef★ | `1` (`1`) | `+2–3` (16) | 62% | 1 | Beggar *(+ Southern)* |

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Sig Pts | +Rnd (Builds) | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Adventurous Noble** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | +4-+5 | Dashing noble swordsman open to any frontline fighting style |
| **Anatomist** |  |  | ★ |  |  | ★ |  |  | 4 | +2 (3) | 0 | Fearless, clinical scholar steady under dark magic and ranged fire |
| **Apprentice** |  | ★ |  |  |  |  |  |  | 2 | +2–3 (12) | 0 | Eager, tireless trainee ready to grow into any company role |
| **Assassin *(+ Southern)*** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +4-+5 | Lightning-fast shadow killer striking before foes can react |
| **Barbarian** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | +3-+4 | Tough-as-nails northern scrapper thriving in brutal brawls |
| **Bastard** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | +3-+4 | Aggressive household fighter trained in lethal weaponwork |
| **Beast Slayer** | ★ |  |  |  |  | ★ |  |  | 3 | +1–2 (6) | +3-+4 | Hardy monster-tracker steady with bow, net, or hybrid gear |
| **Beggar *(+ Southern)*** |  |  |  |  |  |  |  | ★ | 1 | +2–3 (16) | 0 | Low-profile street survivor — pure wildcard with 16 possible paths |
| **Bowyer** |  |  | ★ |  |  | ★ |  |  | 4 | +2 (3) | 0 | Steady-nerved bow-maker built for calm, accurate ranged volleys |
| **Brawler** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | 0 | Tough-as-nails tavern scrapper thriving in brutal brawls |
| **Butcher *(+ Southern)*** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | 0 | Cold-blooded chopper completely unfazed by gore and carnage |
| **Caravan Hand *(+ Southern)*** | ★ | ★ |  |  |  |  |  |  | 3 | +1–2 (6) | 0 | Sturdy road escort used to long marches and heavy packs |
| **Cripple *(+ Southern)*** |  |  |  | ★ |  |  |  | ★ | 2 | +1–2 (5) | 0 | Wiry, low-profile survivor relying on quick reflexes and cover |
| **Cultist** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Fanatical, tireless Davkul devotee — pure non-Primary utility/banner |
| **Daytaler *(+ Southern)*** | ★ |  |  |  |  |  |  |  | 1 | +2–3 (16) | 0 | Hearty everyday commoner — ultimate 16-build blank-slate wildcard |
| **Deserter** |  |  |  |  |  |  | ★ | ★ | 5 | +1 (5) | +0-+1 | Cautious former soldier skilled at surviving blades and arrows alike |
| **Disowned Noble** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +3-+4 | Slick noble bladesman favoring quick footwork and sharp strikes |
| **Eunuch *(+ Southern)*** |  |  | ★ |  |  |  | ★ |  | 6 | +1 (3) | 0 | Composed palace guard standing firm under pressure |
| **Executioner *(+ Southern)*** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | +3-+4 | Cold-blooded headsman completely unfazed by gore and carnage |
| **Farmhand** | ★ | ★ |  |  |  |  |  |  | 3 | +1–2 (6) | 0 | Tireless, burly field laborer built for heavy loads and long fights |
| **Fisherman *(+ Southern)*** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | 0 | Hard-working coastal fighter handy with nets, spears, or heavy arms |
| **Flagellant** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | 0 | Fanatical zealot driven forward by iron faith and fury |
| **Gambler *(+ Southern)*** |  |  | ★ | ★ |  |  |  |  | 3 | +1–2 (6) | 0 | Quick-witted risk-taker with cool nerves and snappy timing |
| **Gladiator** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | +4-+5 | Arena-hardened duelist built for lethal, high-grit exchanges |
| **Gravedigger** | ★ |  | ★ |  |  |  |  |  | 3 | +1–2 (6) | 0 | Stoic, sturdy laborer unfazed by the dead and rough labor |
| **Graverobber** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | 0 | Wiry tomb raider fighting dirty while keeping low under fire |
| **Hedge Knight** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | +4-+5 | Heavy-handed powerhouse swinging massive weapons in full plate |
| **Historian *(+ Southern)*** |  |  | ★ |  |  |  |  |  | 2 | +2–3 (12) | 0 | Composed scholar open to banner, support, or tactical hybrid roles |
| **Houndmaster** | ★ |  |  |  |  | ★ |  |  | 3 | +1–2 (6) | 0 | Hardy pack-handler steady at range or backing up the line |
| **Hunter** |  | ★ |  |  |  | ★ |  |  | 4 | +2 (3) | +3-+4 | Dead-eye woodsman built for sustained volleys and long hunts |
| **Indebted (Northern)** | ★ | ★ |  |  |  |  |  |  | 3 | +1–2 (6) | 0 | Hardy, tireless northern captive forged in harsh wilds |
| **Indebted (Southern)** | ★ | ★ |  |  |  |  |  |  | 3 | +1–2 (6) | 0 | Enduring, hardy southern captive hardened by scorching toil |
| **Indebted (Standard)** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | 0 | Pit-hardened fighter relying on grit and lethal melee strikes |
| **Juggler *(+ Southern)*** |  |  |  | ★ |  | ★ |  |  | 3 | +1–2 (6) | 0 | Nimble entertainer with quick hands for support, throws, or skirmishing |
| **Killer on the Run** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | 0 | Lightning-fast killer striking first from the shadows |
| **Lumberjack** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | 0 | Heavy-handed woodsman swinging massive axes without tiring |
| **Manhunter** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | 0 | Hardened captor pushing through ranged fire to run down targets |
| **Mason** |  | ★ |  |  |  |  | ★ |  | 6 | +1 (3) | 0 | Rock-solid stoneworker holding the line in heavy gear |
| **Messenger** |  | ★ |  | ★ |  |  |  |  | 3 | +1–2 (6) | 0 | Tireless long-distance runner built for speed and flanking |
| **Militia** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +0-+1 | Versatile town levy drilled in melee linework and ranged fire |
| **Miller** |  | ★ |  |  |  |  | ★ |  | 6 | +1 (3) | 0 | Broad-shouldered flour-hauler holding firm through long brawls |
| **Miner** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | 0 | Hard-muscled pickaxe digger swinging heavy blows all day |
| **Minstrel** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Tireless, poised performer — pure non-Primary musician/banner/support |
| **Monk** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Serene, steadfast ascetic — pure non-Primary banner/support specialist |
| **Nomad (Melee)** | ★ |  |  |  |  |  | ★ |  | 5 | +1 (5) | +3-+4 | Wiry, resilient desert wanderer built to survive tough melees |
| **Nomad (Ranged)** |  |  |  |  |  | ★ | ★ |  | 6 | +1 (3) | +3-+4 | Desert skirmisher weaving past blows while loosing accurate throws |
| **Oathtaker** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | +4-+5 | Oathbound zealot driven forward by iron faith and martial skill |
| **Peddler *(+ Southern)*** |  |  |  |  |  |  | ★ |  | 4 | +2 (12) | 0 | Slippery merchant with a knack for staying alive in any role |
| **Pimp** | ★ |  |  | ★ |  |  |  |  | 2 | +1–2 (5) | 0 | Scrappy, quick-footed street operator adaptable to support or nimble fights |
| **Poacher** |  | ★ |  |  |  | ★ |  |  | 4 | +2 (3) | 0 | Enduring woodsman built for sustained archery and throwing |
| **Raider** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | +3-+4 | Fierce coastal reaver dangerous with any frontline weapon |
| **Ratcatcher** |  |  |  |  |  | ★ |  | ★ | 3 | +1–2 (6) | 0 | Evasive sewer hunter snapping steady shots from cover |
| **Refugee** |  | ★ |  |  |  |  |  | ★ | 3 | +1–2 (6) | 0 | Hardened runaway used to long marches and ducking stray arrows |
| **Retired Soldier** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | +3-+4 | Drilled line veteran marching steadily through enemy volleys |
| **Sellsword** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +4-+5 | Versatile mercenary veteran skilled with blade, polearm, and crossbow |
| **Servant *(+ Southern)*** |  |  |  | ★ |  |  |  |  | 1 | +2–3 (16) | 0 | Nimble, attentive household hand — open 16-build agile wildcard |
| **Shepherd *(+ Southern)*** |  |  |  |  |  | ★ | ★ |  | 6 | +1 (3) | 0 | Watchful hill-walking herder defending the flock with sling and crook |
| **Squire** |  | ★ |  |  |  |  | ★ |  | 6 | +1 (3) | +3-+4 | Noble trainee drilled in shieldwork and wearing heavy plate |
| **Swordmaster** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +4-+5 | Peerless swift bladesman reading openings before foes move |
| **Tailor *(+ Southern)*** |  |  |  |  |  | ★ |  |  | 2 | +2–3 (12) | 0 | Steady-handed craftsperson — open ranged, hybrid, or utility wildcard |
| **Thief *(+ Southern)*** |  |  |  | ★ |  |  | ★ |  | 5 | +1 (5) | 0 | Slippery cutpurse weaving effortlessly through close melee |
| **Vagabond** | ★ |  |  |  |  |  | ★ |  | 5 | +1 (5) | 0 | Hardy road wanderer built tough to weather rough ambushes |
| **Wildman** | ★ | ★ |  |  |  |  |  |  | 3 | +1–2 (6) | +0-+1 | Untamed powerhouse of monstrous stamina and raw physical vigor |
| **Witchhunter** |  |  | ★ |  |  | ★ |  |  | 4 | +2 (3) | +3-+4 | Fearless, clinical hunter of horrors steady with crossbow and bolt |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Sig Pts | +Rnd (Builds) | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Belly Dancer** | ★ |  |  | ★ |  |  |  |  | 2 | +1–2 (5) | 0 | Graceful, agile performer — nimble utility/entertainer or swift duelist |
| **Companion (1H / Southern)** |  | ★ |  |  |  |  | ★ |  | 6 | +1 (3) | 0 | Dependable shield-bearing veteran built to hold the line |
| **Companion (2H / Southern)** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | 0 | Stout frontline companion swinging heavy two-handed weapons |
| **Companion (Ranged / Southern)** |  | ★ |  |  |  | ★ |  |  | 4 | +2 (3) | 0 | Quick-eyed ranged companion built for sustained volleys |
| **Converted Crusader** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | +4-+5 | Shattered, unyielding crusader marching relentlessly through fire |
| **Converted Cultist** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Newly indoctrinated zealot forged in endurance and unshakable faith |
| **Crusader** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | +8 | Holy knight of towering faith and relentless frontline strikes |
| **Gladiator (Old)** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | +2 | Aging pit fighter relying on hard strikes and battle grit |
| **Gladiator (Origin)** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | 0 | Flashy arena fighter built for gritty close-quarters duels |
| **King's Guard** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | 0 | Elite royal bodyguard forged for heavy armor and massive weapons |
| **Lindwurm Slayer** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +3-+4 | Daring dragon-hunter versatile across melee and ranged arms |
| **Monk Turned Flagellant** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Broken ascetic channeling faith into raw stamina and resolve |
| **Oathtaker (Old / Origin)** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | 0 | Aging oathbound zealot driven by iron faith and martial conviction |
| **Orc Slayer** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | +8 | Grim greenskin-hunter built for fearless frontline slugfests |
| **Pacified Flagellant** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | 0 | Calmed penitent retaining iron willpower and endless stamina |
| **Regent in Absentia** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | 0 | Commanding noble officer with crisp martial training |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Sig Pts | +Rnd (Builds) | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Old Swordmaster** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +2 | Aging master duelist with sharp timing and technique |
| **Renowned Swordmaster** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +4-+5 | Legendary swift duelist of unmatched blade artistry |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Sig Pts | +Rnd (Builds) | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Arbalester** |  |  |  |  |  | ★ | ★ |  | 6 | +1 (3) | +3-+4 | Disciplined pavise crossbowman trading shots behind heavy cover |
| **Atilliator** |  |  |  |  |  | ★ | ★ |  | 6 | +1 (3) | 0 | Disciplined pavise crossbowman trading shots behind heavy cover |
| **Barkeep** |  |  | ★ |  |  |  | ★ |  | 6 | +1 (3) | 0 | Cool-headed tavern protector built to weather brawls and hold the door |
| **Berserker** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | +3-+4 | Raw-strength powerhouse swinging heavy weapons relentlessly |
| **Blacksmith** |  | ★ |  |  | ★ |  |  |  | 6 | +1 (3) | 0 | Raw-strength smith swinging heavy hammers without tiring |
| **Bodyguard** |  |  | ★ |  |  |  | ★ |  | 6 | +1 (3) | +3-+4 | Composed hired protector holding the line without flinching |
| **Bounty Hunter** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +3-+4 | Versatile hunter-tracker lethal up close or at range |
| **Carpenter** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | 0 | Stout-hearted tradesman stepping boldly into melee |
| **Cartographer** |  |  | ★ |  |  |  |  | ★ | 3 | +1–2 (6) | 0 | Keen-eyed scout reading terrain to stay calm and avoid enemy fire |
| **Champion** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | +5-+6 | Towering melee brute dominating close-quarters exchanges |
| **Cobbler** |  | ★ |  |  |  |  | ★ |  | 6 | +1 (3) | 0 | Tireless tradesman steady on their feet in prolonged defense |
| **Con Artist** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | 0 | Aggressive quick-striker lunging first with ruthless timing |
| **Cook** | ★ |  |  | ★ |  |  |  |  | 2 | +1–2 (5) | 0 | Hearty, quick-handed camp cook adaptable to any company role |
| **Dissenter** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | 0 | Bold, defiant rebel dangerous in any frontline build |
| **Drifter** | ★ |  |  |  |  |  |  | ★ | 2 | +1–2 (5) | 0 | Hardy road drifter skilled at surviving rough ambushes and fire |
| **Druid** |  | ★ | ★ |  |  |  |  |  | 4 | +2 (3) | +0-+1 | Wilderness mystic of deep stamina and unshakable spirit |
| **Falconer** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | 0 | Versatile hunter-tracker lethal up close or at range |
| **Fletcher** |  | ★ |  |  |  | ★ |  |  | 4 | +2 (3) | 0 | Dedicated bowyer-archer built for sustained longbow volleys |
| **Folk Hero** |  |  | ★ |  | ★ |  |  |  | 6 | +1 (3) | +5-+6 | Stout-hearted commoner champion charging fearlessly into melee |
| **Gardener** | ★ |  |  |  |  |  |  | ★ | 2 | +1–2 (5) | 0 | Hardy outdoor tender used to rough weather and taking cover |
| **Hangman** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | 0 | Grim, cold-eyed authority advancing steadily under fire |
| **Herbalist** |  |  | ★ |  |  |  |  | ★ | 3 | +1–2 (6) | 0 | Composed wilderness gatherer calm and evasive under ambush |
| **Lancer** |  |  |  | ★ | ★ |  |  |  | 5 | +1 (5) | +3-+4 | Aggressive quick-striker lunging first with ruthless accuracy |
| **Leper** |  |  | ★ |  |  |  | ★ |  | 6 | +1 (3) | 0 | Numb, fearless outcast shrugging off blows and panic |
| **Locksmith** |  |  |  | ★ |  |  | ★ |  | 5 | +1 (5) | 0 | Deft, quick-fingered craftsman slipping past grabs |
| **Master Archer** |  | ★ |  |  |  | ★ |  |  | 4 | +2 (3) | +4-+5 | Peerless longbow specialist loosing relentless volleys |
| **Myrmidon** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +3-+4 | Versatile spear-and-javelin skirmisher dangerous at any range |
| **Outlander** |  |  |  |  | ★ |  |  |  | 4 | +2 (12) | +3-+4 | Bold, defiant fighter adaptable to any frontline weapon |
| **Painter** |  |  |  | ★ |  | ★ |  |  | 3 | +1–2 (6) | 0 | Keen-eyed, nimble artist with crisp ranged timing |
| **Paladin Commander** |  |  |  |  | ★ |  |  | ★ | 5 | +1 (5) | +5-+6 | Grim, battle-hardened commander advancing steadily under fire |
| **Pirate** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | +3-+4 | Hard-bitten sea raider thriving in bloody close quarters |
| **Roofer** |  |  |  | ★ |  |  | ★ |  | 5 | +1 (5) | 0 | Sure-footed acrobat with uncanny balance and reflexes |
| **Skirmisher** |  |  |  |  | ★ | ★ |  |  | 6 | +1 (3) | +0-+1 | Versatile spear-and-javelin skirmisher dangerous at any range |
| **Surgeon** |  |  | ★ | ★ |  |  |  |  | 3 | +1–2 (6) | 0 | Cool-headed battlefield sawbones with swift, steady hands |
| **Torturer** | ★ |  |  |  | ★ |  |  |  | 5 | +1 (5) | 0 | Towering melee brute dominating close-quarters exchanges |
| **Town Watchman** |  |  |  |  |  |  | ★ | ★ | 5 | +1 (5) | 0 | City guard drilled in holding the line under blades and bolts |

---

## Expected Average Level 11 Stats (Leveled Every Time)

Each value below is the **expected average Level 11 stat** for a newly recruited brother assuming that attribute is leveled on all **10** level-ups (`L1 → L11`), averaged uniformly across all 6–7 pt maximal completions of the background's signature (excluding traits/gear/perks, **including** expected random bonus talent stars). **Bold** values mark the background's guaranteed signature (`★`) stats. Under **Hardened**, add `+5` to HP.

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
| **Adventurous Noble** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Anatomist** | 97.2 | 125.9 | **89.9** | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Apprentice** | 94.4 | **152.9** | 71.9 | 155.4 | 77.1 | 73.1 | 26.3 | 38.1 |
| **Assassin *(+ Southern)*** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Barbarian** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Bastard** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Beast Slayer** | **102.9** | 134.9 | 73.9 | 152.2 | 75.7 | **88.9** | 25.3 | 36.6 |
| **Beggar *(+ Southern)*** | 91.2 | 136.0 | 74.9 | 151.8 | 78.2 | 75.8 | 27.0 | **42.9** |
| **Bowyer** | 97.2 | 125.9 | **89.9** | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Brawler** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Butcher *(+ Southern)*** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Caravan Hand *(+ Southern)*** | **102.9** | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Cripple *(+ Southern)*** | 85.9 | 136.7 | 75.5 | **164.9** | 76.3 | 76.3 | 25.7 | **42.9** |
| **Cultist** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Daytaler *(+ Southern)*** | **102.9** | 136.0 | 74.9 | 151.8 | 78.2 | 75.8 | 27.0 | 36.4 |
| **Deserter** | 89.3 | 131.3 | 70.7 | 149.7 | 72.9 | 72.1 | **34.9** | **42.9** |
| **Disowned Noble** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Eunuch *(+ Southern)*** | 91.6 | 125.9 | **89.9** | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Executioner *(+ Southern)*** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Farmhand** | **102.9** | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Fisherman *(+ Southern)*** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Flagellant** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Gambler *(+ Southern)*** | 91.6 | 134.9 | **89.9** | **164.9** | 75.7 | 74.9 | 25.3 | 36.6 |
| **Gladiator** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Gravedigger** | **102.9** | 134.9 | **89.9** | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Graverobber** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Hedge Knight** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Historian *(+ Southern)*** | 94.4 | 132.6 | **89.9** | 155.4 | 77.1 | 73.1 | 26.3 | 38.1 |
| **Houndmaster** | **102.9** | 134.9 | 73.9 | 152.2 | 75.7 | **88.9** | 25.3 | 36.6 |
| **Hunter** | 97.2 | **152.9** | 65.9 | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Indebted (Northern)** | **102.9** | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Indebted (Southern)** | **102.9** | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Indebted (Standard)** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Juggler *(+ Southern)*** | 91.6 | 134.9 | 73.9 | **164.9** | 75.7 | **88.9** | 25.3 | 36.6 |
| **Killer on the Run** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Lumberjack** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Manhunter** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Mason** | 91.6 | **152.9** | 65.9 | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Messenger** | 91.6 | **152.9** | 73.9 | **164.9** | 75.7 | 74.9 | 25.3 | 36.6 |
| **Militia** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Miller** | 91.6 | **152.9** | 65.9 | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Miner** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Minstrel** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Monk** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Nomad (Melee)** | **102.9** | 131.3 | 70.7 | 149.7 | 72.9 | 72.1 | **34.9** | 35.3 |
| **Nomad (Ranged)** | 91.6 | 125.9 | 65.9 | 152.2 | 72.9 | **88.9** | **34.9** | 36.6 |
| **Oathtaker** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Peddler *(+ Southern)*** | 93.0 | 132.6 | 71.9 | 153.8 | 72.9 | 73.1 | **34.9** | 37.4 |
| **Pimp** | **102.9** | 136.7 | 75.5 | **164.9** | 76.3 | 76.3 | 25.7 | 33.4 |
| **Poacher** | 97.2 | **152.9** | 65.9 | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Raider** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Ratcatcher** | 91.6 | 134.9 | 73.9 | 152.2 | 75.7 | **88.9** | 25.3 | **42.9** |
| **Refugee** | 91.6 | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | **42.9** |
| **Retired Soldier** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Sellsword** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Servant *(+ Southern)*** | 91.2 | 136.0 | 74.9 | **164.9** | 78.2 | 75.8 | 27.0 | 36.4 |
| **Shepherd *(+ Southern)*** | 91.6 | 125.9 | 65.9 | 152.2 | 72.9 | **88.9** | **34.9** | 36.6 |
| **Squire** | 91.6 | **152.9** | 65.9 | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Swordmaster** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Tailor *(+ Southern)*** | 94.4 | 132.6 | 71.9 | 155.4 | 77.1 | **88.9** | 26.3 | 38.1 |
| **Thief *(+ Southern)*** | 89.3 | 131.3 | 70.7 | **164.9** | 72.9 | 72.1 | **34.9** | 35.3 |
| **Vagabond** | **102.9** | 131.3 | 70.7 | 149.7 | 72.9 | 72.1 | **34.9** | 35.3 |
| **Wildman** | **102.9** | **152.9** | 73.9 | 152.2 | 75.7 | 74.9 | 25.3 | 36.6 |
| **Witchhunter** | 97.2 | 125.9 | **89.9** | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |

### Vanilla Event & Origin Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | **102.9** | 136.7 | 75.5 | **164.9** | 76.3 | 76.3 | 25.7 | 33.4 |
| **Companion (1H / Southern)** | 91.6 | **152.9** | 65.9 | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Companion (2H / Southern)** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Companion (Ranged / Southern)** | 97.2 | **152.9** | 65.9 | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Converted Crusader** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Converted Cultist** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Crusader** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Gladiator (Old)** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Gladiator (Origin)** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **King's Guard** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Lindwurm Slayer** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Monk Turned Flagellant** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Oathtaker (Old / Origin)** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Orc Slayer** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Pacified Flagellant** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Regent in Absentia** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |

### Reforged Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Renowned Swordmaster** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |

### More Backgrounds & Events (XBE) Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Arbalester** | 91.6 | 125.9 | 65.9 | 152.2 | 72.9 | **88.9** | **34.9** | 36.6 |
| **Atilliator** | 91.6 | 125.9 | 65.9 | 152.2 | 72.9 | **88.9** | **34.9** | 36.6 |
| **Barkeep** | 91.6 | 125.9 | **89.9** | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Berserker** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Blacksmith** | 91.6 | **152.9** | 65.9 | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Bodyguard** | 91.6 | 125.9 | **89.9** | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Bounty Hunter** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Carpenter** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Cartographer** | 91.6 | 134.9 | **89.9** | 152.2 | 75.7 | 74.9 | 25.3 | **42.9** |
| **Champion** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Cobbler** | 91.6 | **152.9** | 65.9 | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Con Artist** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Cook** | **102.9** | 136.7 | 75.5 | **164.9** | 76.3 | 76.3 | 25.7 | 33.4 |
| **Dissenter** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Drifter** | **102.9** | 136.7 | 75.5 | 145.9 | 76.3 | 76.3 | 25.7 | **42.9** |
| **Druid** | 97.2 | **152.9** | **89.9** | 158.6 | 72.9 | 67.9 | 23.4 | 39.7 |
| **Falconer** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Fletcher** | 97.2 | **152.9** | 65.9 | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Folk Hero** | 91.6 | 125.9 | **89.9** | 152.2 | **89.9** | 67.9 | 23.4 | 36.6 |
| **Gardener** | **102.9** | 136.7 | 75.5 | 145.9 | 76.3 | 76.3 | 25.7 | **42.9** |
| **Hangman** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Herbalist** | 91.6 | 134.9 | **89.9** | 152.2 | 75.7 | 74.9 | 25.3 | **42.9** |
| **Lancer** | 89.3 | 131.3 | 70.7 | **164.9** | **89.9** | 72.1 | 23.4 | 35.3 |
| **Leper** | 91.6 | 125.9 | **89.9** | 152.2 | 72.9 | 67.9 | **34.9** | 36.6 |
| **Locksmith** | 89.3 | 131.3 | 70.7 | **164.9** | 72.9 | 72.1 | **34.9** | 35.3 |
| **Master Archer** | 97.2 | **152.9** | 65.9 | 158.6 | 72.9 | **88.9** | 23.4 | 39.7 |
| **Myrmidon** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Outlander** | 93.0 | 132.6 | 71.9 | 153.8 | **89.9** | 73.1 | 23.4 | 37.4 |
| **Painter** | 91.6 | 134.9 | 73.9 | **164.9** | 75.7 | **88.9** | 25.3 | 36.6 |
| **Paladin Commander** | 89.3 | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | **42.9** |
| **Pirate** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Roofer** | 89.3 | 131.3 | 70.7 | **164.9** | 72.9 | 72.1 | **34.9** | 35.3 |
| **Skirmisher** | 91.6 | 125.9 | 65.9 | 152.2 | **89.9** | **88.9** | 23.4 | 36.6 |
| **Surgeon** | 91.6 | 134.9 | **89.9** | **164.9** | 75.7 | 74.9 | 25.3 | 36.6 |
| **Torturer** | **102.9** | 131.3 | 70.7 | 149.7 | **89.9** | 72.1 | 23.4 | 35.3 |
| **Town Watchman** | 89.3 | 131.3 | 70.7 | 149.7 | 72.9 | 72.1 | **34.9** | **42.9** |

---

## Holistic Endgame Bro Comparison (Vanilla vs Balanced Backgrounds)

Unlike the per-stat ceilings above (which assume one stat is leveled all 10 times), the tables below simulate full **30-pick Level 11 builds** (3 attribute picks per level-up across 10 levels, deterministic Monte Carlo with `2,000` recruits per background) comparing **Vanilla** (`V:`) against **Balanced Backgrounds** (`BB:`). Under **Hardened**, add `+5` HP to every HP figure below.

### Holistic Level-1 Stat Budget (All 8 Stats & Net Talent Stars)

| Group | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum | Core-6 Melee | Avg Net ★ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Vanilla Lowborn** *(45 bgs)* | 54.5 | 97.0 | 36.6 | 105.8 | 52.3 | 37.9 | 3.1 | 3.0 | **390.2** | 349.3 | +4.50 |
| **Vanilla Highborn** *(19 bgs)* | 55.0 | 95.4 | 41.1 | 106.0 | 60.3 | 40.6 | 6.2 | 3.5 | **407.9** | 363.8 | +4.50 |
| **BB All Hireables** *(100 bgs)* | 61.0 | 103.5 | 42.1 | 111.6 | 57.6 | 43.0 | 4.2 | 4.5 | **427.5** | 380.0 | +4.71 |
| ├─ **BB `4+2` Sig** *(Primary + Secondary, 29)* | 58.9 | 101.9 | 41.6 | 109.7 | 59.0 | 42.5 | 5.2 | 4.0 | **422.9** | 376.4 | +4.43 |
| ├─ **BB `4+1` Sig** *(Primary + Tertiary, 25)* | 60.8 | 99.3 | 38.7 | 111.9 | 60.6 | 40.2 | 4.3 | 4.5 | **420.4** | 375.8 | +4.42 |
| ├─ **BB `2+2` Sig** *(2 Secondary, non-Primary, 11)* | 63.0 | 111.0 | 47.1 | 114.3 | 52.0 | 47.1 | 2.5 | 5.5 | **442.6** | 389.9 | +5.42 |
| ├─ **BB `2+1` Sig** *(Secondary + Tertiary, 17)* | 62.7 | 108.2 | 45.1 | 112.5 | 54.0 | 45.5 | 3.6 | 4.7 | **436.2** | 386.0 | +5.10 |
| ├─ **BB `1+1` Sig** *(2 Tertiary, 5)* | 64.6 | 103.9 | 42.6 | 113.4 | 54.4 | 43.5 | 3.8 | 5.2 | **431.4** | 382.7 | +5.02 |
| └─ **BB 1-Stat Wildcards** *(12–16 builds, 13)* | 60.6 | 102.4 | 41.3 | 111.5 | 59.1 | 42.5 | 3.8 | 4.6 | **425.7** | 378.6 | +4.63 |

### Battleforged Fat-Neutral 2H *(MAtk×10, MDef×10, remaining 10 picks → Res/HP/Fat)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / HP |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Hedge Knight** *(Highborn)* | 90.4 | 107.5 | 54.6 | 94.4 | 86.0 | 31.6 | **464.5** | 91.7 / 38.3 / 91.7 |
| **V: Oathtaker** *(Highborn)* | 84.7 | 100.2 | 56.0 | 117.5 | 87.3 | 30.7 | **476.3** | 91.8 / 39.1 / 85.9 |
| **V: Farmhand** *(Best Lowborn)* | 82.2 | 110.1 | 52.1 | 105.0 | 74.7 | 24.9 | **449.0** | 80.3 / 32.0 / 83.6 |
| **BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★ +1 rnd)* | 77.3 | 117.0 | 51.8 | 109.4 | 89.8 | 23.4 | **468.7** | 92.0 / 29.1 / 83.3 |
| **BB: Oathtaker / Butcher** *(MAtk★, Res★ +1 rnd)* | 87.0 | 99.4 | 56.5 | 109.7 | 89.8 | 23.4 | **466.0** | 91.7 / 29.6 / 92.7 |
| **BB: Brawler / Gladiator** *(MAtk★, HP★ +1 rnd)* | 89.2 | 101.0 | 51.9 | 107.7 | 90.0 | 23.4 | **463.2** | 92.0 / 29.1 / 94.0 |
| **BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)* | 77.3 | 117.0 | 51.8 | 109.9 | 72.9 | 34.9 | **463.8** | 77.5 / 38.8 / 83.1 |
| **BB: Bodyguard / Barkeep** *(MDef★, Res★ +1 rnd)* | 86.9 | 99.7 | 56.6 | 109.5 | 73.1 | 35.0 | **460.7** | 77.4 / 38.9 / 93.9 |
| **BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)* | 76.5 | 101.5 | 52.7 | 119.0 | 72.8 | 34.9 | **457.4** | 77.5 / 39.2 / 80.2 |
| **BB: Farmhand / Wildman** *(Fat★, HP★ +1–2 rnd)* | 92.2 | 117.0 | 52.7 | 109.8 | 75.8 | 25.2 | **472.7** | 84.4 / 31.8 / 90.1 |

### Battleforged Berserker 2H *(MAtk×10, MDef×10, remaining 10 picks → Fat/HP/Res)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / Fat |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Hedge Knight** *(Highborn)* | 79.5 | 125.6 | 49.8 | 94.5 | 86.3 | 31.8 | **467.6** | 92.2 / 39.0 / 127.9 |
| **V: Wildman** *(Lowborn)* | 80.1 | 134.3 | 50.7 | 100.0 | 77.8 | 22.6 | **465.4** | 82.1 / 31.3 / 137.8 |
| **BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★ +1 rnd)* | 71.5 | 131.3 | 46.7 | 109.8 | 89.9 | 23.4 | **472.7** | 92.2 / 29.2 / 133.8 |
| **BB: Raider / Adv. Noble** *(MAtk★ +2 rnd)* | 74.9 | 113.1 | 49.1 | 111.1 | 90.0 | 23.3 | **461.5** | 91.7 / 27.7 / 126.5 |
| **BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)* | 71.6 | 131.2 | 46.6 | 109.9 | 72.9 | 34.9 | **467.1** | 78.2 / 38.5 / 134.3 |
| **BB: Wildman / Farmhand** *(Fat★, HP★ +1–2 rnd)* | 78.8 | 135.7 | 49.1 | 109.6 | 75.8 | 25.4 | **474.5** | 84.0 / 32.1 / 135.4 |

### Nimble Dodge Duelist *(MAtk×10, MDef×10, remaining 10 picks → HP/Ini/Res)*

| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | Top-10% MAtk / MDef / HP / Ini |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V: Assassin** *(Highborn)* | 73.6 | 90.0 | 47.4 | 134.5 | 85.6 | 32.6 | **463.7** | 91.0 / 40.4 / 74.0 / 135.9 |
| **V: Gladiator** *(Highborn)* | 81.1 | 95.0 | 45.0 | 111.7 | 86.3 | 31.9 | **451.1** | 91.7 / 39.2 / 81.5 / 113.5 |
| **V: Thief** *(Lowborn)* | 79.5 | 95.0 | 44.8 | 122.1 | 74.7 | 31.9 | **448.0** | 79.9 / 39.8 / 80.4 / 123.1 |
| **BB: Gladiator / Brawler** *(MAtk★, HP★ +1 rnd)* | 94.4 | 99.6 | 45.9 | 110.7 | 89.9 | 23.4 | **463.9** | 92.1 / 29.4 / 96.0 / 114.2 |
| **BB: Assassin / Swordmaster** *(MAtk★, Ini★ +1 rnd)* | 79.4 | 99.1 | 46.2 | 127.7 | 89.8 | 23.4 | **465.5** | 91.7 / 29.1 / 82.9 / 129.7 |
| **BB: Adv. Noble / Raider** *(MAtk★ +2 rnd)* | 84.0 | 100.3 | 46.6 | 117.4 | 89.8 | 23.4 | **461.5** | 91.7 / 29.1 / 87.4 / 121.3 |
| **BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)* | 79.4 | 99.7 | 46.2 | 127.6 | 72.7 | 34.9 | **460.6** | 77.5 / 38.7 / 83.5 / 128.5 |
| **BB: Deserter / Town Watchman** *(MDef★, RDef★ +1 rnd)* | 80.6 | 99.3 | 46.4 | 114.4 | 72.9 | 34.9 | **448.4** | 78.3 / 39.0 / 83.2 / 116.8 |

### Non-`MAtk+MDef` Specialists *(Archers, Hybrids, Bannermen, Megatanks)*

| Archetype & Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Archer — V: Hunter** *(Highborn)* | 79.6 | 124.2 | 46.1 | 115.9 | 52.0 | 88.5 | 2.5 | 14.4 | **523.2** |
| **Archer — V: Poacher** *(Lowborn)* | 78.9 | 121.5 | 45.4 | 114.1 | 53.0 | 80.7 | 2.4 | 11.3 | **507.3** |
| **Archer — BB: Hunter / Poacher** *(Fat★, RAtk★ +2 rnd)* | 83.6 | 129.6 | 46.3 | 130.2 | 51.9 | 89.0 | 2.6 | 22.4 | **555.5** |
| **Archer — BB: Beast Slayer / Houndmaster** *(RAtk★, HP★ +1–2 rnd)* | 86.1 | 123.5 | 48.8 | 123.0 | 54.2 | 89.0 | 3.5 | 18.6 | **546.7** |
| **Archer — BB: Witchhunter / Bowyer** *(Res★, RAtk★ +2 rnd)* | 83.4 | 119.8 | 54.0 | 127.4 | 51.9 | 88.9 | 2.5 | 22.7 | **550.6** |
| **Archer — BB: Tailor** *(RAtk★ +2–3 rnd)* | 81.8 | 121.8 | 48.1 | 123.1 | 55.2 | 88.9 | 4.0 | 18.6 | **541.4** |
| **Hybrid — V: Sellsword** *(Highborn)* | 72.8 | 104.2 | 45.5 | 105.0 | 86.5 | 80.8 | 14.0 | 9.0 | **517.7** |
| **Hybrid — BB: Militia / Sellsword** *(MAtk★, RAtk★ +1 rnd)* | 74.5 | 103.2 | 44.1 | 109.5 | 89.9 | 88.9 | 6.4 | 4.1 | **520.7** |
| **Hybrid — BB: Shepherd / Nomad (Ranged)** *(MDef★, RAtk★ +1 rnd)* | 72.8 | 102.7 | 43.8 | 109.7 | 72.9 | 88.9 | 15.5 | 4.0 | **510.3** |
| **Banner — V: Adv. Noble** *(Highborn)* | 70.0 | 118.0 | 85.1 | 105.1 | 84.9 | 37.0 | 10.3 | -5.0 | **505.4** |
| **Banner — V: Cultist** *(Lowborn)* | 69.8 | 118.9 | 80.4 | 105.1 | 74.7 | 37.0 | 3.9 | 2.5 | **492.2** |
| **Banner — BB: Oathtaker / Butcher** *(MAtk★, Res★ +1 rnd)* | 72.8 | 115.9 | 90.0 | 109.6 | 90.0 | 36.9 | 3.7 | 3.9 | **522.9** |
| **Banner — BB: Minstrel / Monk / Cultist** *(Fat★, Res★ +2 rnd)* | 82.2 | 129.3 | 89.9 | 114.5 | 73.1 | 37.1 | 7.1 | 5.4 | **538.5** |
| **Banner — BB: Historian** *(Res★ +2–3 rnd)* | 76.5 | 119.1 | 89.9 | 112.0 | 77.5 | 40.7 | 6.3 | 4.6 | **526.6** |
| **Tank — V: Hedge Knight** *(Highborn)* | 97.1 | 130.8 | 62.0 | 94.5 | 62.5 | 37.0 | 31.7 | 2.5 | **518.2** |
| **Tank — V: Thief** *(Lowborn)* | 83.3 | 120.0 | 56.1 | 115.9 | 51.9 | 37.0 | 31.9 | 8.9 | **505.0** |
| **Tank — BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)* | 88.2 | 138.2 | 55.9 | 109.7 | 52.0 | 36.9 | 35.0 | 3.8 | **519.8** |
| **Tank — BB: Bodyguard / Barkeep** *(MDef★, Res★ +1 rnd)* | 87.9 | 118.8 | 71.7 | 109.4 | 52.0 | 36.8 | 34.8 | 4.1 | **515.6** |
| **Tank — BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)* | 84.6 | 123.4 | 57.4 | 119.0 | 52.0 | 40.3 | 34.9 | 3.4 | **515.0** |
| **Tank — BB: Peddler** *(MDef★ +2 rnd)* | 89.7 | 123.7 | 57.3 | 110.7 | 52.1 | 41.1 | 34.9 | 4.4 | **513.9** |
