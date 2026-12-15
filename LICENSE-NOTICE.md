# Licence and provenance notice — Mo' Structures (Horizon port)

This port is **LGPL-3.0-only**, the licence declared by the artefact itself
(`META-INF/neoforge.mods.toml`: `license = "LGPL-3.0"`). `LICENSE` is the full
GNU Lesser General Public License v3.0; `COPYING` is the GNU GPL v3.0 it
incorporates by reference. The complete corresponding source of this port is
the carried content under `content/`, the carry report and the tools under
`tools/`.

The port is a clean-room content carry, not a translation of the Java code.
`horizon-port-pack` rewrote the jar's own `data/` and `assets/` into 26.3's
data-pack format and mapped the mod's structure type to vanilla's; no Java
source was copied into this repository. The 15 Java classes in the jar were
read only to identify the feature families and the two Java-only processors
that Horizon does not carry (recorded in `notes.md`).

Upstream: <https://github.com/frqnny/mostructures>. Artefact sha256:
`63b41898366ac6370c1cbff7879fa23fce3ebc53ab12a1e66188d6106836f709`.
