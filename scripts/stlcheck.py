#!/usr/bin/env python3
"""檢查 STL 是否為封閉、方向一致的實體（支援 ASCII / 二進位）。
Check that STL files are closed, consistently oriented solids (ASCII or binary).

    python3 scripts/stlcheck.py out/*.stl
"""
import collections
import math
import struct
import sys


def triangles(path):
    data = open(path, "rb").read()
    if len(data) >= 84:
        n = struct.unpack("<I", data[80:84])[0]
        if len(data) == 84 + 50 * n:  # binary
            for i in range(n):
                v = struct.unpack("<12f", data[84 + 50 * i : 84 + 50 * i + 48])
                yield v[3:6], v[6:9], v[9:12]
            return
    cur = []
    for line in data.decode("ascii", "replace").splitlines():
        t = line.split()
        if t and t[0] == "vertex":
            cur.append(tuple(float(x) for x in t[1:4]))
            if len(cur) == 3:
                yield tuple(cur)
                cur = []


def check(path):
    edges = collections.Counter()
    n = degenerate = 0
    vol = 0.0
    lo, hi = [math.inf] * 3, [-math.inf] * 3
    for a, b, c in triangles(path):
        n += 1
        for u, w in ((a, b), (b, c), (c, a)):
            edges[(u, w)] += 1
        for p in (a, b, c):
            for k in range(3):
                lo[k], hi[k] = min(lo[k], p[k]), max(hi[k], p[k])
        ab = [b[k] - a[k] for k in range(3)]
        ac = [c[k] - a[k] for k in range(3)]
        cr = [ab[1] * ac[2] - ab[2] * ac[1], ab[2] * ac[0] - ab[0] * ac[2], ab[0] * ac[1] - ab[1] * ac[0]]
        if math.sqrt(sum(x * x for x in cr)) < 1e-9:
            degenerate += 1
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    bad = sum(1 for (u, w), k in edges.items() if k != 1 or edges.get((w, u), 0) != 1)
    size = [round(hi[k] - lo[k], 2) for k in range(3)]
    ok = n > 0 and bad == 0 and degenerate == 0 and vol > 0
    print(f"{'ok  ' if ok else 'FAIL'}  {path}: {n} triangles, {bad} bad edges, "
          f"{degenerate} degenerate, volume {vol / 1000:.2f} cm3, size {size} mm")
    return ok


if __name__ == "__main__":
    results = [check(p) for p in sys.argv[1:]]
    sys.exit(0 if results and all(results) else 1)
