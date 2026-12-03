#!/usr/bin/env python3
"""
Generate BACKGROUND_STATS.md directly from mod config files.

Reads:
  - mod_balanced_backgrounds/config/params.nut (global Resolve / Ranged Skill bonuses)
  - mod_balanced_backgrounds/config/background_stats.nut (per-background modifiers & pending level-ups)
  - Battle-Brothers-Scripts/, mod-reforged/, battle-brothers-xbe/ (for Vanilla/mod comparison diffs)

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

SHORT = {
    "Hitpoints": "HP",
    "Stamina": "Fat",
    "Bravery": "Res",
    "Initiative": "Ini",
    "MeleeSkill": "MAtk",
    "RangedSkill": "RAtk",
    "MeleeDefense": "MDef",
    "RangedDefense": "RDef",
}

VANILLA_BASE = {
    "Hitpoints": (50, 60),
    "Stamina": (90, 100),
    "Bravery": (30, 40),
    "Initiative": (100, 110),
    "MeleeSkill": (47, 57),
    "RangedSkill": (32, 42),
    "MeleeDefense": (0, 5),
    "RangedDefense": (0, 5),
}

# Bytecode-verified fallbacks for the 2 Vanilla scripts whose decompiled arrays are empty
# in ninkjin/Battle-Brothers-Scripts.
VANILLA_OVERRIDES = {
    "background.executioner": {
        "Hitpoints": (10, 7),
        "Bravery": (12, 10),
        "Stamina": (9, 14),
        "Initiative": (-5, -5),
        "MeleeSkill": (6, 8),
        "RangedSkill": (-5, 0),
        "MeleeDefense": (-5, 0),
        "RangedDefense": (-5, -5),
    },
    "nomad_ranged_background": {
        "Hitpoints": (0, 0),
        "Bravery": (0, -3),
        "Stamina": (2, 0),
        "Initiative": (0, 0),
        "MeleeSkill": (5, 3),
        "RangedSkill": (15, 14),
        "MeleeDefense": (5, 3),
        "RangedDefense": (6, 5),
    },
}

DISPLAY_NAMES = {
    "background.adventurous_noble": "Adventurous Noble",
    "background.anatomist": "Anatomist",
    "background.apprentice": "Apprentice *(Baseline)*",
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

HEADER_COLS = (
    "| Background | HP Min | HP Max | Fat Min | Fat Max | Res Min | Res Max | Ini Min | Ini Max | "
    "MAtk Min | MAtk Max | RAtk Min | RAtk Max | MDef Min | MDef Max | RDef Min | RDef Max | Extra Lvls |"
)
SEP_COLS = "| :--- | " + " | ".join([":---:"] * 17) + " |"


def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def parse_global_bonuses(path: str) -> tuple[int, int]:
    txt = strip_comments(open(path, encoding="utf-8").read())
    m_res = re.search(r"GlobalBraveryBonus\s*=\s*(-?\d+)", txt)
    m_ratk = re.search(r"GlobalRangedSkillBonus\s*=\s*(-?\d+)", txt)
    res_bonus = int(m_res.group(1)) if m_res else 7
    ratk_bonus = int(m_ratk.group(1)) if m_ratk else 7
    return res_bonus, ratk_bonus


def parse_background_stats(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    entries = {}
    for m in re.finditer(r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(([^)]+)\)', txt):
        key = m.group(1) or m.group(2)
        pairs = re.findall(r"\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", m.group(3))
        if len(pairs) < 8:
            continue
        attrs = {KEYS[i]: (int(pairs[i][0]), int(pairs[i][1])) for i in range(8)}
        pend = (int(pairs[8][0]), int(pairs[8][1])) if len(pairs) > 8 else None
        entries[key] = (attrs, pend)
    return entries


def parse_vanilla_sources() -> tuple[dict, dict]:
    vanilla_attrs = {}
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
            m_fn = re.search(r"function\s+onChangeAttributes\s*\(\s*\)(.*?)\n\t\}", txt, re.S)
            attrs = {k: (0, 0) for k in KEYS}
            if m_fn:
                body = m_fn.group(1)
                for k in KEYS:
                    ma = re.search(rf"{k}\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", body)
                    if ma:
                        attrs[k] = (int(ma.group(1)), int(ma.group(2)))
            m_lvl = re.search(r"this\.m\.Level\s*=\s*([^\n;]+)", txt)
            lvl = m_lvl.group(1).strip() if m_lvl else None
            vanilla_attrs[cls] = attrs
            vanilla_lvls[cls] = lvl
            if m_id:
                vanilla_attrs[m_id.group(1)] = attrs
                vanilla_lvls[m_id.group(1)] = lvl

    for k, v in VANILLA_OVERRIDES.items():
        vanilla_attrs[k] = v

    if "background.swordmaster" in vanilla_attrs:
        vanilla_attrs["background.rf_old_swordmaster"] = vanilla_attrs["background.swordmaster"]
    if "background.gladiator" in vanilla_attrs:
        vanilla_attrs["gladiator_origin_background"] = vanilla_attrs["background.gladiator"]
        vanilla_attrs["old_gladiator_background"] = vanilla_attrs["background.gladiator"]
    if "background.paladin" in vanilla_attrs:
        vanilla_attrs["old_paladin_background"] = vanilla_attrs["background.paladin"]

    return vanilla_attrs, vanilla_lvls


def display_name(key: str) -> str:
    if key in DISPLAY_NAMES:
        return DISPLAY_NAMES[key]
    if key.startswith("background.hackflows_"):
        return key.replace("background.hackflows_", "").replace("_", " ").title()
    return key.replace("background.", "").replace("_background", "").replace("_", " ").title()


def fmt_signed(n: int) -> str:
    return "0" if n == 0 else f"{n:+d}"


def fmt_mod_pair(pair: tuple[int, int]) -> str:
    lo, hi = pair
    if lo == 0 and hi == 0:
        return "0"
    if lo == hi:
        return f"{lo:+d}"
    return f"{lo:+d}/{hi:+d}"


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


def fmt_vanilla_diff(key: str, new_attrs: dict, vanilla_attrs: dict, res_bonus: int, ratk_bonus: int) -> str:
    v = vanilla_attrs.get(key)
    if not v:
        return "*(reference repo not cloned)*"
    diffs = []
    for k in KEYS:
        if v[k] != new_attrs[k]:
            diffs.append(f"{SHORT[k]} {fmt_mod_pair(v[k])}→{fmt_mod_pair(new_attrs[k])}")
    if not diffs:
        return f"Unchanged relative to baseline (+{res_bonus}/+{res_bonus} Res & +{ratk_bonus}/+{ratk_bonus} RAtk global only)"
    return ", ".join(diffs)


def render_ranges_table(keys_list: list[str], entries: dict, mod_base: dict, vanilla_lvls: dict) -> str:
    lines = [HEADER_COLS, SEP_COLS]
    for k in keys_list:
        attrs, pend = entries[k]
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            lo = mod_base[ak][0] + attrs[ak][0]
            hi = mod_base[ak][1] + attrs[ak][1]
            cells.extend([str(lo), str(hi)])
        cells.append(fmt_extra_lvls(k, pend, vanilla_lvls))
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def render_deltas_table(keys_list: list[str], entries: dict, vanilla_lvls: dict) -> str:
    lines = [HEADER_COLS, SEP_COLS]
    for k in keys_list:
        attrs, pend = entries[k]
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            lo, hi = attrs[ak]
            cells.extend([fmt_signed(lo), fmt_signed(hi)])
        cells.append(fmt_extra_lvls(k, pend, vanilla_lvls))
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def render_changes_table(keys_list: list[str], entries: dict, vanilla_attrs: dict, res_bonus: int, ratk_bonus: int) -> str:
    lines = [
        f"| Background | Relative-to-Baseline Modifier Changes (Before Global +{res_bonus}/+{res_bonus} Res & +{ratk_bonus}/+{ratk_bonus} RAtk) |",
        "| :--- | :--- |",
    ]
    for k in keys_list:
        attrs, _ = entries[k]
        lines.append(f"| **{display_name(k)}** | {fmt_vanilla_diff(k, attrs, vanilla_attrs, res_bonus, ratk_bonus)} |")
    return "\n".join(lines)


def main() -> int:
    res_bonus, ratk_bonus = parse_global_bonuses(PARAMS_PATH)
    entries = parse_background_stats(BG_STATS_PATH)
    vanilla_attrs, vanilla_lvls = parse_vanilla_sources()

    mod_base = dict(VANILLA_BASE)
    mod_base["Bravery"] = (VANILLA_BASE["Bravery"][0] + res_bonus, VANILLA_BASE["Bravery"][1] + res_bonus)
    mod_base["RangedSkill"] = (VANILLA_BASE["RangedSkill"][0] + ratk_bonus, VANILLA_BASE["RangedSkill"][1] + ratk_bonus)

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

    md = f"""# Background Stats

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

This document lists every case-by-case background stat modifier and starting extra level-up range implemented in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut).

## Baseline (Apprentice / Human Base)

All backgrounds receive a global **`+{res_bonus}/+{res_bonus}`** bonus to **Resolve** and **`+{ratk_bonus}/+{ratk_bonus}`** to **Ranged Skill** relative to Vanilla Battle Brothers so that reliable bannermen and ranged brothers can be found across all backgrounds without extreme background stat gaps.

| Stat | Vanilla Min | Vanilla Max | Balanced Min | Balanced Max |
| :--- | :---: | :---: | :---: | :---: |
| **Hitpoints (HP)** | {VANILLA_BASE['Hitpoints'][0]} | {VANILLA_BASE['Hitpoints'][1]} | **{mod_base['Hitpoints'][0]}** | **{mod_base['Hitpoints'][1]}** |
| **Fatigue (Fat)** | {VANILLA_BASE['Stamina'][0]} | {VANILLA_BASE['Stamina'][1]} | **{mod_base['Stamina'][0]}** | **{mod_base['Stamina'][1]}** |
| **Resolve (Res)** | {VANILLA_BASE['Bravery'][0]} | {VANILLA_BASE['Bravery'][1]} | **{mod_base['Bravery'][0]}** | **{mod_base['Bravery'][1]}** |
| **Initiative (Ini)** | {VANILLA_BASE['Initiative'][0]} | {VANILLA_BASE['Initiative'][1]} | **{mod_base['Initiative'][0]}** | **{mod_base['Initiative'][1]}** |
| **Melee Skill (MAtk)** | {VANILLA_BASE['MeleeSkill'][0]} | {VANILLA_BASE['MeleeSkill'][1]} | **{mod_base['MeleeSkill'][0]}** | **{mod_base['MeleeSkill'][1]}** |
| **Ranged Skill (RAtk)** | {VANILLA_BASE['RangedSkill'][0]} | {VANILLA_BASE['RangedSkill'][1]} | **{mod_base['RangedSkill'][0]}** | **{mod_base['RangedSkill'][1]}** |
| **Melee Defense (MDef)** | {VANILLA_BASE['MeleeDefense'][0]} | {VANILLA_BASE['MeleeDefense'][1]} | **{mod_base['MeleeDefense'][0]}** | **{mod_base['MeleeDefense'][1]}** |
| **Ranged Defense (RDef)** | {VANILLA_BASE['RangedDefense'][0]} | {VANILLA_BASE['RangedDefense'][1]} | **{mod_base['RangedDefense'][0]}** | **{mod_base['RangedDefense'][1]}** |

### Notes

- **Sections**:
  1. [Base Stat Ranges](#base-stat-ranges) — actual in-game Level-1 Min / Max stat rolls for every background, with extra starting level-ups (`Extra Lvls`) in the final column.
  2. [Stat Deltas Relative to Apprentice](#stat-deltas-relative-to-apprentice) — exact Min / Max modifiers relative to the Balanced Backgrounds Apprentice baseline above (Apprentice = `0` across all stats), with extra starting level-ups (`Extra Lvls`) in the final column.
  3. [Changes vs. Vanilla / Mod Base](#changes-vs-vanilla--mod-base) — concise summary of each background's relative-to-Apprentice modifier changes (`old → new`, prior to the global `+{res_bonus}/+{res_bonus}` Res and `+{ratk_bonus}/+{ratk_bonus}` RAtk shift).
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's modifiers automatically.
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual.
- **Origin starts**: Day-1 Origin starting brothers keep their scenario starting levels.
- **Unknown third-party modded backgrounds**: Any background not listed below automatically has its modifiers gently clamped (`HP/MAtk: [-5, +5]`, `Fat/RAtk: [-5, +6]`, `MDef/RDef: [-4, +4]`, `Res: [-10, +12]`, `Ini: [-12, +15]`) plus the global `+{res_bonus}/+{res_bonus}` Resolve and `+{ratk_bonus}/+{ratk_bonus}` Ranged Skill bonus.

---

## Base Stat Ranges

Actual in-game Level-1 Min and Max stat rolls, with extra starting level-ups (`Extra Lvls`) in the final column.

### Vanilla Backgrounds (Hireable)

{render_ranges_table(vanilla_hireable, entries, mod_base, vanilla_lvls)}

### Vanilla Event & Origin Backgrounds

{render_ranges_table(vanilla_special, entries, mod_base, vanilla_lvls)}

### Reforged Backgrounds

{render_ranges_table(reforged_keys, entries, mod_base, vanilla_lvls)}

### More Backgrounds & Events (XBE) Backgrounds

{render_ranges_table(xbe_keys, entries, mod_base, vanilla_lvls)}

---

## Stat Deltas Relative to Apprentice

Per-background Min and Max stat modifiers relative to the Balanced Backgrounds Apprentice baseline (`HP {mod_base['Hitpoints'][0]}–{mod_base['Hitpoints'][1]}`, `Fat {mod_base['Stamina'][0]}–{mod_base['Stamina'][1]}`, `Res {mod_base['Bravery'][0]}–{mod_base['Bravery'][1]}`, `Ini {mod_base['Initiative'][0]}–{mod_base['Initiative'][1]}`, `MAtk {mod_base['MeleeSkill'][0]}–{mod_base['MeleeSkill'][1]}`, `RAtk {mod_base['RangedSkill'][0]}–{mod_base['RangedSkill'][1]}`, `MDef {mod_base['MeleeDefense'][0]}–{mod_base['MeleeDefense'][1]}`, `RDef {mod_base['RangedDefense'][0]}–{mod_base['RangedDefense'][1]}`), with extra starting level-ups (`Extra Lvls`) in the final column.

### Vanilla Backgrounds (Hireable)

{render_deltas_table(vanilla_hireable, entries, vanilla_lvls)}

### Vanilla Event & Origin Backgrounds

{render_deltas_table(vanilla_special, entries, vanilla_lvls)}

### Reforged Backgrounds

{render_deltas_table(reforged_keys, entries, vanilla_lvls)}

### More Backgrounds & Events (XBE) Backgrounds

{render_deltas_table(xbe_keys, entries, vanilla_lvls)}

---

## Changes vs. Vanilla / Mod Base

Summary of how each background's relative-to-Apprentice stat modifiers were trimmed or buffed compared to its original Vanilla / Reforged / XBE definition (before adding the global `+{res_bonus}/+{res_bonus}` Resolve and `+{ratk_bonus}/+{ratk_bonus}` Ranged Skill bonus).

### Vanilla Backgrounds (Hireable)

{render_changes_table(vanilla_hireable, entries, vanilla_attrs, res_bonus, ratk_bonus)}

### Vanilla Event & Origin Backgrounds

{render_changes_table(vanilla_special, entries, vanilla_attrs, res_bonus, ratk_bonus)}

### Reforged Backgrounds

{render_changes_table(reforged_keys, entries, vanilla_attrs, res_bonus, ratk_bonus)}

### More Backgrounds & Events (XBE) Backgrounds

{render_changes_table(xbe_keys, entries, vanilla_attrs, res_bonus, ratk_bonus)}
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
