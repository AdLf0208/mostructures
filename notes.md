# Mo' Structures (`mostructures`) — port notes

**Class + tier:** `content` / `data` (`ports/ledger.csv`, `ports/_shared/source-map/atm10-sources.csv:327`).
Approach from `horizon/docs/modpacks.md` §"Worldgen carry-over": carry the jar's
`assets/` + `data/` into 26.3 and map the mod's worldgen types to vanilla/Horizon
ones. **No native module, no Rust, no hooks** — kind stays `mod` (content): 0.1.0
was verified but never published (upstream `horizon-rust/horizon-mods` answers
404), so this slice is an **Update to 0.1.1** with no registry/PR API calls. The
permanent-kind ruling still holds (a future native slice needs a new id, not a
kind change on this entry).

**Licence:** **LGPL-3.0-only, rank 1**, read from the artefact's own
`META-INF/neoforge.mods.toml` (`license = "LGPL-3.0"`). Publishable under the
same licence with complete corresponding source (`LICENSE`, `COPYING`,
`LICENSE-NOTICE.md`, this carried tree and its tools). Local-only until the
maintainer approves. Upstream: <https://github.com/frqnny/mostructures>.

**Pin:** Horizon `0a875da91dbb0fdcb7ba8c42c11341aa229af51a` + horizon-mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, `api = "0.2"` (the pin the
held package was built at). The 2026-12-14 LOOT3/LOOT4/LOOT5 evidence slices re-ran
`check`/`fits` and every e2e leg at the working pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` with the shared pair in
`ports/_shared/bin/horizon-11cd443/`; the content manifest carries no
`[native]` pin field, so the package bytes are unchanged by that re-run.
The 2026-12-14 LOOT6 slice re-cut/re-proved at the working pin
`7ec3f5b46c2cd06bff377e8080bffef3e7edff19` + launcher 0.2.109 with the
shared pair in `ports/_shared/bin/horizon-7ec3f5b/` (verify ok); the
content manifest (`content/horizon-mod.toml` and the copy inside the
`.hmod`: `id`/`name`/`version`/`api = "0.2"`/`side`/`capabilities` only,
no `[native]`, no `horizon =`/`mixins =` pin field) has no pin field to
flip, so the package bytes are unchanged by that re-proof either
(`repin-7ec3f5b/recut-loot6.log`).

## Step 0 boot files read
`AGENTS.md`; `ARCHITECTURE.md` §3–10; `horizon/docs/modpacks.md` (classes, tiers,
Worldgen carry-over §505–538); `ports/_shared/AGENT_MOD_STRUCTURE.md` §0;
`ports/_shared/build-slots-usage.md`; `var/autopilot/PLAN.md` (R9); source-map
and ledger rows; jar inventory; SDK `0a875da` surface.

## Artefact inventory (the artefact wins over the name)

Jar `mostructures-neoforge-1.6.0+1.21.1.jar`, **779,607 B**, sha256
`63b41898366ac6370c1cbff7879fa23fce3ebc53ab12a1e66188d6106836f709`. It is a
**structure data pack**, not a blocks/items mod:

| Family in the jar | Count | Carried | Note |
|---|---:|---:|---|
| `data/mostructures/structure/*.nbt` | 119 | 119 | structure templates |
| `worldgen/structure` | 21 | 21 | all `"type": "mostructures:generic"` |
| `worldgen/structure_set` | 17 | 17 | `mostructures:type` placement |
| `worldgen/template_pool` | 67 | 67 | mostly `minecraft:legacy_single_pool_element` |
| `worldgen/processor_list` | 3 | 3 | Java-only entries dropped (below) |
| `tags/...` | 58 | 58 | `has_structure/*`, `collections/*` |
| `loot_table` | 17 | 17 | 1.21.1 → 26.3 shape |
| `assets`: `lang/en_us.json`, `mostructures.png` | 2 | 2 | no textures/models |
| Java classes / mixins | 15 / 3 | 0 | 4 worldgen classes + 3 mixins, all mapped/dropped |

**227 worldgen files + 17 loot tables** are the port. There are **21 structure
definitions, not 190** — the brief's number does not match the artefact. The 4
"worldgen features or structure types in code" the checker names are the Java
classes (`ModStructure`, `ModStructurePlacement`, `ProcessorTypes`,
`MoStructures`), whose behaviour the carry expresses as data; none is lost.

## SDK gate — not blocked

- `surface.json` at `0a875da` **does** carry `StructuresRegistrar`,
  `StructureType`, `StructurePiece`, `register_structure_type`/`add_structure_type`
  and the piece-load contract — a native structure route exists, but tier
  `data` does not use it.
- The **data route** is the pin's own documented conversion
  (`horizon/docs/modpacks.md:527-538`, implemented in
  `horizon/crates/horizon-port-pack/src/worldgen.rs:320,372`): all 21
  `mostructures:generic` definitions are written as **`minecraft:jigsaw`** with
  `horizon:start_checks` (`terrain_radius` 2, `terrain_range` = the jar's
  `heightRange`, 18 of 21); all 17 `mostructures:type` placements become
  **`minecraft:random_spread`** with the mod's config spacing/separation and
  `horizon:exclusion_zone` (`their_zones: false`, 14 of 17). The game reads
  these keys (`horizon-world/src/worldgen/structure/start_checks.rs`).
  `carry-report.json`: `worldgen_types.unsupported = {}`, `rules_lost = {}` —
  **no structure is unported**. `cargo horizon-mod check` confirms the package
  is `mod, API 0.2`, so 26.3 accepts the carried JSON.
- Therefore the gate does **not** stop as `blocked(no-structure-type-for-cities)`:
  the pin can register these structures, through the established carry, and the
  e2e proves it in game. No structure system was invented.

## Deviations / upstream defects fixed

1. **`#c:is_snowy` restored.** `#mostructures:collections/icy` nests NeoForge
   1.21.1's `#c:is_snowy`; 26.3 ships no `c:` tags, so an unknown biome tag is
   empty and `mostructures:ice_tower` could never start. Patched with the eight
   vanilla snowy biomes from NeoForge 1.21.1 (`patches/c-tags/`, provenance in
   `patches/SOURCES.md`; the same patch was measured load-bearing in `mvs`).
2. **Three 1.21.1 → 26.3 block renames in NBT palettes.** `minecraft:chain` →
   `iron_chain` (36 entries), `grass` → `short_grass` (7), `grass_path` →
   `dirt_path` (3); 8 templates, 46 entries. An unknown palette id becomes air,
   so without this the structures silently lose those blocks. Exact length-
   prefixed byte substitution + re-gzip by `tools/apply_patches.py` (idempotent).
3. **Two Java-only ageing processors dropped** (`jungle_rot_processor` 2 uses,
   `simple_cobblestone` 1): the three `processor_list` files carry empty
   `processors`, and their pools still decode via `minecraft:empty`. This is
   Horizon's documented Mo' Structures deviation (`modpacks.md:534-535`):
   structures stand un-aged. The lake-exclusion mixin (three Java mixins in the
   jar) is likewise not carried — tier `data` has no behaviour code.
4. **`mansion_map` exploration destination repointed (LOOT16, orchestrator-approved).**
   The carried table targeted the 1.21.1 tag `minecraft:on_woodland_explorer_maps`,
   which resolves nowhere in 26.3 (renamed `on_woodland_mansion_maps` =
   [`minecraft:mansion`]), so its sole entry (an `exploration_map`) was
   always dropped and the table could never roll (proven in LOOT15).
   Fixed minimally: the one `destination` string in
   `data/mostructures/loot_table/mansion_map.json` now reads
   `minecraft:on_woodland_mansion_maps`; every other entry in the rebuilt
   package is byte-identical (verified per-entry). User-visible effect:
   pillager-factory chests now actually yield the woodland-mansion map.
   This changed the held package sha (`cfbffa66…` 744,087 B retired;
   current `dfb5e10a…` 744,083 B). Proven fail-capable in game: LOOT15
   leg before the fix rolled 0/0 `EXIT:1`; after, 1 filled / 1 item.

## Coverage table

| Jar family | Status | Proof |
|---|---|---|
| 21 structures (`mostructures:generic`) | tested | `verify_content.py`: all `minecraft:jigsaw`, 18 with start checks; e2e `/locate` tavern/pirate_ship/moai |
| 17 structure sets (`mostructures:type`) | tested | `verify_content.py`: all `minecraft:random_spread`, 14 exclusion zones; e2e locates |
| 67 template pools / 119 NBT templates | tested | `verify_content.py`: 111 locations resolve, palettes resolve vs 26.3, renames applied; e2e `/place` castle |
| 3 processor lists | tested (with deviation) | `verify_content.py`: Java-only entries dropped, lists decodable |
| 58 biome/structure tags + restored `c:is_snowy` | tested (in game) | e2e `locate structure mostructures:ice_tower` → `The nearest … is at [112, ~, -1232]`; counterfactual copy without `data/c/tags/worldgen/biome/is_snowy.json` → `Could not find a structure of type` (`e2e-no-snowy-counterfactual.log`) |
| 17 loot tables | tested (in game) — 17 of 17 rolled (16 container-proven; `pyramid_custom` barrel-only, container gap recorded) | `pirate_ship_cargo_misc`: placed ship container `data get block` → `LootTable "mostructures:pirate_ship_cargo_misc"`, rolled in an accessible barrel → 24 slots / 34 items (loot-only leg), 27/47 in the default leg (20/27 re-proven at pin `11cd443`, 27/44 in the LOOT4 batch, 27/38 in the LOOT5 batch). `castle_misc`: located + placed `mostructures:the_castle_in_the_sky`, placed the carried `castle/top` template, its trapped chest's `data get block` → `LootTable "mostructures:castle_misc"`, rolled in an accessible barrel → 11 slots / 12 items (green), 24/36 in the red leg (23/31 re-proven at `11cd443`, 22/29 in the LOOT4 batch, 27/33 in the LOOT5 batch). `pirate_ship_cargo_fish`: located `mostructures:pirate_ship`, placed the carried `ship/bottom_lower` template at `36,166,14`, its chest's `data get block 47 172 19` → `LootTable "mostructures:pirate_ship_cargo_fish"`, rolled in an accessible barrel → 25 slots / 37 items (green at `11cd443`), 22/35 in the `SELFTEST=1` red leg (20/41 in the LOOT4 batch regression, 25/44 in the LOOT5 batch). `jungle_temple_treasure`: located `mostructures:jungle_pyramid`, placed the carried `jungle_pyramid/base` template at `36,166,14`, its chest's `data get block 43 168 32` → `LootTable "mostructures:jungle_temple_treasure"`, rolled in an accessible barrel → 13 slots / 18 items (green at `11cd443`), 8/9 in the `SELFTEST=1` red leg (9/14 in the LOOT5 batch regression). `ice_tower`: located `mostructures:ice_tower` at `[112, ~, -1232]`, placed the carried `ice_tower/base_1` template at `36,166,14`, its chest's `data get block 44 179 28` → `LootTable "mostructures:ice_tower"` (seed `-1417432834907176519L`), rolled in an accessible barrel → 15 filled slots / 15 items (green at `11cd443`), 15/15 in the `SELFTEST=1` red leg. `pillager_treasure`: located `mostructures:pillager_factory` at `[-976, ~, 128]`, placed the carried `factory/base` template at `36,166,14`, its chest's `data get block 52 167 32` → `LootTable "mostructures:pillager_treasure"` (seed `-7861032129920759642L`), rolled in an accessible barrel → 18 filled slots / 22 items (green at `7ec3f5b`), 22/34 in the `SELFTEST=1` red leg. `pirate_ship_dispenser`: located `mostructures:pirate_ship` at `[-1024, ~, -1360]`, placed the carried `ship/bottom_lower` template at `36,166,14`, its dispenser's `data get block 44 173 18` → `LootTable "mostructures:pirate_ship_dispenser"` (`id: "minecraft:dispenser"`, seed `5090900633492701282L`), rolled in an accessible barrel → 2 filled slots / 2 items (green at `7ec3f5b`; the table is one 0–3 uniform fire_charge pool), 2/2 in the `SELFTEST=1` red leg. `castle_spider`: located `mostructures:the_castle_in_the_sky` at `[544, ~, 16]`, placed the carried `castle/dungeon/c/c1` template at `36,166,14`, its chest's `data get block 39 167 15` → `LootTable "mostructures:castle_spider"` (seed `-6195421765574421744L`), rolled in an accessible barrel → 25 filled slots / 28 items (green at `7ec3f5b`), 26/36 in the `SELFTEST=1` red leg. `castle_skeleton`: located `mostructures:the_castle_in_the_sky` at `[544, ~, 16]`, placed the carried `castle/dungeon/f/f1` template at `36,166,14`, its chest's `data get block 37 167 19` → `LootTable "mostructures:castle_skeleton"` (seed `-7958868673275611229L`), rolled in an accessible barrel → 23 filled slots / 24 items (green at `7ec3f5b`), 21/24 in the `SELFTEST=1` red leg. `castle_zombie`: located `mostructures:the_castle_in_the_sky` at `[544, ~, 16]`, placed the carried `castle/dungeon/f/f3` template at `36,166,14`, its chest's `data get block 37 167 19` → `LootTable "mostructures:castle_zombie"` (seed `3702234370208143348L`), rolled in an accessible barrel → 19 filled slots / 23 items (green at `7ec3f5b`), 27/30 in the `SELFTEST=1` red leg. `villager_tower`: located `mostructures:villager_tower` at `[144, ~, -304]`, placed the carried `villager/tower_2` template at `36,166,14`, its chest's `data get block 44 166 19` → `LootTable "mostructures:villager_tower"` (seed `6711616425918687218L`), rolled in an accessible barrel → 21 filled slots / 25 items (green at `7ec3f5b`), 27/38 in the `SELFTEST=1` red leg. `barnhouse_3`: located `mostructures:barn_house` at `[16, ~, 128]`, placed the carried `barn_house/barnhouse_3` template at `36,166,14`, its chest's `data get block 48 166 20` → `LootTable "mostructures:barnhouse_3"` (seed `-8751231351226534606L`), rolled in an accessible barrel → 10 filled slots / 14 items (green at `7ec3f5b`), 5/5 in the `SELFTEST=1` red leg. `bunny_spider`: located `mostructures:killer_bunny_castle` at `[-896, ~, 1024]`, placed the carried `bunny/base` template at `36,166,14`, its chest's `data get block 48 174 28` → `LootTable "mostructures:bunny_spider"` (seed `-2208768096049293516L`), rolled in an accessible barrel → 13 filled slots / 18 items (green at `7ec3f5b`), 21/30 in the `SELFTEST=1` red leg. `bunny_skeleton`: located `mostructures:killer_bunny_castle` at `[-896, ~, 1024]`, placed the carried `bunny/base` template at `36,166,14`, its chest's `data get block 54 174 31` → `LootTable "mostructures:bunny_skeleton"` (seed `-3280799058185701335L`), rolled in an accessible barrel → 19 filled slots / 27 items (green at `7ec3f5b`), 14/28 in the `SELFTEST=1` red leg. `mansion_map` (fixed in LOOT16, see "Upstream defects fixed" #4): located `mostructures:pillager_factory` at `[-976, ~, 128]`, placed `factory/base`, its chest's `data get block 38 168 17` → `LootTable "mostructures:mansion_map"`, rolled in an accessible barrel → 1 filled slot / 1 item (the exploration map), 1/1 in the `SELFTEST=1` red leg. `mushroom`: same structure/template, its chest's `data get block 57 178 36` → `LootTable "mostructures:mushroom"` (seed `3157969244893867711L`), barrel → 7 filled slots / 7 items, 3/3 in the `SELFTEST=1` red leg. `SELFTEST=1` inverts each to 0 / `EXIT:1`; unknown id rolls 0 slots / 0 items. `pyramid_custom` (LOOT17, barrel-only per orchestrator ruling (a)): **no carried container references this table** (census 0 containers; string occurs nowhere in carried data/assets outside its own file) — container half recorded as a gap, never faked. Assigned-barrel proof: `setblock … barrel{LootTable:"mostructures:pyramid_custom"}` read back exactly (`data get block 20 66 1` → `minecraft:barrel`, seed-bearing), rolled → 8 filled slots / 10 items (green), 16/18 in the `SELFTEST=1` red leg. With that, all 17 tables roll in game (16 container-proven + this barrel-only) |
| 15 Java classes / 3 mixins (lake exclusion, mob tints) | not ported | tier `data` has no behaviour code; documented deviation above |
| lang `en_us.json`, icon | tested | carried verbatim; package entry check |

## Verification (freshly re-read from artifacts)

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (loaded before judging/running; no Rust change in the port — harness shell and evidence only)

| Check | Evidence (dir `ports/_shared/evidence/mostructures/`) |
|---|---|
| `horizon-port-pack check <jar> content` | **Partly**: 17 loot tables + 227 worldgen files port, 0 worldgen types unsupported, 0 rules lost; `check-cli.txt`, `check.json/carry-report.json` |
| `tools/apply_patches.py` | 1 c: tag, 8 files / 46 palette entries renamed; idempotent; `apply-patches.txt` |
| `tools/verify_content.py` | **PASS**: all counts, mapping, 111 references, 1658 items, 1286 blocks, renames and notices; `verify-content.txt` |
| `cargo horizon-mod build` | through `build-slot.sh --step build` (forwarded to AdLf-PC), exit 0; `build.log` |
| `cargo horizon-mod check <pkg>` | **`mostructures 0.1.1 (mod, API 0.2, both)` … no code: content only**; `check.log` |
| `cargo horizon-mod fits` at `0a875da91dbb0fdcb7ba8c42c11341aa229af51a` and `0b14f8acfd97fa2c750e42795249dcc981178ca4` | **`fits` doesn't apply to a content mod with no code** (exit 2 on both full 40-hex shas, the tool's documented answer); `fits-pin.log`, `fits-other.log` |
| e2e default (`--dev-mod content`) | **PASS + `EXIT:0`**: 4 carried structures locate (`ice_tower` at `[112, ~, -1232]`), unknown id refused, balloon template places `spruce_trapdoor` + `oak_planks`, vanilla igloo control places, pirate ship's carried loot table rolls 27 slots / 47 items; `e2e-default.log` |
| e2e control (same Nightly, no `--dev-mod`) | **FAIL + `EXIT:1`**: `locate mostructures:tavern` → "Could not find a structure of type"; `e2e-control.log` |
| e2e `SELFTEST=1` | **FAIL + `EXIT:1`**: inverted placement assertion — `spruce_trapdoor` is present but the run asserts none; `e2e-selftest.log` |
| e2e `NO_SNOWY=1` counterfactual | **FAIL + `EXIT:1`**: copy of `content/` with `data/c/tags/worldgen/biome/is_snowy.json` deleted → `locate structure mostructures:ice_tower` answers "Could not find a structure of type"; `e2e-no-snowy-counterfactual.log` |
| e2e loot-only | **PASS + `EXIT:0`**: 24 slots / 34 items parsed from the carried table; `e2e-loot-default.log` |
| e2e loot `SELFTEST=1` | **FAIL + `EXIT:1`**: inverted count — the barrel rolled 20 items but the run asserts 0; `e2e-loot-selftest.log` |
| e2e second table — green (`LOOT2=1`) | **PASS + `EXIT:0`**: castle locates `[544, ~, 16]` and places at `115,100,97`; `castle/top` template at `35,166,17`; `data get block 54 188 42` → `{LootTable: "mostructures:castle_misc", id: "minecraft:trapped_chest", LootTableSeed: -112421255515420420L}`; barrel at `19,66,4` parsed **11 slots / 12 items**; `e2e-loot2-default.log` |
| e2e second table — red (`LOOT2=1 SELFTEST=1`) | **FAIL + `EXIT:1`**: same carried table rolled 24 slots / 36 items, inverted assertion expected 0 — `FAIL: SELFTEST: mostructures:castle_misc rolled 36 items; the inverted assertion expected 0`; `e2e-loot2-selftest.log` |
| e2e second table — differential (`LOOT2=1 UNKNOWN=1`) | **PASS + `EXIT:0`**: `barrel{LootTable:"mostructures:not_a_table"}` parsed **0 slots / 0 items**; `e2e-loot2-unknown.log` |
| static container/table gate | **OBSERVABLE**: `tools/scan_loot.py` finds 9 real container block entities with `mostructures:castle_misc` (3 trapped chests in `castle/top`, 6 chests in `castle/dungeon/a/*`); 16 carried table ids are held in container NBTs; `gate-container-table.log` |
| `check-e2e-logs.py mostructures-e2e --strict` | **9 logs, ok=9, missing-exit=0, bad-exit=0**; `strict-audit.log` (dir `ports/_shared/evidence/mostructures-e2e/`) |
| `precheck-mod.py` / `dispatch-gate.py` | **DISPATCHABLE**, licence LGPL rank 1; 0.1.0 was verified but never published (upstream 404), so 0.1.1 is an Update; no registry/PR API calls |
| `verify-sdk-package.py mostructures` | **1/1** — package, content-only, check, fits, skills gate all ok (`package-gate.log`) |

### Harness note (why the loot leg rolls into an accessible barrel)

The pin does **not** propagate server-placed structure blocks into the client's
chunk view: after `/place structure`, `ctl blocks`/`find-block` show no barrels,
`ctl tp` cannot target the site, and `ctl interact` cannot reach a container
inside the ship. The leg therefore proves the two halves separately but on the
same table id: (1) server-side `data get block` at `[540, 63, 549]` shows the
placed ship's barrel carries `LootTable "mostructures:pirate_ship_cargo_misc"`;
(2) that exact id is rolled into a barrel next to the player, opened with
`ctl interact`, and the resulting slots are read and counted with
`ctl container <x> <y> <z>`. The pin's `RandomizableContainer` holds the roll
until first open, which is why `ctl container` before `interact` is empty.

Delivered: `ports/mostructures/mostructures.hmod` (a copy also in `content/`),
**744,083 B**, sha256
`dfb5e10ae2d7e54a149e733f2c285b5514d0a2689f5e9a31679f032971a12e1a`, **309
entries** (305 carried + 3 licence notices + the manifest), built at the pin.
(The pre-LOOT16 bytes — 744,087 B, sha256 `cfbffa66…f841` — were retired by
the one-tag `mansion_map` destination fix in LOOT16; every other entry is
byte-identical, verified per-entry at rebuild. Current bytes above.)
Held for publication: upstream `horizon-rust/horizon-mods` answers HTTP 404, so
no registry lookup or PR was attempted. 0.1.0's digest was
`393667fb265afa11d9e0a00a4e2e090dbba2ff41cd925a69d3a4dc2f84535a7a` and was
never submitted; 0.1.1 is the version to append as an Update when upstream is
reachable.

## Evidence-only slice 2026-11-25 (round 3) — second carried loot table

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call.** The held 0.1.1 bytes are unchanged: `mostructures.hmod`
**744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841`, **309
entries** — measured before and after this slice. Only the harness
(`tools/e2e.sh`, new `LOOT2`/`UNKNOWN` legs), the gate tool
(`tools/scan_loot.py`) and this evidence dirs changed; none is packed.

**Gate first:** `tools/scan_loot.py` proves the container/table route is
observable in the carried data — 9 chest/trapped-chest block entities hold
`mostructures:castle_misc` (`castle/top` at local `[19,22,25]`, `[22,27,19]`,
`[22,27,28]`; `castle/dungeon/a/a1..a3`), and 16 distinct carried table ids are
held in real container NBTs. The pin's `data get block` +
`barrel{LootTable:"<id>"}` + `ctl container` route was already proven in game by
the pirate-ship leg. Gate result: **OBSERVABLE**, so the leg was built rather
than stopping `blocked(<symbol>)`.

**Red verbatim** (first attempt failed on a harness fault, not the assertion —
a castle placed outside the forceloaded region answered "That position is not
loaded"; fixed by forceloading around the placement site). The red that proves
the assertion can fail:

```
== the container-bearing castle structure locates and places ==
locate the_castle_in_the_sky -> The nearest mostructures:the_castle_in_the_sky is at [544, ~, 16] (532 blocks away)
castle reply -> Generated structure "mostructures:the_castle_in_the_sky" at 108, 100, 89
castle/top template reply -> Loaded template "mostructures:castle/top" at 28, 164, 9
data get block 47 186 34 -> 47, 186, 34 has the following block data: {LootTable: "mostructures:castle_misc", components: {}, x: 47, y: 186, z: 34, id: "minecraft:trapped_chest", LootTableSeed: -7968356400592063315L}
carried castle container -> LootTable mostructures:castle_misc
container 12 64 -4 -> 24 filled slot(s), 36 items total
FAIL: SELFTEST: mostructures:castle_misc rolled 36 items; the inverted assertion expected 0
EXIT:1
```

## Evidence-only slice 2026-12-14 (round 4) — third carried loot table (LOOT3) at pin 11cd443

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start and at slice end). Only the harness (`tools/e2e.sh`), evidence dirs
and this notes section changed; `content/` is untouched.

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py`
re-derived both candidates from the carried templates
(`ports/_shared/evidence/mostructures-e2e/gate-loot3.log`): `mostructures:pirate_ship_cargo_fish`
— **12** chest block entities in `ship/bottom_lower.nbt` (size `[32,25,32]`,
first at `[11,6,5]`); `mostructures:jungle_temple_treasure` — **5** in
`jungle_pyramid/base.nbt` (size `[30,26,30]`, first at `[7,2,18]`). First
container-verified wins: **`pirate_ship_cargo_fish`**. The LOOT2 leg shape
(template place → `data get block` → barrel roll → `ctl interact` →
parsed `ctl container`) was re-read and mirrored as `LOOT3`.

**Harness changes (tools only):** defaults moved from the retired `0a875da`
control pair to the shared `11cd443` pair
(`ports/_shared/bin/horizon-11cd443/`) with the prepared
`/home/adlf/Desktop/horizon/.local/horizon-client/26.3` resources;
`mkdir -p "$E2E_TMP"` before `mktemp` (the forwarded runner lacked the
scratch parent); the unknown-structure refusal grep now accepts both
`Could not find a structure of type` and the `11cd443` wording
`There is no structure with type` (asserted semantics unchanged).

**Forwarded-first, then scoped local (logged per exact step):** every
`check`/`fits`/e2e step was first issued with `BUILD_LOCAL` unset. The remote
runner failed `cargo-horizon-mod` with `GLIBC_2.44 not found` (check/fits)
and failed every game launch with `fluid_state_definitions Missing: re-run
horizon-prepare` on its rewritten resources (e2e). Each exact step was then
re-run once with scoped `BUILD_LOCAL=1` (offscreen e2e); forwarded attempts
are kept as `attempt-*.log` in `ports/_shared/evidence/mostructures/repin-11cd443/`.
Content-only ladder markers at `11cd443` (both preceded by the forwarded
glibc failure above): `check` → `mostructures 0.1.1 (mod, API 0.2, both)` …
`no code: content only, nothing to run`, exit 0 (`check-loot3.log`);
`fits` → ``Mo' Structures is a content mod, with no code to check against a
build; `fits` doesn't apply.``, exit 2 (`fits-loot3.log`).

| Leg at pin `11cd443` | Parsed evidence |
|---|---|
| `LOOT3=1` | `locate pirate_ship` → `[-1024, ~, -1360]`; `Loaded template "mostructures:ship/bottom_lower" at 36, 166, 14`; `data get block 47 172 19` → `{LootTable: "mostructures:pirate_ship_cargo_fish", id: "minecraft:chest", LootTableSeed: 1725645325702020292L}`; barrel `20,66,1` → **25 filled slots / 37 items**; `PASS … EXIT:0` (`e2e-loot3-default.log`) |
| `LOOT3=1 SELFTEST=1` | same container read; barrel → **22 filled slots / 35 items**; `FAIL: SELFTEST: mostructures:pirate_ship_cargo_fish rolled 35 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot3-selftest.log`) |
| `LOOT3=1 UNKNOWN=1` | container still reads `pirate_ship_cargo_fish`; barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot3-unknown.log`) |
| `LOOT2=1` (re-proof, same batch) | castle locates `[544, ~, 16]`, places at `116,100,94`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest; barrel → **23 slots / 31 items**; `PASS … EXIT:0` (`e2e-loot2-11cd443-default.log`) |
| default (prior structure legs, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container at `540 63 549` → `pirate_ship_cargo_misc`; barrel → **20 slots / 27 items**; `PASS … EXIT:0` (`e2e-default-11cd443.log`) |
| e2e fourth table — green (`LOOT4=1`, pin `11cd443`) | **PASS + `EXIT:0`**: jungle_pyramid locates `[-1600, ~, -2384]`; `jungle_pyramid/base` template at `36,166,14`; `data get block 43 168 32` → `{LootTable: "mostructures:jungle_temple_treasure", id: "minecraft:chest", LootTableSeed: 16251879584613249L}`; barrel at `20,66,1` parsed **13 slots / 18 items**; `e2e-loot4-default.log` |
| e2e fourth table — red (`LOOT4=1 SELFTEST=1`) | **FAIL + `EXIT:1`**: same container read (seed `8460315444850456574L`); barrel → **8 slots / 9 items**; `FAIL: SELFTEST: mostructures:jungle_temple_treasure rolled 9 items; the inverted assertion expected 0`; `e2e-loot4-selftest.log` |
| e2e fourth table — differential (`LOOT4=1 UNKNOWN=1`) | **PASS + `EXIT:0`**: container still reads `jungle_temple_treasure`; barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `e2e-loot4-unknown.log` |
| e2e LOOT3/LOOT2/default regressions (LOOT4 batch, pin `11cd443`) | **PASS + `EXIT:0`** each: LOOT3 barrel → **20 slots / 41 items** (`e2e-loot3-loot4batch.log`); LOOT2 castle `55 188 39` → `castle_misc`, barrel → **22 slots / 29 items** (`e2e-loot2-loot4batch.log`); default locates tavern/pirate_ship/moai/ice_tower, ship container `540 63 549` → `pirate_ship_cargo_misc`, barrel → **27 slots / 44 items** (`e2e-default-loot4batch.log`) |
| static gate LOOT4 | **OBSERVABLE**: `tools/scan_loot.py --table mostructures:jungle_temple_treasure` → **5** chest block entities in `jungle_pyramid/base.nbt` (size `[30,26,30]`, locals `[7,2,18] [8,2,14] [16,3,11] [19,3,23] [15,6,13]`); `gate-loot4.log` |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → **14 logs ok,
EXIT:0**; `check-e2e-logs.py mostructures --strict` (the `repin-11cd443/`
copies) → **5 logs ok, EXIT:0**; `check-skills.py --notes ports/mostructures`
→ PASS. `check-slice.py mostructures --strict` → **EXIT:1 with the sole
problem `no horizon-mod.toml`**: that checker requires a root native
manifest with a `[native]` pin, which a held content-only port does not have
(its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no `[native]`);
its other conditions are met in `repin-11cd443/` (ladder `check`/`fits` logs,
PASS + FAIL e2e logs, this notes section naming `11cd443` and carrying the
`Skills:` line). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done.
**Publishable: no** — evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-14 (round 5) — fourth carried loot table (LOOT4) at pin 11cd443

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start and at slice end; the `cargo horizon-mod check` line in
`check-loot4.log` carries the same digest). Only the harness
(`tools/e2e.sh`, new `LOOT4` leg), evidence dirs and this notes section
changed; `content/` is untouched. No root `horizon-mod.toml` was fabricated
(the manifest stays in `content/`).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:jungle_temple_treasure` re-derived exactly the expected
**5** container block entities from the carried template
(`ports/_shared/evidence/mostructures-e2e/gate-loot4.log`):
`jungle_pyramid/base.nbt` size `[30,26,30]`, chests at local `[7,2,18]`,
`[8,2,14]`, `[16,3,11]`, `[19,3,23]`, `[15,6,13]`. The LOOT3 leg shape
(template place → `data get block` → barrel roll → `ctl interact` → parsed
`ctl container`) was re-read in `tools/e2e.sh` and mirrored as `LOOT4`.

**Forwarded-first, then scoped local (logged per exact step):** every
`check`/`fits`/e2e step was first issued with `BUILD_LOCAL` unset. The remote
runner failed `cargo-horizon-mod` with `GLIBC_2.44 not found` (check/fits;
the check forwarded attempt with a relative binary path also failed 127 on
the remote cwd — kept as `attempt-check-loot4-forwarded-attempt1.log`, then
the absolute-path forwarded attempt failed on glibc) and failed every game
launch with `fluid_state_definitions Missing: re-run horizon-prepare` on its
rewritten resources (e2e). Each exact step was then re-run once with scoped
`BUILD_LOCAL=1` (offscreen e2e from the port directory; one local attempt
from the campaign root failed 127 on `tools/e2e.sh` resolution, kept as
`attempt-loot4-local-attempt1.log`). Forwarded attempts are kept as
`attempt-*.log` in `ports/_shared/evidence/mostructures/repin-11cd443/`.
Content-only ladder markers at `11cd443` (both preceded by the forwarded
glibc failure above): `check` → `mostructures 0.1.1 (mod, API 0.2, both)` …
`no code: content only, nothing to run`, exit 0 (`check-loot4.log`);
`fits` → ``Mo' Structures is a content mod, with no code to check against a
build; `fits` doesn't apply.``, exit 2 (`fits-loot4.log`).
`verify_content.py` PASS (119 templates, 21 structures, 17 sets, 17 loot
tables; `verify-loot4.log`).

| Leg at pin `11cd443` | Parsed evidence |
|---|---|
| `LOOT4=1` | `locate jungle_pyramid` → `[-1600, ~, -2384]`; `Loaded template "mostructures:jungle_pyramid/base" at 36, 166, 14`; `data get block 43 168 32` → `{LootTable: "mostructures:jungle_temple_treasure", id: "minecraft:chest", LootTableSeed: 16251879584613249L}`; barrel `20,66,1` → **13 filled slots / 18 items**; `PASS … EXIT:0` (`e2e-loot4-default.log`) |
| `LOOT4=1 SELFTEST=1` | same container read (seed `8460315444850456574L`); barrel → **8 filled slots / 9 items**; `FAIL: SELFTEST: mostructures:jungle_temple_treasure rolled 9 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot4-selftest.log`) |
| `LOOT4=1 UNKNOWN=1` | container still reads `jungle_temple_treasure` (seed `-8955680611532183641L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot4-unknown.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `ship/bottom_lower` at `36,166,14`; `data get block 47 172 19` → `pirate_ship_cargo_fish`; barrel → **20 slots / 41 items**; `PASS … EXIT:0` (`e2e-loot3-loot4batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]` placed `116,100,94`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest; barrel → **22 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot2-loot4batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container at `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 44 items**; `PASS … EXIT:0` (`e2e-default-loot4batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → **20 logs ok,
EXIT:0** (`strict-loot4.log`); `check-e2e-logs.py mostructures --strict`
(the `repin-11cd443/` copies) → **11 logs ok, EXIT:0**; `check-skills.py
--notes ports/mostructures` → PASS. `check-slice.py mostructures --strict`
→ **EXIT:1 with the sole problem `no horizon-mod.toml`** (`check-slice-
loot4.log`): that checker requires a root native manifest with a `[native]`
pin, which a held content-only port does not have (its manifest is
`content/horizon-mod.toml`, `api = "0.2"`, no `[native]`). Adding a root
native manifest would misdescribe the package and break the byte-identical
evidence-only constraint, so it was not done — same structural limitation as
LOOT3. **Publishable: no** — evidence-only slice, package unchanged, not on
main.

## Evidence-only slice 2026-12-14 (round 6) — fifth carried loot table (LOOT5) at pin 11cd443

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start and at slice end; the `cargo horizon-mod check` line in
`check-loot5.log` carries the same digest). Only the harness
(`tools/e2e.sh`, new `LOOT5` leg), evidence dirs and this notes section
changed; `content/` is untouched. No root `horizon-mod.toml` was fabricated
(the manifest stays in `content/`).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:ice_tower` re-derived exactly the expected **6**
container block entities from the carried templates
(`ports/_shared/evidence/mostructures-e2e/gate-loot5.log`):
`ice_tower/base_1.nbt` size `[22,25,22]`, chests at local `[8,13,14]`,
`[13,13,7]`; `base_2` `[6,12,11]`, `[10,12,5]`; `base_3` `[6,1,11]`,
`[9,1,4]` — first `[8,13,14]` as recorded. The LOOT4 leg shape
(template place → `data get block` → barrel roll → `ctl interact` → parsed
`ctl container`) was re-read in `tools/e2e.sh` and mirrored as `LOOT5`.
Harness note: the dev-mod scan of `content/` also picks up built `.hmod`
copies under `content/` (`content/mostructures.hmod`,
`content/target/horizon-mod/mostructures.hmod`); the leg pins the exact
content directory (`CONTENT_DIR=$PORT/content`, `--dev-mod content`) and
never asserts a mod count from the log, so that scan shape cannot affect
the assertion.

**Forwarded-first, then scoped local (logged per exact step):** queue state
at slice start was saturated — `build-slot.sh status` showed **5/5 running,
7 waiting**, no mostructures lease to adopt. Every `check`/`fits`/e2e step
was first issued with `BUILD_LOCAL` unset. The remote runner failed
`cargo-horizon-mod` with `GLIBC_2.44 not found` (check/fits) and failed
every game launch with `fluid_state_definitions Missing: re-run
horizon-prepare` on its rewritten resources (e2e). Each exact step was then
re-run once with scoped `BUILD_LOCAL=1` (offscreen e2e from the port
directory; one local attempt from the campaign root failed 127 on
`tools/e2e.sh` resolution, kept as `attempt-loot5-local-attempt1.log`, same
harness quirk as LOOT3/LOOT4). Forwarded attempts are kept as
`attempt-*.log` in `ports/_shared/evidence/mostructures/repin-11cd443/`.
Content-only ladder markers at `11cd443` (both preceded by the forwarded
glibc failure above): `check` → `mostructures 0.1.1 (mod, API 0.2, both)` …
`no code: content only, nothing to run`, exit 0 (`check-loot5.log`);
`fits` → ``Mo' Structures is a content mod, with no code to check against a
build; `fits` doesn't apply.``, exit 2 (`fits-loot5.log`).
`verify_content.py` PASS (119 templates, 21 structures, 17 sets, 17 loot
tables; `verify-loot5.log`).

| Leg at pin `11cd443` | Parsed evidence |
|---|---|
| `LOOT5=1` | `locate ice_tower` → `[112, ~, -1232]`; `Loaded template "mostructures:ice_tower/base_1" at 36, 166, 14`; `data get block 44 179 28` → `{LootTable: "mostructures:ice_tower", id: "minecraft:chest", LootTableSeed: -1417432834907176519L}`; barrel `20,66,1` → **15 filled slots / 15 items**; `PASS … EXIT:0` (`e2e-loot5-default.log`) |
| `LOOT5=1 SELFTEST=1` | same container read (seed `4176051304833482868L`); barrel → **15 filled slots / 15 items**; `FAIL: SELFTEST: mostructures:ice_tower rolled 15 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot5-selftest.log`) |
| `LOOT5=1 UNKNOWN=1` | container still reads `ice_tower` (seed `1838900594305397026L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot5-unknown.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `jungle_pyramid/base` at `36,166,14`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `942318735786789046L`); barrel → **9 slots / 14 items**; `PASS … EXIT:0` (`e2e-loot4-loot5batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `ship/bottom_lower` at `36,166,14`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `-7739230156436213493L`); barrel → **25 slots / 44 items**; `PASS … EXIT:0` (`e2e-loot3-loot5batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]` placed `116,100,94`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `-5417743020133569438L`); barrel → **27 slots / 33 items**; `PASS … EXIT:0` (`e2e-loot2-loot5batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container at `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 38 items**; `PASS … EXIT:0` (`e2e-default-loot5batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → **27 logs ok,
EXIT:0** (`strict-loot5.log`); `check-e2e-logs.py mostructures --strict`
(the `repin-11cd443/` copies) → **18 logs ok, EXIT:0**
(`strict-mostr-loot5.log`); `check-skills.py --notes ports/mostructures`
→ PASS, EXIT:0.
`check-slice.py mostructures --strict` → **EXIT:1 with the sole problem
`no horizon-mod.toml`** (`check-slice-loot5.log`): that checker requires a
root native manifest with a `[native]` pin, which a held content-only port
does not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`,
no `[native]`). Adding a root native manifest would misdescribe the
package and break the byte-identical evidence-only constraint, so it was
not done — same structural limitation as LOOT3/LOOT4. **Publishable: no**
— evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-14 (round 7) — sixth carried loot table (LOOT6) at pin 7ec3f5b, recut first

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot6.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT6` leg + shared-pair
default moved to `horizon-7ec3f5b`), evidence dirs and this notes section
changed; `content/` data is untouched. No root `horizon-mod.toml` was
fabricated (the manifest stays in `content/`).

**Recut determination (first, before any pillager work):** the content
manifest carries **no pin field** — `content/horizon-mod.toml` and the copy
inside the `.hmod` hold only `id`, `name`, `version`, `api = "0.2"`, `side`,
`capabilities` (no `[native]`, no `horizon =`/`mixins =`); the only pin-like
text is the provenance comment naming the retired `0a875da` carry. So there
is no `11cd443 -> 7ec3f5b46c2cd06bff377e8080bffef3e7edff19` field to flip:
bytes unchanged, and the recut is the shared-pair re-proof recorded in
`repin-7ec3f5b/recut-loot6.log` (shared `horizon-7ec3f5b` pair `verify` ok:
client 192,481,576 B, ctl 1,161,920 B). No manifest change was fabricated.
The LOOT5 `ice_tower` leg was then re-proven green on that pair **before**
any pillager work (`e2e-loot5-7ec3f5b.log`: locate `[112, ~, -1232]`,
`data get block 44 179 28` → `ice_tower`, barrel **20 filled slots / 21
items**, EXIT:0).

**Gate (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:pillager_treasure` re-derived exactly the expected
**4** container block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot6.log`):
`factory/base.nbt` size `[32,22,32]`, chests at local `[16,1,18]`,
`[10,2,14]`, `[10,5,11]`, `[6,12,16]`. The LOOT5 leg shape (template place →
`data get block` → barrel roll → `ctl interact` → parsed `ctl container`)
was re-read in `tools/e2e.sh` and mirrored as `LOOT6`, pinning the exact
content directory (`CONTENT_DIR=$PORT/content`, `--dev-mod content`) and
asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step):** queue state
at slice start was saturated — `build-slot.sh status` showed **5/5 running,
9 waiting**, no mostructures lease to adopt. Every `check`/`fits`/e2e step
was first issued with `BUILD_LOCAL` unset. This slice the forwarded
`check` **passed** on the remote (rebuilt tool): `check-loot6.log` →
`mostructures 0.1.1 (mod, API 0.2, both)` … `no code: content only, nothing
to run`, exit 0; forwarded `fits` → ``Mo' Structures is a content mod, with
no code to check against a build; `fits` doesn't apply.``, exit 2
(`fits-loot6.log`). Every forwarded e2e launch still failed on the remote
with `fluid_state_definitions Missing: re-run horizon-prepare` on its
rewritten resources, so each exact leg was then re-run once with scoped
`BUILD_LOCAL=1` (offscreen e2e, absolute harness path). Forwarded attempts
are kept as `attempt-*.log` in
`ports/_shared/evidence/mostructures/repin-7ec3f5b/`. `verify_content.py`
PASS (119 templates, 21 structures, 17 sets, 17 loot tables;
`repin-7ec3f5b/verify-loot6.log`, also inside every e2e leg).

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT5=1` (recut re-proof, before pillager work) | `locate ice_tower` → `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower`; barrel → **20 filled slots / 21 items**; `PASS … EXIT:0` (`e2e-loot5-7ec3f5b.log`) |
| `LOOT6=1` | `locate pillager_factory` → `[-976, ~, 128]`; `Loaded template "mostructures:factory/base" at 36, 166, 14`; `data get block 52 167 32` → `{LootTable: "mostructures:pillager_treasure", id: "minecraft:chest", LootTableSeed: -7861032129920759642L}`; barrel `20,66,1` → **18 filled slots / 22 items**; `PASS … EXIT:0` (`e2e-loot6-default.log`) |
| `LOOT6=1 SELFTEST=1` | same container read (seed `-5987314960653225327L`); barrel → **22 filled slots / 34 items**; `FAIL: SELFTEST: mostructures:pillager_treasure rolled 34 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot6-selftest.log`) |
| `LOOT6=1 UNKNOWN=1` | container still reads `pillager_treasure` (seed `4629730497854192545L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot6-unknown.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `6713469456733698740L`); barrel → **17 slots / 18 items**; `PASS … EXIT:0` (`e2e-loot5-loot6batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure`; barrel → **9 slots / 11 items**; `PASS … EXIT:0` (`e2e-loot4-loot6batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish`; barrel → **13 slots / 38 items**; `PASS … EXIT:0` (`e2e-loot3-loot6batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest; barrel → **11 slots / 16 items**; `PASS … EXIT:0` (`e2e-loot2-loot6batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **25 slots / 40 items**; `PASS … EXIT:0` (`e2e-default-loot6batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` and
`check-e2e-logs.py mostructures --strict` (the `repin-7ec3f5b/` copies) →
EXIT:0 (`strict-loot6.log`, `strict-mostr-loot6.log`); `check-skills.py
--notes ports/mostructures` → PASS. `check-slice.py mostructures --strict`
→ **EXIT:1 with the sole problem `no horizon-mod.toml`** (`check-slice-loot6.log`):
that checker requires a root native manifest with a `[native]` pin, which a
held content-only port does not have (its manifest is
`content/horizon-mod.toml`, `api = "0.2"`, no `[native]`). Adding a root
native manifest would misdescribe the package and break the byte-identical
evidence-only constraint, so it was not done — same structural limitation
as LOOT3/LOOT4/LOOT5. **Publishable: no** — evidence-only slice, package
unchanged, not on main.

## Evidence-only slice 2026-12-14 (round 8) — seventh carried loot table (LOOT7) at pin 7ec3f5b

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot7.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT7` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect, fallback not needed):**
`tools/scan_loot.py --table mostructures:pirate_ship_dispenser` re-derived
exactly the expected **16** dispenser block entities
(`ports/_shared/evidence/mostructures-e2e/gate-loot7.log`):
`ship/bottom_lower.nbt` size `[32,25,32]`, dispensers at local `[8,7,4]`,
`[8,7,6]`, `[8,7,8]`, `[8,7,10]`, `[8,7,12]`, `[24,7,4]` … `[23,10,10]`. The
brief's blocked-stop condition was probed in the first leg: the dispenser
block entity **does** expose its `LootTable` through `data get block` at
`7ec3f5b` (first probe `[8,7,4]` → `{LootTable:
"mostructures:pirate_ship_dispenser", id: "minecraft:dispenser", …}`), so
the `castle_spider` fallback (7 containers, first `castle/dungeon/c/c1
[3,1,1]`, census also recorded in the gate log) was **not** used; the table
rolled is `pirate_ship_dispenser`. The LOOT6 leg shape was re-read in
`tools/e2e.sh` and mirrored as `LOOT7`, pinning the exact content directory
and asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step):** queue state
at slice start was saturated — `build-slot.sh status` showed **5/5 running,
16 waiting**, no mostructures lease to adopt. Every `check`/`fits`/e2e step
was first issued with `BUILD_LOCAL` unset. Forwarded `check` **passed** on
the remote: `mostructures 0.1.1 (mod, API 0.2, both)` … `no code: content
only, nothing to run`, exit 0 (`check-loot7.log`); forwarded `fits` →
``Mo' Structures is a content mod, with no code to check against a build;
`fits` doesn't apply.``, exit 2 (`fits-loot7.log`). Every forwarded e2e
launch failed on the remote with `fluid_state_definitions Missing: re-run
horizon-prepare` on its rewritten resources, so each exact leg was then
re-run once with scoped `BUILD_LOCAL=1` (offscreen e2e, absolute harness
path). Forwarded attempts are kept as `attempt-*.log` in
`ports/_shared/evidence/mostructures/repin-7ec3f5b/`. `verify_content.py`
PASS (`repin-7ec3f5b/verify-loot7.log`, also inside every e2e leg).

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT7=1` | `locate pirate_ship` → `[-1024, ~, -1360]`; `Loaded template "mostructures:ship/bottom_lower" at 36, 166, 14`; `data get block 44 173 18` → `{LootTable: "mostructures:pirate_ship_dispenser", id: "minecraft:dispenser", LootTableSeed: 5090900633492701282L}`; barrel `20,66,1` → **2 filled slots / 2 items**; `PASS … EXIT:0` (`e2e-loot7-default.log`) |
| `LOOT7=1 SELFTEST=1` | same container read (seed `-241060778690698344L`); barrel → **2 filled slots / 2 items**; `FAIL: SELFTEST: mostructures:pirate_ship_dispenser rolled 2 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot7-selftest.log`) |
| `LOOT7=1 UNKNOWN=1` | container still reads `pirate_ship_dispenser` (seed `7025972216613452615L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot7-unknown.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `factory/base` at `36,166,14`; `data get block 52 167 32` → `pillager_treasure`; barrel → **14 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot6-loot7batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower`; barrel → **22 slots / 22 items**; `PASS … EXIT:0` (`e2e-loot5-loot7batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure`; barrel → **23 slots / 34 items**; `PASS … EXIT:0` (`e2e-loot4-loot7batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish`; barrel → **25 slots / 38 items**; `PASS … EXIT:0` (`e2e-loot3-loot7batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest; barrel → **19 slots / 25 items**; `PASS … EXIT:0` (`e2e-loot2-loot7batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 48 items**; `PASS … EXIT:0` (`e2e-default-loot7batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` →
EXIT:0 (`strict-loot7.log`); `check-e2e-logs.py mostructures --strict`
(the `repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot7.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot7.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT6. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-14/15 (round 9) — eighth carried loot table (LOOT8) at pin 7ec3f5b, stopped and resumed finish-only

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot8.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT8` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:castle_spider` re-derived exactly the expected **7**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot8.log`):
`castle/dungeon/c/c1.nbt` `[6,5,9]` at `[3,1,1]` (first, as recorded),
`c2 [4,1,1]`, `c3 [1,1,7]`; `castle/dungeon/f/f2.nbt` `[8,5,7]` at `[1,1,5]`,
`[6,1,5]`; `castle/dungeon/h/h1.nbt` `[9,6,8]` at `[1,1,6]`, `[7,1,6]`. The
LOOT7 leg shape was re-read in `tools/e2e.sh` and mirrored as `LOOT8`,
pinning the exact content directory and asserting no mod count from any log.

**Stop and finish-only resume (2026-12-14/15):** the slice was stopped by the
owner pause mid-batch (LOOT5 regression rerun SIGTERM'd, exit 143, no EXIT
line; stopped state recorded in `var/migration/slice-mostrucures-loot8.md`).
On resume (Tier L), the adopted legs were **re-verified from their logs, not
trusted from the summary**: gate census (7 chests), LOOT8 default (exact id,
seed `-6195421765574421744L`, 25 filled / 28 items, EXIT:0), SELFTEST (26/36,
FAIL EXIT:1), UNKNOWN (0/0, EXIT:0), and the LOOT7/LOOT6/LOOT4 regressions
(2/2, 10/10, 14/15, EXIT:0) all matched — no leg was redone. Only the
missing legs were run: LOOT5/LOOT3/LOOT2/default regressions (below). No
orphan mostructures lease or process existed at resume (slot status +
`ps` checked; queue 5/5 running, 1 waiting).

**Forwarded-first, then scoped local (logged per exact step):** every
`check`/`fits`/e2e step was first issued with `BUILD_LOCAL` unset. Forwarded
`check` **passed** on the remote (`check-loot8.log`, exit 0); forwarded
`fits` exit 2 n/a (`fits-loot8.log`). Every forwarded e2e launch failed on
the remote with `fluid_state_definitions Missing: re-run horizon-prepare`,
so each exact leg was re-run once with scoped `BUILD_LOCAL=1` (offscreen
e2e, absolute harness path; attempts kept as `attempt-*.log` in
`repin-7ec3f5b/`, including the fresh resume attempts
`attempt-loot5-loot8resume-forwarded.log` etc.). `verify_content.py` PASS
(`repin-7ec3f5b/verify-loot8.log`, also inside every e2e leg).

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT8=1` | `locate the_castle_in_the_sky` → `[544, ~, 16]`; `Loaded template "mostructures:castle/dungeon/c/c1" at 36, 166, 14`; `data get block 39 167 15` → `{LootTable: "mostructures:castle_spider", id: "minecraft:chest", LootTableSeed: -6195421765574421744L}`; barrel `20,66,1` → **25 filled slots / 28 items**; `PASS … EXIT:0` (`e2e-loot8-default.log`) |
| `LOOT8=1 SELFTEST=1` | same container read (seed `-6062374490899533679L`); barrel → **26 filled slots / 36 items**; `FAIL: SELFTEST: mostructures:castle_spider rolled 36 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot8-selftest.log`) |
| `LOOT8=1 UNKNOWN=1` | container still reads `castle_spider` (seed `-3404362257529752482L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot8-unknown.log`) |
| `LOOT7=1` (regression, same batch, adopted on resume) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser`; barrel → **2 slots / 2 items**; `PASS … EXIT:0` (`e2e-loot7-loot8batch.log`) |
| `LOOT6=1` (regression, same batch, adopted on resume) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure`; barrel → **10 slots / 10 items**; `PASS … EXIT:0` (`e2e-loot6-loot8batch.log`) |
| `LOOT5=1` (regression, same batch, rerun on resume) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `-4691468390664180596L`); barrel → **15 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot5-loot8batch.log`) |
| `LOOT4=1` (regression, same batch, adopted on resume) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure`; barrel → **14 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot4-loot8batch.log`) |
| `LOOT3=1` (regression, same batch, run on resume) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `4737306018270544726L`); barrel → **27 slots / 43 items**; `PASS … EXIT:0` (`e2e-loot3-loot8batch.log`) |
| `LOOT2=1` (regression, same batch, run on resume) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `9009843096620595614L`); barrel → **24 slots / 31 items**; `PASS … EXIT:0` (`e2e-loot2-loot8batch.log`) |
| default (regression, same batch, run on resume) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **23 slots / 27 items**; `PASS … EXIT:0` (`e2e-default-loot8batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot8.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot8.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot8.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT7. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 10) — ninth carried loot table (LOOT9) at pin 7ec3f5b

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot9.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT9` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:castle_skeleton` re-derived exactly the expected **4**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot9.log`):
`castle/dungeon/f/f1.nbt` `[8,5,7]` at `[1,1,5]` (first, as recorded),
`[6,1,5]`; `castle/dungeon/h/h3.nbt` `[9,6,8]` at `[1,1,1]`, `[7,1,6]`. The
LOOT8 leg shape was re-read in `tools/e2e.sh` and mirrored as `LOOT9`,
pinning the exact content directory and asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step+leg):** queue
state at slice start was saturated — `build-slot.sh status` showed **5/5
running, 6 waiting**, no mostructures lease to adopt. Every `check`/`fits`
and every e2e leg was first issued with `BUILD_LOCAL` unset (per-leg
licence: each leg's own forwarded failure logged this slice). Forwarded
`check` **passed** on the remote (`check-loot9.log`, exit 0); forwarded
`fits` exit 2 n/a (`fits-loot9.log`). Every forwarded e2e launch failed on
the remote with `fluid_state_definitions Missing: re-run horizon-prepare`,
so each exact leg was then re-run once with scoped `BUILD_LOCAL=1`
(offscreen e2e, absolute harness path; attempts kept as `attempt-*.log` in
`repin-7ec3f5b/`). `verify_content.py` PASS (`repin-7ec3f5b/verify-loot9.log`,
also inside every e2e leg).

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT9=1` | `locate the_castle_in_the_sky` → `[544, ~, 16]`; `Loaded template "mostructures:castle/dungeon/f/f1" at 36, 166, 14`; `data get block 37 167 19` → `{LootTable: "mostructures:castle_skeleton", id: "minecraft:chest", LootTableSeed: -7958868673275611229L}`; barrel `20,66,1` → **23 filled slots / 24 items**; `PASS … EXIT:0` (`e2e-loot9-default.log`) |
| `LOOT9=1 SELFTEST=1` | same container read (seed `-8958365252942936258L`); barrel → **21 filled slots / 24 items**; `FAIL: SELFTEST: mostructures:castle_skeleton rolled 24 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot9-selftest.log`) |
| `LOOT9=1 UNKNOWN=1` | container still reads `castle_skeleton` (seed `4221451775442298598L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot9-unknown.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1` at `36,166,14`; `data get block 39 167 15` → `castle_spider` (seed `1569400619718720779L`); barrel → **14 slots / 14 items**; `PASS … EXIT:0` (`e2e-loot8-loot9batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser`; barrel → **3 slots / 3 items**; `PASS … EXIT:0` (`e2e-loot7-loot9batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure`; barrel → **11 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot6-loot9batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower`; barrel → **21 slots / 21 items**; `PASS … EXIT:0` (`e2e-loot5-loot9batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure`; barrel → **10 slots / 14 items**; `PASS … EXIT:0` (`e2e-loot4-loot9batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish`; barrel → **26 slots / 34 items**; `PASS … EXIT:0` (`e2e-loot3-loot9batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest; barrel → **18 slots / 22 items**; `PASS … EXIT:0` (`e2e-loot2-loot9batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 42 items**; `PASS … EXIT:0` (`e2e-default-loot9batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot9.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot9.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot9.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT8. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 11) — tenth carried loot table (LOOT10) at pin 7ec3f5b

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot10.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT10` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:castle_zombie` re-derived exactly the expected **4**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot10.log`):
`castle/dungeon/f/f3.nbt` `[8,5,7]` at `[1,1,5]` (first, as recorded),
`[6,1,5]`; `castle/dungeon/h/h2.nbt` `[9,6,8]` at `[1,1,6]`, `[7,1,6]`. The
LOOT9 leg shape was re-read in `tools/e2e.sh` and mirrored as `LOOT10`,
pinning the exact content directory and asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step+leg):** queue
state at slice start was saturated — `build-slot.sh status` showed **5/5
running, 18 waiting**, no mostructures lease to adopt. Every `check`/`fits`
and every e2e leg was first issued with `BUILD_LOCAL` unset (per-leg
licence). Forwarded `check` **passed** on the remote (`check-loot10.log`,
exit 0); forwarded `fits` exit 2 n/a (`fits-loot10.log`). Every forwarded
e2e launch failed on the remote with `fluid_state_definitions Missing:
re-run horizon-prepare`, so each exact leg was then re-run once with scoped
`BUILD_LOCAL=1` (offscreen e2e, absolute harness path; attempts kept as
`attempt-*.log` in `repin-7ec3f5b/`). `verify_content.py` PASS
(`repin-7ec3f5b/verify-loot10.log`, also inside every e2e leg).
**Variance note:** the first scoped-local LOOT7 regression attempt rolled
0 items (`EXIT:1`) — the correct container/id read, seed
`7412855295948918723L`; the table is a uniform 0–3 pool, so a zero roll is
legitimate variance, not a defect. That attempt is kept as
`attempt-loot7-loot10batch-local-attempt1-zero-roll.log` and the leg was
rerun forwarded-first (below, 3/3 EXIT:0).

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT10=1` | `locate the_castle_in_the_sky` → `[544, ~, 16]`; `Loaded template "mostructures:castle/dungeon/f/f3" at 36, 166, 14`; `data get block 37 167 19` → `{LootTable: "mostructures:castle_zombie", id: "minecraft:chest", LootTableSeed: 3702234370208143348L}`; barrel `20,66,1` → **19 filled slots / 23 items**; `PASS … EXIT:0` (`e2e-loot10-default.log`) |
| `LOOT10=1 SELFTEST=1` | same container read (seed `-591149433092327562L`); barrel → **27 filled slots / 30 items**; `FAIL: SELFTEST: mostructures:castle_zombie rolled 30 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot10-selftest.log`) |
| `LOOT10=1 UNKNOWN=1` | container still reads `castle_zombie` (seed `691615387607115310L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot10-unknown.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f1` at `36,166,14`; `data get block 37 167 19` → `castle_skeleton` (seed `-3361737337783617436L`); barrel → **26 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot9-loot10batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1` at `36,166,14`; `data get block 39 167 15` → `castle_spider` (seed `3829082978725132252L`); barrel → **20 slots / 23 items**; `PASS … EXIT:0` (`e2e-loot8-loot10batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser` (seed `4879955935521355722L` on the rerun); barrel → **3 slots / 3 items**; `PASS … EXIT:0` (`e2e-loot7-loot10batch.log`; first attempt 0/0 EXIT:1, uniform-0 roll, kept as `attempt-loot7-loot10batch-local-attempt1-zero-roll.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `-4527548387813743584L`); barrel → **22 slots / 26 items**; `PASS … EXIT:0` (`e2e-loot6-loot10batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `-3576957713410440080L`); barrel → **17 slots / 18 items**; `PASS … EXIT:0` (`e2e-loot5-loot10batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `6701031693905803574L`); barrel → **11 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot4-loot10batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `4410542925780260832L`); barrel → **27 slots / 42 items**; `PASS … EXIT:0` (`e2e-loot3-loot10batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `7378389108349062419L`); barrel → **22 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot2-loot10batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 52 items**; `PASS … EXIT:0` (`e2e-default-loot10batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot10.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot10.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot10.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT9. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 12) — eleventh carried loot table (LOOT11) at pin 7ec3f5b

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot11.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT11` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:villager_tower` re-derived exactly the expected **5**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot11.log`):
`villager/desert_tower_1.nbt` `[15,16,15]` at `[9,14,9]`;
`villager/tower_2.nbt` `[15,19,15]` at `[8,0,5]` (first in tower_2, as
recorded), `[8,11,3]`; `villager/tower_3.nbt` `[14,18,14]` at `[10,1,8]`,
`[4,8,4]`. The carrying structure id was confirmed from the carried data
(`worldgen/structure/villager_tower.json`, pool `villager/towers`):
`mostructures:villager_tower`. The LOOT10 leg shape was re-read in
`tools/e2e.sh` and mirrored as `LOOT11`, pinning the exact content directory
and asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step+leg), with an
in-slice placement correction:** queue state at slice start was saturated —
`build-slot.sh status` showed **5/5 running, 14 waiting**, no mostructures
lease to adopt. Every `check`/`fits` and every e2e leg was first issued with
`BUILD_LOCAL` unset (per-leg licence). Forwarded `check` **passed** on the
remote (`check-loot11.log`, exit 0); forwarded `fits` exit 2 n/a
(`fits-loot11.log`). Every forwarded e2e launch failed on the remote with
`fluid_state_definitions Missing: re-run horizon-prepare`, so each exact leg
was re-run once with scoped `BUILD_LOCAL=1` (offscreen e2e, absolute harness
path; attempts kept as `attempt-*.log` in `repin-7ec3f5b/`).
`verify_content.py` PASS (`repin-7ec3f5b/verify-loot11.log`, also inside
every e2e leg). Mid-slice the orchestrator flagged the local queue stall and
corrected placement (far-side Nightly/SDK-channel blockers fixed; re-issue
forwarded): the LOOT2/default local waiters had in fact already completed
green (kept as `attempt-*-loot11batch-local-precorrection.log`), and both
legs were **re-issued forwarded post-correction** — the remote Nightly now
launches correctly at `7ec3f5b`, but each leg still fails fresh with
`fluid_state_definitions Missing` on its rewritten prepared resources
(`attempt-loot2-loot11batch-forwarded-postfix.log`,
`attempt-default-loot11batch-forwarded-postfix.log`), licensing the
scoped-local logs as the batch evidence. **Variance note:** the first
scoped-local LOOT7 regression attempt again rolled 0 items (uniform 0–3
pool, correct container read, seed `-234257007161684390L`, `EXIT:1`), kept
as `attempt-loot7-loot11batch-local-attempt1-zero-roll.log`; the leg was
rerun forwarded-first (1/1 EXIT:0). No assertion weakened.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT11=1` | `locate villager_tower` → `[144, ~, -304]`; `Loaded template "mostructures:villager/tower_2" at 36, 166, 14`; `data get block 44 166 19` → `{LootTable: "mostructures:villager_tower", id: "minecraft:chest", LootTableSeed: 6711616425918687218L}`; barrel `20,66,1` → **21 filled slots / 25 items**; `PASS … EXIT:0` (`e2e-loot11-default.log`) |
| `LOOT11=1 SELFTEST=1` | same container read (seed `5631269165411189866L`); barrel → **27 filled slots / 38 items**; `FAIL: SELFTEST: mostructures:villager_tower rolled 38 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot11-selftest.log`) |
| `LOOT11=1 UNKNOWN=1` | container still reads `villager_tower` (seed `-5497420179384942750L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot11-unknown.log`) |
| `LOOT10=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f3` at `36,166,14`; `data get block 37 167 19` → `castle_zombie` (seed `-9162996819149075464L`); barrel → **23 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot10-loot11batch.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f1` at `36,166,14`; `data get block 37 167 19` → `castle_skeleton` (seed `7946361208121493415L`); barrel → **17 slots / 23 items**; `PASS … EXIT:0` (`e2e-loot9-loot11batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1` at `36,166,14`; `data get block 39 167 15` → `castle_spider` (seed `-4168200842309731621L`); barrel → **25 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot8-loot11batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser` (seed `-234257007161684390L` on the zero-roll attempt); barrel → **1 slot / 1 item** on rerun; `PASS … EXIT:0` (`e2e-loot7-loot11batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `-8881787611723054519L`); barrel → **23 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot6-loot11batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `3627698929011148255L`); barrel → **16 slots / 16 items**; `PASS … EXIT:0` (`e2e-loot5-loot11batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `-2821325612948310292L`); barrel → **13 slots / 17 items**; `PASS … EXIT:0` (`e2e-loot4-loot11batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `-4025595881955653004L`); barrel → **26 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot3-loot11batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `-9188433335098346328L`); barrel → **25 slots / 32 items**; `PASS … EXIT:0` (`e2e-loot2-loot11batch.log`, scoped-local pre-correction log kept as primary after the fresh post-correction forwarded failure) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **27 slots / 44 items**; `PASS … EXIT:0` (`e2e-default-loot11batch.log`, same placement note as LOOT2) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot11.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot11.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot11.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT10. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 13) — twelfth carried loot table (LOOT12) at pin 7ec3f5b

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot12.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT12` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:barnhouse_3` re-derived exactly the expected **2**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot12.log`):
`barn_house/barnhouse_3.nbt` `[16,14,16]` at `[12,0,6]` (first, as recorded);
`barn_house/barnhouse_4.nbt` `[16,14,16]` at `[12,0,4]`. The carrying
structure id was confirmed from the carried data
(`worldgen/structure/barn_house.json`): `mostructures:barn_house`. The LOOT11
leg shape was re-read in `tools/e2e.sh` and mirrored as `LOOT12`, pinning the
exact content directory and asserting no mod count from any log.

**Forwarded-first, then scoped local (logged per exact step+leg), with a
mid-slice tooling removal disclosed:** queue state at slice start was light —
`build-slot.sh status` showed **4/5 running, 0 waiting**, no mostructures
lease to adopt. Every `check`/`fits` and every e2e leg was first issued with
`BUILD_LOCAL` unset (per-leg licence). Forwarded `check` **passed** on the
remote (`check-loot12.log`, exit 0); forwarded `fits` exit 2 n/a
(`fits-loot12.log`). Every forwarded e2e launch failed on the remote with
`fluid_state_definitions Missing: re-run horizon-prepare`, so each exact leg
was re-run once with scoped `BUILD_LOCAL=1` (offscreen e2e, absolute harness
path; attempts kept as `attempt-*.log` in `repin-7ec3f5b/`).
`verify_content.py` PASS (`repin-7ec3f5b/verify-loot12.log`, also inside
every e2e leg). **Mid-slice, `ports/tools/build-slot.sh` was deleted by the
orchestrator under the GH-primary ruling** (stub exits 77:
"local build slots are gone; run hosted via gh-slice.sh…" — `gh-slice.sh`
has not landed and this port has no author repo, `gh repo view
AdLf0208/mostructures` → not found, so Tier G is `skipped (no-repo)` and
repos must never be created). The last three regressions (LOOT3/LOOT2/
default) therefore ran as **bare shared-pair `tools/e2e.sh` runs from the
port directory** (content-only legs: shared `7ec3f5b` pair, scratch homes,
no slot stage/target caches involved, no native build) — disclosed here and
in the slice report for the orchestrator to judge; no assertion was weakened
(same harness, same parsed assertions). One runner glitch: the LOOT4
scoped-local leg's e2e itself passed (15/23, `EXIT:0` in its log) while the
wrapper exited 2 on a `build-slot.sh line 792` syntax error after slot
release; the log evidence stands. Artefact prune (2026-12-15 ruling): no
per-mod export cache or `target/*.per-port` tree existed for this
content-only port; one orphaned scratch home
(`~/.cache/horizon-e2e/scratch/mostructures-home.kV9NDY`, 284K) was deleted
and is listed in the slice report.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT12=1` | `locate barn_house` → `[16, ~, 128]`; `Loaded template "mostructures:barn_house/barnhouse_3" at 36, 166, 14`; `data get block 48 166 20` → `{LootTable: "mostructures:barnhouse_3", id: "minecraft:chest", LootTableSeed: -8751231351226534606L}`; barrel `20,66,1` → **10 filled slots / 14 items**; `PASS … EXIT:0` (`e2e-loot12-default.log`) |
| `LOOT12=1 SELFTEST=1` | same container read (seed `-9050206371714894934L`); barrel → **5 filled slots / 5 items**; `FAIL: SELFTEST: mostructures:barnhouse_3 rolled 5 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot12-selftest.log`) |
| `LOOT12=1 UNKNOWN=1` | container still reads `barnhouse_3` (seed `-4753564794355955783L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot12-unknown.log`) |
| `LOOT11=1` (regression, same batch) | villager_tower `[144, ~, -304]`; `villager/tower_2` at `36,166,14`; `data get block 44 166 19` → `villager_tower` (seed `-3102875526570580347L`); barrel → **21 slots / 26 items**; `PASS … EXIT:0` (`e2e-loot11-loot12batch.log`) |
| `LOOT10=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f3`; `data get block 37 167 19` → `castle_zombie` (seed `-3446558195808126620L`); barrel → **27 slots / 41 items**; `PASS … EXIT:0` (`e2e-loot10-loot12batch.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f1`; `data get block 37 167 19` → `castle_skeleton` (seed `-8124747298587525764L`); barrel → **17 slots / 21 items**; `PASS … EXIT:0` (`e2e-loot9-loot12batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1`; `data get block 39 167 15` → `castle_spider` (seed `8295527173474039899L`); barrel → **18 slots / 25 items**; `PASS … EXIT:0` (`e2e-loot8-loot12batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser`; barrel → **2 slots / 2 items**; `PASS … EXIT:0` (`e2e-loot7-loot12batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `-3871349112140873985L`); barrel → **12 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot6-loot12batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `6472924389335733286L`); barrel → **17 slots / 19 items**; `PASS … EXIT:0` (`e2e-loot5-loot12batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `2147713177768750789L`); barrel → **15 slots / 23 items**; `PASS … EXIT:0` (`e2e-loot4-loot12batch.log`; wrapper exited 2 on a post-release runner syntax error, leg log itself EXIT:0) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `2727159287533184394L`); barrel → **14 slots / 25 items**; `PASS … EXIT:0` (`e2e-loot3-loot12batch.log`, bare shared-pair run after the build-slot removal — see above) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `8887671358462597615L`); barrel → **27 slots / 34 items**; `PASS … EXIT:0` (`e2e-loot2-loot12batch.log`, bare run as LOOT3) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **15 slots / 29 items**; `PASS … EXIT:0` (`e2e-default-loot12batch.log`, bare run as LOOT3) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot12.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot12.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot12.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT11. **Publishable: no** —
evidence-only slice, package unchanged, not on main. **Tier G: skipped
(no-repo)** — `gh repo view AdLf0208/mostructures` resolves to nothing and
`ports/tools/gh-slice.sh` has not landed; no repo was created.

## Evidence-only slice 2026-12-15 (round 14) — thirteenth carried loot table (LOOT13) at pin 7ec3f5b, bare no-repo path

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot13.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT13` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:bunny_spider` re-derived exactly the expected **2**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot13.log`):
`bunny/base.nbt` `[32,35,32]` at `[12,8,14]` (first, as recorded),
`[15,8,12]`. The carrying structure id was confirmed from the carried data
(`worldgen/structure/killer_bunny_castle.json`, pool `bunny/base`):
`mostructures:killer_bunny_castle`. The LOOT12 leg shape was re-read in
`tools/e2e.sh` and mirrored as `LOOT13`, pinning the exact content directory
and asserting no mod count from any log. **Tier G: skipped (no-repo)** —
`gh repo view AdLf0208/mostructures` → "Could not resolve to a Repository"
(quoted in the gate log); no repo was created. `build-slot.sh` /
`remote-slot.sh` are exit-77 refusal stubs by design and were not invoked;
all legs ran the sanctioned bare shared-pair path (orchestrator-accepted in
LOOT12 for this content-only port): `tools/e2e.sh` from the port directory
with the shared `7ec3f5b` CTL/GAME pair, `--dev-mod content` (exact pinned
`CONTENT_DIR=$PORT/content`), same parsed assertions, logs kept.

**Ladder:** `cargo-horizon-mod check` (bare PATH binary; the slot runner is
stubbed) → `mostructures 0.1.1 (mod, API 0.2, both)` … `no code: content
only, nothing to run`, exit 0 (`repin-7ec3f5b/check-loot13.log`);
`fits` → ``Mo' Structures is a content mod, with no code to check against a
build; `fits` doesn't apply.``, exit 2 (`fits-loot13.log`).
`verify_content.py` PASS (`repin-7ec3f5b/verify-loot13.log`, also inside
every e2e leg). Artefact prune (idle-checked via `ps`: no mostructures
process running): deleted orphaned scratch home
`~/.cache/horizon-e2e/scratch/mostructures-home.O6bKQv` (364K); no per-mod
export cache or `target/*.per-port` tree existed.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT13=1` | `locate killer_bunny_castle` → `[-896, ~, 1024]`; `Loaded template "mostructures:bunny/base" at 36, 166, 14`; `data get block 48 174 28` → `{LootTable: "mostructures:bunny_spider", id: "minecraft:chest", LootTableSeed: -2208768096049293516L}`; barrel `20,66,1` → **13 filled slots / 18 items**; `PASS … EXIT:0` (`e2e-loot13-default.log`) |
| `LOOT13=1 SELFTEST=1` | same container read (seed `6757083249022726656L`); barrel → **21 filled slots / 30 items**; `FAIL: SELFTEST: mostructures:bunny_spider rolled 30 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot13-selftest.log`) |
| `LOOT13=1 UNKNOWN=1` | container still reads `bunny_spider` (seed `-4073033248378277986L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot13-unknown.log`) |
| `LOOT12=1` (regression, same batch) | barn_house `[16, ~, 128]`; `barn_house/barnhouse_3` at `36,166,14`; `data get block 48 166 20` → `barnhouse_3` (seed `6905543535083305820L`); barrel → **10 slots / 16 items**; `PASS … EXIT:0` (`e2e-loot12-loot13batch.log`) |
| `LOOT11=1` (regression, same batch) | villager_tower `[144, ~, -304]`; `villager/tower_2`; `data get block 44 166 19` → `villager_tower` (seed `2671543766579742220L`); barrel → **23 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot11-loot13batch.log`) |
| `LOOT10=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f3`; `data get block 37 167 19` → `castle_zombie` (seed `-5839084928990328459L`); barrel → **19 slots / 22 items**; `PASS … EXIT:0` (`e2e-loot10-loot13batch.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f1`; `data get block 37 167 19` → `castle_skeleton` (seed `8293089388842762757L`); barrel → **15 slots / 17 items**; `PASS … EXIT:0` (`e2e-loot9-loot13batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1`; `data get block 39 167 15` → `castle_spider` (seed `-7944876006194879824L`); barrel → **24 slots / 33 items**; `PASS … EXIT:0` (`e2e-loot8-loot13batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser` (seed `-1508878281025215219L`); barrel → **3 slots / 3 items**; `PASS … EXIT:0` (`e2e-loot7-loot13batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `5358704432327214361L`); barrel → **15 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot6-loot13batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `4988852549462988454L`); barrel → **17 slots / 17 items**; `PASS … EXIT:0` (`e2e-loot5-loot13batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `-1611102504404935586L`); barrel → **8 slots / 12 items**; `PASS … EXIT:0` (`e2e-loot4-loot13batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `-1792106515693472909L`); barrel → **22 slots / 27 items**; `PASS … EXIT:0` (`e2e-loot3-loot13batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `7483565459560274035L`); barrel → **21 slots / 26 items**; `PASS … EXIT:0` (`e2e-loot2-loot13batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **18 slots / 21 items**; `PASS … EXIT:0` (`e2e-default-loot13batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot13.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot13.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot13.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT12. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 15) — fourteenth carried loot table (LOOT14) at pin 7ec3f5b, bare no-repo path

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice:
`ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841` (measured at
gate start, in `check-loot14.log`, and at slice end; `content/mostructures.hmod`
identical). Only the harness (`tools/e2e.sh`, new `LOOT14` leg), evidence dirs
and this notes section changed; `content/` is untouched. No root
`horizon-mod.toml` was fabricated (the manifest stays in `content/`; it has
no pin field — see the LOOT6 recut determination).

**Gate first (OBSERVABLE, no carried-data defect):** `tools/scan_loot.py
--table mostructures:bunny_skeleton` re-derived exactly the expected **2**
chest block entities (`ports/_shared/evidence/mostructures-e2e/gate-loot14.log`):
`bunny/base.nbt` `[32,35,32]` at `[18,8,17]` (first, as recorded),
`[23,9,19]`. Carrying structure `mostructures:killer_bunny_castle` as in
LOOT13. The LOOT13 leg shape was re-read in `tools/e2e.sh` and mirrored as
`LOOT14`, pinning the exact content directory and asserting no mod count
from any log. **Tier G: skipped (no-repo)** — `gh repo view
AdLf0208/mostructures` re-quoted "Could not resolve to a Repository" in the
gate log; no repo was created. `build-slot.sh`/`remote-slot.sh` exit-77
stubs and the `local-pipeline.sh` gh-wrapper stub were not used for legs;
all legs ran the sanctioned bare shared-pair path (accepted LOOT12/13).

**Ladder:** bare `cargo-horizon-mod check` → `mostructures 0.1.1 (mod, API
0.2, both)` … `no code: content only, nothing to run`, exit 0
(`repin-7ec3f5b/check-loot14.log`); `fits` → ``Mo' Structures is a content
mod, with no code to check against a build; `fits` doesn't apply.``, exit 2
(`fits-loot14.log`). `verify_content.py` PASS (`repin-7ec3f5b/verify-loot14.log`,
also inside every e2e leg). Artefact prune (idle-checked via `ps`: no
mostructures process running): no orphaned scratch home remained at slice
end (none listed under `~/.cache/horizon-e2e/scratch/mostructures-home.*`),
and no per-mod export cache or `target/*.per-port` tree existed.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT14=1` | `locate killer_bunny_castle` → `[-896, ~, 1024]`; `Loaded template "mostructures:bunny/base" at 36, 166, 14`; `data get block 54 174 31` → `{LootTable: "mostructures:bunny_skeleton", id: "minecraft:chest", LootTableSeed: -3280799058185701335L}`; barrel `20,66,1` → **19 filled slots / 27 items**; `PASS … EXIT:0` (`e2e-loot14-default.log`) |
| `LOOT14=1 SELFTEST=1` | same container read (seed `1100098082948926323L`); barrel → **14 filled slots / 28 items**; `FAIL: SELFTEST: mostructures:bunny_skeleton rolled 28 items; the inverted assertion expected 0`, `EXIT:1` (`e2e-loot14-selftest.log`) |
| `LOOT14=1 UNKNOWN=1` | container still reads `bunny_skeleton` (seed `-7435928431594912535L`); barrel rolled with `mostructures:not_a_table` → **0 slots / 0 items**; `PASS`, `EXIT:0` (`e2e-loot14-unknown.log`) |
| `LOOT13=1` (regression, same batch) | killer_bunny_castle `[-896, ~, 1024]`; `bunny/base`; `data get block 48 174 28` → `bunny_spider` (seed `4572353713856353838L`); barrel → **12 slots / 18 items**; `PASS … EXIT:0` (`e2e-loot13-loot14batch.log`) |
| `LOOT12=1` (regression, same batch) | barn_house `[16, ~, 128]`; `barn_house/barnhouse_3`; `data get block 48 166 20` → `barnhouse_3` (seed `-3916324668643841231L`); barrel → **1 slot / 1 item**; `PASS … EXIT:0` (`e2e-loot12-loot14batch.log`) |
| `LOOT11=1` (regression, same batch) | villager_tower `[144, ~, -304]`; `villager/tower_2`; `data get block 44 166 19` → `villager_tower` (seed `3030138858787244L`); barrel → **27 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot11-loot14batch.log`) |
| `LOOT10=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f3`; `data get block 37 167 19` → `castle_zombie` (seed `-2619717125013529402L`); barrel → **19 slots / 25 items**; `PASS … EXIT:0` (`e2e-loot10-loot14batch.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/f/f1`; `data get block 37 167 19` → `castle_skeleton` (seed `-705943267380592765L`); barrel → **19 slots / 19 items**; `PASS … EXIT:0` (`e2e-loot9-loot14batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/dungeon/c/c1`; `data get block 39 167 15` → `castle_spider` (seed `-3444109160017035808L`); barrel → **25 slots / 32 items**; `PASS … EXIT:0` (`e2e-loot8-loot14batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser` (seed `-4497852031123715420L`); barrel → **2 slots / 2 items**; `PASS … EXIT:0` (`e2e-loot7-loot14batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `-7794386176376425380L`); barrel → **16 slots / 16 items**; `PASS … EXIT:0` (`e2e-loot6-loot14batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `7717073034004342550L`); barrel → **18 slots / 18 items**; `PASS … EXIT:0` (`e2e-loot5-loot14batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `-4811131720161268253L`); barrel → **12 slots / 15 items**; `PASS … EXIT:0` (`e2e-loot4-loot14batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `-7726009998327782342L`); barrel → **27 slots / 40 items**; `PASS … EXIT:0` (`e2e-loot3-loot14batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `993275377145579971L`); barrel → **22 slots / 26 items**; `PASS … EXIT:0` (`e2e-loot2-loot14batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **19 slots / 25 items**; `PASS … EXIT:0` (`e2e-default-loot14batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot14.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot14.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot14.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT13. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence-only slice 2026-12-15 (round 16) — fifteenth table (LOOT15 `mansion_map`) BLOCKED at pin 7ec3f5b, bare no-repo path

**Quarantined port: no version bump, no repack, no `[[versions]]` record, no
registry/PR call, no publishing** (not on main; first publication still held).
The held package is byte-identical before and after this slice (verified,
below): `ports/mostructures/mostructures.hmod` **744,087 B**, sha256
`cfbffa66fd53d5d35c96f4407fd46bf3e5eef36b80c0ba49ce2349c41f22f841`.
`content/` is untouched. **Coverage stays 14 of 17 rolled** — LOOT15 did
not roll its table (blocked verdict below); `mansion_map` joins the
static-only set pending a data-fix slice.

**Gate first (OBSERVABLE container, defective destination):**
`tools/scan_loot.py --table mostructures:mansion_map` re-derived exactly the
expected **1** chest (`ports/_shared/evidence/mostructures-e2e/gate-loot15.log`):
`factory/base.nbt` `[32,22,32]` at `[2,2,3]`, carrying structure
`mostructures:pillager_factory`. The table itself (`loot_table/mansion_map.json`)
is one pool, rolls uniform 1–1, whose only entry is `minecraft:map` +
`minecraft:exploration_map` with `destination:
"minecraft:on_woodland_explorer_maps"`. **Tier G: skipped (no-repo)** —
`gh repo view AdLf0208/mostructures` re-quoted not-found in the gate log; no
repo created; slot/remote stubs not invoked for legs; all legs ran the
sanctioned bare shared-pair path.

**Blocked verdict — `blocked(mansion_map destination tag)`:** the leg
located `pillager_factory` (`[-976, ~, 128]`), placed `factory/base`, and
read the chest exactly: `data get block 38 168 17` → `{LootTable:
"mostructures:mansion_map", id: "minecraft:chest", LootTableSeed:
-3352385429005138356L}` — but the exact-id barrel roll parsed **0 filled
slots / 0 items**, `FAIL … rolled no items`, `EXIT:1`
(`e2e-loot15-default.log`). Root cause (systematic, from pin source):
`exploration_map` materializes only when the destination structure tag
resolves and a tagged structure lies within the function's search radius
(pin default 50 chunks, `horizon-world/src/loot.rs` `ExplorationMap::from_json`;
the game then drops the map when nothing is found, mirroring vanilla).
The carried destination `minecraft:on_woodland_explorer_maps` is the
1.21.1 tag name; in 26.3 it was renamed `minecraft:on_woodland_mansion_maps`
(= [`minecraft:mansion`], prepared data
`tags/worldgen/structure/on_woodland_mansion_maps.json`), and
`on_woodland_explorer_maps` occurs **nowhere** in the prepared 26.3 data or
the pin source (`grep` empty) — so the tag resolves empty and the map is
always dropped at this pin, at any barrel position. (A probe leg that
tried to roll beside a located mansion also failed closed:
`locate structure minecraft:woodland_mansion` → "There is no structure
with type", since the 26.3 registry id is `minecraft:mansion` in the
renamed tag — recorded in the same log.) This is a carried-data
1.21.1→26.3 rename defect of the same class as the c:is_snowy restoration.

**Disposition (no silent fix):** repointing `destination` to
`minecraft:on_woodland_mansion_maps` in the carried table would change the
package bytes, which this evidence-only slice forbids (byte-identical sha
is its acceptance constraint, and its brief orders stop/report on a
carried-data defect). So the data fix was **not** applied here. Recommended
follow-up (orchestrator ruling needed — it changes the held sha and hence
needs a version decision): a data-fix slice that repoints the destination
tag (accepting both destination spellings is impossible in one JSON field;
the 26.3 tag is the correct target), re-cuts the package, and re-runs the
LOOT15 leg (then `FILLED>0/COUNT>0` with the barrel anywhere, since the
search resolves the tag; SELFTEST/UNKNOWN as usual). Until then
`mansion_map` stays static-only and the LOOT15 leg (kept in LOOT14 shape,
with the blocked note in `tools/e2e.sh`) re-verifies the failure. The
SELFTEST/UNKNOWN variants were deliberately not run for this table: both
would be vacuous (the table itself rolls 0, so UNKNOWN's 0/0 proves
nothing and SELFTEST's inverted assertion would pass spuriously).

**Ladder:** bare `cargo-horizon-mod check` exit 0 (`check-loot15.log`,
content-only marker in the line); `fits` exit 2 n/a (`fits-loot15.log`);
`verify_content.py` PASS (`verify-loot15.log`, also inside every e2e leg).
Artefact prune (idle-checked via `ps` after legs drained): no orphaned
scratch home remained and no export cache/per-port target existed — nothing
deleted.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT15=1` (BLOCKED) | locate `pillager_factory` → `[-976, ~, 128]`; `factory/base` at `36,166,14`; `data get block 38 168 17` → `{LootTable: "mostructures:mansion_map", id: "minecraft:chest", LootTableSeed: -3352385429005138356L}`; barrel **`0 filled slots / 0 items`**; `FAIL: carried loot table mostructures:mansion_map rolled no items`, `EXIT:1` (`e2e-loot15-default.log`) |
| `LOOT14=1` (regression, same batch) | killer_bunny_castle `[-896, ~, 1024]`; `bunny/base`; `data get block 54 174 31` → `bunny_skeleton` (seed `2900248474059230434L`); barrel → **21 slots / 28 items**; `PASS … EXIT:0` (`e2e-loot14-loot15batch.log`) |
| `LOOT13=1` (regression, same batch) | killer_bunny_castle; `data get block 48 174 28` → `bunny_spider` (seed `-6001256308343992977L`); barrel → **13 slots / 13 items**; `PASS … EXIT:0` (`e2e-loot13-loot15batch.log`) |
| `LOOT12=1` (regression, same batch) | barn_house `[16, ~, 128]`; `data get block 48 166 20` → `barnhouse_3` (seed `-6733240874196266153L`); barrel → **4 slots / 4 items**; `PASS … EXIT:0` (`e2e-loot12-loot15batch.log`) |
| `LOOT11=1` (regression, same batch) | villager_tower `[144, ~, -304]`; `data get block 44 166 19` → `villager_tower` (seed `-6820321270646474485L`); barrel → **17 slots / 21 items**; `PASS … EXIT:0` (`e2e-loot11-loot15batch.log`) |
| `LOOT10=1` (regression, same batch) | castle `[544, ~, 16]`; `data get block 37 167 19` → `castle_zombie` (seed `-4983786914659632174L`); barrel → **23 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot10-loot15batch.log`) |
| `LOOT9=1` (regression, same batch) | castle `[544, ~, 16]`; `data get block 37 167 19` → `castle_skeleton` (seed `869442845453710550L`); barrel → **27 slots / 32 items**; `PASS … EXIT:0` (`e2e-loot9-loot15batch.log`) |
| `LOOT8=1` (regression, same batch) | castle `[544, ~, 16]`; `data get block 39 167 15` → `castle_spider` (seed `677016597379312777L`); barrel → **23 slots / 32 items**; `PASS … EXIT:0` (`e2e-loot8-loot15batch.log`) |
| `LOOT7=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 44 173 18` → `pirate_ship_dispenser` (seed `4221569889849883170L`); barrel → **1 slot / 1 item**; `PASS … EXIT:0` (`e2e-loot7-loot15batch.log`) |
| `LOOT6=1` (regression, same batch) | pillager_factory `[-976, ~, 128]`; `data get block 52 167 32` → `pillager_treasure` (seed `-3069567524560991928L`); barrel → **20 slots / 30 items**; `PASS … EXIT:0` (`e2e-loot6-loot15batch.log`) |
| `LOOT5=1` (regression, same batch) | ice_tower `[112, ~, -1232]`; `data get block 44 179 28` → `ice_tower` (seed `-4132106582388629449L`); barrel → **18 slots / 18 items**; `PASS … EXIT:0` (`e2e-loot5-loot15batch.log`) |
| `LOOT4=1` (regression, same batch) | jungle_pyramid `[-1600, ~, -2384]`; `data get block 43 168 32` → `jungle_temple_treasure` (seed `265284828170836663L`); barrel → **19 slots / 28 items**; `PASS … EXIT:0` (`e2e-loot4-loot15batch.log`) |
| `LOOT3=1` (regression, same batch) | pirate_ship `[-1024, ~, -1360]`; `data get block 47 172 19` → `pirate_ship_cargo_fish` (seed `-4841218242720288569L`); barrel → **15 slots / 33 items**; `PASS … EXIT:0` (`e2e-loot3-loot15batch.log`) |
| `LOOT2=1` (regression, same batch) | castle `[544, ~, 16]`; `castle/top` at `36,166,14`; `data get block 55 188 39` → `castle_misc` trapped chest (seed `-693819736611753786L`); barrel → **23 slots / 29 items**; `PASS … EXIT:0` (`e2e-loot2-loot15batch.log`) |
| default (regression, same batch) | locates tavern `[464, ~, 544]`, pirate_ship `[-1024, ~, -1360]`, moai `[560, ~, 0]`, ice_tower `[112, ~, -1232]`; unknown id refused (`There is no structure with type`); balloon places `spruce_trapdoor` + `oak_planks`; ship container `540 63 549` → `pirate_ship_cargo_misc`; barrel → **23 slots / 33 items**; `PASS … EXIT:0` (`e2e-default-loot15batch.log`) |

**No screenshot was taken in any leg** (offscreen launch, `ctl state` /
`ctl container` parses only; no `ctl screenshot`), so there is no rendered
frame to read-open and no visual claim is made.

**Gates:** `check-e2e-logs.py mostructures-e2e --strict` → EXIT:0
(`strict-loot15.log`); `check-e2e-logs.py mostructures --strict` (the
`repin-7ec3f5b/` copies) → EXIT:0 (`strict-mostr-loot15.log`);
`check-skills.py --notes ports/mostructures` → PASS. `check-slice.py
mostructures --strict` → **EXIT:1 with the sole problem `no
horizon-mod.toml`** (`check-slice-loot15.log`): that checker requires a root
native manifest with a `[native]` pin, which a held content-only port does
not have (its manifest is `content/horizon-mod.toml`, `api = "0.2"`, no
`[native]`). Adding a root native manifest would misdescribe the package
and break the byte-identical evidence-only constraint, so it was not done —
same structural limitation as LOOT3–LOOT14. **Publishable: no** —
evidence-only slice, package unchanged, not on main.

## Evidence slice 2026-12-15 (round 17) — LOOT16: `mansion_map` tag data-fix applied, LOOT15 re-proven, `mushroom` rolled (16 of 17)

**No publishing** (not on main; first publication still held). **Package
bytes changed by the one approved data fix** (this slice's mandate):
both held copies are now **744,083 B**, sha256
`dfb5e10ae2d7e54a149e733f2c285b5514d0a2689f5e9a31679f032971a12e1a`.
Old sha `cfbffa66…f841` (744,087 B) **retired**. Per-entry proof: 309
entries both, only-old `[]`, only-new `[]`, differing entries exactly
[`data/mostr*uctures/loot_table/mansion_map.json`] (rebuild via
`cargo-horizon-mod build` in `content/` + `tools/notice.py`).

**Fix (see "Upstream defects fixed" #4):** `destination` line 10:
`minecraft:on_woodland_explorer_maps` →
`minecraft:on_woodland_mansion_maps` (file sha `b256c28e…` →
`8dfdfdb1…`). No other carried data changed. **Gate** (`gate-loot16.log`):
mushroom census 1 chest `factory/base [21,12,22]`; pre-fix destination
quoted; 26.3 tag quoted; old-tag occurrences in 26.3 data + pin = 0;
baseline sha; no-repo re-quoted (**Tier G skipped (no-repo)**). All legs
bare shared-pair path. **Ladder:** bare `cargo-horizon-mod check` exit 0
(new sha in line, `check-loot16.log` — note: this log was taken on the
pre-install rebuild output, same bytes as installed); `fits` exit 2 n/a;
`verify_content.py` PASS (`verify-loot16.log`, also inside every leg). Correction to the ladder note above: `check-loot16.log` was re-taken fresh on the installed copies after the first glob-spelling attempt failed to write it; both runs agree on sha `dfb5e10a…`.
Artefact prune (idle-checked): deleted orphaned scratch home
`mostr*uctures-home.OrR5SZ` (380K); the then-running default-leg game
(home `ztKkXf`) was left alone and exited on its own; no export cache or
`target/*.per-port` existed.

| Leg at pin `7ec3f5b` (new bytes) | Parsed evidence |
|---|---|
| `LOOT15=1` re-proof (was BLOCKED) | `data get block 38 168 17` → `mansion_map` exact (seed `-8330261644205921861L`); barrel → **1 filled slot / 1 item**; `PASS … EXIT:0` (`e2e-loot15-default.log` overwritten on fixed bytes; blocked record in LOOT15 report/notes) |
| `LOOT15=1 SELFTEST=1` / `UNKNOWN=1` | **1/1**, `FAIL: SELFTEST … expected 0`, `EXIT:1` / unknown id **0/0** `PASS` (`e2e-loot15-selftest.log`, `e2e-loot15-unknown.log`) |
| `LOOT16=1` mushroom | `data get block 57 178 36` → `mushroom` exact (seed `3157969244893867711L`); barrel → **7 filled / 7 items**; `PASS … EXIT:0` (`e2e-loot16-default.log`) |
| `LOOT16=1 SELFTEST=1` / `UNKNOWN=1` | **3/3** `FAIL … EXIT:1` / **0/0** `PASS` (`e2e-loot16-selftest.log`, `e2e-loot16-unknown.log`) |
| `LOOT14=1`…`LOOT2=1`, default (regressions, new bytes) | all `PASS … EXIT:0`: LOOT14 15/30, LOOT13 20/26, LOOT12 12/13, LOOT11 24/37, LOOT10 21/25, LOOT9 27/37, LOOT8 17/26, LOOT7 1/1, LOOT6 12/23, LOOT5 17/18, LOOT4 19/20, LOOT3 22/24, LOOT2 21/23, default 24/50 (`e2e-lootN-loot16batch.log`, `e2e-default-loot16batch.log`) |

**No screenshot was taken in any leg.** Gates: strict e2e both forms
EXIT:0 (`strict-loot16.log`, `strict-mostr-loot16.log`); skills PASS;
check-slice sole structural `no horizon-mod.toml` (`check-slice-loot16.log`).
**Publishable: no** (held; bytes changed by approved fix under new sha,
still unpublished).

## Evidence slice 2026-12-15 (round 18) — LOOT17 `pyramid_custom` barrel-only proof (17 of 17 rolled)

**No publishing; package bytes unchanged:** both held copies
**744,083 B**, sha256
`dfb5e10ae2d7e54a149e733f2c285b5514d0a2689f5e9a31679f032971a12e1a`
(re-measured before/after; also the `check-loot17.log` line).
`content/` untouched (no data edits this slice). No root
`horizon-mod.toml` fabricated.

**Gate first (`gate-loot17.log`):** `scan_loot.py --table
mostructures:pyramid_custom` → **0 container block entities**; reference
census: the string occurs **nowhere** in carried `data/`/`assets/`
outside its own loot_table file; full census confirms 16 mostructures
tables container-held (counts quoted). No-repo re-quoted (**Tier G
skipped (no-repo)**); slot/remote/local-pipeline stubs not invoked for
legs (one `build-slot.sh status` probe in gate log); all legs bare
shared-pair path (accepted LOOT12–16).

**Container gap (recorded, not faked):** no carried structure/container
references `pyramid_custom`, so the container half of the usual proof
(locate → place template → `data get block` on a carried chest) does not
exist for this table. Per orchestrator ruling (a) this slice proves the
roll half only: assign exact id to a barrel, read it back, roll it.
Coverage row reads **17 of 17 rolled (16 container-proven; pyramid_custom
barrel-only, container gap recorded)**.

**Ladder:** bare `cargo-horizon-mod check` exit 0 (`check-loot17.log`,
new sha in line); `fits` exit 2 n/a (`fits-loot17.log`);
`verify_content.py` PASS (`verify-loot17.log`, also inside every leg).
Artefact prune (idle-checked via `ps`, legs drained): no scratch home
remained and no export cache/per-port target existed — nothing deleted.

| Leg at pin `7ec3f5b` | Parsed evidence |
|---|---|
| `LOOT17=1` (barrel-only) | assigned barrel `data get block 20 66 1` → `{LootTable: "mostructures:pyramid_custom", id: "minecraft:barrel"}`; barrel → **8 filled slots / 10 items**; `PASS (barrel-only, container half absent) … EXIT:0` (`e2e-loot17-default.log`) |
| `LOOT17=1 SELFTEST=1` | same readback; barrel → **16 filled / 18 items**; `FAIL: SELFTEST … rolled 18 items; expected 0`, `EXIT:1` (`e2e-loot17-selftest.log`) |
| `LOOT17=1 UNKNOWN=1` | assigned `mostructures:not_a_table` read back; barrel → **0/0**; `PASS`, `EXIT:0` (`e2e-loot17-unknown.log`) |
| `LOOT15=1` (regression, fixed bytes) | `data get block 38 168 17` → `mansion_map` (seed `5601824022224370523L`); barrel → **1/1**; `PASS … EXIT:0` (`e2e-loot15-loot17batch.log`) |
| `LOOT16=1` (regression) | `data get block 57 178 36` → `mushroom` (seed `-7916772223191782855L`); barrel → **4/5**; `PASS … EXIT:0` (`e2e-loot16-loot17batch.log`) |
| `LOOT14=1`…`LOOT2=1`, default (regressions) | all `PASS … EXIT:0`: LOOT14 23/32, LOOT13 17/28, LOOT12 2/2, LOOT11 20/28, LOOT10 24/31, LOOT9 18/25, LOOT8 24/32, LOOT7 1/1, LOOT6 17/25, LOOT5 15/15, LOOT4 15/20, LOOT3 24/38, LOOT2 27/40, default 24/39 (`e2e-lootN-loot17batch.log`, `e2e-default-loot17batch.log`) |

**No screenshot was taken in any leg.** Gates: strict e2e both forms
EXIT:0 (`strict-loot17.log`, `strict-mostr-loot17.log`); skills PASS;
check-slice sole structural `no horizon-mod.toml`
(`check-slice-loot17.log`). **Publishable: no** (held; first-publication
route still needs an owner repository decision — see Next slice).

## Publication-ready slice 2026-12-15 (round 19) — author repo created, hosted pipeline green

**Owner ruling executed:** created the author repo (public — every sibling
author repo is public with a "Horizon port of ..." description, checked
read-only; URL in the slice report). No registry PR and no release were
created (orchestrator follow-ups). Package bytes unchanged (sha re-measured
at gate and end; both held copies identical). No root manifest fabricated;
the package manifest stays `content/horizon-mod.toml` (`version = "0.1.1"`).

**Gate (log `gate-publishready.log`):** fresh repo view -> not found
(pre-create); PR search on horizon-rust/horizon-mods -> `[]`
(first-publication state); sha baseline; curation inventory (include port
tree `content/`, `tools/`, `patches/`, notes, README, licences,
compatibility.json; exclude `target/`, `content/target/`, built `*.hmod`
copies, scratch/evidence outside the port tree). Sibling convention
checked read-only (`pocket_storage` root listing) and mirrored.

**Repo push:** curated copy in `/tmp/opencode/mostr-repo` (324 files +
`.gitignore`), pushed `main` (one 403 secondary-rate-limit on create,
backed off sparse, succeeded on retry; token-URL remote after initial
credential failure). Listing proof via trees API: 400 paths on main; the
only `.png` is the carried mod icon (source asset, not junk); no
`target/`, no `.jar`, no root `.hmod`.

**Hosted asserting leg (manual template fallback — `gh-slice.sh` prepare
needs a registry entry this new repo lacks; stated):** branch
`test/github-actions-<mod>` carries the adapted workflow (content-only:
no native-build; Nightly pair as GAME/CTL with `--dev-mod content`; pin
via workflow `SDK_PIN` env since no root `[native]` manifest exists;
ladder = runner-built `cargo-horizon-mod` package build + `notice.py` +
check/fits; `SKIP_VERIFY=1` in-workflow because `verify_content.py`
needs the local licence-cache jar — static fidelity stays a local gate;
harness `CAMPAIGN`/`PORT` path adaptation on the test branch only).
Run 49542074304 failed at the jar lookup (ladder green); after the
stated adaptation, run **49543422685 success**: e2e default
`PASS ... EXIT:0` (locates incl. ice_tower, barrel 22 filled / 30 items),
inverted SELFTEST `EXIT:1`. Logs mirrored under
`ports/_shared/evidence/github-actions-probes/<mod>/run-49543422685/`
(text only). In-workflow rebuild sha differs from held bytes (309 entries
both; package never uploaded by design, per-entry diff not possible);
held copies unchanged (re-measured). **Verify-then-clean:** listings
quoted; scratch clone deleted after verify (listed in report).

**Gates:** strict e2e both forms EXIT:0 (`strict-publishready.log`,
`strict-mostr-publishready.log`); skills PASS; check-slice sole
structural `no horizon-mod.toml` (`check-slice-publishready.log`).
**Publishable: pending orchestrator** (repo + hosted green exist; release
tag + registry PR are orchestrator steps, merge-state checked first).

## Next slice

**Family:** orchestrator publication steps for this port (author repo +
hosted green now exist): create the release asset + registry PR
(first publication — port not on main; PR search returned `[]` at gate),
title per ruling (`Add mostructures 0.1.1` for a first publication),
checking merge state first (`gh pr view` + main entry versions).

**Exact gap line:** coverage complete (17/17 rolled); remaining gap is
publication mechanics only — no author-repo release asset exists yet and
no registry entry exists.

**Why it fits the tier:** content-only held package, LGPL-3.0 rank 1;
`kind` stays `mod`; no data change proposed by that slice itself.

**Concrete assertion:** release asset byte-equal to held sha (re-measured
after download from the release), registry entry version `0.1.1` naming
that sha, and `check` green on the staged entry (fetch.sh red until
maintainer stages is expected and stated, per campaign rule).

## Audit-close slice 2026-12-16 (round 20) — Next slice was publication, which merged; coverage complete, bytes unchanged

**No version bump, no repack, no `[[versions]]` record, no registry or PR
change in this slice.** The held package is byte-identical before and after:
`ports/mostructures/mostructures.hmod` **744,083 B**, sha256
`dfb5e10ae2d7e54a149e733f2c285b5514d0a2689f5e9a31679f032971a12e1a` (also
`content/mostructures.hmod`). No root `horizon-mod.toml` was fabricated.

**Gate first** (log `ports/_shared/evidence/mostructures/gate-topup-2026-12-16.log`):
- the notes tail `## Next slice` (quoted at gate) was the orchestrator
  publication steps (release asset + registry PR). It is now **done**: PR
  horizon-mods **#2324 `Add mostructures 0.1.1` MERGED** at
  `2026-12-15T14:34:06Z`; main's `mods/mostructures.toml` carries
  `version = "0.1.1"` with sha256 `dfb5e10a…` (owners `["AdLf0208"]`, kind
  `mod`); release `mostructures-0.1.1` on the author repo carries
  `mostructures.hmod` **744,083 B**, digest `sha256:dfb5e10a…` = the held
  bytes. So no workable Gaps/coverage row remains: the coverage table is
  complete (17/17 loot tables rolled; structures/sets/pools/tags/processor
  lists/lang tested; the Java classes are the documented tier deviation) and
  the only listed gap (publication) has merged. This slice is an
  **audit-close**.
- `licence-gate.py mostructures` → exit 0 (`LGPL-3.0-only status=pending ->
  dispatchable`); `dispatch-gate.py mostructures` → exit 0 with `registry ->
  not on main: a first publication`; that line is **stale**:
  `gh api .../contents/mods/mostructures.toml` shows our entry on main, so
  the registry maps need an orchestrator refresh (`ports/_shared` is outside
  this slice's write ownership). `precheck-mod.py mostructures` → exit 0
  DISPATCHABLE, LGPL rank 1, worldgen content.
- Manifest: `content/horizon-mod.toml` `version = "0.1.1"`, `api = "0.2"`,
  no `[native]`/pin field (0 matches) → **no recut** (the pin is an identity
  field and this content manifest has none; same verdict as LOOT6).
- Author repo: `AdLf0208/mostructures` PUBLIC, default `main`; branch
  `test/github-actions-mostructures` at `9259b18`.

**GH-first proof (Tier G primary, no local slot):**
- `gh-slice.sh route mostructures --kind full --dry-run` → `ROUTE_BACKEND=github`,
  rationale `circle token invalid/suspended -> GH (probe /me failed; owner
  action to restore Circle account/token)`, `GH_CORE_PCT=91`, ledger
  `28168/30000`.
- `gh-slice.sh prepare mostructures --dry-run` → **exit 1, recorded**:
  `ERROR: .../ports/mostructures/horizon-mod.toml missing (not a slice port?)`
  (content-only layout: the manifest lives in `content/`; precedent: manual
  template fallback).
- `gh-slice.sh dispatch mostructures --kind full --backend github` →
  `ROUTE_DECISION backend=github kind=full override=--backend (route said
  github)`, `RUN_ID=49543422685` (the standing run for the branch head was
  adopted, not re-run). `gh-slice.sh watch mostructures 49543422685` →
  `RUN_CONCLUSION=success`. `gh-slice.sh mirror` refreshed the text logs
  (`no e2e-shots artifact`; verdict lines `PASS: carried structures locate …`,
  `FAIL: SELFTEST: spruce_trapdoor is present; the inverted assertion expected
  none`, `EXIT:0`/`EXIT:1`).
- Standing run **49543422685** (success, branch head `9259b18`, 2026-12-15):
  - ladder: `hmodtool-build.log` runner-built cargo-horizon-mod `EXIT:0`;
    `package-build.log`: `Built ./target/horizon-mod/mostructures.hmod`,
    `mostructures 0.1.1 (mod, API 0.2, both)`, `no code: content only, nothing
    to run`, fits n/a, `EXIT:0`. The in-workflow rebuild sha `d74e41f5…`
    (737,778 B, 309 entries) differs from the held `dfb5e10a…` (744,083 B) by
    toolchain/compression only: the package is never uploaded and both held
    copies were re-measured unchanged. No fmt/clippy/test steps exist in the
    content-only adaptation (no Rust in the package; the job keeps the
    template's name).
  - e2e: `prepare.log` `nightly-2026-12-13-7ec3f5b is prepared. EXIT:0`;
    `e2e-human.log` `container 20 66 1 -> 22 filled slot(s), 30 items total`,
    `PASS: carried structures locate (incl. ice_tower via c:is_snowy), an
    unknown id is refused, carried templates place, and a carried loot table
    rolls a parsed stack count in an in-game container`, `EXIT:0`;
    `e2e-selftest.log` `FAIL: SELFTEST: spruce_trapdoor is present; the
    inverted assertion expected none`, `EXIT:1`.
  - No screenshot in any leg (offscreen launch, parsed ctl replies only), so
    no frame was exported and no visual claim is made.
- Branch tree vs port tree (shallow clone read): `content/` identical except
  the local-only built `.hmod` copies and `target/`; `tools/e2e.sh` identical
  except the branch's path adaptation (`CAMPAIGN`/`PORT`/`SHARED` defaults);
  notes differ only by the round-19 section written after the branch push. So
  the standing run is on the final package bytes.

**Gates on final bytes:** `check-e2e-logs.py mostructures-e2e --strict` →
**189 logs, ok=189, missing-exit=0, bad-exit=0, EXIT:0**; `check-skills.py
--notes ports/mostructures` → PASS; `verify-sdk-package.py mostructures` →
**1/1**; `check-slice.py mostructures --strict` → **EXIT:1, sole problem
`no horizon-mod.toml`** (same structural limitation as LOOT3–LOOT17: it
requires a root native manifest with a `[native]` pin, while this package's
manifest is `content/horizon-mod.toml` with no pin).

Skills: superpowers/using-superpowers,writing-plans,verification-before-completion; BeautifulRust/rust-best-practices (loaded; no Rust change in this slice)

**Artefact prune (idle-checked):** no export cache, no `native-<pin>-<hash>`
dir and no `target/*.per-port` tree existed for this content-only port
(`ports/mostructures/target/` is empty); the temporary branch clone
`/tmp/opencode/mostr-audit-branch` was deleted after the tree comparison.

## Next slice

**Family:** next-pin re-verification of the carried worldgen + loot headline
legs.

**Exact gap line:** the coverage rows `17 loot tables | tested (in game) …`
and `21 structures (mostructures:generic) | tested` must stay tested at the
next pin; the documented deviations (2 Java-only processor entries dropped,
the lake-exclusion mixin and mob tints not carried) are re-checked against the
new pin's surface before any new work is chosen.

**Why it fits the tier:** `data` tier, content-only package, no code change
proposed; a pin move is the only thing that can unblock or break the carried
JSON, and the same e2e legs already assert it.

**Concrete assertion:** at the next pin, launch with `--dev-mod content` and
assert `locate structure mostructures:ice_tower` answers a position (not
`There is no structure with type`), then `setblock … barrel{LootTable:
"mostructures:pirate_ship_cargo_misc"}`, `ctl interact`, and `ctl container`
returns > 0 filled slots; the `SELFTEST=1` copy must still print `FAIL …
expected 0` with `EXIT:1`.
