#!/usr/bin/env python3
"""
Generate BACKGROUND_STATS.md directly from mod config files.

Reads:
  - mod_balanced_backgrounds/config/params.nut (Favored/Disfavored/All-Arounder ranges, talent rules & hire scaling)
  - mod_balanced_backgrounds/config/background_stats.nut (per-background affinities, all-arounder flag, pending levels, notes)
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

# Standard per-level average gain at 0 stars (each star/X adds/subtracts 0.5/level = 5.0 over 10 levels).
LEVELUP_BASE_AVG = {
    "Hitpoints": 3.0,
    "Stamina": 3.0,
    "Bravery": 3.0,
    "Initiative": 4.0,
    "MeleeSkill": 2.0,
    "RangedSkill": 3.0,
    "MeleeDefense": 2.0,
    "RangedDefense": 3.0,
}

# Standard Vanilla 0-star per-level roll range [min, max].
LEVELUP_BASE_RANGE = {
    "Hitpoints": (2, 4),
    "Stamina": (2, 4),
    "Bravery": (2, 4),
    "Initiative": (3, 5),
    "MeleeSkill": (1, 3),
    "RangedSkill": (2, 4),
    "MeleeDefense": (1, 3),
    "RangedDefense": (2, 4),
}

EXCLUDED_TALENT_MAP = {
    "Hitpoints": "Hitpoints",
    "Fatigue": "Stamina",
    "Bravery": "Bravery",
    "Initiative": "Initiative",
    "MeleeSkill": "MeleeSkill",
    "RangedSkill": "RangedSkill",
    "MeleeDefense": "MeleeDefense",
    "RangedDefense": "RangedDefense",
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
    "background.assassin": "Assassin *(+ Southern)*",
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
    "background.assassin_southern",
    "companion_1h_southern_background",
    "companion_2h_southern_background",
    "companion_ranged_southern_background",
}

REFORGED_KEYS = {
    "background.rf_old_swordmaster",
    "background.rf_renowned_swordmaster",
}

TABLE_HEADER = "| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-Around | Extra Lvls | Notes |"
TABLE_SEP = "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |"

L11_HEADER = "| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef |"
L11_SEP = "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |"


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


def parse_int_param(txt: str, name: str, default: int) -> int:
    m = re.search(rf"\b{name}\s*=\s*(-?\d+)", txt)
    return int(m.group(1)) if m else default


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
        "bonus_slots": parse_int_param(txt, "BonusRandomTalentSlots", 1),
        "bonus_extra_chance": parse_int_param(txt, "BonusExtraSlotChance", 10),
        "bonus_two_star_chance": parse_int_param(txt, "BonusTwoStarChance", 30),
        "aa_slots": parse_int_param(txt, "AllArounderRandomTalentSlots", 3),
    }


def parse_background_stats(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    entries = {}
    pattern = re.compile(
        r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(\s*\{([^}]*)\}((?:[^)]*))\)'
    )
    for m in pattern.finditer(txt):
        key = m.group(1) or m.group(2)
        aff = {k: 0 for k in KEYS}
        for bm in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m.group(3)):
            tok, val = bm.group(1), int(bm.group(2))
            if tok in SHORT_TO_KEY:
                aff[SHORT_TO_KEY[tok]] = val

        tail = m.group(4)
        tail_no_str = re.sub(r'"(?:[^"\\]|\\.)*"', "", tail)
        pend = None
        pm = re.search(r"\[\s*(\d+)\s*,\s*(\d+)\s*\]", tail_no_str)
        if pm:
            pend = (int(pm.group(1)), int(pm.group(2)))
        all_arounder = bool(re.search(r"\btrue\b", tail_no_str))
        nm = re.search(r'"((?:[^"\\]|\\.)*)"', tail)
        notes = nm.group(1).replace('\\"', '"') if nm else ""
        entries[key] = (aff, pend, all_arounder, notes)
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


def parse_vanilla_backgrounds(entries: dict) -> dict:
    """Parse Vanilla hireable background attribute ranges and ExcludedTalents from Battle-Brothers-Scripts."""
    bg_dir = os.path.join(REPO_ROOT, "Battle-Brothers-Scripts", "scripts", "skills", "backgrounds")
    out = {}
    hireable_keys = {
        k for k in entries
        if k not in IGNORED_ALIAS_KEYS
        and k not in VANILLA_SPECIAL_KEYS
        and k not in REFORGED_KEYS
        and not k.startswith("background.hackflows_")
    }
    for path in sorted(glob.glob(os.path.join(bg_dir, "*_background.nut"))):
        cls = os.path.basename(path)[:-4]
        if cls == "character_background":
            continue
        # Skip event-only northern assassin in favor of hireable assassin_southern_background.
        if cls == "assassin_background":
            continue
        if cls.endswith("_southern_background") and cls not in ("assassin_southern_background", "slave_southern_background"):
            continue
        txt = open(path, encoding="utf-8", errors="replace").read()
        m_id = re.search(r'this\.m\.ID\s*=\s*"([^"]+)"', txt)
        bg_id = m_id.group(1) if m_id else None
        if cls == "assassin_southern_background":
            key = "background.assassin"
        else:
            key = cls if cls in hireable_keys else bg_id
        if key not in hireable_keys:
            continue

        mods = {k: (0, 0) for k in KEYS}
        m_attr = re.search(r"function onChangeAttributes\(\)(.*?)^\t\}", txt, re.S | re.M)
        if m_attr:
            block = m_attr.group(1)
            for k in KEYS:
                mk = re.search(rf"{k}\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", block)
                if mk:
                    mods[k] = (int(mk.group(1)), int(mk.group(2)))

        excl = set()
        m_ex = re.search(r"this\.m\.ExcludedTalents\s*=\s*\[([^\]]*)\]", txt, re.S)
        if m_ex:
            for tk in re.findall(r"Attributes\.(\w+)", m_ex.group(1)):
                if tk in EXCLUDED_TALENT_MAP:
                    excl.add(EXCLUDED_TALENT_MAP[tk])

        ranges = {
            k: (VANILLA_NEUTRAL[k][0] + mods[k][0], VANILLA_NEUTRAL[k][1] + mods[k][1])
            for k in KEYS
        }
        is_highborn = entries[key][1] is not None
        clean_name = re.sub(r"\s*\*\(\+ Southern\)\*", "", display_name(key))
        out[key] = {
            "name": clean_name,
            "is_highborn": is_highborn,
            "ranges": ranges,
            "excl": excl,
        }
    return out


def _convolve_pmf(a: dict, b: dict) -> dict:
    res = {}
    for va, pa in a.items():
        for vb, pb in b.items():
            res[va + vb] = res.get(va + vb, 0.0) + pa * pb
    return res


def _uniform_pmf(lo: int, hi: int) -> dict:
    n = hi - lo + 1
    return {v: 1.0 / n for v in range(lo, hi + 1)}


def vanilla_l11_avg_and_top10(stat_key: str, lo: int, hi: int, excl: set) -> tuple[float, int]:
    """Compute exact Vanilla L11 average and 90th-percentile (top 10%) threshold via PMF convolution."""
    start_pmf = _uniform_pmf(lo, hi)
    if stat_key in excl:
        t_probs = {0: 1.0}
    else:
        n_elig = 8 - len(excl)
        p_pick = min(3.0 / n_elig, 1.0)
        t_probs = {
            0: 1.0 - p_pick,
            1: p_pick * 0.60,
            2: p_pick * 0.30,
            3: p_pick * 0.10,
        }

    bmin, bmax = LEVELUP_BASE_RANGE[stat_key]
    total_pmf = {}
    for t, pt in t_probs.items():
        if pt <= 0.0:
            continue
        if t == 0:
            step = _uniform_pmf(bmin, bmax)
        elif t == 1:
            step = _uniform_pmf(bmin + 1, bmax)
        elif t == 2:
            step = {bmax: 1.0}
        else:
            step = _uniform_pmf(bmin + 2, bmax + 1)
        acc = start_pmf
        for _ in range(10):
            acc = _convolve_pmf(acc, step)
        for v, pv in acc.items():
            total_pmf[v] = total_pmf.get(v, 0.0) + pt * pv

    avg = sum(v * p for v, p in total_pmf.items())
    cdf = 0.0
    p90 = 0
    for v in sorted(total_pmf):
        cdf += total_pmf[v]
        if cdf >= 0.90:
            p90 = v
            break
    return avg, p90


def render_vanilla_specialized_l11_table(vanilla_bgs: dict) -> str:
    """Build the Vanilla specialized Lowborn vs Highborn L11 comparison table."""
    lines = [
        "| Stat | Specialized Lowborn | Avg Lowborn (Vanilla) | Top 10% Lowborn (Vanilla) | Specialized Highborn | Avg Highborn (Vanilla) | Top 10% Highborn (Vanilla) |",
        "| :--- | :--- | :---: | :---: | :--- | :---: | :---: |",
    ]
    for k in KEYS:
        def pick_best(want_hb: bool):
            scored = []
            for bg in vanilla_bgs.values():
                if bg["is_highborn"] != want_hb:
                    continue
                lo, hi = bg["ranges"][k]
                score = (hi, lo, k not in bg["excl"], len(bg["excl"]))
                scored.append((score, bg))
            scored.sort(key=lambda x: (x[0], x[1]["name"]), reverse=True)
            best_score = scored[0][0]
            tied = sorted([bg["name"] for sc, bg in scored if sc == best_score])
            rep = scored[0][1]
            avg, p90 = vanilla_l11_avg_and_top10(k, rep["ranges"][k][0], rep["ranges"][k][1], rep["excl"])
            return " / ".join(tied), avg, p90

        lb_name, lb_avg, lb_p90 = pick_best(False)
        hb_name, hb_avg, hb_p90 = pick_best(True)
        lines.append(
            f"| **{STAT_LABELS[k]}** | {lb_name} | `{lb_avg:.1f}` | `{lb_p90}` "
            f"| {hb_name} | `{hb_avg:.1f}` | `{hb_p90}` |"
        )
    return "\n".join(lines)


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


def expected_l11_stats(aff: dict, is_aa: bool, params: dict) -> dict:
    """Compute exact expected average Level 11 stats assuming each stat is leveled all 10 times."""
    fav = params["favored"]
    disfav = params["disfavored"]
    aa_bonus = params["all_arounder"]
    bonus_slots = params["bonus_slots"]
    p_extra = params["bonus_extra_chance"] / 100.0
    p_two = params["bonus_two_star_chance"] / 100.0
    aa_slots = params["aa_slots"]

    num_favored = sum(1 for k in KEYS if aff[k] > 0)
    n_cand = sum(1 for k in KEYS if aff[k] >= 0)

    out = {}
    for k in KEYS:
        a = aff[k]
        if a > 0:
            base_avg = 0.5 * (fav[k][0] + fav[k][1])
        elif a < 0:
            base_avg = 0.5 * (disfav[k][0] + disfav[k][1])
        elif is_aa:
            base_avg = 0.5 * (VANILLA_NEUTRAL[k][0] + VANILLA_NEUTRAL[k][1]) + aa_bonus[k]
        else:
            base_avg = 0.5 * (VANILLA_NEUTRAL[k][0] + VANILLA_NEUTRAL[k][1])

        if is_aa or num_favored == 0:
            if a >= 0 and n_cand > 0:
                slots = min(aa_slots, n_cand)
                # Vanilla random talent distribution: 60% 1*, 30% 2*, 10% 3* -> avg 1.5 stars
                e_stars = (slots / n_cand) * 1.5
            else:
                e_stars = float(a)
        else:
            if a < 0 or n_cand == 0:
                e_stars = float(a)
            else:
                e_slots = (1.0 - p_extra) * min(bonus_slots, n_cand) + p_extra * min(bonus_slots + 1, n_cand)
                p_pick = e_slots / n_cand
                e_add = 1.0 if a >= 2 else (1.0 + p_two)
                e_stars = a + p_pick * e_add

        # Over 10 level-ups (L1 -> L11), each star/X shifts expected gain by +/-5.0.
        out[k] = base_avg + 10.0 * LEVELUP_BASE_AVG[k] + 5.0 * e_stars
    return out


def group_hireable_rows(keys_list: list[str], entries: dict) -> list[list[str]]:
    """Group backgrounds sharing the exact same (affinities, all_arounder) into paired rows.
    Lowborn entries come first, Highborn (PendingLevels != null) second."""
    by_sig = {}
    for k in keys_list:
        aff, _pend, aa, _notes = entries[k]
        sig = (aa, tuple(aff[ak] for ak in KEYS))
        by_sig.setdefault(sig, []).append(k)

    groups = []
    for members in by_sig.values():
        members.sort(key=lambda k: (1 if entries[k][1] is not None else 0, display_name(k).lower()))
        groups.append(members)

    groups.sort(key=lambda grp: display_name(grp[0]).lower())
    return groups


def fmt_group_name(members: list[str]) -> str:
    return " / ".join(f"**{display_name(k)}**" for k in members)


def fmt_group_extra_lvls(members: list[str], entries: dict, vanilla_lvls: dict) -> str:
    # Prefer Highborn PendingLevels if any member has one.
    for k in members:
        pend = entries[k][1]
        if pend is not None:
            return fmt_extra_lvls(k, pend, vanilla_lvls)
    return fmt_extra_lvls(members[0], entries[members[0]][1], vanilla_lvls)


def render_table(keys_list: list[str], entries: dict, vanilla_lvls: dict, merge_pairs: bool = False) -> str:
    lines = [TABLE_HEADER, TABLE_SEP]
    groups = group_hireable_rows(keys_list, entries) if merge_pairs else [[k] for k in keys_list]
    for members in groups:
        aff, _pend, aa, notes = entries[members[0]]
        if not notes:
            for k in members:
                if entries[k][3]:
                    notes = entries[k][3]
                    break
        cells = [fmt_group_name(members)]
        for ak in KEYS:
            cells.append(fmt_affinity(aff[ak]))
        cells.append("Yes" if aa else "")
        cells.append(fmt_group_extra_lvls(members, entries, vanilla_lvls))
        cells.append(notes)
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def render_l11_table(keys_list: list[str], entries: dict, params: dict, merge_pairs: bool = False) -> str:
    lines = [L11_HEADER, L11_SEP]
    groups = group_hireable_rows(keys_list, entries) if merge_pairs else [[k] for k in keys_list]
    for members in groups:
        aff, _pend, aa, _notes = entries[members[0]]
        proj = expected_l11_stats(aff, aa, params)
        cells = [fmt_group_name(members)]
        for ak in KEYS:
            val_str = f"{proj[ak]:.1f}"
            if aff[ak] > 0:
                val_str = f"**{val_str}**"
            elif aff[ak] < 0:
                val_str = f"*{val_str}*"
            cells.append(val_str)
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def main() -> int:
    params = parse_params(PARAMS_PATH)
    entries = parse_background_stats(BG_STATS_PATH)
    vanilla_lvls = parse_vanilla_levels()
    vanilla_bgs = parse_vanilla_backgrounds(entries)
    vanilla_l11_table = render_vanilla_specialized_l11_table(vanilla_bgs)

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

    # Deterministic per-tier Level 11 baseline (before random bonus stars).
    l11_tier_rows = "\n".join(
        f"| **{STAT_LABELS[k]}** "
        f"| `{0.5 * (disfav[k][0] + disfav[k][1]) + 10 * LEVELUP_BASE_AVG[k] - 10:.1f}` "
        f"| `{0.5 * (disfav[k][0] + disfav[k][1]) + 10 * LEVELUP_BASE_AVG[k] - 5:.1f}` "
        f"| `{0.5 * (VANILLA_NEUTRAL[k][0] + VANILLA_NEUTRAL[k][1]) + 10 * LEVELUP_BASE_AVG[k]:.1f}` "
        f"| `{0.5 * (VANILLA_NEUTRAL[k][0] + VANILLA_NEUTRAL[k][1]) + aa[k] + 10 * LEVELUP_BASE_AVG[k] + 5 * (params['aa_slots'] / 8.0 * 1.5):.1f}` "
        f"| `{0.5 * (fav[k][0] + fav[k][1]) + 10 * LEVELUP_BASE_AVG[k] + 5:.1f}` "
        f"| `{0.5 * (fav[k][0] + fav[k][1]) + 10 * LEVELUP_BASE_AVG[k] + 10:.1f}` |"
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
- **Random Bonus Stars**: Specialized backgrounds normally roll **{params['bonus_slots']}** additional non-disfavored attribute (with a rare **{params['bonus_extra_chance']}%** chance for **{params['bonus_slots'] + 1}**) for `+1` ({100 - params['bonus_two_star_chance']}%) or `+2` ({params['bonus_two_star_chance']}%) bonus stars (capped at `★★★`). Negative stars **only** appear on disfavored stats.
- **`All-Around` (`Yes`)**: Slightly elevated Vanilla-variance rolls across all 8 stats, no favored/disfavored stats, and standard Vanilla {params['aa_slots']}-stat random talents.
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats. Every hireable Highborn shares a row and identical statline with its Lowborn twin (`Lowborn / Highborn`); `Extra Lvls` applies to the Highborn twin only (the Lowborn twin starts at Level 1).
- **Hiring Cost Scaling (by total `BrosHired` in run)**: {hire_str} *(plus Highborn pending level surcharge and 20%-discounted gear)*. All brothers receive modest lowborn daily wages (`8c/day` at L1, scaling gently with level).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's profile automatically.

---

## Vanilla Backgrounds (Hireable)

{render_table(vanilla_hireable, entries, vanilla_lvls, merge_pairs=True)}

## Vanilla Event & Origin Backgrounds

{render_table(vanilla_special, entries, vanilla_lvls)}

## Reforged Backgrounds

{render_table(reforged_keys, entries, vanilla_lvls)}

## More Backgrounds & Events (XBE) Backgrounds

{render_table(xbe_keys, entries, vanilla_lvls, merge_pairs=True)}

---

## Expected Average Level 11 Stats (Leveled Every Time)

Each value below is the **expected average Level 11 stat** for a newly recruited brother assuming that attribute is leveled on all **10** level-ups (`L1 → L11`), excluding traits/gear/perks and **including** the expected contribution of random bonus talent stars across that background's eligible non-disfavored stats. **Bold** values mark Favored (`★` / `★★`) stats; *italic* values mark Disfavored (`X` / `XX`) stats. Under **Hardened**, add `+5` to HP.

### Baseline Level 11 Averages by Tier *(before random bonus stars on specialized backgrounds)*

| Stat | `XX` (-2) | `X` (-1) | Neutral (0) | All-Arounder *(incl. 3★ pool)* | `★` (+1) | `★★` (+2) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
{l11_tier_rows}

### Vanilla Specialized Level 11 Comparison *(Best Stat-Max Background per Class)*

For comparison, each row below picks the Vanilla hireable Lowborn and Highborn background with the highest Vanilla maximum roll in that stat (tie-breaking on highest minimum and talent eligibility) and computes its exact Vanilla Level 11 **Average** and **Top 10%** (90th percentile) assuming that stat is leveled all 10 times under Vanilla's 3-random-star talent distribution (including each background's Vanilla `ExcludedTalents`).

{vanilla_l11_table}

### Vanilla Backgrounds (Hireable) — Expected Level 11

{render_l11_table(vanilla_hireable, entries, params, merge_pairs=True)}

### Vanilla Event & Origin Backgrounds — Expected Level 11

{render_l11_table(vanilla_special, entries, params)}

### Reforged Backgrounds — Expected Level 11

{render_l11_table(reforged_keys, entries, params)}

### More Backgrounds & Events (XBE) Backgrounds — Expected Level 11

{render_l11_table(xbe_keys, entries, params, merge_pairs=True)}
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
