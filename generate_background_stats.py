#!/usr/bin/env python3
"""
Generate BACKGROUND_STATS.md directly from mod config files.

Reads:
  - mod_balanced_backgrounds/config/params.nut (Favored/Disfavored/All-Arounder ranges & hire scaling)
  - mod_balanced_backgrounds/config/background_stats.nut (per-background affinities, all-arounder flag, pending levels)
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

VANILLA_NEUTRAL = {
    "Hitpoints": (50, 60),
    "Stamina": (90, 100),
    "Bravery": (30, 40),
    "Initiative": (100, 110),
    "MeleeSkill": (47, 57),
    "RangedSkill": (32, 42),
    "MeleeDefense": (0, 5),
    "RangedDefense": (0, 5),
}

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

SHORT_TO_KEY = {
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

TABLE_HEADER = "| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls |"
TABLE_SEP = "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |"


def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def parse_range_block(txt: str, name: str) -> dict:
    out = {}
    m = re.search(rf"{name}\s*=\s*\{{([^}}]*)\}}", txt, re.S)
    if m:
        for k in KEYS:
            mk = re.search(rf"{k}\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", m.group(1))
            if mk:
                out[k] = (int(mk.group(1)), int(mk.group(2)))
    return out


def parse_params(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    fav = parse_range_block(txt, "FavoredAttrRanges")
    disfav = parse_range_block(txt, "DisfavoredAttrRanges")
    aa = {}
    m_aa = re.search(r"AllArounderBonus\s*=\s*\{([^}]*)\}", txt, re.S)
    if m_aa:
        for k in KEYS:
            mk = re.search(rf"{k}\s*=\s*(-?\d+)", m_aa.group(1))
            if mk:
                aa[k] = int(mk.group(1))
    hire_costs = []
    m_hc = re.search(r"HiringCostByBrosHired\s*=\s*\[([^\]]*)\]", txt, re.S)
    if m_hc:
        hire_costs = [int(x) for x in re.findall(r"\d+", m_hc.group(1))]
    return {
        "favored": fav,
        "disfavored": disfav,
        "all_arounder": aa,
        "hire_costs": hire_costs,
    }


def parse_background_stats(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    entries = {}
    pattern = re.compile(
        r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(\s*\{([^}]*)\}(?:\s*,\s*(null|\[\s*\d+\s*,\s*\d+\s*\]))?(?:\s*,\s*(true|false))?\s*\)'
    )
    for m in pattern.finditer(txt):
        key = m.group(1) or m.group(2)
        aff = {k: 0 for k in KEYS}
        for bm in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m.group(3)):
            tok, val = bm.group(1), int(bm.group(2))
            if tok in SHORT_TO_KEY:
                aff[SHORT_TO_KEY[tok]] = val
        pend_raw = m.group(4)
        pend = None
        if pend_raw and pend_raw != "null":
            pm = re.findall(r"\d+", pend_raw)
            pend = (int(pm[0]), int(pm[1]))
        all_arounder = (m.group(5) == "true")
        entries[key] = (aff, pend, all_arounder)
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


def fmt_affinity(val: int) -> str:
    if val >= 2:
        return "★★"
    if val == 1:
        return "★"
    if val == -1:
        return "X"
    if val <= -2:
        return "XX"
    return ""


def render_table(keys_list: list[str], entries: dict, vanilla_lvls: dict) -> str:
    lines = [TABLE_HEADER, TABLE_SEP]
    for k in keys_list:
        aff, pend, aa = entries[k]
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            cells.append(fmt_affinity(aff[ak]))
        cells.append("Yes" if aa else "")
        cells.append(fmt_extra_lvls(k, pend, vanilla_lvls))
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def main() -> int:
    params = parse_params(PARAMS_PATH)
    entries = parse_background_stats(BG_STATS_PATH)
    vanilla_lvls = parse_vanilla_levels()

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

    fav = params["favored"]
    disfav = params["disfavored"]
    aa = params["all_arounder"]
    range_rows = "\n".join(
        f"| **{STAT_LABELS[k]}** "
        f"| `{disfav[k][0]}–{disfav[k][1]}` "
        f"| `{VANILLA_NEUTRAL[k][0]}–{VANILLA_NEUTRAL[k][1]}` "
        f"| `{VANILLA_NEUTRAL[k][0] + aa[k]}–{VANILLA_NEUTRAL[k][1] + aa[k]}` "
        f"| `{fav[k][0]}–{fav[k][1]}` |"
        for k in KEYS
    )

    hire_str = ", ".join(f"#{i+1}: {c:,}c" for i, c in enumerate(params["hire_costs"]))

    md = f"""# Background Favored & Disfavored Stat Profiles

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

Every background uses the attribute ranges defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) according to its per-attribute affinity tier in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut):

| Stat | Disfavored (`X` / `XX`) | Neutral (Vanilla) | All-Arounder | Favored (`★` / `★★`) |
| :--- | :---: | :---: | :---: | :---: |
{range_rows}

### Legend & Rules

- **`★★` (Highly Favored)**: Rolls the tight **Favored** range (`3` points, `±1`) and receives **2 guaranteed talent stars**.
- **`★` (Favored)**: Rolls the tight **Favored** range (`3` points, `±1`) and receives **1 guaranteed talent star**.
- *(Blank — Neutral)*: Rolls standard Vanilla human variance.
- **`X` (Disfavored)**: Rolls the tight **Disfavored** range (`3` points, `±1`) and receives **1 negative talent star** (red `X`, `-0.5/level`).
- **`XX` (Highly Disfavored)**: Rolls the tight **Disfavored** range (`3` points, `±1`) and receives **2 negative talent stars** (double red `XX`, `-1.0/level`).
- **Random Bonus Stars**: Specialized backgrounds normally roll **1** additional non-disfavored attribute (with a rare **10%** chance for **2**) for `+1` (70%) or `+2` (30%) bonus stars (capped at `★★★`). Negative stars **only** appear on disfavored stats.
- **`All-Around` (`Yes`)**: Slightly elevated Vanilla-variance rolls across all 8 stats, no favored/disfavored stats, and standard Vanilla 3-stat random talents.
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats.
- **Hiring Cost Scaling (by total `BrosHired` in run)**: {hire_str} *(plus Highborn pending level surcharge and 20%-discounted gear)*. All brothers receive modest lowborn daily wages (`8c/day` at L1, scaling gently with level).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's profile automatically.

---

## Vanilla Backgrounds (Hireable)

{render_table(vanilla_hireable, entries, vanilla_lvls)}

## Vanilla Event & Origin Backgrounds

{render_table(vanilla_special, entries, vanilla_lvls)}

## Reforged Backgrounds

{render_table(reforged_keys, entries, vanilla_lvls)}

## More Backgrounds & Events (XBE) Backgrounds

{render_table(xbe_keys, entries, vanilla_lvls)}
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
