#!/usr/bin/env python3
"""Make room in an old level for a new section (round of lengthening, v0.11).

Usage: tools/stretch.py scripts/levelN.gd AT WIDTH

Every number literal >= AT in the level script (x positions: ground, enemies, coins, LEVEL_END,
GOAL_X, ...) moves right by WIDTH. Works because in these level scripts every y value, count and
step is well below any AT we use (AT > 1000), so only x positions are that large. Comment lines
are left alone. Review the diff afterwards: a number that is not an x position but is >= AT
(none known) would need to be put back by hand.
"""
import re
import sys

path, at, width = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
num = re.compile(r"(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])")


def shift(m: re.Match) -> str:
    s = m.group(1)
    v = float(s)
    if v < at:
        return s
    v += width
    return ("%.1f" % v) if "." in s else str(int(v))


out = []
for line in open(path, encoding="utf-8"):
    code, sep, comment = line.partition("#")
    if code.lstrip().startswith("##") or not code.strip():
        out.append(line)
        continue
    out.append(num.sub(shift, code) + sep + comment)
open(path, "w", encoding="utf-8").write("".join(out))
