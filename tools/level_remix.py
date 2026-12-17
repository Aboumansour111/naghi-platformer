#!/usr/bin/env python3
"""v0.12 level remix: makes every level ~1.7-1.9x longer, reproducibly.

    godot --headless --path . res://tools/dump_levels.tscn -- /tmp/levels.json
    python3 tools/level_remix.py /tmp/levels.json > scripts/level_ext.gd

The dump is each level's OWN data (before scripts/level_ext.gd). For every level the stretch is
inserted at its last checkpoint (so the finale - and a boss arena - stays the last thing) and is
made of "rooms", one checkpoint each (2500-3500 px apart, like the rest of the game):
  * own rooms: sections between two checkpoints of this level (its signature mechanic), harder ones
    later, each "intensified" with the world's own hazard on free flat ground;
  * callback rooms: a section of an EARLIER level of the same world (kishotenketsu "twist": an old
    mechanic meets the new one) when this level has everything that section needs;
  * one built room: a stone-stair climb to a plateau with a coin trail, a hidden block, then a pit
    run whose pits widen with the difficulty (+ a truck / boar chase in worlds 2 and 12).
Difficulty grows with the level's place in its world and with the room's place in the stretch.
All sections are copies of layouts the smoke bot already finishes; only geese / rocks / crows etc.
(things that hurt but never block the way) are added on top.
"""
import json
import sys

GY = 600.0
PLAY_ORDER = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 29, 11, 12, 30, 31, 13, 14, 32, 33, 15, 16, 17, 18, 19, 20, 21, 22,
              23, 24, 34, 35, 25, 26, 36, 37, 27, 28, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51]
WORLDS = [(1, 7), (8, 11), (12, 15), (16, 19), (20, 23), (24, 27), (28, 31), (32, 35), (36, 39), (40, 43),
          (44, 47), (48, 51)]   # display positions, = level_select.gd WORLDS
RANGE = {"GROUND", "MUD", "CARTS", "COLUMNS", "SWINGS", "WAVES", "BOATS", "TUNNELS", "TIMED", "WINDS", "OIL",
         "TRAFFIC", "ICE", "CARPETS", "STONE_WALLS", "HANG_WALLS", "CHIMNEYS", "STOPLIGHTS", "QUAKE_WALLS", "SEA",
         "CURRENTS", "TIDES", "SANDBARS", "AIR_POCKETS", "ANTIGRAV", "QUICKSAND", "FOG", "SHADES"}
PAIR2 = {"PIGEON_FLOCKS", "GONDOLAS", "SLIDES"}          # x0 at [0], x1 at [2]
BOUNDS = {"ALIENS", "GEESE", "RAMS"}                     # [x, min, max]
DROP = {"PIPES", "HINTS", "CHECKPOINTS", "BOSS", "GLOW_FISH", "TEA", "CHASERS", "AIR_POCKETS"}
DECOR = {"HOUSES", "BUSHES"}
# mechanics a section may bring into another level of its world (they need no level switch)
FREE = {"GEESE", "CRATES", "BRICKS", "PLATFORMS", "PILLARS", "COIN_BRICKS", "SECRETS", "CROWS", "GULLS", "ROCKS",
        "MUD", "AWNINGS", "CRUMBLES", "CARTS", "HOUSES", "BUSHES", "STONE_WALLS", "GOONS", "BLASTERS", "RAMS",
        "ALIENS", "METEORS", "QUICKSAND", "MIRAGES", "FLARES", "WINDS", "ICE", "OIL", "GEYSERS", "LIFTS", "BALLOONS"}
# the hazard each world adds to make a section harder (template entries; x is filled in)
HAZARD = {0: ("GEESE", None), 1: ("ROCKS", [0, 2.8, 0.0]), 2: ("GULLS", [0, 320, 200]),
          3: ("GOONS", [0, "shoot", 2.6]), 4: ("RAMS", None), 5: ("FLARES", [0, 2.8, 0.0]),
          6: ("GULLS", [0, 320, 200]), 7: ("METEORS", [0, 3.0, 0.0]), 8: ("ALIENS", None),
          9: ("CROWS", [0, 400, 160, False]), 10: ("CROWS", [0, 400, 160, False]), 11: ("GEESE", None)}
CHASE = {1: "truck", 11: "boar"}
CUT_OVERRIDE = {24: (14400.0, 1500.0)}


def x0x1(key, e):
    if isinstance(e, (int, float)):
        return float(e), float(e)
    if key in RANGE:
        return float(e[0]), float(e[1])
    if key in PAIR2:
        return float(e[0]), float(e[2])
    return float(e[0]), float(e[0])


def shift(key, e, d):
    if isinstance(e, (int, float)):
        return float(e) + d
    out = list(e)
    idx = [0, 1] if key in RANGE else [0, 2] if key in PAIR2 else [0, 1, 2] if key in BOUNDS else [0]
    for i in idx:
        if i < len(out) and isinstance(out[i], (int, float)) and not isinstance(out[i], bool):
            out[i] = float(out[i]) + d
    if key == "GOONS" and len(out) > 2 and out[1] == "chase":
        out[2] = float(out[2]) + d
    return out


def has(d, k):
    v = d.get(k)
    return isinstance(v, list) and len(v) > 0


CLIP = {"WINDS", "FOG", "ICE", "SHADES", "MUD", "OIL", "QUICKSAND", "TUNNELS", "CURRENTS", "SEA"}


def windows(d, lid, cut, maxlen=3500.0):
    """Sections [a, b) between two checkpoints of the level, before `cut`, that copy cleanly."""
    cps = [float(c) for c in d["CHECKPOINTS"]]
    out = []
    for a, b in zip(cps, cps[1:]):
        if b > cut or not (2500.0 <= b - a <= maxlen):
            continue
        sec = {"src": lid, "a": a, "b": b, "keys": {}, "coins": []}
        ok = True
        for key, arr in d.items():
            if key in DROP or key == "COINS" or not isinstance(arr, list) or key in ("SOUVENIR", "BOSS"):
                continue
            if key in ("LEVEL_END", "GOAL_X") or not arr:
                continue
            if key not in RANGE | PAIR2 | BOUNDS and not isinstance(arr[0], (list, int, float)):
                continue
            items = []
            for e in arr:
                if key == "GROUND":
                    s, t = max(float(e[0]), a), min(float(e[1]), b)
                    if t > s:
                        items.append([s, t])
                    continue
                s, t = x0x1(key, e)
                if key in CLIP and s < b and t > a and (s < a or t > b):
                    c = list(e)
                    c[0], c[1] = max(s, a), min(t, b)
                    if key == "CURRENTS":   # never push a swimmer against the next room's quay
                        c[0], c[1] = max(s, a + 400.0), min(t, b - 500.0)
                    if c[1] - c[0] >= 150.0:
                        items.append(c)
                    continue
                if a <= s < b and t <= b:
                    items.append(e)
                elif s < b and t > a:
                    ok = False   # it reaches across the section edge
            if items:
                sec["keys"][key] = items
        if not ok:
            continue
        sec["coins"] = [c for c in d["COINS"] if a <= c[0] < b]
        gaps = [g for g in sec["keys"].get("GROUND", [])]
        pits = max(0, len(gaps) - 1)
        busy = sum(len(v) for k, v in sec["keys"].items() if k not in DECOR | {"GROUND", "COIN_BRICKS", "SECRETS", "BRICKS"})
        sec["score"] = (pits * 2 + busy) / (b - a) * 1000.0
        out.append(sec)
    return out


def compatible(sec, src, dst):
    for f in ("GRAVITY_MUL", "BIKE", "AUTO_RUN", "DASH", "WALL_JUMP"):
        if src[f] != dst[f]:
            return False
    for k in sec["keys"]:
        if k in FREE or k == "GROUND" or has(dst, k):
            continue
        return False
    return True


def safe_spots(sec_ground, used, a, b, margin=450.0, clear=230.0):
    spots = []
    for s, t in sec_ground:
        x = s + margin
        while x <= t - margin:
            if all(abs(x - u) > clear for u in used) and a + 200 < x < b - 200:
                spots.append((x, s, t))
                used.append(x)
                x += 2 * clear
            else:
                x += 60.0
    return spots


def occupied(keys):
    xs = []
    for k, arr in keys.items():
        if k in DECOR or k == "GROUND":
            continue
        for e in arr:
            s, t = x0x1(k, e)
            xs.append(s)
            if t != s:
                xs.append(t)
                xs.extend([s + (t - s) * f for f in (0.25, 0.5, 0.75)])
    return xs


def place_section(sec, at, world, diff, add, coins):
    d = at - sec["a"]
    keys = sec["keys"]
    for k, arr in keys.items():
        add.setdefault(k, []).extend(shift(k, e, d) for e in arr)
    coins.extend([[c[0] + d, c[1]] for c in sec["coins"]])
    n = int(round(diff * 3.0))   # 0..3 extra hazards
    if n <= 0:
        return
    hk, tpl = HAZARD[world]
    spots = safe_spots([[s + d, t + d] for s, t in keys.get("GROUND", [])], [x + d for x in occupied(keys)],
                       at, at + sec["b"] - sec["a"])
    for x, s, t in spots[:n]:
        if hk in BOUNDS:
            e = [x, max(s + 300, x - 150), min(t - 300, x + 150)]
        else:
            e = list(tpl)
            e[0] = x
            if hk in ("ROCKS", "FLARES", "METEORS"):
                e[2] = round((x / 97.0) % 2.0, 2)
        add.setdefault(hk, []).append(e)


def built_room(at, world, diff, lvl, add, coins):
    """3300 px: stone stairs up to a plateau (coin trail), a hidden block, a goose on the flat, then a
    run of three pits whose width grows with the difficulty, high platforms with coins over the islands."""
    L = 3300.0
    w = round(170.0 + 60.0 * diff)          # pit width 170 .. 230 (a run-up jump clears ~260)
    g0 = at + 1600.0
    isl = 400.0
    npits = 3
    if lvl["GRAVITY_MUL"] < 1.0:             # space: floaty jumps go ~2x as far: two wide pits, long islands
        w = 380.0 if lvl["GRAVITY_MUL"] >= 0.55 else 440.0
        isl, npits, L = 1000.0, 2, 3500.0
        g0 = at + 1500.0
    ground = [[at, g0]]
    for k in range(npits):
        ground.append([g0 + (k + 1) * w + k * isl, g0 + (k + 1) * (w + isl) if k < npits - 1 else at + L])
    add.setdefault("GROUND", []).extend(ground)
    steps = [[at + 300, at + 460, GY - 110], [at + 460, at + 620, GY - 220], [at + 620, at + 1000, GY - 330]]
    add.setdefault("STONE_WALLS", []).extend(steps)
    for i in range(3):
        coins.append([at + 380 + i * 160, GY - 110 - 110 * i - 70])
    for i in range(5):
        coins.append([at + 670 + i * 70, GY - 330 - 70])      # plateau trail
    add.setdefault("SECRETS", []).append([at + 1120, 360, 4 + int(diff * 3)])
    coins.extend([[at + 1450 + i * 60, GY - 60] for i in range(2)])
    for k in range(npits):                   # an arc of coins over every pit
        cx = g0 + k * (w + isl) + w / 2.0
        for i in range(3):
            t = i - 1
            coins.append([cx + t * 80.0, GY - 170 + t * t * 18.0])
    if diff >= 0.3:                          # a goose on the flat between the stairs and the pits
        add.setdefault("GEESE", []).append([at + 1250.0, at + 1150.0, at + 1380.0])
    for k in range(npits - 1):               # a high platform over each island: a coin line on top
        cx = g0 + w + isl / 2.0 + k * (w + isl)
        add.setdefault("PLATFORMS", []).append([cx, 380])
        coins.extend([[cx - 60 + i * 60, 320] for i in range(3)])
    add.setdefault("BUSHES", []).extend([at + 180, at + 1290, at + L - 60])
    if lvl["THIRST"]:
        add.setdefault("CANTEENS", []).append([at + 200, GY - 90])
        add.setdefault("SHADES", []).append([at + 1050, at + 1500])
    if world in CHASE and diff >= 0.25:
        add.setdefault("CHASERS", []).append([at - 400.0, CHASE[world], at + 1100.0, at + L - 150.0])
    if world == 1 and lvl["ROCKS"]:
        add.setdefault("ROCKS", []).append([at + 1500, 2.6, 0.0])
    return L


def main():
    D = json.load(open(sys.argv[1]))
    pos = {lid: i + 1 for i, lid in enumerate(PLAY_ORDER)}
    out = {}
    report = []
    for lid in PLAY_ORDER:
        d = D[str(lid)]
        p = pos[lid]
        world = next(i for i, (a, b) in enumerate(WORLDS) if a <= p <= b)
        wa, wb = WORLDS[world]
        wi = (p - wa) / max(1, wb - wa)     # 0 first level of the world .. 1 last
        cut = float(d["CHECKPOINTS"][-1])
        lead = 0.0
        if lid in CUT_OVERRIDE:   # its last checkpoint is in open water: start after the dive
            cut, lead = CUT_OVERRIDE[lid]
        cps = [float(c) for c in d["CHECKPOINTS"]]
        own = sorted(windows(d, lid, cut, min(4000.0, max(3500.0, max(b - a for a, b in zip(cps, cps[1:]))))), key=lambda s: s["score"])
        calls = []
        for q in range(wa, p):
            src = D[str(PLAY_ORDER[q - 1])]
            calls += [s for s in windows(src, PLAY_ORDER[q - 1], float(src["CHECKPOINTS"][-1])) if compatible(s, src, d)]
        calls.sort(key=lambda s: -s["src"])   # the most recent level first
        m = 4 if wi < 0.5 else 5
        mount = d["BIKE"] or d["AUTO_RUN"]
        plan = []
        if m == 4:
            plan = ["call", "own", "built", "own"]
        else:
            plan = ["own", "call", "built", "call", "own"]
        if mount:
            plan = ["own" if t == "built" else t for t in plan]
        if lead:   # the dive level: its own sections end in open water, so the built room goes last
            plan = ["own", "built", "own", "built"]
        add, coins, x = {}, [], cut
        if lead:   # a calm stretch of shore (coins, no checkpoint: the last one is close behind)
            add["GROUND"] = [[cut, cut + lead]]
            add["BUSHES"] = [cut + 300, cut + 1100]
            coins.extend([[cut + 250 + i * 90, GY - 60 - (30 if i % 2 else 0)] for i in range(10)])
            x += lead
        used, ci, oi = [], 0, 0
        rooms = []
        own_easy = own[: max(1, len(own) // 2)]
        for r, kind in enumerate(plan):
            diff = min(1.0, 0.25 + 0.45 * wi + 0.3 * r / (len(plan) - 1))
            if kind == "call" and ci < len(calls):
                sec = calls[ci]
                ci += 2 if len(calls) > 3 else 1
            elif kind == "built":
                add.setdefault("CHECKPOINTS", []).append(x)
                x += built_room(x, world, diff, d, add, coins)
                rooms.append("built")
                continue
            else:
                # own rooms: easier sections first, the hardest one last
                if r == len(plan) - 1:
                    sec = own[-1] if own[-1]["a"] not in used or len(own) == 1 else own[-2]
                else:
                    cand = [s for s in own if s["a"] not in used] or own
                    sec = cand[oi % len(cand)] if r < len(plan) - 1 else cand[-1]
                    oi += 1
                used.append(sec["a"])
            add.setdefault("CHECKPOINTS", []).append(x)
            place_section(sec, x, world, diff, add, coins)
            rooms.append("L%d@%d" % (sec["src"], sec["a"]))
            x += sec["b"] - sec["a"]
        L = x - cut
        if d["THIRST"]:   # midday heat (level 39): a canteen by every new checkpoint
            add.setdefault("CANTEENS", []).extend([[c + 150.0, GY - 90] for c in add["CHECKPOINTS"]])
        out[lid] = {"cut": cut, "len": L, "goal": float(d["GOAL_X"]) + L, "end": float(d["LEVEL_END"]) + L,
                    "add": add, "coins": coins}
        report.append("L%d pos%d w%d %d->%d (%.2fx) rooms=%s coins+%d" % (
            lid, p, world + 1, d["LEVEL_END"], d["LEVEL_END"] + L, (d["LEVEL_END"] + L) / d["LEVEL_END"],
            ",".join(rooms), len(coins)))
    sys.stderr.write("\n".join(report) + "\n")
    print("## generated by tools/level_remix.py from tools/dump_levels.gd - do not edit by hand")
    print("## (python3 tools/level_remix.py levels.json > scripts/level_ext.gd)")
    print("const EXT := {")
    for lid in PLAY_ORDER:
        print("\t%d: %s," % (lid, gd(out[lid])))
    print("}")


def gd(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(float(v))
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        return "[" + ", ".join(gd(e) for e in v) + "]"
    if isinstance(v, dict):
        return "{" + ", ".join("%s: %s" % (json.dumps(str(k)), gd(e)) for k, e in v.items()) + "}"
    raise TypeError(v)


if __name__ == "__main__":
    main()
