#!/usr/bin/env python3
"""Static fidelity check for the carried Mo' Structures content mod.

Run: python3 tools/verify_content.py [--content DIR] [--resources DIR]

The assertions are deliberately concrete: they compare the carried folder with
the jar inventory the carry reported, check the 1.21.1 -> 26.3 worldgen mapping
(custom structure type -> minecraft:jigsaw with horizon:start_checks, custom
placement -> minecraft:random_spread with horizon:exclusion_zone), resolve every
cross-reference, and resolve every id the carried data names against the 26.3
prepared resources. A silent rename (e.g. minecraft:chain) would make a template
place air, so it fails here rather than in a screenshot.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PORT = ROOT / "ports" / "mostructures"
DEF_CONTENT = PORT / "content"
DEF_RES = Path("/home/adlf/Desktop/horizon/.local/horizon-client/26.3")
JAR = ROOT / "ports/_shared/licence-cache/mostructures-neoforge-1.6.0+1.21.1.jar"

# The report of the authoritative `horizon-port-pack check <jar> content`.
EXPECTED = {
    "structure/nbt": 119,
    "worldgen/structure": 21,
    "worldgen/structure_set": 17,
    "worldgen/template_pool": 67,
    "worldgen/processor_list": 3,
    "loot_table": 17,
    "tags": 58,
}
DROPPED = {"mostructures:jungle_rot_processor": 2, "mostructures:simple_cobblestone": 1}


def load_json(path: Path):
    try:
        return json.loads(path.read_text())
    except Exception as exc:  # a malformed carried file must fail the check
        raise AssertionError(f"{path.relative_to(CONTENT)}: invalid JSON: {exc}") from exc


def fail(msg: str) -> None:
    print(f"FAIL: {msg}", file=sys.stderr)
    raise SystemExit(1)


def files(sub: Path) -> list[Path]:
    return sorted(p for p in sub.rglob("*") if p.is_file()) if sub.is_dir() else []


def main() -> int:
    global CONTENT
    ap = argparse.ArgumentParser()
    ap.add_argument("--content", default=str(DEF_CONTENT))
    ap.add_argument("--resources", default=str(DEF_RES))
    args = ap.parse_args()
    CONTENT = Path(args.content)
    res = Path(args.resources)

    data = CONTENT / "data" / "mostructures"
    print("== carried family counts ==")
    actual = {
        "structure/nbt": len(files(data / "structure")),
        "worldgen/structure": len(files(data / "worldgen" / "structure")),
        "worldgen/structure_set": len(files(data / "worldgen" / "structure_set")),
        "worldgen/template_pool": len(files(data / "worldgen" / "template_pool")),
        "worldgen/processor_list": len(files(data / "worldgen" / "processor_list")),
        "loot_table": len(files(data / "loot_table")),
        "tags": len(files(data / "tags")),
    }
    for family, want in EXPECTED.items():
        got = actual[family]
        print(f"  {family}: {got} (expected {want})")
        if got != want:
            fail(f"{family}: carried {got}, expected {want}")

    # Every structure is the mapped vanilla type with the mod's heightRange as a
    # start check; `mostructures:generic` is a Java type the pin does not register.
    structures = {}
    for p in files(data / "worldgen" / "structure"):
        d = load_json(p)
        sid = d.get("type")
        if sid != "minecraft:jigsaw":
            fail(f"{p.name}: type {sid!r} is not minecraft:jigsaw")
        if d.get("biomes", "").startswith("#mostructures:has_structure/") is False:
            fail(f"{p.name}: biomes {d.get('biomes')!r} is not a mod structure tag")
        structures["mostructures:" + p.stem] = d
    checked = sum(1 for d in structures.values() if "horizon:start_checks" in d)
    # 18 of the 21 jar definitions declare heightRange; the carry turns each
    # one into terrain_radius=2 / terrain_range=<heightRange> start checks.
    if checked != 18:
        fail(f"start checks on {checked} structures, expected 18 (the jar's heightRange count)")
    for d in structures.values():
        if "horizon:start_checks" in d:
            sc = d["horizon:start_checks"]
            if sc.get("terrain_radius") != 2 or "terrain_range" not in sc:
                fail(f"start checks lost terrain_radius/terrain_range: {sc}")
    print(f"  all {len(structures)} structures are minecraft:jigsaw; "
          f"{checked} carry horizon:start_checks (terrain_radius 2)")

    # Every structure set uses the mapped random spread, and every structure it
    # names is carried. The mod's spacing/separation config is written into the
    # placement, and the sets it avoids are an exclusion zone.
    sets_with_zone = 0
    for p in files(data / "worldgen" / "structure_set"):
        d = load_json(p)
        place = d.get("placement", {})
        if place.get("type") != "minecraft:random_spread":
            fail(f"structure_set/{p.name}: placement type {place.get('type')!r}")
        if "horizon:exclusion_zone" in place:
            sets_with_zone += 1
            zone = place["horizon:exclusion_zone"]
            if zone.get("their_zones") is not False:
                fail(f"structure_set/{p.name}: exclusion zone lost their_zones=false")
        for entry in d.get("structures", []):
            sid = entry.get("structure")
            if sid not in structures:
                fail(f"structure_set/{p.name}: unknown structure {sid}")
    if sets_with_zone != 14:
        fail(f"exclusion zones on {sets_with_zone} sets, expected 14")
    print(f"  all 17 sets use minecraft:random_spread; {sets_with_zone} carry exclusion zones")

    # Pools and processor lists referenced by a structure/pool must exist; the
    # two Java-only ageing processors are documented as dropped (their uses
    # resolve to minecraft:empty so the pools still decode).
    pool_root = data / "worldgen" / "template_pool"
    proc_root = data / "worldgen" / "processor_list"
    pools = {"mostructures:" + str(p.relative_to(pool_root).with_suffix("")) for p in files(pool_root)}
    processors = {"mostructures:" + str(p.relative_to(proc_root).with_suffix("")) for p in files(proc_root)}
    referenced = set()
    for p in files(data / "worldgen" / "template_pool"):
        d = load_json(p)
        for el in d.get("elements", []):
            e = el.get("element", {})
            loc = e.get("location")
            if loc and loc.startswith("mostructures:"):
                referenced.add(loc)
            proc = e.get("processors")
            if proc and isinstance(proc, str) and proc.startswith("mostructures:"):
                if proc in DROPPED:
                    fail(f"{p.name}: Java-only processor {proc} was not dropped by the carry")
                if proc not in processors:
                    fail(f"{p.name}: unresolved processor list {proc}")
    # The uses come from the artefact's processor lists, not the carried data:
    # the carry drops each Java-only processor entry, leaving the list (and the
    # pool that names it) decodable but without the ageing effect.
    dropped_uses = {k: 0 for k in DROPPED}
    with zipfile.ZipFile(JAR) as z:
        for name in z.namelist():
            if name.startswith("data/mostructures/worldgen/processor_list/") and name.endswith(".json"):
                text = z.read(name).decode("utf-8")
                for proc in DROPPED:
                    dropped_uses[proc] += text.count(proc)
    for p in files(proc_root):
        d = load_json(p)
        if d.get("processors"):
            fail(f"processor_list/{p.name}: Java-only entries were not dropped: {d['processors']}")
    for d in structures.values():
        pool = d.get("start_pool")
        if pool and pool not in pools:
            fail(f"structure: unresolved start pool {pool}")
    for loc in sorted(referenced):
        # A location resolves to data/mostructures/structure/<loc>.nbt.
        nbt = data / "structure" / (loc.removeprefix("mostructures:") + ".nbt")
        if not nbt.is_file():
            fail(f"unresolved template location {loc} (expected {nbt.name})")
    if dropped_uses != DROPPED:
        fail(f"dropped processor uses changed: {dropped_uses} != {DROPPED}")
    print(f"  {len(referenced)} template locations and {len(pools)} pools resolve; "
          f"dropped processors: {dropped_uses}")

    # 26.3 id tables: every loot item and every block named in a template must
    # exist. NBT stores ids as length-prefixed plain UTF-8, so a byte scan is
    # exact for the `minecraft:...` namespace and needs no NBT decoder here.
    items = set()
    item_path = res / "items.json"
    if item_path.is_file():
        loaded = json.loads(item_path.read_text())
        items = {v if isinstance(v, str) else v.get("id", "") for v in loaded} - {""}
    blocks = set()
    bb_path = res / "block-behaviours.json"
    if bb_path.is_file():
        blocks = {b.get("name", "") for b in json.loads(bb_path.read_text()).get("blocks", [])} - {""}
    if not items or not blocks:
        fail(f"prepared 26.3 id tables missing under {res}")

    def id_values(node):
        """Only the keys that actually name an id, not function names like minecraft:uniform."""
        if isinstance(node, dict):
            for k, v in node.items():
                if k in ("name", "item", "tag") and isinstance(v, str) and ":" in v:
                    yield v
                else:
                    yield from id_values(v)
        elif isinstance(node, list):
            for v in node:
                yield from id_values(v)

    for p in files(data / "loot_table"):
        d = load_json(p)
        for m in id_values(d):
            if m in items or m in blocks or "/" in m:
                continue  # a tag or a nested loot-table path, not a direct item id
            fail(f"loot_table/{p.name}: unknown 26.3 id {m}")
    print(f"  loot tables resolve against {len(items)} 26.3 items")

    # Read the real NBT palette, not a byte regex over the gzipped stream: the
    # latter would also match loot-table paths, component names and jigsaw
    # names, and over compressed bytes it finds nothing at all (vacuous).
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from nbt import structure_facts

    nbt_files = files(data / "structure")
    unknown = {}
    scanned = 0
    for p in nbt_files:
        facts = structure_facts(str(p))
        scanned += 1
        for sid in facts["blocks"]:
            if sid and sid not in blocks:
                unknown.setdefault(sid, []).append(p.name)
        if "minecraft:chain" in facts["blocks"]:
            fail(f"{p.name}: 1.21.1 minecraft:chain was not migrated to iron_chain")
    if unknown:
        for sid, where in sorted(unknown.items()):
            print(f"UNKNOWN {sid}: {len(where)} template(s), e.g. {where[0]}", file=sys.stderr)
        fail(f"{len(unknown)} unknown 26.3 block id(s) in carried template palettes")
    print(f"  {scanned} template palettes resolve against {len(blocks)} 26.3 blocks (chain migrated)")

    # The restored c: biome tag is load-bearing for ice_tower.
    ctag = CONTENT / "data/c/tags/worldgen/biome/is_snowy.json"
    if not ctag.is_file() or len(load_json(ctag)["values"]) != 8:
        fail("the restored c:is_snowy biome tag is missing or changed")
    print("  restored c:is_snowy tag present (8 snowy biomes)")

    # The delivered package must exist and carry the notice files.
    for candidate in (PORT / "mostructures.hmod", CONTENT / "mostructures.hmod"):
        if candidate.is_file():
            with zipfile.ZipFile(candidate) as z:
                names = set(z.namelist())
            for notice in ("LICENSE", "COPYING", "LICENSE-NOTICE.md"):
                if notice not in names:
                    fail(f"{candidate.name}: missing {notice}")
            print(f"  package {candidate.name}: {len(names)} entries, notices present")
            break
    else:
        fail("no delivered mostructures.hmod")

    print("PASS: carried Mo' Structures content matches the jar and 26.3")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
