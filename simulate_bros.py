#!/usr/bin/env python3
"""
Balanced Backgrounds v5.0 - Recruit Simulator
=============================================
Reads Favored/Disfavored/All-Arounder ranges, talent rules, and BrosHired-scaling economy
parameters from `mod_balanced_backgrounds/config/params.nut` and per-background profiles
from `mod_balanced_backgrounds/config/background_stats.nut`, then simulates recruits.

Usage:
    ./simulate_bros.py --random 20 --seed 42
    ./simulate_bros.py retired_soldier 8 --seed 42
    ./simulate_bros.py apprentice 8 --bros-hired 5
    ./simulate_bros.py --list
"""

import argparse
import glob
import itertools
import math
import os
import random
import re
import sys

REPO_ROOT = os.path.dirname(os.path.abspath(__file__))
PARAMS_PATH = os.path.join(REPO_ROOT, "mod_balanced_backgrounds", "config", "params.nut")
BG_STATS_PATH = os.path.join(REPO_ROOT, "mod_balanced_backgrounds", "config", "background_stats.nut")

ATTR_KEYS = [
    "Hitpoints",
    "Stamina",
    "Bravery",
    "Initiative",
    "MeleeSkill",
    "RangedSkill",
    "MeleeDefense",
    "RangedDefense",
]

ATTR_SHORT = {
    "Hitpoints": "HP",
    "Stamina": "Fat",
    "Bravery": "Res",
    "Initiative": "Ini",
    "MeleeSkill": "MAtk",
    "RangedSkill": "RAtk",
    "MeleeDefense": "MDef",
    "RangedDefense": "RDef",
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

ENUM_TO_KEY = [
    "Hitpoints",     # 0
    "Bravery",       # 1
    "Stamina",       # 2 (Fatigue)
    "Initiative",    # 3
    "MeleeSkill",    # 4
    "RangedSkill",   # 5
    "MeleeDefense",  # 6
    "RangedDefense", # 7
]

BASE_HUMAN_RANGES = {
    "Hitpoints": (50, 60),
    "Stamina": (90, 100),
    "Bravery": (30, 40),
    "Initiative": (100, 110),
    "MeleeSkill": (47, 57),
    "RangedSkill": (32, 42),
    "MeleeDefense": (0, 5),
    "RangedDefense": (0, 5),
}

LEVELUP_RANGES = {
    "Hitpoints": (2, 4),
    "Stamina": (2, 4),
    "Bravery": (2, 4),
    "Initiative": (3, 5),
    "MeleeSkill": (1, 3),
    "RangedSkill": (2, 4),
    "MeleeDefense": (1, 3),
    "RangedDefense": (2, 4),
}

SPECIAL_NON_HIREABLE_SUBSTRINGS = (
    "companion_",
    "crusader",
    "orc_slayer",
    "kings_guard",
    "lindwurm_slayer",
    "belly_dancer",
    "converted_cultist",
    "crucified",
    "monk_turned",
    "pacified_flagellant",
    "regent_in",
    "old_gladiator",
    "old_paladin",
    "gladiator_origin",
    "rf_old_swordmaster",
)

CONST_ATTR_MAP = {
    "Hitpoints": 0, "Bravery": 1, "Fatigue": 2, "Initiative": 3,
    "MeleeSkill": 4, "RangedSkill": 5, "MeleeDefense": 6, "RangedDefense": 7,
}


def round_int(x: float) -> int:
    return int(math.floor(x + 0.5)) if x >= 0.0 else -int(math.floor(-x + 0.5))


def clamp_int(v: int, lo: int, hi: int) -> int:
    return max(lo, min(hi, v))


def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def parse_range_block(txt: str, name: str) -> dict:
    out = {}
    m = re.search(rf"{name}\s*=\s*\{{([^}}]+)\}}", txt, re.S)
    if m:
        for bm in re.finditer(r"(\w+)\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", m.group(1)):
            out[bm.group(1)] = (int(bm.group(2)), int(bm.group(3)))
    return out


def parse_params(path: str) -> dict:
    txt = strip_comments(open(path, encoding="utf-8").read())
    params = {}

    for m in re.finditer(r"^\s*(\w+)\s*=\s*(-?\d+(?:\.\d+)?|true|false)\s*,?\s*$", txt, re.M):
        k, v = m.group(1), m.group(2)
        if v == "true":
            params[k] = True
        elif v == "false":
            params[k] = False
        elif "." in v:
            params[k] = float(v)
        else:
            params[k] = int(v)

    params["FavoredAttrRanges"] = parse_range_block(txt, "FavoredAttrRanges")
    params["DisfavoredAttrRanges"] = parse_range_block(txt, "DisfavoredAttrRanges")

    m_aa = re.search(r"AllArounderBonus\s*=\s*\{([^}]+)\}", txt, re.S)
    aa = {}
    if m_aa:
        for am in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m_aa.group(1)):
            aa[am.group(1)] = int(am.group(2))
    params["AllArounderBonus"] = aa

    m_hc = re.search(r"HiringCostByBrosHired\s*=\s*\[([^\]]+)\]", txt, re.S)
    if m_hc:
        params["HiringCostByBrosHired"] = [int(x) for x in re.findall(r"\d+", m_hc.group(1))]

    m_pw = re.search(r"PendingLevelWeights\s*=\s*\[([^\]]+)\]", txt)
    if m_pw:
        params["PendingLevelWeights"] = [int(x.strip()) for x in m_pw.group(1).split(",") if x.strip()]

    m_fr = re.search(r"FallbackHighbornPendingRange\s*=\s*\[([^\]]+)\]", txt)
    if m_fr:
        vals = [int(x.strip()) for x in m_fr.group(1).split(",") if x.strip()]
        params["FallbackHighbornPendingRange"] = (vals[0], vals[1])

    return params


def parse_background_stats(path: str) -> tuple[dict, dict]:
    txt = strip_comments(open(path, encoding="utf-8").read())
    by_class = {}
    by_id = {}

    m_bc = re.search(r"ByClassName\s*=\s*\{(.*?)\n\t\},", txt, re.S)
    m_bi = re.search(r"ByID\s*=\s*\{(.*?)\n\t\},", txt, re.S)
    pattern = re.compile(
        r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(\s*\{([^}]*)\}([^)]*)\)'
    )

    def extract_entries(block: str) -> dict:
        out = {}
        for m in pattern.finditer(block):
            key = m.group(1) or m.group(2)
            aff = {k: 0 for k in ATTR_KEYS}
            for bm in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m.group(3)):
                tok, val = bm.group(1), int(bm.group(2))
                if tok in SHORT_TO_KEY:
                    aff[SHORT_TO_KEY[tok]] = val
            tail = m.group(4) or ""
            tail_no_str = re.sub(r'"(?:[^"\\]|\\.)*"', "", tail)
            pend = None
            pm = re.search(r"\[\s*(\d+)\s*,\s*(\d+)\s*\]", tail_no_str)
            if pm:
                pend = (int(pm.group(1)), int(pm.group(2)))
            all_arounder = bool(re.search(r"\btrue\b", tail_no_str))
            out[key] = {"affinities": aff, "pending": pend, "all_arounder": all_arounder}
        return out

    if m_bc:
        by_class = extract_entries(m_bc.group(1))
    if m_bi:
        by_id = extract_entries(m_bi.group(1))
    return by_class, by_id


def discover_backgrounds() -> dict:
    sources = [
        ("Vanilla", os.path.join(REPO_ROOT, "Battle-Brothers-Scripts", "scripts", "skills", "backgrounds", "*_background.nut")),
        ("Reforged", os.path.join(REPO_ROOT, "mod-reforged", "scripts", "skills", "backgrounds", "*_background.nut")),
        ("XBE", os.path.join(REPO_ROOT, "battle-brothers-xbe", "scripts", "skills", "backgrounds", "hackflows", "*_background.nut")),
    ]
    raw = {}
    for source, pattern in sources:
        for path in sorted(glob.glob(pattern)):
            bn = os.path.basename(path)
            if bn == "character_background.nut":
                continue
            cls = bn[:-4]
            txt = open(path, encoding="utf-8", errors="replace").read()
            m_id = re.search(r'this\.m\.ID\s*=\s*"([^"]+)"', txt)
            m_inh = re.search(r'(?:this|::)\.inherit\("([^"]+)"', txt)
            parent = os.path.basename(m_inh.group(1)) if m_inh else None
            if not parent:
                m_sup = re.search(r"this\.([a-z0-9_]+_background)\.create\(\)", txt)
                if m_sup:
                    parent = m_sup.group(1)

            lvl_range = None
            m_lrand = re.search(r"this\.m\.Level\s*=\s*(?:this|::)\.Math\.rand\(\s*(\d+)\s*,\s*(\d+)\s*\)", txt)
            m_lfix = re.search(r"this\.m\.Level\s*=\s*(\d+)", txt)
            if m_lrand:
                lvl_range = (int(m_lrand.group(1)), int(m_lrand.group(2)))
            elif m_lfix:
                v = int(m_lfix.group(1))
                lvl_range = (v, v)

            m_daily = re.search(r"this\.m\.DailyCost\s*=\s*(\d+)", txt)
            raw[cls] = {
                "class_name": cls,
                "source": source,
                "parent": parent,
                "id": m_id.group(1) if m_id else None,
                "daily_cost": int(m_daily.group(1)) if m_daily else None,
                "level_range": lvl_range,
                "is_lowborn": "IsLowborn = true" in txt,
                "is_noble": "IsNoble = true" in txt,
            }

    resolved = {}
    for cls, info in raw.items():
        cur = dict(info)
        p = cur["parent"]
        visited = set()
        while p and p in raw and p not in visited:
            visited.add(p)
            par = raw[p]
            for field in ("id", "daily_cost", "level_range"):
                if cur[field] is None:
                    cur[field] = par[field]
            if not cur["is_lowborn"]:
                cur["is_lowborn"] = par["is_lowborn"]
            if not cur["is_noble"]:
                cur["is_noble"] = par["is_noble"]
            p = par["parent"]
        if cur["level_range"] is None:
            cur["level_range"] = (1, 1)
        if cur["daily_cost"] is None:
            cur["daily_cost"] = 8
        resolved[cls] = cur

    return resolved


def get_bb_entry(bg: dict, by_class: dict, by_id: dict):
    if bg["class_name"] in by_class:
        return by_class[bg["class_name"]]
    if bg["id"] in by_id:
        return by_id[bg["id"]]
    return {"affinities": {k: 0 for k in ATTR_KEYS}, "pending": None, "all_arounder": True}


def get_stat_range(k: str, aff: int, all_arounder: bool, params: dict, hardened_hp: bool = True) -> tuple[int, int]:
    v0, v1 = BASE_HUMAN_RANGES[k]
    if all_arounder:
        b = params["AllArounderBonus"][k]
        lo, hi = v0 + b, v1 + b
    elif aff > 0:
        lo, hi = params["FavoredAttrRanges"][k]
    elif aff < 0:
        lo, hi = params["DisfavoredAttrRanges"][k]
    else:
        lo, hi = v0, v1
    if hardened_hp and k == "Hitpoints":
        lo += 5
        hi += 5
    return lo, hi


def roll_bb_talents(entry: dict, params: dict, rng: random.Random) -> dict:
    aff = entry["affinities"]
    max_neg = max(1, params.get("MaxNegativeTalentDepth", 2))
    talents = [0] * 8
    num_fav = 0
    for i in range(8):
        k = ENUM_TO_KEY[i]
        a = aff[k]
        if a > 0:
            talents[i] = clamp_int(a, 1, 3)
            num_fav += 1
        elif a < 0:
            talents[i] = clamp_int(a, -max_neg, -1)

    if entry["all_arounder"] or num_fav == 0:
        cands = [i for i in range(8) if talents[i] >= 0]
        slots = min(params.get("AllArounderRandomTalentSlots", 3), len(cands))
        for idx in rng.sample(cands, slots):
            r = rng.randint(1, 100)
            talents[idx] = 1 if r <= 60 else (2 if r <= 90 else 3)
    else:
        cands = [i for i in range(8) if aff[ENUM_TO_KEY[i]] >= 0 and talents[i] < 3]
        desired = params.get("BonusRandomTalentSlots", 1)
        extra_chance = params.get("BonusExtraSlotChance", 10)
        if extra_chance > 0 and rng.randint(1, 100) <= extra_chance:
            desired += 1
        slots = min(desired, len(cands))
        two_chance = params.get("BonusTwoStarChance", 30)
        for idx in rng.sample(cands, slots):
            add = 2 if rng.randint(1, 100) <= two_chance else 1
            talents[idx] = min(3, talents[idx] + add)

    return {ENUM_TO_KEY[i]: talents[i] for i in range(8)}


def roll_bb_level(bg: dict, entry: dict, params: dict, rng: random.Random) -> int:
    v_lo, v_hi = bg["level_range"]
    v_lvl = rng.randint(v_lo, v_hi)
    if not params.get("EnableHighbornPendingLevels", True):
        return v_lvl
    if bg["id"] == "background.companion" or v_lvl >= 8:
        return v_lvl
    pending = entry["pending"]
    if pending is None:
        return v_lvl
    lo, hi = clamp_int(pending[0], 1, 6), clamp_int(pending[1], pending[0], 6)
    weights = params.get("PendingLevelWeights", [28, 26, 20, 13, 8, 5])
    pool = [(n, max(0, weights[n - 1]) if n - 1 < len(weights) else 1) for n in range(lo, hi + 1)]
    tot = sum(w for _, w in pool)
    r = rng.randint(1, tot)
    cum = 0
    for n, w in pool:
        cum += w
        if r <= cum:
            return 1 + n
    return 1 + hi


def expected_level_gain(k: str, t: int) -> float:
    lo, hi = LEVELUP_RANGES[k]
    if t < 0:
        return 0.5 * (lo + max(lo, hi + t))
    if t == 1:
        return 0.5 * (lo + 1 + hi)
    if t == 2:
        return float(hi)
    if t >= 3:
        return 0.5 * (lo + 2 + hi + 1)
    return 0.5 * (lo + hi)


def _build_maximal_profiles() -> list[frozenset[str]]:
    prim = ["MeleeSkill", "MeleeDefense"]
    sec = ["Stamina", "Bravery", "RangedSkill"]
    tert = ["Hitpoints", "Initiative", "RangedDefense"]
    out = []
    for p in prim:
        for s in sec:
            for t in tert:
                out.append(frozenset((p, s, t)))
    for p in prim:
        for t1, t2 in itertools.combinations(tert, 2):
            out.append(frozenset((p, t1, t2)))
    for s1, s2 in itertools.combinations(sec, 2):
        for t1, t2 in itertools.combinations(tert, 2):
            out.append(frozenset((s1, s2, t1, t2)))
    return out


MAXIMAL_PROFILES = _build_maximal_profiles()


def roll_completed_affinities(sig_aff: dict, rng: random.Random) -> dict:
    sig = frozenset(k for k in ATTR_KEYS if sig_aff[k] > 0)
    matches = [m for m in MAXIMAL_PROFILES if sig <= m]
    chosen = rng.choice(matches) if matches else sig
    return {k: (1 if k in chosen else 0) for k in ATTR_KEYS}


def simulate_recruit(bg: dict, params: dict, by_class: dict, by_id: dict, rng: random.Random, bros_hired: int = 0, hardened_hp: bool = True) -> dict:
    entry = get_bb_entry(bg, by_class, by_id)
    eff_aff = roll_completed_affinities(entry["affinities"], rng) if not entry["all_arounder"] else entry["affinities"]
    eff_entry = dict(entry, affinities=eff_aff)
    stats = {}
    for k in ATTR_KEYS:
        lo, hi = get_stat_range(k, eff_aff[k], entry["all_arounder"], params, hardened_hp)
        stats[k] = rng.randint(lo, hi)
    talents = roll_bb_talents(eff_entry, params, rng)
    level = roll_bb_level(bg, entry, params, rng)

    hire_table = params["HiringCostByBrosHired"]
    base_cost = hire_table[clamp_int(bros_hired, 0, len(hire_table) - 1)]
    pend_lvls = max(0, level - 1)
    pend_cost = math.floor(params["PendingLevelCostMult"] * (pend_lvls ** params["PendingLevelCostExp"])) if pend_lvls > 0 else 0
    noise_pct = max(0, params.get("HiringCostNoisePct", 0))
    noise_mult = rng.randint(100 - noise_pct, 100 + noise_pct) * 0.01 if noise_pct > 0 else 1.0
    hire_cost = 10 * math.ceil((base_cost + pend_cost) * noise_mult * 0.1)

    wage_mult = params.get("DailyWageMultPerLevel", 1.19)
    wage = round_int(params["BaseDailyWage"] * (wage_mult ** min(10, level - 1)))

    # Expected Level-11 Endgame Potential (10 total level-ups from Level 1 -> Level 11)
    proj = {k: round_int(stats[k] + 10 * expected_level_gain(k, talents[k])) for k in ATTR_KEYS}

    return {
        "bg_name": bg["class_name"].replace("_background", "").replace("_", " ").title(),
        "source": bg["source"],
        "level": level,
        "stats": stats,
        "talents": talents,
        "proj": proj,
        "hire_cost": hire_cost,
        "wage": wage,
        "all_arounder": entry["all_arounder"],
    }


def fmt_talent(t: int) -> str:
    if t > 0:
        return "*" * t
    if t < 0:
        return "X" * (-t)
    return ""


def print_bros(title: str, bros: list, show_bg: bool = False):
    print(f"\n=== {title} ===")
    bg_hdr = f"{'Background':22s} " if show_bg else ""
    hdr = f"{'#':>2s} {bg_hdr}{'Start':>7s} | {'HP':>6s} {'Fat':>6s} {'Res':>6s} {'Ini':>6s} {'MAtk':>6s} {'RAtk':>6s} {'MDef':>6s} {'RDef':>6s} | {'NoGear':>7s} {'Wage':>5s}"
    print(hdr)
    print("-" * len(hdr))
    for i, b in enumerate(bros, 1):
        cells = [f"{b['stats'][k]:>3d}{fmt_talent(b['talents'][k]):<3s}" for k in ATTR_KEYS]
        start = f"L{b['level']}(+{b['level']-1})"
        bg_col = f"{b['bg_name'][:22]:22s} " if show_bg else ""
        print(f"{i:>2d} {bg_col}{start:>7s} | {' '.join(cells)} | {b['hire_cost']:>6d}c {b['wage']:>4d}/d")


def main():
    parser = argparse.ArgumentParser(description="Simulate Balanced Backgrounds v5.0 recruits")
    parser.add_argument("background", nargs="?", help="Background name/class (e.g. beggar, retired_soldier, farmhand)")
    parser.add_argument("count", nargs="?", type=int, default=8, help="Number of recruits (default: 8)")
    parser.add_argument("--random", type=int, default=0, help="Generate N random bros from random hireable Vanilla/XBE backgrounds")
    parser.add_argument("--bros-hired", type=int, default=0, help="Total bros hired so far in the run (default: 0)")
    parser.add_argument("--no-hardened-hp", action="store_true", help="Exclude Hardened's global +5 HP bonus")
    parser.add_argument("--seed", type=int, default=None, help="Random seed")
    parser.add_argument("--list", action="store_true", help="List all discovered backgrounds and affinities")
    args = parser.parse_args()

    params = parse_params(PARAMS_PATH)
    by_class, by_id = parse_background_stats(BG_STATS_PATH)
    bgs = discover_backgrounds()
    hardened_hp = not args.no_hardened_hp

    if args.list:
        print(f"Discovered {len(bgs)} backgrounds:")
        print(f"{'Class':36s} {'Src':8s} {'AA':2s} {'Pend':6s} {'HP':>4s} {'Fat':>4s} {'Res':>4s} {'Ini':>4s} {'MAtk':>4s} {'RAtk':>4s} {'MDef':>4s} {'RDef':>4s}")
        for cls in sorted(bgs):
            bg = bgs[cls]
            e = get_bb_entry(bg, by_class, by_id)
            pend = f"+{e['pending'][0]}-+{e['pending'][1]}" if e["pending"] else "0"
            cells = [fmt_talent(e["affinities"][k]) or "." for k in ATTR_KEYS]
            print(f"{cls:36s} {bg['source']:8s} {'Y' if e['all_arounder'] else '.':2s} {pend:6s} " + " ".join(f"{c:>4s}" for c in cells))
        return

    rng = random.Random(args.seed)

    if args.random > 0:
        pool = [
            b for cls, b in sorted(bgs.items())
            if b["source"] in ("Vanilla", "XBE")
            and not any(s in cls for s in SPECIAL_NON_HIREABLE_SUBSTRINGS)
            and not (cls.endswith("_southern_background") and cls not in ("assassin_southern_background", "slave_southern_background"))
        ]
        chosen_bgs = [rng.choice(pool) for _ in range(args.random)]
        bros = [simulate_recruit(bg, params, by_class, by_id, rng, args.bros_hired, hardened_hp) for bg in chosen_bgs]
        hp_note = "incl. Hardened +5 HP" if hardened_hp else "Vanilla HP"
        print_bros(f"{args.random} Random Recruits (BrosHired={args.bros_hired}, {hp_note})", bros, show_bg=True)
        return

    if not args.background:
        parser.print_help()
        sys.exit(1)

    query = args.background.lower().replace(" ", "_")
    candidates = [
        cls for cls, info in bgs.items()
        if query == cls or query == cls.replace("_background", "") or (info["id"] and query == info["id"].replace("background.", ""))
    ]
    if not candidates:
        candidates = [cls for cls in bgs if query in cls]
    if not candidates:
        print(f"Unknown background '{args.background}'. Run --list to see available backgrounds.", file=sys.stderr)
        sys.exit(1)

    bg = bgs[sorted(candidates, key=len)[0]]
    bros = [simulate_recruit(bg, params, by_class, by_id, rng, args.bros_hired, hardened_hp) for _ in range(args.count)]
    print_bros(f"{bg['class_name']} ({bg['source']}, BrosHired={args.bros_hired})", bros, show_bg=False)


if __name__ == "__main__":
    main()
