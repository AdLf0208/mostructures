# Mo' Structures — Horizon port

Adds 21 carried Mo' Structures jigsaw structures, their template pools, biome tags and loot tables to Horizon world generation.

## Overview

Mo’ Structures is a structure mod by frqnny that adds a variety of structures — including ice towers, pirate ships, jungle pyramids, pillager factories and sky castles — to Minecraft world generation.

This repository is a clean-room Horizon content carry, packaged as a content-only `.hmod` (kind `mod`, no native Rust): 21 jigsaw structures, 17 structure sets, 67 template pools, 3 processor lists, 119 templates, 58 biome tags and 17 loot tables.

## Original mod

| | |
|---|---|
| Upstream mod | Mo' Structures 1.6.0+1.21.1 (NeoForge 1.21.1) |
| Original authors | frqnny |
| Port author | AdLf0208 |
| Upstream repository | https://github.com/frqnny/mostructures |
| Project page | [Modrinth](https://modrinth.com/mod/mo-structures) |
| Port kind | Clean-room content carry: upstream worldgen JSON and loot tables rewritten for Minecraft 26.3; no Java source is copied. |

## Features

- **21 jigsaw structures** — including `ice_tower`, `pirate_ship`, `jungle_pyramid`, `pillager_factory`, `the_castle_in_the_sky`, `villager_tower`, `barn_house` and `killer_bunny_castle`.
- **Full supporting data** — 17 structure sets, 67 template pools, 3 processor lists, 119 structure templates, 58 biome tags and 17 loot tables.
- **26.3 worldgen mapping** — carried Java structure/placement types are mapped to vanilla `minecraft:jigsaw` / `minecraft:random_spread` with Horizon start checks and exclusion zones.
- **Provenance patches** — two hand patches restore a NeoForge `c:` biome tag and migrate three renamed block ids in the NBT palettes.
- **In-game proof** — the restored tag makes `ice_tower` locatable; all 17 loot tables roll (16 container-proven plus one barrel-only case), with an inverted `SELFTEST` counterfactual.

### Not yet ported

- The three upstream Java mixins (lake exclusion and two mob tints) and the two Java-only block-ageing processors; the mod ships no custom blocks or items and no gameplay code.

## Install

1. Install the [Horizon launcher](https://github.com/horizon-rust/horizon/releases).
2. Download `mostructures.hmod` from the latest release (or build it below).
3. Add the package to the instance's mods; the launcher checks the manifest pin.

## Compatibility

- Horizon `0a875da91dbb0fdcb7ba8c42c11341aa229af51a` + horizon-mixins `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, Minecraft Java 26.3
- Mod API `0.2`; package kind `mod` (content-only `.hmod`); side `both`
- Package file `mostructures.hmod`; carried manifest is `content/horizon-mod.toml`.

## Build, test and verification

Content is carried and patched under `content/` and `patches/`; `tools/verify_content.py` validates the carried tree, `tools/apply_patches.py` reproduces the hand patches and `tools/e2e.sh` is the in-game scenario.

No Rust build step is needed for the content-only package; the campaign runs acceptance in hosted GitHub Actions and the full inventory, gate evidence and coverage table are in `notes.md`.

Verification record:
- The carried-loot in-game proofs and inverted `SELFTEST` evidence for each round are recorded in `notes.md` (this repo has no separate `VALIDATION.md`).

## Licensing

**Code licence:** LGPL-3.0-only — see [`LICENSE`](LICENSE).

**Assets:** The carried data and assets are the upstream artefact’s own files, rewritten for 26.3 under LGPL-3.0-only. Full text is in `LICENSE`; `COPYING` holds the incorporated GPL-3.0 text.

**Attribution / source:** Mo’ Structures by frqnny, LGPL-3.0-only. The complete corresponding source is this repository’s `content/`, `patches/` and `tools/`; `LICENSE-NOTICE.md` records the artefact hash and provenance. Clean-room content carry; no Java source is copied.

**Files:** `LICENSE`, `COPYING`, `LICENSE-NOTICE.md`.

## Links and media

- Upstream repository: https://github.com/frqnny/mostructures
- Official Modrinth page: https://modrinth.com/mod/mo-structures

**Media policy:** No upstream screenshots or ARR images are copied into this repository; link the official gallery instead or use generated visuals with a recorded licence basis.

## Project guide

- `notes.md` — full inventory, gate evidence, deviations and coverage table.
- `LICENSE-NOTICE.md` — licence and provenance.
- `compatibility.json` — pin and artefact metadata.
