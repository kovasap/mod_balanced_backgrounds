#!/usr/bin/env python3
"""
Generate BACKGROUND_STATS.md directly from mod config files.

Reads:
  - mod_balanced_backgrounds/config/params.nut (uniform base stat ranges & talent probabilities)
  - mod_balanced_backgrounds/config/background_stats.nut (per-background favored/disfavored stats & pending level-ups)
  - Battle-Brothers-Scripts/, mod-reforged/, battle-brothers-xbe/ (for Vanilla/mod non-highborn starting level ranges)

Usage:
  python3 generate_background_stats.py
"""

import glob
import os
import re
import sys

REPO_ROOT = os.path.dirname(os.path.abspath(__file__))
PARAMS_PATH = os.path.join(REPO_ROOT, "mod_balanced_backgrounds", "config", "params.nut")
BG_STATS_PATH = os.path.join(REPO_ROOT, "mod_balanced_backgrounds", "config", "background_stats.nut")
OUTPUT_PATH = os.path.join(REPO_ROOT, "BACKGROUND_STATS.md")

KEYS = [
    "Hitpoints",
    "Stamina",
    "Bravery",
    "Initiative",
    "MeleeSkill",
    "RangedSkill",
    "MeleeDefense",
    "RangedDefense",
]

STAT_LABELS = {
    "Hitpoints": "Hitpoints (HP)",
    "Stamina": "Fatigue (Fat)",
    "Bravery": "Resolve (Res)",
    "Initiative": "Initiative (Ini)",
    "MeleeSkill": "Melee Skill (MAtk)",
    "RangedSkill": "Ranged Skill (RAtk)",
    "MeleeDefense": "Melee Defense (MDef)",
    "RangedDefense": "Ranged Defense (RDef)",
}

TOKEN_TO_KEY = {
    "HP": "Hitpoints",
    "FAT": "Stamina",
    "RES": "Bravery",
    "INI": "Initiative",
    "MATK": "MeleeSkill",
    "RATK": "RangedSkill",
    "MDEF": "MeleeDefense",
    "RDEF": "RangedDefense",
}

DISPLAY_NAMES = {
    "background.adventurous_noble": "Adventurous Noble",
    "background.anatomist": "Anatomist",
    "background.apprentice": "Apprentice",
    "background.assassin": "Assassin (Event)",
    "background.assassin_southern": "Assassin (Southern)",
    "background.barbarian": "Barbarian",
    "background.bastard": "Bastard",
    "background.beast_slayer": "Beast Slayer",
    "background.beggar": "Beggar *(+ Southern)*",
    "background.bowyer": "Bowyer",
    "background.brawler": "Brawler",
    "background.butcher": "Butcher *(+ Southern)*",
    "background.caravan_hand": "Caravan Hand *(+ Southern)*",
    "background.cripple": "Cripple *(+ Southern)*",
    "background.cultist": "Cultist",
    "background.daytaler": "Daytaler *(+ Southern)*",
    "background.deserter": "Deserter",
    "background.disowned_noble": "Disowned Noble",
    "background.eunuch": "Eunuch *(+ Southern)*",
    "background.executioner": "Executioner *(+ Southern)*",
    "background.farmhand": "Farmhand",
    "background.fisherman": "Fisherman *(+ Southern)*",
    "background.flagellant": "Flagellant",
    "background.gambler": "Gambler *(+ Southern)*",
    "background.gladiator": "Gladiator",
    "background.gravedigger": "Gravedigger",
    "background.graverobber": "Graverobber",
    "background.hedge_knight": "Hedge Knight",
    "background.historian": "Historian *(+ Southern)*",
    "background.houndmaster": "Houndmaster",
    "background.hunter": "Hunter",
    "background.juggler": "Juggler *(+ Southern)*",
    "background.killer_on_the_run": "Killer on the Run",
    "background.lumberjack": "Lumberjack",
    "background.manhunter": "Manhunter",
    "background.mason": "Mason",
    "background.messenger": "Messenger",
    "background.militia": "Militia",
    "background.miller": "Miller",
    "background.miner": "Miner",
    "background.minstrel": "Minstrel",
    "background.monk": "Monk",
    "background.nomad": "Nomad (Melee)",
    "nomad_ranged_background": "Nomad (Ranged)",
    "background.paladin": "Oathtaker",
    "background.peddler": "Peddler *(+ Southern)*",
    "background.pimp": "Pimp",
    "background.poacher": "Poacher",
    "background.raider": "Raider",
    "background.ratcatcher": "Ratcatcher",
    "background.refugee": "Refugee",
    "background.retired_soldier": "Retired Soldier",
    "background.sellsword": "Sellsword",
    "background.servant": "Servant *(+ Southern)*",
    "background.shepherd": "Shepherd *(+ Southern)*",
    "background.slave": "Indebted (Standard)",
    "slave_southern_background": "Indebted (Southern)",
    "slave_barbarian_background": "Indebted (Northern)",
    "background.squire": "Squire",
    "background.swordmaster": "Swordmaster",
    "background.tailor": "Tailor *(+ Southern)*",
    "background.thief": "Thief *(+ Southern)*",
    "background.vagabond": "Vagabond",
    "background.wildman": "Wildman",
    "background.witchhunter": "Witchhunter",
    # Vanilla Event & Origin
    "background.belly_dancer": "Belly Dancer",
    "companion_1h_background": "Companion (1H / Southern)",
    "companion_2h_background": "Companion (2H / Southern)",
    "companion_ranged_background": "Companion (Ranged / Southern)",
    "background.converted_cultist": "Converted Cultist",
    "background.crucified": "Converted Crusader",
    "background.crusader": "Crusader",
    "gladiator_origin_background": "Gladiator (Origin)",
    "old_gladiator_background": "Gladiator (Old)",
    "background.kings_guard": "King's Guard",
    "background.lindwurm_slayer": "Lindwurm Slayer",
    "background.monk_turned_flagellant": "Monk Turned Flagellant",
    "old_paladin_background": "Oathtaker (Old / Origin)",
    "background.orc_slayer": "Orc Slayer",
    "background.pacified_flagellant": "Pacified Flagellant",
    "background.regent_in_absentia": "Regent in Absentia",
    # Reforged
    "background.rf_old_swordmaster": "Old Swordmaster",
    "background.rf_renowned_swordmaster": "Renowned Swordmaster",
}

VANILLA_SPECIAL_KEYS = {
    "background.belly_dancer",
    "companion_1h_background",
    "companion_2h_background",
    "companion_ranged_background",
    "background.converted_cultist",
    "background.crucified",
    "background.crusader",
    "gladiator_origin_background",
    "old_gladiator_background",
    "background.kings_guard",
    "background.lindwurm_slayer",
    "background.monk_turned_flagellant",
    "old_paladin_background",
    "background.orc_slayer",
    "background.pacified_flagellant",
    "background.regent_in_absentia",
}

IGNORED_ALIAS_KEYS = {
    "companion_1h_southern_background",
    "companion_2h_southern_background",
    "companion_ranged_southern_background",
}

REFORGED_KEYS = {
    "background.rf_old_swordmaster",
    "background.rf_renowned_swordmaster",
}

TABLE_HEADER = "| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Extra Lvls |"
TABLE_SEP = "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |"


def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def parse_params(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    uniform = {}
    m_u = re.search(r"UniformAttrRanges\s*=\s*\{([^}]*)\}", txt, re.S)
    if m_u:
        for k in KEYS:
            mk = re.search(rf"{k}\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", m_u.group(1))
            if mk:
                uniform[k] = (int(mk.group(1)), int(mk.group(2)))

    def parse_int(name: str, default: int) -> int:
        m = re.search(rf"{name}\s*=\s*(-?\d+)", txt)
        return int(m.group(1)) if m else default

    def parse_weight_pairs(name: str) -> list[tuple[int, int]]:
        m = re.search(rf"{name}\s*=\s*\[((?:\s*\[[^\]]*\]\s*,?)*)\s*\]", txt, re.S)
        if not m:
            return []
        return [(int(a), int(b)) for a, b in re.findall(r"\[\s*(-?\d+)\s*,\s*(\d+)\s*\]", m.group(1))]

    return {
        "uniform": uniform,
        "favored_pct": parse_int("FavoredTalentChancePct", 50),
        "disfavored_pct": parse_int("DisfavoredTalentChancePct", 65),
        "pos_weights": parse_weight_pairs("PositiveTalentCountWeights"),
        "neg_weights": parse_weight_pairs("NegativeTalentCountWeights"),
    }


def parse_background_stats(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    entries = {}
    pattern = re.compile(
        r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(\s*\[([^\]]*)\]\s*,\s*\[([^\]]*)\](?:\s*,\s*\[\s*(\d+)\s*,\s*(\d+)\s*\])?\s*\)'
    )
    for m in pattern.finditer(txt):
        key = m.group(1) or m.group(2)
        fav_tokens = [t.strip() for t in m.group(3).split(",") if t.strip()]
        dis_tokens = [t.strip() for t in m.group(4).split(",") if t.strip()]
        favored = {TOKEN_TO_KEY[t] for t in fav_tokens}
        disfavored = {TOKEN_TO_KEY[t] for t in dis_tokens}
        overlap = favored & disfavored
        if overlap:
            raise ValueError(f"{key} has stats in both Favored and Disfavored: {sorted(overlap)}")
        pend = (int(m.group(5)), int(m.group(6))) if m.group(5) is not None else None
        entries[key] = (favored, disfavored, pend)
    return entries


def parse_vanilla_levels() -> dict:
    vanilla_lvls = {}
    patterns = [
        os.path.join(REPO_ROOT, "Battle-Brothers-Scripts", "scripts", "skills", "backgrounds", "*_background.nut"),
        os.path.join(REPO_ROOT, "mod-reforged", "scripts", "skills", "backgrounds", "*_background.nut"),
        os.path.join(REPO_ROOT, "battle-brothers-xbe", "scripts", "skills", "backgrounds", "hackflows", "*_background.nut"),
    ]
    for pattern in patterns:
        for path in glob.glob(pattern):
            bn = os.path.basename(path)
            if bn == "character_background.nut":
                continue
            cls = bn[:-4]
            txt = open(path, encoding="utf-8", errors="replace").read()
            m_id = re.search(r'this\.m\.ID\s*=\s*"([^"]+)"', txt)
            m_lvl = re.search(r"this\.m\.Level\s*=\s*([^\n;]+)", txt)
            lvl = m_lvl.group(1).strip() if m_lvl else None
            vanilla_lvls[cls] = lvl
            if m_id:
                vanilla_lvls[m_id.group(1)] = lvl
    return vanilla_lvls


def display_name(key: str) -> str:
    if key in DISPLAY_NAMES:
        return DISPLAY_NAMES[key]
    if key.startswith("background.hackflows_"):
        return key.replace("background.hackflows_", "").replace("_", " ").title()
    return key.replace("background.", "").replace("_background", "").replace("_", " ").title()


def fmt_extra_lvls(key: str, pend, vanilla_lvls: dict) -> str:
    if pend is not None:
        return f"+{pend[0]}-+{pend[1]}"
    if key in ("background.crusader", "background.orc_slayer"):
        return "+8"
    if key in ("background.rf_old_swordmaster", "old_gladiator_background"):
        return "+2"
    lvl = vanilla_lvls.get(key)
    if lvl and "rand(1, 2)" in lvl:
        return "+0-+1"
    return "0"


def weighted_mean(pairs: list[tuple[int, int]]) -> float:
    total = sum(w for _, w in pairs)
    if total <= 0:
        return 0.0
    return sum(v * w for v, w in pairs) / total


def render_affinity_table(keys_list: list[str], entries: dict, vanilla_lvls: dict) -> str:
    lines = [TABLE_HEADER, TABLE_SEP]
    for k in keys_list:
        favored, disfavored, pend = entries[k]
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            if ak in favored:
                cells.append("+")
            elif ak in disfavored:
                cells.append("-")
            else:
                cells.append("")
        cells.append(fmt_extra_lvls(k, pend, vanilla_lvls))
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def main() -> int:
    params = parse_params(PARAMS_PATH)
    entries = parse_background_stats(BG_STATS_PATH)
    vanilla_lvls = parse_vanilla_levels()

    uniform = params["uniform"]
    pos_mean = weighted_mean(params["pos_weights"])
    neg_mean = weighted_mean(params["neg_weights"])

    xbe_keys = sorted(
        [k for k in entries if k.startswith("background.hackflows_")],
        key=lambda k: display_name(k).lower(),
    )
    reforged_keys = sorted(
        [k for k in entries if k in REFORGED_KEYS],
        key=lambda k: display_name(k).lower(),
    )
    vanilla_special = sorted(
        [k for k in entries if k in VANILLA_SPECIAL_KEYS],
        key=lambda k: display_name(k).lower(),
    )
    vanilla_hireable = sorted(
        [
            k for k in entries
            if k not in IGNORED_ALIAS_KEYS
            and k not in VANILLA_SPECIAL_KEYS
            and k not in REFORGED_KEYS
            and not k.startswith("background.hackflows_")
        ],
        key=lambda k: display_name(k).lower(),
    )

    uniform_rows = "\n".join(
        f"| **{STAT_LABELS[k]}** | {uniform[k][0]} | {uniform[k][1]} |"
        for k in KEYS
    )

    md = f"""# Background Favored & Disfavored Stats

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

All backgrounds share the exact same Level-1 base attribute ranges, defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut):

| Stat | Min | Max |
| :--- | :---: | :---: |
{uniform_rows}

Backgrounds are differentiated by their **Favored** (`+`) and **Disfavored** (`-`) stats (defined in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut)), along with their base Reforged/Hardened perk group weights and highborn starting extra level-ups (`Extra Lvls`).

### Legend & Talent Rules

- **`+` (Favored)**: `{params['favored_pct']}%` of each recruit's positive talent star slots target that background's favored stats (when open); the remaining `{100 - params['favored_pct']}%` roll uniformly across all open stats. Recruits average **`{pos_mean:.2f}`** positive talented stats (`+30%` over Vanilla's `3.00`).
- **`-` (Disfavored)**: `{params['disfavored_pct']}%` of each recruit's negative talent slots (displayed as a red minus sign, reducing level-up rolls from `[Min, Max]` to `[Min, Max - 1]`) target that background's disfavored stats (when open); the remaining `{100 - params['disfavored_pct']}%` roll uniformly across remaining neutral stats. Recruits average **`{neg_mean:.2f}`** negative talented stat.
- *(Blank)* = Neutral stat (standard random odds).
- **`Extra Lvls`**: Guaranteed extra starting level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`). Day-1 Origin starting brothers keep their scenario starting levels.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's favored/disfavored stats automatically.
- **Unknown third-party modded backgrounds**: Any unlisted background automatically derives its favored/disfavored stats from its original `onChangeAttributes()` modifiers at runtime.

---

## Vanilla Backgrounds (Hireable)

{render_affinity_table(vanilla_hireable, entries, vanilla_lvls)}

## Vanilla Event & Origin Backgrounds

{render_affinity_table(vanilla_special, entries, vanilla_lvls)}

## Reforged Backgrounds

{render_affinity_table(reforged_keys, entries, vanilla_lvls)}

## More Backgrounds & Events (XBE) Backgrounds

{render_affinity_table(xbe_keys, entries, vanilla_lvls)}
"""

    with open(OUTPUT_PATH, "w", encoding="utf-8") as f:
        f.write(md)

    print(
        f"Generated {OUTPUT_PATH} "
        f"({len(vanilla_hireable)} vanilla hireable, {len(vanilla_special)} vanilla special, "
        f"{len(reforged_keys)} reforged, {len(xbe_keys)} XBE; {len(md.splitlines())} lines)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
