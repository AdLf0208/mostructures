# Mo' Structures — Horizon port

A clean-room Horizon port of **Mo' Structures 1.6.0+1.21.1**
([upstream](https://github.com/frqnny/mostructures), LGPL-3.0-only), targeting
Minecraft 26.3 and Horizon SDK `0a875da91dbb0fdcb7ba8c42c11341aa229af51a`.

## What this port implements

The artefact is a structure data pack: 21 jigsaw structures, 17 structure sets,
67 template pools, 3 processor lists, 119 structure templates, 58 biome tags and
17 loot tables. `horizon-port-pack` carried all 227 worldgen files and 17 loot
tables into 26.3, mapping the mod's Java structure/placement types to vanilla's
`minecraft:jigsaw` / `minecraft:random_spread` with Horizon's start checks and
exclusion zones. Two hand patches restore a NeoForge `c:` biome tag and migrate
three renamed block ids in the NBT palettes. Version 0.1.1 proves the restored
tag and the carried loot tables in game: `ice_tower` locates only with the tag,
and a placed pirate ship's container rolls a parsed stack count.

## What this port does not implement

The three Java mixins (lake exclusion and two mob tints) and the two Java-only
block-ageing processors. The mod has no custom blocks/items and no gameplay
code, so there is no native module: the package is a content `.hmod`, kind
`mod`.

## Install

Load `mostructures.hmod` as a content mod with the Horizon launcher (or
`--dev-mod content` for development) on Horizon game 26.3. No Rust build step
is needed.

## Layout

- `content/` — the carried `horizon-mod.toml`, `assets/`, `data/` and the carry report
- `patches/` — the two hand patches and their provenance
- `tools/` — `verify_content.py`, `nbt.py`, `apply_patches.py`, `notice.py`, `e2e.sh`
- `notes.md` — full inventory, gate evidence, deviations and coverage table

Licence: LGPL-3.0-only, same as the original. Full source of the port is in
this repository (`LICENSE`, `COPYING`, `LICENSE-NOTICE.md` and the files above).
