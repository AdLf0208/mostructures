#!/usr/bin/env python3
"""Static gate: find carried structure templates whose block entities carry a
`LootTable` id. Used to prove the container/table route is observable before a
game leg rolls the table, and to give the exact local coordinates to probe.
"""
from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nbt  # noqa: E402


def walk() -> list[dict]:
    root = "/home/adlf/Desktop/all_the_mods_10_rust_rewrite/ports/mostructures/content/data/mostructures/structure"
    rows = []
    for dirpath, _, names in os.walk(root):
        for name in sorted(names):
            if not name.endswith(".nbt"):
                continue
            path = os.path.join(dirpath, name)
            data = nbt.read(path)
            for block in data.get("blocks", []):
                if not isinstance(block, dict) or "nbt" not in block:
                    continue
                be = block["nbt"]
                if not isinstance(be, dict) or "LootTable" not in be:
                    continue
                rows.append(
                    {
                        "template": os.path.relpath(path, root)[:-4],
                        "size": data.get("size"),
                        "pos": block.get("pos"),
                        "id": be.get("id"),
                        "LootTable": be.get("LootTable"),
                    }
                )
    return rows


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--table", default="")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    rows = [r for r in walk() if not args.table or r["LootTable"] == args.table]
    if args.json:
        print(json.dumps(rows, indent=2))
    else:
        for r in rows:
            print(f"{r['template']:55} pos={r['pos']} id={r['id']} table={r['LootTable']} size={r['size']}")
        print(f"total container block entities: {len(rows)}")
