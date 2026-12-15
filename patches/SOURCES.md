# Sources of the hand patches

| Patch | Source | Why |
|---|---|---|
| `c-tags/worldgen/biome/is_snowy.json` | NeoForge 1.21.1's own generated `data/c/tags/worldgen/biome/is_snowy.json` (the same text restored in `ports/mvs/patches/c-tags/` and proved load-bearing there by its `NO_CTAGS=1` leg). Eight vanilla snowy biomes: `snowy_beach`, `snowy_plains`, `ice_spikes`, `snowy_taiga`, `grove`, `snowy_slopes`, `jagged_peaks`, `frozen_peaks`. | 26.3 ships no `c:` tags; the mod's `#mostructures:collections/icy` nests `#c:is_snowy`, so without it `ice_tower` has an empty biome set. |
| `minecraft:chain` → `minecraft:iron_chain` (34 templates), `minecraft:grass` → `minecraft:short_grass` (7), `minecraft:grass_path` → `minecraft:dirt_path` (3) — exact NBT strings plus their length bytes | Minecraft 26.3 renamed these blocks; verified against the prepared 26.3 `block-behaviours.json` (old ids absent, new ids present). The chain migration was measured earlier in `ports/mvs`. | An unknown template block id becomes air, so the carried structures would silently lose those blocks. |

Both patches are applied by `tools/apply_patches.py`, which is idempotent and
re-checks itself. Neither patch changes the mod's behaviour beyond making the
carried data decode at 26.3.
