#!/usr/bin/env python3
"""Idempotent hand patches on the raw `horizon-port-pack` carry.

Two defects the generic carry cannot see:

1. `data/c/tags/worldgen/biome/is_snowy.json` — the mod's
   `#mostructures:collections/icy` tag nests NeoForge 1.21.1's `#c:is_snowy`,
   and 26.3 ships no `c:` tags. An unknown biome tag resolves to an empty set,
   so `mostructures:ice_tower` could never start. Restored from NeoForge
   1.21.1's own generated tag (see `patches/SOURCES.md`).
2. `minecraft:chain` -> `minecraft:iron_chain` in the structure templates —
   26.3 renamed the block; the template parser turns an unknown id into air,
   so 34 templates would silently lose their chains. The palette string is
   length-prefixed in NBT, so both the string and its length byte are rewritten
   and the stream re-gzipped (a byte substitution, not a re-encode).

Run after a fresh carry: `python3 tools/apply_patches.py`.
"""
from __future__ import annotations

import gzip
import shutil
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
CONTENT = PORT / "content"
PATCHES = PORT / "patches"

# 26.3 renamed three blocks used by the 1.21.1 templates. Each entry is the
# length-prefixed NBT string (u16 length byte), so a shorter id cannot match a
# longer one's prefix.
RENAMES = {
    b"\x00\x0fminecraft:chain": b"\x00\x14minecraft:iron_chain",
    b"\x00\x0fminecraft:grass": b"\x00\x15minecraft:short_grass",
    b"\x00\x14minecraft:grass_path": b"\x00\x13minecraft:dirt_path",
}


def copy_tags() -> int:
    src = PATCHES / "c-tags" / "worldgen" / "biome"
    dst = CONTENT / "data" / "c" / "tags" / "worldgen" / "biome"
    dst.mkdir(parents=True, exist_ok=True)
    names = sorted(p.name for p in src.glob("*.json"))
    for name in names:
        shutil.copyfile(src / name, dst / name)
    return len(names)


def rewrite_chain() -> tuple[int, int]:
    files = total = 0
    for path in sorted((CONTENT / "data" / "mostructures" / "structure").rglob("*.nbt")):
        raw = path.read_bytes()
        gz = raw[:2] == b"\x1f\x8b"
        data = gzip.decompress(raw) if gz else raw
        hits = 0
        for old, new in RENAMES.items():
            hits += data.count(old)
            data = data.replace(old, new)
        if not hits:
            continue
        path.write_bytes(gzip.compress(data, mtime=0) if gz else data)
        files += 1
        total += hits
    return files, total


def check() -> list[str]:
    problems = []
    tag = CONTENT / "data/c/tags/worldgen/biome/is_snowy.json"
    if not tag.is_file() or not '"values"' in tag.read_text():
        problems.append("the restored c:is_snowy biome tag is missing")
    left = 0
    for path in (CONTENT / "data" / "mostructures" / "structure").rglob("*.nbt"):
        raw = path.read_bytes()
        data = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
        left += sum(data.count(old) for old in RENAMES)
    if left:
        problems.append(f"{left} palette entries still name a 1.21.1-only block id")
    return problems


def main() -> int:
    if not (CONTENT / "horizon-mod.toml").is_file():
        print("missing content/horizon-mod.toml — run the carry first", file=__import__("sys").stderr)
        return 1
    tags = copy_tags()
    files, blocks = rewrite_chain()
    print(f"c: biome tag copied: {tags}")
    print(f"1.21.1 -> 26.3 block renames: {files} files, {blocks} palette entries")
    problems = check()
    for p in problems:
        print(f"FAIL: {p}")
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
