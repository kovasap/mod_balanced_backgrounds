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
import itertools
import os
import random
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

STAT_TIERS = {
    "MeleeSkill": ("Primary", 4),
    "MeleeDefense": ("Primary", 4),
    "Stamina": ("Secondary", 2),
    "Bravery": ("Secondary", 2),
    "RangedSkill": ("Secondary", 2),
    "Hitpoints": ("Tertiary", 1),
    "Initiative": ("Tertiary", 1),
    "RangedDefense": ("Tertiary", 1),
}

STAT_SHORT = {
    "Hitpoints": "HP",
    "Stamina": "Fat",
    "Bravery": "Res",
    "Initiative": "Ini",
    "MeleeSkill": "MAtk",
    "RangedSkill": "RAtk",
    "MeleeDefense": "MDef",
    "RangedDefense": "RDef",
}

MAX_BUDGET = 7

# Precompute all 33 maximal valid 6- and 7-point profiles (no full stat tier).
def _build_maximal_profiles() -> list[frozenset[str]]:
    prim = ["MeleeSkill", "MeleeDefense"]
    sec = ["Stamina", "Bravery", "RangedSkill"]
    tert = ["Hitpoints", "Initiative", "RangedDefense"]
    out = []
    # 18 of 4+2+1 = 7 pts
    for p in prim:
        for s in sec:
            for t in tert:
                out.append(frozenset((p, s, t)))
    # 6 of 4+1+1 = 6 pts
    for p in prim:
        for t1, t2 in itertools.combinations(tert, 2):
            out.append(frozenset((p, t1, t2)))
    # 9 of 2+2+1+1 = 6 pts
    for s1, s2 in itertools.combinations(sec, 2):
        for t1, t2 in itertools.combinations(tert, 2):
            out.append(frozenset((s1, s2, t1, t2)))
    return out


MAXIMAL_PROFILES = _build_maximal_profiles()
PRIMARY_KEYS = frozenset(("MeleeSkill", "MeleeDefense"))


def matching_maximal_profiles(aff: dict) -> list[frozenset[str]]:
    sig = frozenset(k for k in KEYS if aff[k] > 0)
    return [m for m in MAXIMAL_PROFILES if sig <= m]


def signature_summary(aff: dict) -> tuple[int, int, int, float]:
    """Return (min_rand, max_rand, outcome_count, primary_pct) for a signature."""
    sig = frozenset(k for k in KEYS if aff[k] > 0)
    matches = [m for m in MAXIMAL_PROFILES if sig <= m]
    if not matches:
        return 0, 0, 0, 0.0
    extras = [len(m) - len(sig) for m in matches]
    prim_cnt = sum(1 for m in matches if m & PRIMARY_KEYS)
    return min(extras), max(extras), len(matches), 100.0 * prim_cnt / len(matches)


TABLE_HEADER = "| Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | Sig Pts | +Rnd (Builds) | Extra Lvls | Notes |"
TABLE_SEP = "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |"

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


def _expected_l11_concrete(aff: dict, is_aa: bool, params: dict) -> dict:
    """Compute exact expected average Level 11 stats for one concrete rolled profile."""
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

        out[k] = base_avg + 10.0 * LEVELUP_BASE_AVG[k] + 5.0 * e_stars
    return out


def expected_l11_stats(aff: dict, is_aa: bool, params: dict) -> dict:
    """Compute exact expected average Level 11 stats averaged uniformly over all maximal
    6- and 7-point profiles extending this background's guaranteed signature."""
    matches = matching_maximal_profiles(aff)
    if not matches:
        return _expected_l11_concrete(aff, is_aa, params)
    totals = {k: 0.0 for k in KEYS}
    for m in matches:
        concrete = {k: (1 if k in m else 0) for k in KEYS}
        d = _expected_l11_concrete(concrete, False, params)
        for k in KEYS:
            totals[k] += d[k]
    n = float(len(matches))
    return {k: totals[k] / n for k in KEYS}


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


def profile_cost(aff: dict) -> int:
    return sum(STAT_TIERS[k][1] for k in KEYS if aff[k] > 0)


def profile_shape(aff: dict) -> tuple[int, ...]:
    return tuple(sorted((STAT_TIERS[k][1] for k in KEYS if aff[k] > 0), reverse=True))


def validate_rules(entries: dict) -> None:
    """Enforce 1-2 stat Guaranteed Signatures, max 6 sig pts, no full tier, valid completion
    to the 33 maximal 6-7 pt profiles, and Lowborn parity for every Highborn background."""
    tier_sets = {
        "Primary": frozenset(k for k, (t, _c) in STAT_TIERS.items() if t == "Primary"),
        "Secondary": frozenset(k for k, (t, _c) in STAT_TIERS.items() if t == "Secondary"),
        "Tertiary": frozenset(k for k, (t, _c) in STAT_TIERS.items() if t == "Tertiary"),
    }
    errors = []
    lowborn_sigs = set()
    highborn_entries = []

    for k, (aff, pend, aa, _notes) in entries.items():
        if aa:
            errors.append(f"{k}: All-Arounder is not allowed")
        for ak in KEYS:
            if aff[ak] < 0:
                errors.append(f"{k}: disfavored stat {ak} ({aff[ak]}) is not allowed")
            if aff[ak] > 1:
                errors.append(f"{k}: highly favored stat {ak} ({aff[ak]}) is not allowed")
        fset = frozenset(ak for ak in KEYS if aff[ak] > 0)
        if not (1 <= len(fset) <= 2):
            errors.append(f"{k}: signature must have 1 or 2 favored stats, got {len(fset)} ({sorted(fset)})")
        cost = profile_cost(aff)
        if cost == 0 or cost > 6:
            errors.append(f"{k}: signature budget {cost} out of range 1..6")
        for tname, tset in tier_sets.items():
            if tset <= fset:
                errors.append(f"{k}: favors all {tname} stats ({sorted(tset)})")
        if not matching_maximal_profiles(aff):
            errors.append(f"{k}: signature {sorted(fset)} has no valid 6-7 pt maximal completion")
        if pend is None:
            lowborn_sigs.add(fset)
        else:
            highborn_entries.append((k, fset))

    for k, fset in highborn_entries:
        if fset not in lowborn_sigs:
            errors.append(f"Highborn {k} ({sorted(fset)}) has no Lowborn background sharing its signature")

    if errors:
        raise ValueError("Background stats rule violations:\n  " + "\n  ".join(errors))


def render_profile_overview(hireable_keys: list[str], entries: dict) -> str:
    """Render all 1- and 2-stat Guaranteed Signatures and the hireable backgrounds assigned to each."""
    by_fset = {}
    for k in hireable_keys:
        aff = entries[k][0]
        fset = frozenset(ak for ak in KEYS if aff[ak] > 0)
        by_fset.setdefault(fset, []).append(k)

    rows = []
    for fset, members in sorted(
        by_fset.items(),
        key=lambda item: (
            -len(item[0]),
            -sum(STAT_TIERS[ak][1] for ak in item[0]),
            tuple(-STAT_TIERS[ak][1] for ak in sorted(item[0], key=lambda x: (-STAT_TIERS[x][1], KEYS.index(x)))),
            tuple(KEYS.index(ak) for ak in sorted(item[0], key=lambda x: (-STAT_TIERS[x][1], KEYS.index(x)))),
        ),
    ):
        ordered = sorted(fset, key=lambda x: (-STAT_TIERS[x][1], KEYS.index(x)))
        cost = sum(STAT_TIERS[ak][1] for ak in ordered)
        shape = "+".join(str(STAT_TIERS[ak][1]) for ak in ordered)
        stat_str = ", ".join(f"{STAT_SHORT[ak]}★" for ak in ordered)
        sample_aff = {ak: (1 if ak in fset else 0) for ak in KEYS}
        min_r, max_r, out_cnt, prim_pct = signature_summary(sample_aff)
        rnd_str = f"+{min_r}" if min_r == max_r else f"+{min_r}–{max_r}"
        members_sorted = sorted(members, key=lambda k: (1 if entries[k][1] is not None else 0, display_name(k).lower()))
        names = ", ".join(
            f"**{display_name(k)}**" if entries[k][1] is not None else display_name(k)
            for k in members_sorted
        )
        rows.append(
            f"| {stat_str} | `{shape}` (`{cost}`) | `{rnd_str}` ({out_cnt}) | {prim_pct:.0f}% | {len(members)} | {names} |"
        )

    header = [
        "| Guaranteed Signature | Shape (Pts) | +Rnd (Builds) | Primary % | Count | Hireable Backgrounds *(**bold** = Highborn / Extra Lvls)* |",
        "| :--- | :---: | :---: | :---: | :---: | :--- |",
    ]
    return "\n".join(header + rows)


def render_table(keys_list: list[str], entries: dict, vanilla_lvls: dict) -> str:
    lines = [TABLE_HEADER, TABLE_SEP]
    for k in keys_list:
        aff, pend, _aa, notes = entries[k]
        min_r, max_r, out_cnt, _prim_pct = signature_summary(aff)
        rnd_str = f"+{min_r} ({out_cnt})" if min_r == max_r else f"+{min_r}–{max_r} ({out_cnt})"
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            cells.append(fmt_affinity(aff[ak]))
        cells.append(str(profile_cost(aff)))
        cells.append(rnd_str)
        cells.append(fmt_extra_lvls(k, pend, vanilla_lvls))
        cells.append(notes)
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def render_l11_table(keys_list: list[str], entries: dict, params: dict) -> str:
    lines = [L11_HEADER, L11_SEP]
    for k in keys_list:
        aff, _pend, aa, _notes = entries[k]
        proj = expected_l11_stats(aff, aa, params)
        cells = [f"**{display_name(k)}**"]
        for ak in KEYS:
            val_str = f"{proj[ak]:.1f}"
            if aff[ak] > 0:
                val_str = f"**{val_str}**"
            cells.append(val_str)
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def _roll_levelup_gain(rng: random.Random, stat_key: str, talent: int) -> int:
    lo, hi = LEVELUP_BASE_RANGE[stat_key]
    if talent < 0:
        return rng.randint(lo, max(lo, hi + talent))
    if talent == 0:
        return rng.randint(lo, hi)
    if talent == 1:
        return rng.randint(lo + 1, hi)
    if talent == 2:
        return hi
    return rng.randint(lo + 2, hi + 1)


def _sim_gen_vanilla_bro(rng: random.Random, vbg: dict) -> tuple[dict, dict]:
    base = {k: rng.randint(vbg["ranges"][k][0], vbg["ranges"][k][1]) for k in KEYS}
    talents = {k: 0 for k in KEYS}
    pool = [k for k in KEYS if k not in vbg["excl"]]
    for k in rng.sample(pool, min(3, len(pool))):
        r = rng.randint(1, 100)
        talents[k] = 1 if r <= 60 else (2 if r <= 90 else 3)
    return base, talents


def _sim_gen_bb_bro(rng: random.Random, entry: tuple, params: dict) -> tuple[dict, dict]:
    sig_aff, _pend, is_aa, _notes = entry
    fav = params["favored"]
    disfav = params["disfavored"]
    aa = params["all_arounder"]
    base = {}
    talents = {k: 0 for k in KEYS}
    if is_aa:
        for k in KEYS:
            lo, hi = VANILLA_NEUTRAL[k]
            base[k] = rng.randint(lo + aa[k], hi + aa[k])
        for k in rng.sample(KEYS, min(params["aa_slots"], len(KEYS))):
            r = rng.randint(1, 100)
            talents[k] = 1 if r <= 60 else (2 if r <= 90 else 3)
    else:
        matches = matching_maximal_profiles(sig_aff)
        chosen = rng.choice(matches) if matches else frozenset(k for k in KEYS if sig_aff[k] > 0)
        aff = {k: (1 if k in chosen else 0) for k in KEYS}
        non_dis = []
        for k in KEYS:
            a = aff[k]
            if a > 0:
                lo, hi = fav[k]
                talents[k] = a
                non_dis.append(k)
            elif a < 0:
                lo, hi = disfav[k]
                talents[k] = a
            else:
                lo, hi = VANILLA_NEUTRAL[k]
                non_dis.append(k)
            base[k] = rng.randint(lo, hi)
        slots = params["bonus_slots"] + (
            1 if params["bonus_extra_chance"] > 0 and rng.randint(1, 100) <= params["bonus_extra_chance"] else 0
        )
        avail = [k for k in non_dis if talents[k] < 3]
        for k in rng.sample(avail, min(slots, len(avail))):
            add = 2 if rng.randint(1, 100) <= params["bonus_two_star_chance"] else 1
            talents[k] = min(3, talents[k] + add)
    return base, talents


def _sim_level_up(rng: random.Random, base: dict, talents: dict, policy) -> dict:
    cur = dict(base)
    for _ in range(10):
        rolls = {k: _roll_levelup_gain(rng, k, talents[k]) for k in KEYS}
        for k in policy(cur, rolls):
            cur[k] += rolls[k]
    return cur


def _pol_fat_neut(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Bravery":
            return r * (2.2 if cur[k] < 45 else (1.4 if cur[k] < 55 else 0.4))
        if k == "Stamina":
            return r * (1.3 if cur[k] < 95 else (0.9 if cur[k] < 105 else 0.2))
        return r * (1.6 if cur[k] < 85 else 1.2)
    return ["MeleeSkill", "MeleeDefense", max(("Hitpoints", "Bravery", "Stamina"), key=score)]


def _pol_bf_zerker(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Bravery":
            return r * (1.8 if cur[k] < 45 else (1.1 if cur[k] < 52 else 0.2))
        if k == "Hitpoints":
            return r * (1.7 if cur[k] < 72 else (1.15 if cur[k] < 85 else 0.5))
        return r * 1.35
    return ["MeleeSkill", "MeleeDefense", max(("Stamina", "Hitpoints", "Bravery"), key=score)]


def _pol_nimble_dodge(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Bravery":
            return r * (1.9 if cur[k] < 42 else (1.0 if cur[k] < 48 else 0.1))
        if k == "Hitpoints":
            return r * (1.5 if cur[k] < 85 else (1.15 if cur[k] < 100 else 0.7))
        return r * 0.85
    return ["MeleeSkill", "MeleeDefense", max(("Hitpoints", "Initiative", "Bravery"), key=score)]


def _pol_archer(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Hitpoints":
            return r * (1.6 if cur[k] < 70 else (1.0 if cur[k] < 85 else 0.4))
        if k == "Stamina":
            return r * (1.4 if cur[k] < 115 else (1.05 if cur[k] < 128 else 0.5))
        if k == "Bravery":
            return r * (1.3 if cur[k] < 45 else 0.2)
        if k == "RangedDefense":
            return r * 0.95
        return r * 0.7
    cands = sorted(("Stamina", "Hitpoints", "Bravery", "RangedDefense", "Initiative"), key=score, reverse=True)
    return ["RangedSkill", cands[0], cands[1]]


def _pol_hybrid(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "MeleeDefense":
            return r * 1.5
        if k == "Hitpoints":
            return r * (1.35 if cur[k] < 75 else 0.9)
        if k == "Stamina":
            return r * (1.2 if cur[k] < 110 else 0.7)
        return r * (1.3 if cur[k] < 45 else 0.3)
    return ["MeleeSkill", "RangedSkill", max(("MeleeDefense", "Hitpoints", "Stamina", "Bravery"), key=score)]


def _pol_banner(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Stamina":
            return r * (1.35 if cur[k] < 120 else 0.9)
        if k == "Hitpoints":
            return r * (1.35 if cur[k] < 80 else 0.9)
        return r * 1.25
    return ["Bravery", "MeleeSkill", max(("Stamina", "Hitpoints", "MeleeDefense"), key=score)]


def _pol_tank(cur: dict, rolls: dict) -> list[str]:
    def score(k: str) -> float:
        r = rolls[k]
        if k == "Bravery":
            return r * (1.35 if cur[k] < 60 else (1.0 if cur[k] < 75 else 0.5))
        if k == "Hitpoints":
            return r * (1.35 if cur[k] < 95 else 1.05)
        return r * (1.35 if cur[k] < 125 else 1.0)
    cands = sorted(("Hitpoints", "Stamina", "Bravery"), key=score, reverse=True)
    return ["MeleeDefense", cands[0], cands[1]]


def _core6_sum(d: dict) -> float:
    return d["Hitpoints"] + d["Stamina"] + d["Bravery"] + d["Initiative"] + d["MeleeSkill"] + d["MeleeDefense"]


def render_holistic_comparison_section(entries: dict, params: dict, vanilla_bgs: dict, n_trials: int = 2000) -> str:
    """Render deterministic-seeded holistic L1 stat budget & L11 30-pick archetype comparison tables."""
    if not vanilla_bgs:
        return "_(Holistic Vanilla comparison skipped: `Battle-Brothers-Scripts/` not found.)_"

    rng = random.Random(20261215)

    # --- 1. Holistic Level-1 Stat Budget ---
    v_low = [k for k, v in vanilla_bgs.items() if not v["is_highborn"]]
    v_hi = [k for k, v in vanilla_bgs.items() if v["is_highborn"]]
    bb_hire = [
        k for k in entries
        if k not in IGNORED_ALIAS_KEYS
        and k not in VANILLA_SPECIAL_KEYS
        and k not in REFORGED_KEYS
    ]
    bb_4_2 = [k for k in bb_hire if profile_shape(entries[k][0]) == (4, 2)]
    bb_4_1 = [k for k in bb_hire if profile_shape(entries[k][0]) == (4, 1)]
    bb_2_2 = [k for k in bb_hire if profile_shape(entries[k][0]) == (2, 2)]
    bb_2_1 = [k for k in bb_hire if profile_shape(entries[k][0]) == (2, 1)]
    bb_1_1 = [k for k in bb_hire if profile_shape(entries[k][0]) == (1, 1)]
    bb_1stat = [k for k in bb_hire if len(profile_shape(entries[k][0])) == 1]

    def avg_l1_group(mode: str, ids: list[str], samples_per_bg: int = 400) -> tuple[dict, float]:
        totals = {k: 0.0 for k in KEYS}
        stars_tot = 0.0
        for bg_id in ids:
            for _ in range(samples_per_bg):
                b, t = (
                    _sim_gen_vanilla_bro(rng, vanilla_bgs[bg_id])
                    if mode == "vanilla"
                    else _sim_gen_bb_bro(rng, entries[bg_id], params)
                )
                for k in KEYS:
                    totals[k] += b[k]
                stars_tot += sum(t.values())
        denom = max(1, len(ids) * samples_per_bg)
        return {k: totals[k] / denom for k in KEYS}, stars_tot / denom

    l1_lines = [
        "| Group | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum | Core-6 Melee | Avg Net ★ |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]
    for label, mode, ids in [
        (f"**Vanilla Lowborn** *({len(v_low)} bgs)*", "vanilla", v_low),
        (f"**Vanilla Highborn** *({len(v_hi)} bgs)*", "vanilla", v_hi),
        (f"**BB All Hireables** *({len(bb_hire)} bgs)*", "bb", bb_hire),
        (f"├─ **BB `4+2` Sig** *(Primary + Secondary, {len(bb_4_2)})*", "bb", bb_4_2),
        (f"├─ **BB `4+1` Sig** *(Primary + Tertiary, {len(bb_4_1)})*", "bb", bb_4_1),
        (f"├─ **BB `2+2` Sig** *(2 Secondary, non-Primary, {len(bb_2_2)})*", "bb", bb_2_2),
        (f"├─ **BB `2+1` Sig** *(Secondary + Tertiary, {len(bb_2_1)})*", "bb", bb_2_1),
        (f"├─ **BB `1+1` Sig** *(2 Tertiary, {len(bb_1_1)})*", "bb", bb_1_1),
        (f"└─ **BB 1-Stat Wildcards** *(12–16 builds, {len(bb_1stat)})*", "bb", bb_1stat),
    ]:
        if not ids:
            continue
        d, st = avg_l1_group(mode, ids)
        sum8 = sum(d.values())
        core6 = _core6_sum(d)
        l1_lines.append(
            f"| {label} | {d['Hitpoints']:.1f} | {d['Stamina']:.1f} | {d['Bravery']:.1f} | {d['Initiative']:.1f} "
            f"| {d['MeleeSkill']:.1f} | {d['RangedSkill']:.1f} | {d['MeleeDefense']:.1f} | {d['RangedDefense']:.1f} "
            f"| **{sum8:.1f}** | {core6:.1f} | {st:+.2f} |"
        )

    # --- 2. Realistic Level-11 Archetype Comparisons ---
    def run_archetype(mode: str, bg_id: str, pol, scorer) -> tuple[dict, dict]:
        finals = []
        for _ in range(n_trials):
            b, t = (
                _sim_gen_vanilla_bro(rng, vanilla_bgs[bg_id])
                if mode == "vanilla"
                else _sim_gen_bb_bro(rng, entries[bg_id], params)
            )
            finals.append(_sim_level_up(rng, b, t, pol))
        mean_d = {k: sum(x[k] for x in finals) / n_trials for k in KEYS}
        top_n = max(1, n_trials // 10)
        top10 = sorted(finals, key=scorer, reverse=True)[:top_n]
        top_d = {k: sum(x[k] for x in top10) / top_n for k in KEYS}
        return mean_d, top_d

    def fmt_melee_table(rows_spec, pol, scorer, top_cols, top_hdr) -> str:
        lines = [
            f"| Background | HP | Fat | Res | Ini | MAtk | MDef | Core-6 | {top_hdr} |",
            "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
        ]
        for label, mode, bg_id in rows_spec:
            if (mode == "vanilla" and bg_id not in vanilla_bgs) or (mode == "bb" and bg_id not in entries):
                continue
            md, td = run_archetype(mode, bg_id, pol, scorer)
            top_str = " / ".join(f"{td[c]:.1f}" for c in top_cols)
            lines.append(
                f"| {label} | {md['Hitpoints']:.1f} | {md['Stamina']:.1f} | {md['Bravery']:.1f} | {md['Initiative']:.1f} "
                f"| {md['MeleeSkill']:.1f} | {md['MeleeDefense']:.1f} | **{_core6_sum(md):.1f}** | {top_str} |"
            )
        return "\n".join(lines)

    fat_neut_tbl = fmt_melee_table(
        [
            ("**V: Hedge Knight** *(Highborn)*", "vanilla", "background.hedge_knight"),
            ("**V: Oathtaker** *(Highborn)*", "vanilla", "background.paladin"),
            ("**V: Farmhand** *(Best Lowborn)*", "vanilla", "background.farmhand"),
            ("**BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★ +1 rnd)*", "bb", "background.hedge_knight"),
            ("**BB: Oathtaker / Butcher** *(MAtk★, Res★ +1 rnd)*", "bb", "background.paladin"),
            ("**BB: Brawler / Gladiator** *(MAtk★, HP★ +1 rnd)*", "bb", "background.brawler"),
            ("**BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)*", "bb", "background.mason"),
            ("**BB: Bodyguard / Barkeep** *(MDef★, Res★ +1 rnd)*", "bb", "background.hackflows_bodyguard"),
            ("**BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)*", "bb", "background.thief"),
            ("**BB: Farmhand / Wildman** *(Fat★, HP★ +1–2 rnd)*", "bb", "background.farmhand"),
        ],
        _pol_fat_neut,
        lambda x: x["MeleeSkill"] * 1.8 + x["MeleeDefense"] * 2.6 + x["Hitpoints"] * 0.7 + x["Bravery"] * 0.6 + min(x["Stamina"], 105) * 0.4,
        ("MeleeSkill", "MeleeDefense", "Hitpoints"),
        "Top-10% MAtk / MDef / HP",
    )

    bf_zerker_tbl = fmt_melee_table(
        [
            ("**V: Hedge Knight** *(Highborn)*", "vanilla", "background.hedge_knight"),
            ("**V: Wildman** *(Lowborn)*", "vanilla", "background.wildman"),
            ("**BB: Hedge Knight / Lumberjack** *(MAtk★, Fat★ +1 rnd)*", "bb", "background.hedge_knight"),
            ("**BB: Raider / Adv. Noble** *(MAtk★ +2 rnd)*", "bb", "background.raider"),
            ("**BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)*", "bb", "background.mason"),
            ("**BB: Wildman / Farmhand** *(Fat★, HP★ +1–2 rnd)*", "bb", "background.wildman"),
        ],
        _pol_bf_zerker,
        lambda x: x["MeleeSkill"] * 1.8 + x["MeleeDefense"] * 2.5 + x["Stamina"] * 0.9 + x["Hitpoints"] * 0.65 + x["Bravery"] * 0.4,
        ("MeleeSkill", "MeleeDefense", "Stamina"),
        "Top-10% MAtk / MDef / Fat",
    )

    nimble_tbl = fmt_melee_table(
        [
            ("**V: Assassin** *(Highborn)*", "vanilla", "background.assassin"),
            ("**V: Gladiator** *(Highborn)*", "vanilla", "background.gladiator"),
            ("**V: Thief** *(Lowborn)*", "vanilla", "background.thief"),
            ("**BB: Gladiator / Brawler** *(MAtk★, HP★ +1 rnd)*", "bb", "background.gladiator"),
            ("**BB: Assassin / Swordmaster** *(MAtk★, Ini★ +1 rnd)*", "bb", "background.assassin"),
            ("**BB: Adv. Noble / Raider** *(MAtk★ +2 rnd)*", "bb", "background.adventurous_noble"),
            ("**BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)*", "bb", "background.thief"),
            ("**BB: Deserter / Town Watchman** *(MDef★, RDef★ +1 rnd)*", "bb", "background.deserter"),
        ],
        _pol_nimble_dodge,
        lambda x: x["MeleeSkill"] * 1.8 + x["MeleeDefense"] * 2.5 + x["Hitpoints"] * 0.75 + x["Initiative"] * 0.65 + x["Bravery"] * 0.35,
        ("MeleeSkill", "MeleeDefense", "Hitpoints", "Initiative"),
        "Top-10% MAtk / MDef / HP / Ini",
    )

    spec_lines = [
        "| Archetype & Background | HP | Fat | Res | Ini | MAtk | RAtk | MDef | RDef | All-8 Sum |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]
    spec_specs = [
        ("**Archer — V: Hunter** *(Highborn)*", "vanilla", "background.hunter", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Archer — V: Poacher** *(Lowborn)*", "vanilla", "background.poacher", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Archer — BB: Hunter / Poacher** *(Fat★, RAtk★ +2 rnd)*", "bb", "background.hunter", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Archer — BB: Beast Slayer / Houndmaster** *(RAtk★, HP★ +1–2 rnd)*", "bb", "background.beast_slayer", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Archer — BB: Witchhunter / Bowyer** *(Res★, RAtk★ +2 rnd)*", "bb", "background.witchhunter", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Archer — BB: Tailor** *(RAtk★ +2–3 rnd)*", "bb", "background.tailor", _pol_archer, lambda x: x["RangedSkill"] * 2.2 + x["Stamina"] * 0.7 + x["Hitpoints"] * 0.5 + x["RangedDefense"] * 0.6),
        ("**Hybrid — V: Sellsword** *(Highborn)*", "vanilla", "background.sellsword", _pol_hybrid, lambda x: x["MeleeSkill"] * 1.6 + x["RangedSkill"] * 1.8 + x["MeleeDefense"] * 1.5),
        ("**Hybrid — BB: Militia / Sellsword** *(MAtk★, RAtk★ +1 rnd)*", "bb", "background.sellsword", _pol_hybrid, lambda x: x["MeleeSkill"] * 1.6 + x["RangedSkill"] * 1.8 + x["MeleeDefense"] * 1.5),
        ("**Hybrid — BB: Shepherd / Nomad (Ranged)** *(MDef★, RAtk★ +1 rnd)*", "bb", "background.shepherd", _pol_hybrid, lambda x: x["MeleeSkill"] * 1.6 + x["RangedSkill"] * 1.8 + x["MeleeDefense"] * 1.5),
        ("**Banner — V: Adv. Noble** *(Highborn)*", "vanilla", "background.adventurous_noble", _pol_banner, lambda x: x["Bravery"] * 2.2 + x["MeleeSkill"] * 1.5 + x["Stamina"] * 0.7),
        ("**Banner — V: Cultist** *(Lowborn)*", "vanilla", "background.cultist", _pol_banner, lambda x: x["Bravery"] * 2.2 + x["MeleeSkill"] * 1.5 + x["Stamina"] * 0.7),
        ("**Banner — BB: Oathtaker / Butcher** *(MAtk★, Res★ +1 rnd)*", "bb", "background.paladin", _pol_banner, lambda x: x["Bravery"] * 2.2 + x["MeleeSkill"] * 1.5 + x["Stamina"] * 0.7),
        ("**Banner — BB: Minstrel / Monk / Cultist** *(Fat★, Res★ +2 rnd)*", "bb", "background.minstrel", _pol_banner, lambda x: x["Bravery"] * 2.2 + x["MeleeSkill"] * 1.5 + x["Stamina"] * 0.7),
        ("**Banner — BB: Historian** *(Res★ +2–3 rnd)*", "bb", "background.historian", _pol_banner, lambda x: x["Bravery"] * 2.2 + x["MeleeSkill"] * 1.5 + x["Stamina"] * 0.7),
        ("**Tank — V: Hedge Knight** *(Highborn)*", "vanilla", "background.hedge_knight", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
        ("**Tank — V: Thief** *(Lowborn)*", "vanilla", "background.thief", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
        ("**Tank — BB: Mason / Squire** *(MDef★, Fat★ +1 rnd)*", "bb", "background.mason", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
        ("**Tank — BB: Bodyguard / Barkeep** *(MDef★, Res★ +1 rnd)*", "bb", "background.hackflows_bodyguard", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
        ("**Tank — BB: Thief / Locksmith** *(MDef★, Ini★ +1 rnd)*", "bb", "background.thief", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
        ("**Tank — BB: Peddler** *(MDef★ +2 rnd)*", "bb", "background.peddler", _pol_tank, lambda x: x["MeleeDefense"] * 3.0 + x["Hitpoints"] * 0.85 + x["Stamina"] * 0.85 + x["Bravery"] * 0.85),
    ]
    for label, mode, bg_id, pol, scorer in spec_specs:
        if (mode == "vanilla" and bg_id not in vanilla_bgs) or (mode == "bb" and bg_id not in entries):
            continue
        md, _ = run_archetype(mode, bg_id, pol, scorer)
        spec_lines.append(
            f"| {label} | {md['Hitpoints']:.1f} | {md['Stamina']:.1f} | {md['Bravery']:.1f} | {md['Initiative']:.1f} "
            f"| {md['MeleeSkill']:.1f} | {md['RangedSkill']:.1f} | {md['MeleeDefense']:.1f} | {md['RangedDefense']:.1f} "
            f"| **{sum(md.values()):.1f}** |"
        )

    return f"""## Holistic Endgame Bro Comparison (Vanilla vs Balanced Backgrounds)

Unlike the per-stat ceilings above (which assume one stat is leveled all 10 times), the tables below simulate full **30-pick Level 11 builds** (3 attribute picks per level-up across 10 levels, deterministic Monte Carlo with `{n_trials:,}` recruits per background) comparing **Vanilla** (`V:`) against **Balanced Backgrounds** (`BB:`). Under **Hardened**, add `+5` HP to every HP figure below.

### Holistic Level-1 Stat Budget (All 8 Stats & Net Talent Stars)

{chr(10).join(l1_lines)}

### Battleforged Fat-Neutral 2H *(MAtk×10, MDef×10, remaining 10 picks → Res/HP/Fat)*

{fat_neut_tbl}

### Battleforged Berserker 2H *(MAtk×10, MDef×10, remaining 10 picks → Fat/HP/Res)*

{bf_zerker_tbl}

### Nimble Dodge Duelist *(MAtk×10, MDef×10, remaining 10 picks → HP/Ini/Res)*

{nimble_tbl}

### Non-`MAtk+MDef` Specialists *(Archers, Hybrids, Bannermen, Megatanks)*

{chr(10).join(spec_lines)}"""


def main() -> int:
    params = parse_params(PARAMS_PATH)
    entries = parse_background_stats(BG_STATS_PATH)
    validate_rules(entries)
    vanilla_lvls = parse_vanilla_levels()
    vanilla_bgs = parse_vanilla_backgrounds(entries)
    vanilla_l11_table = render_vanilla_specialized_l11_table(vanilla_bgs)
    holistic_section = render_holistic_comparison_section(entries, params, vanilla_bgs)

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
    all_hireable = vanilla_hireable + xbe_keys
    profile_overview_table = render_profile_overview(all_hireable, entries)

    fav = params["favored"]
    range_rows = "\n".join(
        f"| **{STAT_LABELS[k]}** "
        f"| **{STAT_TIERS[k][0]}** (`{STAT_TIERS[k][1]} pt{'s' if STAT_TIERS[k][1] > 1 else ''}`) "
        f"| `{VANILLA_NEUTRAL[k][0]}–{VANILLA_NEUTRAL[k][1]}` "
        f"| `{fav[k][0]}–{fav[k][1]}` |"
        for k in KEYS
    )

    # Deterministic per-tier Level 11 baseline (before random bonus stars).
    l11_tier_rows = "\n".join(
        f"| **{STAT_LABELS[k]}** "
        f"| **{STAT_TIERS[k][0]}** (`{STAT_TIERS[k][1]}`) "
        f"| `{0.5 * (VANILLA_NEUTRAL[k][0] + VANILLA_NEUTRAL[k][1]) + 10 * LEVELUP_BASE_AVG[k]:.1f}` "
        f"| `{0.5 * (fav[k][0] + fav[k][1]) + 10 * LEVELUP_BASE_AVG[k] + 5:.1f}` |"
        for k in KEYS
    )

    hire_str = ", ".join(f"#{i+1}: {c:,}c" for i, c in enumerate(params["hire_costs"]))

    md = f"""# Background Favored Stat Profiles

<!-- Generated automatically by generate_background_stats.py from mod_balanced_backgrounds/config/background_stats.nut and params.nut. Do not edit manually. -->

Every background uses the attribute ranges defined in [`mod_balanced_backgrounds/config/params.nut`](mod_balanced_backgrounds/config/params.nut) according to its favored attributes in [`mod_balanced_backgrounds/config/background_stats.nut`](mod_balanced_backgrounds/config/background_stats.nut):

| Stat | Tier (Point Cost) | Neutral (Vanilla) | Favored (`★`) |
| :--- | :---: | :---: | :---: |
{range_rows}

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
- **Random Bonus Stars**: On top of the recruit's 3–4 rolled favored stats, every brother rolls **{params['bonus_slots']}** additional random attribute (with a **{params['bonus_extra_chance']}%** chance for **{params['bonus_slots'] + 1}**) for `+1` ({100 - params['bonus_two_star_chance']}%) or `+2` ({params['bonus_two_star_chance']}%) bonus stars (capped at `★★★`).
- **`Extra Lvls`**: Highborn & veteran combat backgrounds start with guaranteed pending level-ups (`+X-+Y`, `+8`, `+2`, `+0-+1`, or `0`) instead of inflated Level-1 stats.
- **Hiring Cost Scaling (by effective `BrosHired` in run)**: {hire_str} *(first 3 hires stay flat at 400c on a 3-bro origin, auto-offset by starting roster size so all non-Militia origins reach a 6-bro core at 400c; plus Highborn pending level surcharge and 20%-discounted gear; whenever a brother of Level 4+ dies permanently or is dismissed, `BrosHired` decreases by `1`)*. All brothers share the same level-scaled daily wage curve (`8c/day` at L1 → `46c/day` at L11 via `1.19×/level`, between Vanilla Lowborn ~21c and Highborn ~62c).
- **Hardened**: Hardened's global `+5` HP bonus applies on top of these ranges as usual, and Hardened's Cart Upgrade requirement for the 11th & 12th frontline slots is reverted.
- **Southern variants** (`beggar_southern`, `butcher_southern`, `caravan_hand_southern`, `cripple_southern`, `daytaler_southern`, `eunuch_southern`, `executioner_southern`, `fisherman_southern`, `gambler_southern`, `historian_southern`, `juggler_southern`, `peddler_southern`, `servant_southern`, `shepherd_southern`, `tailor_southern`, `thief_southern`) inherit their northern parent's signature automatically.

---

## All 35 Guaranteed 1- & 2-Stat Signatures (Hireable Distribution)

{profile_overview_table}

---

## Vanilla Backgrounds (Hireable)

{render_table(vanilla_hireable, entries, vanilla_lvls)}

## Vanilla Event & Origin Backgrounds

{render_table(vanilla_special, entries, vanilla_lvls)}

## Reforged Backgrounds

{render_table(reforged_keys, entries, vanilla_lvls)}

## More Backgrounds & Events (XBE) Backgrounds

{render_table(xbe_keys, entries, vanilla_lvls)}

---

## Expected Average Level 11 Stats (Leveled Every Time)

Each value below is the **expected average Level 11 stat** for a newly recruited brother assuming that attribute is leveled on all **10** level-ups (`L1 → L11`), averaged uniformly across all 6–7 pt maximal completions of the background's signature (excluding traits/gear/perks, **including** expected random bonus talent stars). **Bold** values mark the background's guaranteed signature (`★`) stats. Under **Hardened**, add `+5` to HP.

### Baseline Level 11 Averages by Tier *(before random bonus stars)*

| Stat | Tier (Pts) | Neutral (0) | Favored (`★`) |
| :--- | :---: | :---: | :---: |
{l11_tier_rows}

### Vanilla Specialized Level 11 Comparison *(Best Stat-Max Background per Class)*

For comparison, each row below picks the Vanilla hireable Lowborn and Highborn background with the highest Vanilla maximum roll in that stat (tie-breaking on highest minimum and talent eligibility) and computes its exact Vanilla Level 11 **Average** and **Top 10%** (90th percentile) assuming that stat is leveled all 10 times under Vanilla's 3-random-star talent distribution (including each background's Vanilla `ExcludedTalents`).

{vanilla_l11_table}

### Vanilla Backgrounds (Hireable) — Expected Level 11

{render_l11_table(vanilla_hireable, entries, params)}

### Vanilla Event & Origin Backgrounds — Expected Level 11

{render_l11_table(vanilla_special, entries, params)}

### Reforged Backgrounds — Expected Level 11

{render_l11_table(reforged_keys, entries, params)}

### More Backgrounds & Events (XBE) Backgrounds — Expected Level 11

{render_l11_table(xbe_keys, entries, params)}

---

{holistic_section}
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
