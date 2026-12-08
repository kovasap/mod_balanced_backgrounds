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
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats. Every hireable Highborn shares a row and identical statline with its Lowborn twin (`Lowborn / Highborn`); `Extra Lvls` applies to the Highborn twin only (the Lowborn twin starts at Level 1).
- **Hiring Cost Scaling (by total `BrosHired` in run)**: #1: 400c, #2: 550c, #3: 750c, #4: 1,000c, #5: 1,300c, #6: 1,700c, #7: 2,200c, #8: 2,850c, #9: 3,700c, #10: 4,800c, #11: 6,200c, #12: 8,000c *(plus Highborn pending level surcharge and 20%-discounted gear)*. All brothers receive modest lowborn daily wages (`8c/day` at L1, scaling gently with level).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's profile automatically.

---

## Vanilla Backgrounds (Hireable)

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Anatomist** / **Witchhunter** | X |  | ★★ |  |  | ★ | X |  |  | +3-+4 | Fearless, clinical hunter of horrors with steady ranged precision |
| **Apprentice** / **Daytaler *(+ Southern)*** / **Squire** |  |  |  |  |  |  |  |  | Yes | +3-+4 | Adaptable recruit with balanced potential across all attributes |
| **Beggar *(+ Southern)*** |  |  |  | ★ |  |  | ★ | ★ |  | 0 | Dodgy street survivor used to ducking blows and stones |
| **Bowyer** |  |  | X |  |  | ★★ |  |  |  | 0 | Master bow-maker with a sharp eye but timid nerves |
| **Brawler** / **Barbarian** | ★★ |  | X |  | ★ |  |  |  |  | +3-+4 | Tough-as-nails melee scrapper trading blows through sheer grit |
| **Butcher *(+ Southern)*** / **Executioner *(+ Southern)*** |  |  | ★ |  | ★★ |  | XX |  |  | +3-+4 | Cold-blooded heavy chopper delivering lethal strikes with zero guard |
| **Caravan Hand *(+ Southern)*** | ★ | ★ | ★ |  |  |  |  |  |  | 0 | Sturdy road escort used to long marches and ambushes |
| **Cripple *(+ Southern)*** / **Swordmaster** | XX | X |  | X | ★★ |  | ★ |  |  | +4-+5 | Peerless blade mastery trapped in an aging or broken body |
| **Cultist** | ★ |  | ★★ | X |  |  |  |  |  | 0 | Fanatical, pain-hardened Davkul devotee |
| **Deserter** |  |  | XX |  | ★ |  | ★ |  |  | +0-+1 | Drilled soldier who breaks easily under pressure |
| **Eunuch *(+ Southern)*** |  | ★ |  |  |  |  | ★ | ★ |  | 0 | Composed palace guard skilled at defense and endurance |
| **Farmhand** | ★ | ★★ |  | X |  |  |  |  |  | 0 | Tireless, sturdy field laborer built for heavy gear |
| **Fisherman *(+ Southern)*** / **Raider** |  | ★ |  |  | ★ |  |  |  |  | +3-+4 | Hard-working coastal fighter swinging heavy tools and weapons all day |
| **Flagellant** / **Oathtaker** | X | X | ★★ |  | ★ |  |  |  |  | +4-+5 | Fanatical zealot driven by iron faith and relentless melee conviction |
| **Gambler *(+ Southern)*** |  |  | ★ | ★★ |  |  |  |  |  | 0 | Quick-witted risk-taker with cool nerves |
| **Gravedigger** |  | ★★ | ★ | X |  |  |  |  |  | 0 | Plodding, tireless laborer unfazed by the dead |
| **Graverobber** |  |  |  |  | ★ |  |  | ★ |  | 0 | Wiry tomb raider fighting dirty while keeping low under fire |
| **Historian *(+ Southern)*** | X | X | ★ |  |  |  | ★ |  |  | 0 | Cautious, composed scholar unsuited to physical strain |
| **Houndmaster** / **Beast Slayer** |  | ★ | ★ |  |  | ★ | X |  |  | +3-+4 | Fearless beast tracker built for long hunts and steady ranged fire |
| **Indebted (Northern)** | ★ |  | ★ | ★ |  |  |  |  |  | 0 | Hardy, fierce northern captive |
| **Indebted (Southern)** |  | ★ |  | ★★ |  |  |  |  |  | 0 | Nimble, tireless southern laborer |
| **Indebted (Standard)** / **Gladiator** | X | X | X | ★ | ★ |  | ★ |  |  | +4-+5 | Arena-hardened duelist relying on lethal speed and footwork |
| **Juggler *(+ Southern)*** / **Nomad (Ranged)** | X | X |  |  |  | ★ | ★ |  |  | +3-+4 | Agile skirmisher weaving past blows while loosing accurate throws and arrows |
| **Killer on the Run** / **Assassin *(+ Southern)*** | XX | X |  | ★★ | ★ |  | ★ |  |  | +4-+5 | Lightning-fast, fragile shadow killer striking before foes react |
| **Lumberjack** / **Hedge Knight** | ★ | ★★ | X | XX | ★ |  |  |  |  | +4-+5 | Heavy-handed powerhouse of immense stamina, slow and unruly |
| **Manhunter** / **Retired Soldier** | X | X |  | X | ★ |  | ★ |  |  | +3-+4 | Hardened veteran fighter with disciplined technique over raw vigor |
| **Mason** | ★ | ★ |  |  |  |  | ★ |  |  | 0 | Rock-solid stoneworker built like a fortress wall |
| **Messenger** |  | ★★ |  |  | X |  |  | ★ |  | 0 | Long-distance runner dodging arrows on the road |
| **Militia** / **Sellsword** | X | X | X |  | ★ | ★ | ★ |  |  | +4-+5 | Versatile fighter trained in blade, shield, and bow |
| **Miller** | ★★ | ★ |  | X |  |  |  |  |  | 0 | Broad-shouldered flour-hauler with lumbering strength |
| **Miner** | ★★ | X | ★ |  |  |  |  |  |  | 0 | Iron-nerved tunnel delver with soot-shortened breath |
| **Minstrel** / **Adventurous Noble** | X | X | ★ |  | ★ |  | ★ | XX |  | +4-+5 | Dashing, poised duelist unused to harsh toil or arrow fire |
| **Monk** |  |  | ★★ |  |  |  |  |  |  | 0 | Serene, steadfast ascetic of unwavering resolve |
| **Peddler *(+ Southern)*** |  |  |  |  | XX |  | ★★ | ★ |  | 0 | Slippery merchant adept at staying alive, awful in a fight |
| **Pimp** / **Disowned Noble** |  | X | X |  | ★★ |  |  |  |  | +3-+4 | Pampered, slick bladesman relying on sharp strikes over endurance |
| **Poacher** / **Hunter** | X |  |  | ★ |  | ★★ | X |  |  | +3-+4 | Dead-eye woodsman with swift draw and light frame |
| **Ratcatcher** |  |  |  | ★★ |  |  |  | ★ |  | 0 | Twitchy, evasive sewer hunter with lightning reflexes |
| **Refugee** |  | ★★ | X | ★ |  |  |  |  |  | 0 | Hardened runaway with strong legs and frayed nerves |
| **Servant *(+ Southern)*** / **Bastard** |  |  | X |  | ★★ |  | X |  |  | +3-+4 | Fiercely aggressive household fighter with rough discipline and guard |
| **Shepherd *(+ Southern)*** | ★ |  |  |  |  | ★ |  |  |  | 0 | Hardy hill-walking herder handy with a sling |
| **Tailor *(+ Southern)*** |  | ★ |  |  |  | ★ |  |  |  | 0 | Patient, steady-handed craftsperson with enduring precision |
| **Thief *(+ Southern)*** | X | X |  | ★ | X |  | ★★ |  |  | 0 | Slippery cutpurse nearly untouchable in melee |
| **Vagabond** / **Nomad (Melee)** | X |  | X |  | ★ |  | ★ | ★ |  | +3-+4 | Wiry wanderer adept at dodging blade and arrow |
| **Wildman** | ★★ | ★★ | ★ |  |  |  | X | XX |  | +0-+1 | Untamed powerhouse of monstrous vitality and zero guard |

## Vanilla Event & Origin Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Belly Dancer** |  |  |  | ★★ | ★ |  |  |  |  | 0 | Graceful, razor-quick dancer deadly with light blades |
| **Companion (1H / Southern)** |  |  |  |  |  |  |  |  | Yes | 0 | Dependable veteran companion with balanced stats |
| **Companion (2H / Southern)** | ★ |  |  |  | ★ |  |  |  |  | 0 | Stout frontline companion swinging heavy weapons |
| **Companion (Ranged / Southern)** |  |  |  | ★ |  | ★ |  |  |  | 0 | Quick-eyed ranged companion |
| **Converted Crusader** | XX | X | ★★ |  | ★ |  | ★ |  |  | +4-+5 | Shattered, fanatical crusader with unyielding skill |
| **Converted Cultist** | ★ |  | ★★ | X |  |  |  |  |  | 0 | Newly indoctrinated zealot hardened in body and faith |
| **Crusader** | ★ | X | ★★ | XX | ★ |  |  | X |  | +8 | Holy knight of towering faith and relentless strikes |
| **Gladiator (Old)** | X | X | X | ★ | ★ |  | ★ |  |  | +2 | Aging pit fighter relying on technique and speed |
| **Gladiator (Origin)** | X | X | X | ★ | ★ |  | ★ |  |  | 0 | Flashy arena fighter built for swift melee duels |
| **King's Guard** | ★ | ★ | X | XX | ★ |  | ★ | XX |  | 0 | Elite royal bodyguard forged for heavy melee combat |
| **Lindwurm Slayer** | X | X | ★ | ★ | ★ | ★ |  | X |  | +3-+4 | Daring dragon-hunter versatile in every weapon |
| **Monk Turned Flagellant** | X | ★ | ★★ |  |  |  |  |  |  | 0 | Broken ascetic channeling faith into raw endurance |
| **Oathtaker (Old / Origin)** | X | X | ★★ |  | ★ |  |  |  |  | 0 | Aging oathbound zealot driven by iron faith and martial conviction |
| **Orc Slayer** | ★ | ★ | ★ | XX | ★ |  | X | X |  | +8 | Grim greenskin-hunter built for brutal slugfests |
| **Pacified Flagellant** |  | ★ | ★★ |  | X |  |  |  |  | 0 | Calmed penitent retaining iron willpower and stamina |
| **Regent in Absentia** |  | X | ★ |  | ★ |  |  |  |  | 0 | Commanding noble officer with crisp martial training |

## Reforged Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Old Swordmaster** | XX | X |  | X | ★★ |  | ★ |  |  | +2 | Aging master duelist with supreme technique |
| **Renowned Swordmaster** | XX | XX |  | ★ | ★★ |  | ★ | X |  | +4-+5 | Legendary swift duelist of unmatched blade artistry |

## More Backgrounds & Events (XBE) Backgrounds

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Atilliator** / **Arbalester** | X |  |  | X |  | ★★ |  | ★ |  | +3-+4 | Disciplined crossbow specialist trading shots from cover |
| **Barkeep** / **Bodyguard** | ★★ |  |  | X |  |  | ★ |  |  | +3-+4 | Stout protector built to weather brawls and hold the door |
| **Blacksmith** / **Berserker** | ★★ | ★ |  |  | ★ |  | X |  |  | +3-+4 | Raw-strength powerhouse shrugging off wounds in heavy melee |
| **Carpenter** / **Folk Hero** | ★★ |  | ★ | X | ★ |  | XX | X |  | +5-+6 | Stout-hearted commoner giant charging headlong without a guard |
| **Cartographer** | X |  | ★ | ★ |  |  |  | ★★ |  | 0 | Keen-eyed scout reading terrain to avoid enemy fire |
| **Cobbler** |  | ★★ | X |  |  |  | ★ |  |  | 0 | Tireless tradesman light on their feet but wary of battle |
| **Con Artist** / **Lancer** | X |  |  | ★ | ★★ |  | X |  |  | +3-+4 | Aggressive quick-striker lunging first with ruthless accuracy |
| **Cook** | ★★ |  | X | ★ |  |  |  |  |  | 0 | Hearty, quick-handed camp cook who dislikes real danger |
| **Dissenter** / **Outlander** | X | X | ★ | ★ | ★ |  |  |  |  | +3-+4 | Bold, defiant fighter relying on speed and nerve |
| **Drifter** / **Pirate** |  |  |  | ★ | ★ |  |  |  |  | +3-+4 | Agile, opportunistic fighter darting in for fast strikes |
| **Druid** | ★ |  | ★★ |  | X |  |  |  |  | +0-+1 | Wilderness mystic of deep vitality and unshakable spirit |
| **Falconer** / **Bounty Hunter** | X | X |  | ★ | ★ | ★ |  |  |  | +3-+4 | Quick-draw hunter-tracker lethal up close or at range |
| **Fletcher** / **Master Archer** | XX |  |  | ★ |  | ★★ | X | ★ |  | +4-+5 | Peerless longbow specialist dueling archers at range |
| **Gardener** | ★ |  |  |  |  |  |  | ★ |  | 0 | Hardy outdoor tender used to rough weather and taking cover |
| **Hangman** / **Paladin Commander** |  | XX | ★★ | XX | ★ |  | ★ |  |  | +5-+6 | Grim, iron-willed authority anchoring the line through sheer nerve |
| **Herbalist** |  |  | ★ |  |  |  |  | ★ |  | 0 | Composed wilderness gatherer calm under ambush |
| **Leper** | ★★ | XX | ★★ |  |  |  |  |  |  | 0 | Numb, fearless outcast impervious to pain and panic |
| **Locksmith** |  |  |  | ★★ |  |  | ★ |  |  | 0 | Deft, quick-fingered craftsman slipping past grabs |
| **Painter** |  |  |  | ★★ |  | ★ |  |  |  | 0 | Keen-eyed, nimble artist with swift precision |
| **Roofer** | X | ★ |  | X | X |  | ★★ |  |  | 0 | Sure-footed acrobat with uncanny balance and dodge |
| **Skirmisher** / **Myrmidon** | ★ |  | XX |  | ★ | ★ | X |  |  | +3-+4 | Hardy spear-and-javelin skirmisher with volatile morale |
| **Surgeon** |  | X | ★ |  | ★ |  |  |  |  | 0 | Cool-headed battlefield sawbones with precise bladework |
| **Torturer** / **Champion** | ★★ | X | X | XX | ★ |  | ★ |  |  | +5-+6 | Towering melee brute dominating close-quarters exchanges |
| **Town Watchman** |  |  | X |  | ★ | ★ |  |  |  | 0 | City levy trained in halberd and crossbow, timid in real war |

---

## Expected Average Level 11 Stats (Leveled Every Time)

Each value below is the **expected average Level 11 stat** for a newly recruited brother assuming that attribute is leveled on all **10** level-ups (`L1 → L11`), excluding traits/gear/perks and **including** the expected contribution of random bonus talent stars across that background's eligible non-disfavored stats. **Bold** values mark Favored (`★` / `★★`) stats; *italic* values mark Disfavored (`X` / `XX`) stats. Under **Hardened**, add `+5` to HP.

### Baseline Level 11 Averages by Tier *(before random bonus stars on specialized backgrounds)*

| Stat | `XX` (-2) | `X` (-1) | Neutral (0) | All-Arounder *(incl. 3★ pool)* | `★` (+1) | `★★` (+2) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Hitpoints (HP)** | `54.0` | `59.0` | `85.0` | `91.8` | `102.0` | `107.0` |
| **Fatigue (Fat)** | `99.0` | `104.0` | `125.0` | `131.8` | `152.0` | `157.0` |
| **Resolve (Res)** | `39.0` | `44.0` | `65.0` | `71.8` | `89.0` | `94.0` |
| **Initiative (Ini)** | `109.0` | `114.0` | `145.0` | `151.8` | `164.0` | `169.0` |
| **Melee Skill (MAtk)** | `51.0` | `56.0` | `72.0` | `78.8` | `89.0` | `94.0` |
| **Ranged Skill (RAtk)** | `51.0` | `56.0` | `67.0` | `73.8` | `88.0` | `93.0` |
| **Melee Defense (MDef)** | `9.0` | `14.0` | `22.5` | `28.3` | `34.0` | `39.0` |
| **Ranged Defense (RDef)** | `14.0` | `19.0` | `32.5` | `38.3` | `42.0` | `47.0` |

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
| **Anatomist** / **Witchhunter** | *59.0* | 126.2 | **94.9** | 146.2 | 73.2 | **89.2** | *14.0* | 33.7 |
| **Apprentice** / **Daytaler *(+ Southern)*** / **Squire** | 91.8 | 131.8 | 71.8 | 151.8 | 78.8 | 73.8 | 28.3 | 38.3 |
| **Beggar *(+ Southern)*** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | 67.9 | **34.9** | **42.9** |
| **Bowyer** | 86.0 | 126.0 | *44.0* | 146.0 | 73.0 | **93.8** | 23.5 | 33.5 |
| **Brawler** / **Barbarian** | **107.8** | 126.0 | *44.0* | 146.0 | **90.0** | 68.0 | 23.5 | 33.5 |
| **Butcher *(+ Southern)*** / **Executioner *(+ Southern)*** | 86.0 | 126.0 | **90.0** | 146.0 | **94.8** | 68.0 | *9.0* | 33.5 |
| **Caravan Hand *(+ Southern)*** | **102.9** | **152.9** | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | 33.4 |
| **Cripple *(+ Southern)*** / **Swordmaster** | *54.0* | *104.0* | 66.4 | *114.0* | **95.1** | 68.4 | **35.4** | 33.9 |
| **Cultist** | **103.0** | 126.0 | **94.8** | *114.0* | 73.0 | 68.0 | 23.5 | 33.5 |
| **Deserter** | 86.0 | 126.0 | *39.0* | 146.0 | **90.0** | 68.0 | **35.0** | 33.5 |
| **Eunuch *(+ Southern)*** | 85.9 | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | **42.9** |
| **Farmhand** | **103.0** | **157.8** | 66.0 | *114.0* | 73.0 | 68.0 | 23.5 | 33.5 |
| **Fisherman *(+ Southern)*** / **Raider** | 85.9 | **152.9** | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Flagellant** / **Oathtaker** | *59.0* | *104.0* | **94.9** | 146.2 | **90.2** | 68.2 | 23.7 | 33.7 |
| **Gambler *(+ Southern)*** | 85.9 | 125.9 | **89.9** | **169.7** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Gravedigger** | 86.0 | **157.8** | **90.0** | *114.0* | 73.0 | 68.0 | 23.5 | 33.5 |
| **Graverobber** | 85.9 | 125.9 | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | **42.9** |
| **Historian *(+ Southern)*** | *59.0* | *104.0* | **90.2** | 146.2 | 73.2 | 68.2 | **35.2** | 33.7 |
| **Houndmaster** / **Beast Slayer** | 86.0 | **153.0** | **90.0** | 146.0 | 73.0 | **89.0** | *14.0* | 33.5 |
| **Indebted (Northern)** | **102.9** | 125.9 | **89.9** | **164.9** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Indebted (Southern)** | 85.9 | **152.9** | 65.9 | **169.7** | 72.9 | 67.9 | 23.4 | 33.4 |
| **Indebted (Standard)** / **Gladiator** | *59.0* | *104.0* | *44.0* | **165.4** | **90.4** | 68.4 | **35.4** | 33.9 |
| **Juggler *(+ Southern)*** / **Nomad (Ranged)** | *59.0* | *104.0* | 66.2 | 146.2 | 73.2 | **89.2** | **35.2** | 33.7 |
| **Killer on the Run** / **Assassin *(+ Southern)*** | *54.0* | *104.0* | 66.2 | **169.9** | **90.2** | 68.2 | **35.2** | 33.7 |
| **Lumberjack** / **Hedge Knight** | **103.2** | **157.9** | *44.0* | *109.0* | **90.2** | 68.2 | 23.7 | 33.7 |
| **Manhunter** / **Retired Soldier** | *59.0* | *104.0* | 66.4 | *114.0* | **90.4** | 68.4 | **35.4** | 33.9 |
| **Mason** | **102.9** | **152.9** | 65.9 | 145.9 | 72.9 | 67.9 | **34.9** | 33.4 |
| **Messenger** | 86.0 | **157.8** | 66.0 | 146.0 | *56.0* | 68.0 | 23.5 | **43.0** |
| **Militia** / **Sellsword** | *59.0* | *104.0* | *44.0* | 146.4 | **90.4** | **89.4** | **35.4** | 33.9 |
| **Miller** | **107.8** | **153.0** | 66.0 | *114.0* | 73.0 | 68.0 | 23.5 | 33.5 |
| **Miner** | **107.8** | *104.0* | **90.0** | 146.0 | 73.0 | 68.0 | 23.5 | 33.5 |
| **Minstrel** / **Adventurous Noble** | *59.0* | *104.0* | **90.4** | 146.4 | **90.4** | 68.4 | **35.4** | *14.0* |
| **Monk** | 85.9 | 125.9 | **94.7** | 145.9 | 72.9 | 67.9 | 23.4 | 33.4 |
| **Peddler *(+ Southern)*** | 86.0 | 126.0 | 66.0 | 146.0 | *51.0* | 68.0 | **39.8** | **43.0** |
| **Pimp** / **Disowned Noble** | 86.2 | *104.0* | *44.0* | 146.2 | **94.9** | 68.2 | 23.7 | 33.7 |
| **Poacher** / **Hunter** | *59.0* | 126.2 | 66.2 | **165.2** | 73.2 | **93.9** | *14.0* | 33.7 |
| **Ratcatcher** | 85.9 | 125.9 | 65.9 | **169.7** | 72.9 | 67.9 | 23.4 | **42.9** |
| **Refugee** | 86.0 | **157.8** | *44.0* | **165.0** | 73.0 | 68.0 | 23.5 | 33.5 |
| **Servant *(+ Southern)*** / **Bastard** | 86.2 | 126.2 | *44.0* | 146.2 | **94.9** | 68.2 | *14.0* | 33.7 |
| **Shepherd *(+ Southern)*** | **102.9** | 125.9 | 65.9 | 145.9 | 72.9 | **88.9** | 23.4 | 33.4 |
| **Tailor *(+ Southern)*** | 85.9 | **152.9** | 65.9 | 145.9 | 72.9 | **88.9** | 23.4 | 33.4 |
| **Thief *(+ Southern)*** | *59.0* | *104.0* | 66.4 | **165.4** | *56.0* | 68.4 | **40.1** | 33.9 |
| **Vagabond** / **Nomad (Melee)** | *59.0* | 126.2 | *44.0* | 146.2 | **90.2** | 68.2 | **35.2** | **43.2** |
| **Wildman** | **107.9** | **157.9** | **90.2** | 146.2 | 73.2 | 68.2 | *14.0* | *14.0* |

### Vanilla Event & Origin Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Belly Dancer** | 85.9 | 125.9 | 65.9 | **169.7** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Companion (1H / Southern)** | 91.8 | 131.8 | 71.8 | 151.8 | 78.8 | 73.8 | 28.3 | 38.3 |
| **Companion (2H / Southern)** | **102.9** | 125.9 | 65.9 | 145.9 | **89.9** | 67.9 | 23.4 | 33.4 |
| **Companion (Ranged / Southern)** | 85.9 | 125.9 | 65.9 | **164.9** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Converted Crusader** | *54.0* | *104.0* | **94.9** | 146.2 | **90.2** | 68.2 | **35.2** | 33.7 |
| **Converted Cultist** | **103.0** | 126.0 | **94.8** | *114.0* | 73.0 | 68.0 | 23.5 | 33.5 |
| **Crusader** | **103.4** | *104.0* | **95.1** | *109.0* | **90.4** | 68.4 | 23.9 | *19.0* |
| **Gladiator (Old)** | *59.0* | *104.0* | *44.0* | **165.4** | **90.4** | 68.4 | **35.4** | 33.9 |
| **Gladiator (Origin)** | *59.0* | *104.0* | *44.0* | **165.4** | **90.4** | 68.4 | **35.4** | 33.9 |
| **King's Guard** | **103.4** | **153.4** | *44.0* | *109.0* | **90.4** | 68.4 | **35.4** | *14.0* |
| **Lindwurm Slayer** | *59.0* | *104.0* | **90.4** | **165.4** | **90.4** | **89.4** | 23.9 | *19.0* |
| **Monk Turned Flagellant** | *59.0* | **153.0** | **94.8** | 146.0 | 73.0 | 68.0 | 23.5 | 33.5 |
| **Oathtaker (Old / Origin)** | *59.0* | *104.0* | **94.9** | 146.2 | **90.2** | 68.2 | 23.7 | 33.7 |
| **Orc Slayer** | **103.4** | **153.4** | **90.4** | *109.0* | **90.4** | 68.4 | *14.0* | *19.0* |
| **Pacified Flagellant** | 86.0 | **153.0** | **94.8** | 146.0 | *56.0* | 68.0 | 23.5 | 33.5 |
| **Regent in Absentia** | 86.0 | *104.0* | **90.0** | 146.0 | **90.0** | 68.0 | 23.5 | 33.5 |

### Reforged Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Old Swordmaster** | *54.0* | *104.0* | 66.4 | *114.0* | **95.1** | 68.4 | **35.4** | 33.9 |
| **Renowned Swordmaster** | *54.0* | *99.0* | 66.4 | **165.4** | **95.1** | 68.4 | **35.4** | *19.0* |

### More Backgrounds & Events (XBE) Backgrounds — Expected Level 11

| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Atilliator** / **Arbalester** | *59.0* | 126.2 | 66.2 | *114.0* | 73.2 | **93.9** | 23.7 | **43.2** |
| **Barkeep** / **Bodyguard** | **107.8** | 126.0 | 66.0 | *114.0* | 73.0 | 68.0 | **35.0** | 33.5 |
| **Blacksmith** / **Berserker** | **107.8** | **153.0** | 66.0 | 146.0 | **90.0** | 68.0 | *14.0* | 33.5 |
| **Carpenter** / **Folk Hero** | **108.1** | 126.4 | **90.4** | *114.0* | **90.4** | 68.4 | *9.0* | *19.0* |
| **Cartographer** | *59.0* | 126.0 | **90.0** | **165.0** | 73.0 | 68.0 | 23.5 | **47.8** |
| **Cobbler** | 86.0 | **157.8** | *44.0* | 146.0 | 73.0 | 68.0 | **35.0** | 33.5 |
| **Con Artist** / **Lancer** | *59.0* | 126.2 | 66.2 | **165.2** | **94.9** | 68.2 | *14.0* | 33.7 |
| **Cook** | **107.8** | 126.0 | *44.0* | **165.0** | 73.0 | 68.0 | 23.5 | 33.5 |
| **Dissenter** / **Outlander** | *59.0* | *104.0* | **90.2** | **165.2** | **90.2** | 68.2 | 23.7 | 33.7 |
| **Drifter** / **Pirate** | 85.9 | 125.9 | 65.9 | **164.9** | **89.9** | 67.9 | 23.4 | 33.4 |
| **Druid** | **103.0** | 126.0 | **94.8** | 146.0 | *56.0* | 68.0 | 23.5 | 33.5 |
| **Falconer** / **Bounty Hunter** | *59.0* | *104.0* | 66.2 | **165.2** | **90.2** | **89.2** | 23.7 | 33.7 |
| **Fletcher** / **Master Archer** | *54.0* | 126.2 | 66.2 | **165.2** | 73.2 | **93.9** | *14.0* | **43.2** |
| **Gardener** | **102.9** | 125.9 | 65.9 | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Hangman** / **Paladin Commander** | 86.2 | *99.0* | **94.9** | *109.0* | **90.2** | 68.2 | **35.2** | 33.7 |
| **Herbalist** | 85.9 | 125.9 | **89.9** | 145.9 | 72.9 | 67.9 | 23.4 | **42.9** |
| **Leper** | **107.8** | *99.0* | **94.8** | 146.0 | 73.0 | 68.0 | 23.5 | 33.5 |
| **Locksmith** | 85.9 | 125.9 | 65.9 | **169.7** | 72.9 | 67.9 | **34.9** | 33.4 |
| **Painter** | 85.9 | 125.9 | 65.9 | **169.7** | 72.9 | **88.9** | 23.4 | 33.4 |
| **Roofer** | *59.0* | **153.4** | 66.4 | *114.0* | *56.0* | 68.4 | **40.1** | 33.9 |
| **Skirmisher** / **Myrmidon** | **103.2** | 126.2 | *39.0* | 146.2 | **90.2** | **89.2** | *14.0* | 33.7 |
| **Surgeon** | 86.0 | *104.0* | **90.0** | 146.0 | **90.0** | 68.0 | 23.5 | 33.5 |
| **Torturer** / **Champion** | **108.1** | *104.0* | *44.0* | *109.0* | **90.4** | 68.4 | **35.4** | 33.9 |
| **Town Watchman** | 86.0 | 126.0 | *44.0* | 146.0 | **90.0** | **89.0** | 23.5 | 33.5 |
