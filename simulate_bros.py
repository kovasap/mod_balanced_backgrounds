#!/usr/bin/env python3
"""
Balanced Backgrounds v4.0 - Side-by-Side Recruit Simulator
==========================================================
Reads base ranges (shared uniform max) and asymmetry/economy parameters from
`mod_balanced_backgrounds/config/params.nut` and per-background higher minimums
(`MinBoosts`), `IsAsymmetrical` flags, and pending levels from
`mod_balanced_backgrounds/config/background_stats.nut`, then generates N random
recruits of any Vanilla, Reforged, or XBE background side-by-side (Vanilla vs.
Balanced Backgrounds).

Usage:
    ./simulate_bros.py beggar
    ./simulate_bros.py farmhand 8 --seed 42
    ./simulate_bros.py hedge_knight 10 --seed 42
    ./simulate_bros.py --list
"""

import argparse
import glob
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

BASE_HUMAN_MIDPOINT = {k: 0.5 * (v[0] + v[1]) for k, v in BASE_HUMAN_RANGES.items()}

BYTECODE_FALLBACK_ATTRS = {
    "executioner_background": {
        "id": "background.executioner",
        "name": "Executioner",
        "hiring_cost": 220,
        "daily_cost": 16,
        "level_range": (1, 3),
        "excluded_talents": [5],
        "attrs": {
            "Hitpoints": (10, 7), "Bravery": (12, 10), "Stamina": (9, 14),
            "Initiative": (-5, -5), "MeleeSkill": (6, 8), "RangedSkill": (-5, 0),
            "MeleeDefense": (-5, 0), "RangedDefense": (-5, -5),
        },
    },
    "nomad_ranged_background": {
        "id": "background.nomad",
        "name": "Nomad (Ranged)",
        "hiring_cost": 200,
        "daily_cost": 15,
        "level_range": (2, 4),
        "excluded_talents": [],
        "attrs": {
            "Hitpoints": (0, 0), "Bravery": (0, -3), "Stamina": (2, 0),
            "Initiative": (0, 0), "MeleeSkill": (5, 3), "RangedSkill": (15, 14),
            "MeleeDefense": (5, 3), "RangedDefense": (6, 5),
        },
    },
}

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

    m_b = re.search(r"BaseAttrRanges\s*=\s*\{([^}]+)\}", txt, re.S)
    base_ranges = {}
    if m_b:
        for bm in re.finditer(r"(\w+)\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", m_b.group(1)):
            base_ranges[bm.group(1)] = (int(bm.group(2)), int(bm.group(3)))
    params["BaseAttrRanges"] = base_ranges

    m_s = re.search(r"FallbackMinRollSpan\s*=\s*\{([^}]+)\}", txt, re.S)
    spans = {}
    if m_s:
        for sm in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m_s.group(1)):
            spans[sm.group(1)] = int(sm.group(2))
    params["FallbackMinRollSpan"] = spans

    m_ap = re.search(r"AsymmetryNegPair\s*=\s*\[([^\]]+)\]", txt, re.S)
    if m_ap:
        params["AsymmetryNegPair"] = [int(x.strip()) for x in m_ap.group(1).split(",") if x.strip()]

    m_pw = re.search(r"PendingLevelWeights\s*=\s*\[([^\]]+)\]", txt)
    if m_pw:
        params["PendingLevelWeights"] = [int(x.strip()) for x in m_pw.group(1).split(",") if x.strip()]

    m_fr = re.search(r"FallbackHighbornPendingRange\s*=\s*\[([^\]]+)\]", txt)
    if m_fr:
        vals = [int(x.strip()) for x in m_fr.group(1).split(",") if x.strip()]
        params["FallbackHighbornPendingRange"] = (vals[0], vals[1])

    m_w = re.search(r"SSPWeights\s*=\s*\{([^}]+)\}", txt, re.S)
    weights = {}
    if m_w:
        for wm in re.finditer(r"(\w+)\s*=\s*(-?\d+(?:\.\d+)?)", m_w.group(1)):
            weights[wm.group(1)] = float(wm.group(2))
    params["SSPWeights"] = weights

    return params


def parse_background_stats(path: str) -> tuple[dict, dict]:
    txt = strip_comments(open(path, encoding="utf-8").read())
    by_class = {}
    by_id = {}

    m_bc = re.search(r"ByClassName\s*=\s*\{(.*?)\n\t\},", txt, re.S)
    m_bi = re.search(r"ByID\s*=\s*\{(.*?)\n\t\},", txt, re.S)
    pattern = re.compile(
        r'(?:\["([^"]+)"\]|(\w+))\s*=\s*bg\(\s*\{([^}]*)\}(?:\s*,\s*(null|\[\s*\d+\s*,\s*\d+\s*\]))?(?:\s*,\s*(true|false))?\s*\)'
    )

    def extract_entries(block: str) -> dict:
        out = {}
        for m in pattern.finditer(block):
            key = m.group(1) or m.group(2)
            boosts = {k: 0 for k in ATTR_KEYS}
            for bm in re.finditer(r"(\w+)\s*=\s*(-?\d+)", m.group(3)):
                tok, val = bm.group(1), int(bm.group(2))
                if tok in SHORT_TO_KEY:
                    boosts[SHORT_TO_KEY[tok]] = val
            pend_raw = m.group(4)
            pend = None
            if pend_raw and pend_raw != "null":
                pm = re.findall(r"\d+", pend_raw)
                pend = (int(pm[0]), int(pm[1]))
            asym = (m.group(5) == "true")
            out[key] = {"boosts": boosts, "pending": pend, "asym": asym}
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
            m_name = re.search(r'this\.m\.Name\s*=\s*"([^"]+)"', txt)
            m_hire = re.search(r"this\.m\.HiringCost\s*=\s*(\d+)", txt)
            m_daily = re.search(r"this\.m\.DailyCost\s*=\s*(\d+)", txt)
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

            excl = None
            m_ex = re.search(r"this\.m\.ExcludedTalents\s*=\s*\[([^\]]*)\]", txt, re.S)
            if m_ex:
                excl = []
                for am in re.finditer(r"Attributes\.(\w+)", m_ex.group(1)):
                    if am.group(1) in CONST_ATTR_MAP:
                        excl.append(CONST_ATTR_MAP[am.group(1)])

            attrs = None
            m_fn = re.search(r"function\s+onChangeAttributes\s*\(\s*\)(.*?)\n\t\}", txt, re.S)
            if m_fn:
                body = m_fn.group(1)
                found = {}
                for k in ATTR_KEYS:
                    ma = re.search(rf"{k}\s*=\s*\[\s*(-?\d+)\s*,\s*(-?\d+)\s*\]", body)
                    if ma:
                        found[k] = (int(ma.group(1)), int(ma.group(2)))
                if len(found) == 8:
                    attrs = found

            raw[cls] = {
                "class_name": cls,
                "source": source,
                "parent": parent,
                "id": m_id.group(1) if m_id else None,
                "name": m_name.group(1) if m_name else cls.replace("_background", "").replace("_", " ").title(),
                "hiring_cost": int(m_hire.group(1)) if m_hire else None,
                "daily_cost": int(m_daily.group(1)) if m_daily else None,
                "level_range": lvl_range,
                "excluded_talents": excl,
                "is_lowborn": "IsLowborn = true" in txt,
                "is_noble": "IsNoble = true" in txt,
                "attrs": attrs,
            }

    for cls, fb in BYTECODE_FALLBACK_ATTRS.items():
        if cls in raw:
            raw[cls].update(fb)

    resolved = {}
    for cls, info in raw.items():
        cur = dict(info)
        p = cur["parent"]
        visited = set()
        while p and p in raw and p not in visited:
            visited.add(p)
            par = raw[p]
            for field in ("id", "hiring_cost", "daily_cost", "level_range", "excluded_talents", "attrs"):
                if cur[field] is None:
                    cur[field] = par[field]
            if not cur["is_lowborn"]:
                cur["is_lowborn"] = par["is_lowborn"]
            if not cur["is_noble"]:
                cur["is_noble"] = par["is_noble"]
            p = par["parent"]
        if cur["attrs"] is None:
            cur["attrs"] = {k: (0, 0) for k in ATTR_KEYS}
        if cur["excluded_talents"] is None:
            cur["excluded_talents"] = []
        if cur["level_range"] is None:
            cur["level_range"] = (1, 1)
        if cur["hiring_cost"] is None:
            cur["hiring_cost"] = 80
        if cur["daily_cost"] is None:
            cur["daily_cost"] = 8
        resolved[cls] = cur

    return resolved


def compute_ssp(deltas: dict, params: dict) -> float:
    wmap = params["SSPWeights"]
    is_ded_r = deltas["RangedSkill"] >= 10.0 and deltas["MeleeSkill"] <= 0.0
    is_glass = deltas["RangedSkill"] >= 20.0 and deltas["MeleeSkill"] < 0.0
    total = 0.0
    for k in ATTR_KEYS:
        v = deltas[k]
        w = wmap[k]
        if v < 0.0:
            if k in ("Initiative", "RangedDefense"):
                v *= params["SecondaryNegDiscount"]
            elif k == "RangedSkill" and deltas["MeleeSkill"] >= 5.0:
                v *= params["OffRoleAttackNegDiscount"]
            elif k in ("MeleeSkill", "MeleeDefense") and is_ded_r:
                v *= params["OffRoleAttackNegDiscount"]
            elif k in ("Hitpoints", "Stamina") and is_glass:
                v *= params["GlassArcherBodyNegDiscount"]
        total += v * w
    pm = max(0.0, deltas["MeleeSkill"] * wmap["MeleeSkill"])
    pr = max(0.0, deltas["RangedSkill"] * wmap["RangedSkill"])
    if pm > 0.0 and pr > 0.0:
        total -= params["DualOffenseDiscount"] * min(pm, pr)
    return total


def get_bb_entry(bg: dict, by_class: dict, by_id: dict):
    if bg["class_name"] in by_class:
        return by_class[bg["class_name"]]
    if bg["id"] in by_id:
        return by_id[bg["id"]]
    return None


def get_bb_ranges_and_asym(bg: dict, params: dict, by_class: dict, by_id: dict) -> tuple[dict, bool]:
    base = params["BaseAttrRanges"]
    entry = get_bb_entry(bg, by_class, by_id)
    if entry is not None:
        ranges = {
            k: (min(base[k][1], base[k][0] + entry["boosts"][k]), base[k][1])
            for k in ATTR_KEYS
        }
        return ranges, entry["asym"]
    ranges = {}
    tot = 0.0
    for k in ATTR_KEYS:
        mid = 0.5 * (bg["attrs"][k][0] + bg["attrs"][k][1])
        tot += mid
        span = params["FallbackMinRollSpan"][k]
        max_b = max(0, (base[k][1] - base[k][0]) - span)
        b = clamp_int(round_int(mid), 0, max_b) if mid > 0 else 0
        ranges[k] = (base[k][0] + b, base[k][1])
    return ranges, (tot < params["FallbackAsymmetryStatSumThreshold"])


def roll_vanilla_talents(excluded: list, rng: random.Random) -> list[int]:
    talents = [0] * 8
    open_attrs = [i for i in range(8) if i not in excluded]
    chosen = rng.sample(open_attrs, min(3, len(open_attrs)))
    for idx in chosen:
        r = rng.randint(1, 100)
        talents[idx] = 1 if r <= 60 else (2 if r <= 90 else 3)
    return talents


def apply_asymmetry_pairs(talents: list[int], num_pairs: int, params: dict, rng: random.Random, prefer_clean_neg: bool) -> None:
    pair_map = params["AsymmetryNegPair"]
    max_neg = max(1, params.get("MaxNegativeTalentDepth", 2))
    for _ in range(num_pairs):
        clean_neg, non_neg, any_cand = [], [], []
        for pos_attr in range(8):
            neg_attr = pair_map[pos_attr]
            if talents[pos_attr] < 3 and talents[neg_attr] > -max_neg:
                any_cand.append(pos_attr)
                if talents[pos_attr] >= 0:
                    non_neg.append(pos_attr)
                    if talents[neg_attr] <= 0:
                        clean_neg.append(pos_attr)
        pool = (clean_neg if (prefer_clean_neg and clean_neg) else (non_neg or any_cand))
        if not pool:
            break
        pos = rng.choice(pool)
        neg = pair_map[pos]
        talents[pos] += 1
        talents[neg] -= 1


def roll_bb_level(bg: dict, params: dict, by_class: dict, by_id: dict, rng: random.Random) -> int:
    v_lo, v_hi = bg["level_range"]
    v_lvl = rng.randint(v_lo, v_hi)
    if not params["EnableHighbornPendingLevels"]:
        return v_lvl
    if bg["id"] == "background.companion" or v_lvl >= 8:
        return v_lvl
    entry = get_bb_entry(bg, by_class, by_id)
    pending = entry["pending"] if entry is not None else None
    if entry is None and not bg["is_lowborn"] and (bg["is_noble"] or bg["daily_cost"] >= params["FallbackHighbornDailyCost"] or v_hi >= 2):
        pending = params["FallbackHighbornPendingRange"]
    if pending is None:
        return v_lvl
    lo, hi = clamp_int(pending[0], 1, 6), clamp_int(pending[1], pending[0], 6)
    weights = params["PendingLevelWeights"]
    pool = [(n, max(0, weights[n - 1]) if n - 1 < len(weights) else 1) for n in range(lo, hi + 1)]
    tot = sum(w for _, w in pool)
    if tot <= 0:
        return 1 + lo
    r = rng.randint(1, tot)
    cum = 0
    for n, w in pool:
        cum += w
        if r <= cum:
            return 1 + n
    return 1 + hi


def simulate_recruit(bg: dict, params: dict, by_class: dict, by_id: dict, modded: bool, rng: random.Random, embrace: bool = False) -> dict:
    stats = {}
    if modded:
        ranges, is_asym = get_bb_ranges_and_asym(bg, params, by_class, by_id)
        for k in ATTR_KEYS:
            lo, hi = ranges[k]
            stats[k] = rng.randint(lo, hi)
        talents_arr = roll_vanilla_talents(bg["excluded_talents"], rng)
        if is_asym:
            apply_asymmetry_pairs(talents_arr, params.get("AsymmetryStartingPairs", 1), params, rng, True)
            if embrace:
                apply_asymmetry_pairs(talents_arr, params.get("EmbraceAsymmetryPairs", 2), params, rng, False)
        talents = {ENUM_TO_KEY[i]: talents_arr[i] for i in range(8)}
        level = roll_bb_level(bg, params, by_class, by_id, rng)

        base = params["BaseAttrRanges"]
        actor_deltas = {k: stats[k] - 0.5 * (base[k][0] + base[k][1]) for k in ATTR_KEYS}
        b_actor = compute_ssp(actor_deltas, params)
        wmap = params["SSPWeights"]
        for k in ATTR_KEYS:
            t = talents[k]
            if t > 0:
                b_actor += t * params["PositiveStarEconomyMult"] * wmap[k]
            elif t < 0:
                b_actor += t * params["NegativeStarEconomyMult"] * wmap[k]

        wage_l1 = max(params["MinDailyWage"], round_int(params["DailyWageBase"] + params["DailyWagePerSSP"] * b_actor))
        l1_cost = max(20.0, params["HiringCostBaseMult"] * 10.0 * math.exp(params["HiringCostExpSlope"] * b_actor))
        pend_cost = math.floor(params["PendingLevelCostMult"] * ((level - 1) ** params["PendingLevelCostExp"])) if level > 1 else 0.0
        hire_cost = 10 * math.ceil((l1_cost + pend_cost) * 0.1)
    else:
        for k in ATTR_KEYS:
            b0, b1 = BASE_HUMAN_RANGES[k]
            lo, hi = b0 + bg["attrs"][k][0], b1 + bg["attrs"][k][1]
            if lo > hi:
                lo, hi = hi, lo
            stats[k] = rng.randint(lo, hi)
        talents_arr = roll_vanilla_talents(bg["excluded_talents"], rng)
        talents = {ENUM_TO_KEY[i]: talents_arr[i] for i in range(8)}
        level = rng.randint(*bg["level_range"])
        actor_deltas = {k: stats[k] - BASE_HUMAN_MIDPOINT[k] for k in ATTR_KEYS}
        b_actor = compute_ssp(actor_deltas, params)
        wage_l1 = max(0, round_int((bg["daily_cost"] + (1 if bg["daily_cost"] > 0 else 0)) * rng.uniform(0.9, 1.1)))
        hire_cost = 10 * math.ceil((bg["hiring_cost"] + math.floor(500.0 * ((level - 1) ** 1.5))) * 0.1)

    return {
        "level": level,
        "stats": stats,
        "talents": talents,
        "ssp": b_actor,
        "wage": wage_l1,
        "hire_cost": hire_cost,
    }


def fmt_talent(t: int) -> str:
    if t > 0:
        return "*" * t
    if t < 0:
        return "X" * (-t)
    return ""


def print_table(title: str, bros: list):
    print(f"\n=== {title} ===")
    hdr = f"{'#':>2s} {'Start':>7s} | {'HP':>6s} {'Fat':>6s} {'Res':>6s} {'Ini':>6s} {'MAtk':>6s} {'RAtk':>6s} {'MDef':>6s} {'RDef':>6s} | {'SSP':>6s} {'NoGear':>7s} {'Wage':>5s}"
    print(hdr)
    print("-" * len(hdr))
    for i, b in enumerate(bros, 1):
        cells = []
        for k in ATTR_KEYS:
            mark = fmt_talent(b["talents"][k])
            cells.append(f"{b['stats'][k]:>3d}{mark:<3s}")
        start = f"L{b['level']}(+{b['level']-1})"
        print(f"{i:>2d} {start:>7s} | {' '.join(cells)} | {b['ssp']:+6.1f} {b['hire_cost']:>6d}c {b['wage']:>4d}/d")


def main():
    parser = argparse.ArgumentParser(description="Simulate Battle Brothers recruits (Vanilla vs Balanced Backgrounds v4.0)")
    parser.add_argument("background", nargs="?", help="Background name or class (e.g. beggar, farmhand, hedge_knight)")
    parser.add_argument("count", nargs="?", type=int, default=8, help="Number of recruits to generate (default: 8)")
    parser.add_argument("--seed", type=int, default=None, help="Random seed")
    parser.add_argument("--embrace", action="store_true", help="Also apply the Embrace Asymmetry perk (+2 pairs) on asymmetrical backgrounds")
    parser.add_argument("--list", action="store_true", help="List all discovered backgrounds and their higher minimums")
    args = parser.parse_args()

    params = parse_params(PARAMS_PATH)
    by_class, by_id = parse_background_stats(BG_STATS_PATH)
    bgs = discover_backgrounds()

    if args.list:
        base = params["BaseAttrRanges"]
        print(f"Discovered {len(bgs)} backgrounds (Vanilla / Reforged / XBE):")
        print(f"{'Class':36s} {'Src':8s} {'Asym':4s} {'Pend':6s} {'HP':>4s} {'Fat':>4s} {'Res':>4s} {'Ini':>4s} {'MAtk':>4s} {'RAtk':>4s} {'MDef':>4s} {'RDef':>4s}")
        for cls in sorted(bgs):
            bg = bgs[cls]
            ranges, asym = get_bb_ranges_and_asym(bg, params, by_class, by_id)
            entry = get_bb_entry(bg, by_class, by_id)
            pend = f"+{entry['pending'][0]}-+{entry['pending'][1]}" if (entry and entry["pending"]) else "0"
            boosts = [ranges[k][0] - base[k][0] for k in ATTR_KEYS]
            cells = [f"+{b}" if b > 0 else "." for b in boosts]
            print(f"{cls:36s} {bg['source']:8s} {'Yes' if asym else '.':4s} {pend:6s} " + " ".join(f"{c:>4s}" for c in cells))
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
    rng_v = random.Random(args.seed)
    rng_m = random.Random(args.seed)

    ranges, asym = get_bb_ranges_and_asym(bg, params, by_class, by_id)
    base = params["BaseAttrRanges"]
    boost_str = ", ".join(f"{ATTR_SHORT[k]} +{ranges[k][0]-base[k][0]}" for k in ATTR_KEYS if ranges[k][0] > base[k][0]) or "None"

    v_bros = [simulate_recruit(bg, params, by_class, by_id, False, rng_v) for _ in range(args.count)]
    m_bros = [simulate_recruit(bg, params, by_class, by_id, True, rng_m, embrace=args.embrace) for _ in range(args.count)]

    print(f"Background: {bg['class_name']} ({bg['source']}, ID={bg['id']})")
    print(f"Higher Minimums: {boost_str} | Asymmetrical: {'Yes' if asym else 'No'}")
    print_table("Vanilla", v_bros)
    title_m = "Balanced Backgrounds v4.0 (+ Embrace Asymmetry)" if (asym and args.embrace) else "Balanced Backgrounds v4.0"
    print_table(title_m, m_bros)


if __name__ == "__main__":
    main()
