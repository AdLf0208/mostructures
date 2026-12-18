#!/usr/bin/env bash
# In-game check for the Mo' Structures data-tier content port (Minecraft 26.3,
# campaign pin 7ec3f5b46c2cd06bff377e8080bffef3e7edff19).
#
# The game is the shared unmodded pair at this pin
# (ports/_shared/bin/horizon-7ec3f5b/horizon-client); the carried content
# is loaded with --dev-mod. A content-only .hmod has no per-port game build.
#
#   1. static fidelity: verify_content.py compares the carried folder with the
#      jar inventory, the worldgen mapping and every id in the 119 NBT palettes.
#   2. generation: /locate structure runs the carried 21 jigsaw structures and
#      their 17 structure sets; the restored c:is_snowy tag lets ice_tower start.
#   3. placement: /place structure puts a carried template in an Overworld arena.
#   4. loot: a placed pirate ship's barrel names a carried loot table; the same
#      table rolled into an accessible barrel yields a parsed stack count.
#
# Modes:
#   default          everything: PASS + EXIT:0
#   CONTROL=1        unmodded game, no --dev-mod: carried ids unknown -> EXIT:1
#   SELFTEST=1       inverted placement and loot assertions -> EXIT:1
#   NO_SNOWY=1       counterfactual content with c:is_snowy removed:
#                    ice_tower cannot locate -> EXIT:1
#   LOOT_ONLY=1      loot leg only (PASS); with SELFTEST=1, inverted -> EXIT:1
#   LOOT2=1          second carried table (castle_misc) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0 (PASS)
#   LOOT3=1          third carried table (pirate_ship_cargo_fish) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0 (PASS)
#   LOOT4=1          fourth carried table (jungle_temple_treasure) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT5=1          fifth carried table (ice_tower) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT6=1          sixth carried table (pillager_treasure) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT7=1          seventh carried table (pirate_ship_dispenser) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT8=1          eighth carried table (castle_spider) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT9=1          ninth carried table (castle_skeleton) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT10=1         tenth carried table (castle_zombie) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT11=1         eleventh carried table (villager_tower) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT12=1         twelfth carried table (barnhouse_3) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT13=1         thirteenth carried table (bunny_spider) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT14=1         fourteenth carried table (bunny_skeleton) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT15=1         fifteenth carried table (mansion_map) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT16=1         sixteenth carried table (mushroom) leg only (PASS);
#                    with SELFTEST=1, inverted -> EXIT:1;
#                    with UNKNOWN=1, an unknown table id must roll 0/0 (PASS)
#   LOOT17=1         seventeenth carried table (pyramid_custom) BARREL-ONLY
#                    leg (orchestrator ruling (a)): no carried container
#                    references this table, so there is no container half
#                    to prove -- recorded as a gap, never faked. The leg
#                    assigns the exact id to a barrel, reads it back with
#                    data get block, rolls it, SELFTEST inverts -> EXIT:1,
#                    UNKNOWN differential must roll 0/0 (PASS)
set -euo pipefail
export LC_ALL=C

CAMPAIGN=${CAMPAIGN:-$PWD}
PORT=${PORT:-$CAMPAIGN}
SHARED=$CAMPAIGN/ports/_shared/bin/horizon-7ec3f5b
CTL=${CTL:-$SHARED/horizon-ctl}
GAME=${GAME:-$SHARED/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
SOCK=${SOCK:-/home/adlf/.cache/horizon-e2e/scratch/mostructures-e2e.sock}
E2E_TMP=${E2E_TMP:-/home/adlf/.cache/horizon-e2e/scratch}
CONTENT_DIR=${CONTENT_DIR:-$PORT/content}
# The harness cd's into a scratch directory before launching the game. A
# relative CONTENT_DIR (the hosted workflow sets CONTENT_DIR=content) would
# then name a directory that does not exist there, and --dev-mod would load
# nothing with no warning: resolve it against the caller's directory once.
case "$CONTENT_DIR" in
    /*) ;;
    *) CONTENT_DIR=$(cd "$CONTENT_DIR" && pwd) ;;
esac
CONTROL=${CONTROL:-0}
SELFTEST=${SELFTEST:-0}
NO_SNOWY=${NO_SNOWY:-0}
LOOT_ONLY=${LOOT_ONLY:-0}
LOOT2=${LOOT2:-0}
LOOT3=${LOOT3:-0}
LOOT4=${LOOT4:-0}
LOOT5=${LOOT5:-0}
LOOT6=${LOOT6:-0}
LOOT7=${LOOT7:-0}
LOOT8=${LOOT8:-0}
LOOT9=${LOOT9:-0}
LOOT10=${LOOT10:-0}
LOOT11=${LOOT11:-0}
LOOT12=${LOOT12:-0}
LOOT13=${LOOT13:-0}
LOOT14=${LOOT14:-0}
LOOT15=${LOOT15:-0}
LOOT16=${LOOT16:-0}
LOOT17=${LOOT17:-0}
UNKNOWN=${UNKNOWN:-0}
SKIP_VERIFY=${SKIP_VERIFY:-0}
if [ "$NO_SNOWY" = 1 ]; then SKIP_VERIFY=1; fi
SEED=20261105
CP=""

[ -x "$CTL" ] || { echo "missing horizon-ctl: $CTL" >&2; exit 1; }
[ -x "$GAME" ] || { echo "missing horizon-client: $GAME" >&2; exit 1; }
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

say() { echo "== $* =="; }
fail() { echo "FAIL: $*" >&2; exit 1; }
ctl() { "$CTL" --socket "$SOCK" "$@"; }
chat_of() { jq -r '.chat[0] // ""' 2>/dev/null || echo ""; }

# The static fidelity check compares against the ATM10 jar under the campaign
# tree. A hosted runner has the flat port layout and no jar, so the check is a
# local gate there; the in-game legs below still assert the carried data.
VERIFY_SKIP_REASON=""
if [ "$SKIP_VERIFY" = 1 ]; then
    VERIFY_SKIP_REASON="SKIP_VERIFY=1"
elif [ ! -f "$CAMPAIGN/ports/_shared/licence-cache/mostructures-neoforge-1.6.0+1.21.1.jar" ]; then
    VERIFY_SKIP_REASON="ATM10 jar not present under $CAMPAIGN/ports/_shared/licence-cache (hosted flat layout)"
fi
if [ -n "$VERIFY_SKIP_REASON" ]; then
    echo "== jar comparison skipped ($VERIFY_SKIP_REASON) =="
else
    say "data fidelity: carried content vs the artefact and 26.3"
    python3 "$PORT/tools/verify_content.py" --content "$CONTENT_DIR" --resources "$RES" \
        || fail "verify_content.py failed"
fi

mkdir -p "$E2E_TMP"
SCRATCH=$(mktemp -d "$E2E_TMP/mostructures-home.XXXXXX")
export HORIZON_HOME=$SCRATCH/game
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$(dirname "$SOCK")" "$SCRATCH"
rm -f "$SOCK"
cd "$SCRATCH"

cleanup() {
    rc=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    [ -n "$CP" ] && rm -rf "$CP" || true
    rm -rf "$SCRATCH" || true
    echo "EXIT:$rc"
}
trap cleanup EXIT

DEV=()
if [ "$CONTROL" != 1 ]; then
    DEV=(--dev-mod "$CONTENT_DIR")
    if [ "$NO_SNOWY" = 1 ]; then
        # Counterfactual: the restored #c:is_snowy tag is the only difference.
        CP=$(mktemp -d "$E2E_TMP/no-snowy.XXXXXX")
        cp -a "$CONTENT_DIR/." "$CP/"
        rm -f "$CP/data/c/tags/worldgen/biome/is_snowy.json"
        DEV=(--dev-mod "$CP")
        say "launch modded COUNTERFACTUAL: c:is_snowy removed, seed $SEED"
    else
        say "launch modded (offscreen, creative, Overworld, seed $SEED, --dev-mod content)"
    fi
else
    say "launch CONTROL: the same unmodded Nightly, no --dev-mod"
fi
if ! "$CTL" --socket "$SOCK" launch \
    --game "$GAME" --world MostructuresE2E --seed "$SEED" --creative --offscreen --wait \
    --game-dir "$SCRATCH/game" --resources "$RES" "${DEV[@]}" \
    > "$SCRATCH/launch.json" 2> "$SCRATCH/launch.err"; then
    echo "launch reply: $(cat "$SCRATCH/launch.json" 2>/dev/null)" >&2
    tail -25 "$SCRATCH/game/logs/latest.log" >&2 || true
    fail "the game did not launch"
fi
jq -c '{dimension, creative, ok: .launch.ok}' "$SCRATCH/launch.json" || true
ctl wait-ready 180 || fail "the game did not become ready"

say "the level opened without a data-file refusal"
LOG=$(ctl logs --lines 8000 2>/dev/null || true)
for bad in "Couldn't parse data file" "invalid world generation field" "Unknown recipe type" "unregistered worldgen"; do
    if grep -qi "$bad" <<<"$LOG"; then
        grep -i "$bad" <<<"$LOG" >&2
        fail "the level opened with '$bad' in the log"
    fi
done
echo "no worldgen/data-file refusal in the log"

# A dev content that failed to load leaves no structures behind, which a later
# /locate would report only as an unknown id: say it here, with the log lines.
log_diag() {
    ctl logs --lines 8000 2>/dev/null | grep -E "Horizon: |Couldn't parse|invalid|Unknown|refus" | tail -25 >&2 || true
}
if [ "$CONTROL" != 1 ]; then
    if grep -q "mod mostructures content not loaded" <<<"$LOG"; then
        log_diag
        fail "the dev content mostructures did not load"
    fi
    grep "Horizon: content from " <<<"$LOG" | tail -2 || true
fi

# ---------------- second carried loot table: castle_misc ----------------
# A second of the 17 carried tables, read from a container in the carried
# castle's own top jigsaw piece and rolled in an accessible barrel. Locating
# and placing the full structure proves the container-bearing structure is in
# the game; placing the carried top template puts its trapped chests at fixed,
# readable coordinates (the pin does not expose server-placed structure blocks
# in the client chunk view, as the harness note in notes.md records).
if [ "$LOOT2" = 1 ]; then
    say "the container-bearing castle structure locates and places"
    reply=$(ctl command "locate structure mostructures:the_castle_in_the_sky" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate the_castle_in_the_sky -> $line"
    grep -q 'The nearest mostructures:the_castle_in_the_sky is at' <<<"$line" \
        || fail "the castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    CX=$((PX+96)); CZ=$((PZ+96))
    ctl command "forceload add $((CX-64)) $((CZ-64)) $((CX+64)) $((CZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    placed=$(ctl command "place structure mostructures:the_castle_in_the_sky $CX 100 $CZ" 2>&1 || true)
    echo "castle reply -> $(echo "$placed" | chat_of)"
    grep -qi 'Generated structure\|Placed' <<<"$placed" \
        || fail "the carried castle structure did not place: $placed"

    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    tmpl=$(ctl command "place template mostructures:castle/top $TX $TY $TZ" 2>&1 || true)
    echo "castle/top template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "19 22 25" "22 27 19" "22 27 28"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:castle_misc"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried castle container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:castle_misc" ] \
        || fail "no castle_misc LootTable in the placed castle/top container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the castle structure locates/places, its carried top container"
    echo "      carries mostructures:castle_misc, and that exact carried table"
    echo "      rolls a parsed non-null stack count in an in-game barrel"
    exit 0
fi

# ---------------- third carried loot table: pirate_ship_cargo_fish ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): ship/bottom_lower.nbt
# holds 12 chest block entities with mostructures:pirate_ship_cargo_fish
# (first at local [11,6,5], size [32,25,32]); jungle_pyramid/base.nbt holds
# 5 with mostructures:jungle_temple_treasure. The pirate table is first
# container-verified, so this leg proves it by the LOOT2 shape: locate the
# pirate_ship structure, place its carried bottom_lower template at fixed
# coordinates, read a container's LootTable with data get block, roll that
# exact id into an accessible barrel, interact, and parse ctl container.
if [ "$LOOT3" = 1 ]; then
    say "the container-bearing pirate_ship structure locates"
    reply=$(ctl command "locate structure mostructures:pirate_ship" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate pirate_ship -> $line"
    grep -q 'The nearest mostructures:pirate_ship is at' <<<"$line" \
        || fail "the pirate_ship structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:ship/bottom_lower $TX $TY $TZ" 2>&1 || true)
    echo "ship/bottom_lower template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "11 6 5" "11 6 7" "17 6 4" "19 6 2" "20 6 7" "21 6 10" "12 7 7" "13 7 6" "13 7 11" "17 7 3" "18 7 2" "20 7 9"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:pirate_ship_cargo_fish"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried ship container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:pirate_ship_cargo_fish" ] \
        || fail "no pirate_ship_cargo_fish LootTable in the placed ship/bottom_lower container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the pirate_ship structure locates, its carried bottom_lower"
    echo "      container carries mostructures:pirate_ship_cargo_fish, and that"
    echo "      exact carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- fourth carried loot table: jungle_temple_treasure ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): jungle_pyramid/base.nbt
# holds 5 chest block entities with mostructures:jungle_temple_treasure
# (size [30,26,30], locals [7,2,18] [8,2,14] [16,3,11] [19,3,23] [15,6,13]).
# This leg proves it by the LOOT3 shape: locate the jungle_pyramid structure,
# place its carried base template at fixed coordinates, read a container's
# LootTable with data get block, roll that exact id into an accessible barrel,
# interact, and parse ctl container.
if [ "$LOOT4" = 1 ]; then
    say "the container-bearing jungle_pyramid structure locates"
    reply=$(ctl command "locate structure mostructures:jungle_pyramid" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate jungle_pyramid -> $line"
    grep -q 'The nearest mostructures:jungle_pyramid is at' <<<"$line" \
        || fail "the jungle_pyramid structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:jungle_pyramid/base $TX $TY $TZ" 2>&1 || true)
    echo "jungle_pyramid/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "7 2 18" "8 2 14" "16 3 11" "19 3 23" "15 6 13"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:jungle_temple_treasure"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried jungle container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:jungle_temple_treasure" ] \
        || fail "no jungle_temple_treasure LootTable in the placed jungle_pyramid/base container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the jungle_pyramid structure locates, its carried base"
    echo "      container carries mostructures:jungle_temple_treasure, and that"
    echo "      exact carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- fifth carried loot table: ice_tower ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): ice_tower/base_1.nbt
# holds 2 chest block entities with mostructures:ice_tower (size [22,25,22],
# locals [8,13,14] [13,13,7]); base_2/base_3 hold 2 each, 6 total. This leg
# proves it by the LOOT4 shape: locate the ice_tower structure, place its
# carried base_1 template at fixed coordinates, read a container's LootTable
# with data get block, roll that exact id into an accessible barrel, interact,
# and parse ctl container.
if [ "$LOOT5" = 1 ]; then
    say "the container-bearing ice_tower structure locates"
    reply=$(ctl command "locate structure mostructures:ice_tower" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate ice_tower -> $line"
    grep -q 'The nearest mostructures:ice_tower is at' <<<"$line" \
        || fail "the ice_tower structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:ice_tower/base_1 $TX $TY $TZ" 2>&1 || true)
    echo "ice_tower/base_1 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "8 13 14" "13 13 7"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:ice_tower"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried ice_tower container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:ice_tower" ] \
        || fail "no ice_tower LootTable in the placed ice_tower/base_1 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the ice_tower structure locates, its carried base_1"
    echo "      container carries mostructures:ice_tower, and that"
    echo "      exact carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- sixth carried loot table: pillager_treasure ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): factory/base.nbt
# holds 4 chest block entities with mostructures:pillager_treasure
# (size [32,22,32], locals [16,1,18] [10,2,14] [10,5,11] [6,12,16]).
# This leg proves it by the LOOT5 shape: locate the pillager_factory
# structure, place its carried base template at fixed coordinates, read a
# container's LootTable with data get block, roll that exact id into an
# accessible barrel, interact, and parse ctl container.
if [ "$LOOT6" = 1 ]; then
    say "the container-bearing pillager_factory structure locates"
    reply=$(ctl command "locate structure mostructures:pillager_factory" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate pillager_factory -> $line"
    grep -q 'The nearest mostructures:pillager_factory is at' <<<"$line" \
        || fail "the pillager_factory structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:factory/base $TX $TY $TZ" 2>&1 || true)
    echo "factory/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "16 1 18" "10 2 14" "10 5 11" "6 12 16"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:pillager_treasure"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried pillager_treasure container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:pillager_treasure" ] \
        || fail "no pillager_treasure LootTable in the placed factory/base container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the pillager_factory structure locates, its carried base"
    echo "      container carries mostructures:pillager_treasure, and that"
    echo "      exact carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- seventh carried loot table: pirate_ship_dispenser ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): ship/bottom_lower.nbt
# holds 16 dispenser block entities with mostructures:pirate_ship_dispenser
# (size [32,25,32], first at local [8,7,4]). This leg proves it by the LOOT6
# shape: locate the pirate_ship structure, place its carried bottom_lower
# template at fixed coordinates, read a dispenser's LootTable with data get
# block, roll that exact id into an accessible barrel, interact, and parse
# ctl container. If the dispenser BE does not expose its LootTable through
# data get block at this pin the probe fails closed (blocked fallback).
if [ "$LOOT7" = 1 ]; then
    say "the container-bearing pirate_ship structure locates"
    reply=$(ctl command "locate structure mostructures:pirate_ship" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate pirate_ship -> $line"
    grep -q 'The nearest mostructures:pirate_ship is at' <<<"$line" \
        || fail "the pirate_ship structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:ship/bottom_lower $TX $TY $TZ" 2>&1 || true)
    echo "ship/bottom_lower template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "8 7 4" "8 7 6" "8 7 8" "8 7 10" "8 7 12" "24 7 4" "24 7 6" "24 7 8" "24 7 10" "24 7 12" "9 10 6" "9 10 8" "9 10 10" "23 10 6" "23 10 8" "23 10 10"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:pirate_ship_dispenser"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried pirate_ship_dispenser container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:pirate_ship_dispenser" ] \
        || fail "no pirate_ship_dispenser LootTable in the placed ship/bottom_lower container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the pirate_ship structure locates, its carried bottom_lower"
    echo "      dispenser container carries mostructures:pirate_ship_dispenser,"
    echo "      and that exact carried table rolls a parsed non-null stack count"
    echo "      in an in-game barrel"
    exit 0
fi

# ---------------- eighth carried loot table: castle_spider ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): castle/dungeon/c/c1.nbt
# holds 1 chest block entity with mostructures:castle_spider (size [6,5,9],
# local [3,1,1]); castle_spider has 7 containers in total (c/c1-c3, f/f2, h/h1).
# This leg proves it by the LOOT7 shape: locate the the_castle_in_the_sky
# structure, place its carried c/c1 template at fixed coordinates, read the
# chest's LootTable with data get block, roll that exact id into an
# accessible barrel, interact, and parse ctl container.
if [ "$LOOT8" = 1 ]; then
    say "the container-bearing castle structure locates"
    reply=$(ctl command "locate structure mostructures:the_castle_in_the_sky" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate the_castle_in_the_sky -> $line"
    grep -q 'The nearest mostructures:the_castle_in_the_sky is at' <<<"$line" \
        || fail "the castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:castle/dungeon/c/c1 $TX $TY $TZ" 2>&1 || true)
    echo "castle/dungeon/c/c1 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "3 1 1"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:castle_spider"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried castle_spider container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:castle_spider" ] \
        || fail "no castle_spider LootTable in the placed castle/dungeon/c/c1 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the castle structure locates, its carried c/c1 container"
    echo "      carries mostructures:castle_spider, and that exact carried"
    echo "      table rolls a parsed non-null stack count in an in-game barrel"
    exit 0
fi

# ---------------- ninth carried loot table: castle_skeleton ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): castle/dungeon/f/f1.nbt
# holds 2 chest block entities with mostructures:castle_skeleton (size
# [8,5,7], locals [1,1,5] [6,1,5]); castle/dungeon/h/h3.nbt holds 2 more,
# 4 total. This leg proves it by the LOOT8 shape: locate the
# the_castle_in_the_sky structure, place its carried f/f1 template at fixed
# coordinates, read a chest's LootTable with data get block, roll that exact
# id into an accessible barrel, interact, and parse ctl container.
if [ "$LOOT9" = 1 ]; then
    say "the container-bearing castle structure locates"
    reply=$(ctl command "locate structure mostructures:the_castle_in_the_sky" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate the_castle_in_the_sky -> $line"
    grep -q 'The nearest mostructures:the_castle_in_the_sky is at' <<<"$line" \
        || fail "the castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:castle/dungeon/f/f1 $TX $TY $TZ" 2>&1 || true)
    echo "castle/dungeon/f/f1 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "1 1 5" "6 1 5"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:castle_skeleton"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried castle_skeleton container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:castle_skeleton" ] \
        || fail "no castle_skeleton LootTable in the placed castle/dungeon/f/f1 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the castle structure locates, its carried f/f1 container"
    echo "      carries mostructures:castle_skeleton, and that exact carried"
    echo "      table rolls a parsed non-null stack count in an in-game barrel"
    exit 0
fi

# ---------------- tenth carried loot table: castle_zombie ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): castle/dungeon/f/f3.nbt
# holds 2 chest block entities with mostructures:castle_zombie (size [8,5,7],
# locals [1,1,5] [6,1,5]); castle/dungeon/h/h2.nbt holds 2 more, 4 total.
# This leg proves it by the LOOT9 shape: locate the the_castle_in_the_sky
# structure, place its carried f/f3 template at fixed coordinates, read a
# chest's LootTable with data get block, roll that exact id into an
# accessible barrel, interact, and parse ctl container.
if [ "$LOOT10" = 1 ]; then
    say "the container-bearing castle structure locates"
    reply=$(ctl command "locate structure mostructures:the_castle_in_the_sky" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate the_castle_in_the_sky -> $line"
    grep -q 'The nearest mostructures:the_castle_in_the_sky is at' <<<"$line" \
        || fail "the castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:castle/dungeon/f/f3 $TX $TY $TZ" 2>&1 || true)
    echo "castle/dungeon/f/f3 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "1 1 5" "6 1 5"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:castle_zombie"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried castle_zombie container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:castle_zombie" ] \
        || fail "no castle_zombie LootTable in the placed castle/dungeon/f/f3 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the castle structure locates, its carried f/f3 container"
    echo "      carries mostructures:castle_zombie, and that exact carried"
    echo "      table rolls a parsed non-null stack count in an in-game barrel"
    exit 0
fi

# ---------------- eleventh carried loot table: villager_tower ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): villager/tower_2.nbt
# holds 2 chest block entities with mostructures:villager_tower (size
# [15,19,15], locals [8,0,5] [8,11,3]); villager_tower has 5 containers in
# total (desert_tower_1, tower_2, tower_3). This leg proves it by the LOOT10
# shape: locate the mostructures:villager_tower structure, place its carried
# tower_2 template at fixed coordinates, read a chest's LootTable with data
# get block, roll that exact id into an accessible barrel, interact, and
# parse ctl container.
if [ "$LOOT11" = 1 ]; then
    say "the container-bearing villager_tower structure locates"
    reply=$(ctl command "locate structure mostructures:villager_tower" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate villager_tower -> $line"
    grep -q 'The nearest mostructures:villager_tower is at' <<<"$line" \
        || fail "the villager_tower structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:villager/tower_2 $TX $TY $TZ" 2>&1 || true)
    echo "villager/tower_2 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "8 0 5" "8 11 3"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:villager_tower"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried villager_tower container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:villager_tower" ] \
        || fail "no villager_tower LootTable in the placed villager/tower_2 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the villager_tower structure locates, its carried tower_2"
    echo "      container carries mostructures:villager_tower, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- twelfth carried loot table: barnhouse_3 ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): barn_house/barnhouse_3.nbt
# holds 1 chest block entity with mostructures:barnhouse_3 (size [16,14,16],
# local [12,0,6]); barn_house/barnhouse_4.nbt holds 1 more, 2 total. This leg
# proves it by the LOOT11 shape: locate the mostructures:barn_house structure,
# place its carried barnhouse_3 template at fixed coordinates, read the
# chest's LootTable with data get block, roll that exact id into an
# accessible barrel, interact, and parse ctl container.
if [ "$LOOT12" = 1 ]; then
    say "the container-bearing barn_house structure locates"
    reply=$(ctl command "locate structure mostructures:barn_house" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate barn_house -> $line"
    grep -q 'The nearest mostructures:barn_house is at' <<<"$line" \
        || fail "the barn_house structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:barn_house/barnhouse_3 $TX $TY $TZ" 2>&1 || true)
    echo "barn_house/barnhouse_3 template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "12 0 6"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:barnhouse_3"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried barnhouse_3 container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:barnhouse_3" ] \
        || fail "no barnhouse_3 LootTable in the placed barn_house/barnhouse_3 container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the barn_house structure locates, its carried barnhouse_3"
    echo "      container carries mostructures:barnhouse_3, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- thirteenth carried loot table: bunny_spider ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): bunny/base.nbt holds
# 2 chest block entities with mostructures:bunny_spider (size [32,35,32],
# locals [12,8,14] [15,8,12]). This leg proves it by the LOOT12 shape: locate
# the mostructures:killer_bunny_castle structure, place its carried base
# template at fixed coordinates, read a chest's LootTable with data get
# block, roll that exact id into an accessible barrel, interact, and parse
# ctl container.
if [ "$LOOT13" = 1 ]; then
    say "the container-bearing killer_bunny_castle structure locates"
    reply=$(ctl command "locate structure mostructures:killer_bunny_castle" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate killer_bunny_castle -> $line"
    grep -q 'The nearest mostructures:killer_bunny_castle is at' <<<"$line" \
        || fail "the killer_bunny_castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:bunny/base $TX $TY $TZ" 2>&1 || true)
    echo "bunny/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "12 8 14" "15 8 12"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:bunny_spider"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried bunny_spider container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:bunny_spider" ] \
        || fail "no bunny_spider LootTable in the placed bunny/base container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the killer_bunny_castle structure locates, its carried base"
    echo "      container carries mostructures:bunny_spider, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- fourteenth carried loot table: bunny_skeleton ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): bunny/base.nbt holds
# 2 chest block entities with mostructures:bunny_skeleton (size [32,35,32],
# locals [18,8,17] [23,9,19]). This leg proves it by the LOOT13 shape: locate
# the mostructures:killer_bunny_castle structure, place its carried base
# template at fixed coordinates, read a chest's LootTable with data get
# block, roll that exact id into an accessible barrel, interact, and parse
# ctl container.
if [ "$LOOT14" = 1 ]; then
    say "the container-bearing killer_bunny_castle structure locates"
    reply=$(ctl command "locate structure mostructures:killer_bunny_castle" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate killer_bunny_castle -> $line"
    grep -q 'The nearest mostructures:killer_bunny_castle is at' <<<"$line" \
        || fail "the killer_bunny_castle structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:bunny/base $TX $TY $TZ" 2>&1 || true)
    echo "bunny/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "18 8 17" "23 9 19"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:bunny_skeleton"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried bunny_skeleton container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:bunny_skeleton" ] \
        || fail "no bunny_skeleton LootTable in the placed bunny/base container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the killer_bunny_castle structure locates, its carried base"
    echo "      container carries mostructures:bunny_skeleton, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- fifteenth carried loot table: mansion_map ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): factory/base.nbt
# holds 1 chest block entity with mostructures:mansion_map (size [32,22,32],
# local [2,2,3]); the table rolls exactly 1 entry (uniform 1-1). This leg
# proves it by the LOOT14 shape: locate the mostructures:pillager_factory
# structure, place its carried base template at fixed coordinates, read the
# chest's LootTable with data get block, roll that exact id into an
# accessible barrel, interact, and parse ctl container.
if [ "$LOOT15" = 1 ]; then
    say "the container-bearing pillager_factory structure locates"
    reply=$(ctl command "locate structure mostructures:pillager_factory" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate pillager_factory -> $line"
    grep -q 'The nearest mostructures:pillager_factory is at' <<<"$line" \
        || fail "the pillager_factory structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:factory/base $TX $TY $TZ" 2>&1 || true)
    echo "factory/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "2 2 3"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:mansion_map"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried mansion_map container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:mansion_map" ] \
        || fail "no mansion_map LootTable in the placed factory/base container"

    # NOTE (LOOT15 fixed in LOOT16): the carried destination tag was
    # repointed on_woodland_explorer_maps -> on_woodland_mansion_maps
    # (26.3 rename; see notes.md "Upstream defects fixed").

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the pillager_factory structure locates, its carried base"
    echo "      container carries mostructures:mansion_map, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- sixteenth carried loot table: mushroom ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): factory/base.nbt
# holds 1 chest block entity with mostructures:mushroom (size [32,22,32],
# local [21,12,22]). This leg proves it by the LOOT15 shape: locate the
# mostructures:pillager_factory structure, place its carried base template
# at fixed coordinates, read the chest's LootTable with data get block,
# roll that exact id into an accessible barrel, interact, and parse
# ctl container.
if [ "$LOOT16" = 1 ]; then
    say "the container-bearing pillager_factory structure locates"
    reply=$(ctl command "locate structure mostructures:pillager_factory" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate pillager_factory -> $line"
    grep -q 'The nearest mostructures:pillager_factory is at' <<<"$line" \
        || fail "the pillager_factory structure did not locate from its carried set: $reply"

    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    TX=$((PX+16)); TY=$((PY+100)); TZ=$((PZ+16))
    ctl command "forceload add $((TX-64)) $((TZ-64)) $((TX+64)) $((TZ+64))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    tmpl=$(ctl command "place template mostructures:factory/base $TX $TY $TZ" 2>&1 || true)
    echo "factory/base template reply -> $(echo "$tmpl" | chat_of)"
    ctl wait 5

    TABLE=""
    for spec in "21 12 22"; do
        read -r ox oy oz <<<"$spec"
        dg=$(ctl command "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz))" 2>&1 || true)
        line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
        echo "data get block $((TX+ox)) $((TY+oy)) $((TZ+oz)) -> $line"
        if grep -q 'LootTable: "mostructures:mushroom"' <<<"$line"; then
            TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
            break
        fi
    done
    echo "carried mushroom container -> LootTable $TABLE"
    [ "$TABLE" = "mostructures:mushroom" ] \
        || fail "no mushroom LootTable in the placed factory/base container"

    ROLL_ID=$TABLE
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    say "roll $ROLL_ID in an accessible barrel and read the parsed stack count"
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS: the pillager_factory structure locates, its carried base"
    echo "      container carries mostructures:mushroom, and that exact"
    echo "      carried table rolls a parsed non-null stack count in an"
    echo "      in-game barrel"
    exit 0
fi

# ---------------- seventeenth carried loot table: pyramid_custom ----------------
# Gate (tools/scan_loot.py, re-derived for this slice): 0 container block
# entities hold mostructures:pyramid_custom, and the string occurs nowhere
# in the carried data/assets outside its own loot_table file -- no carried
# container references this table (16 of 17 tables are container-held).
# Orchestrator ruling (a): barrel-only roll proof. This leg assigns the
# exact id to a barrel next to the player, reads the id back with
# data get block (the assign-half proof), rolls it via interact, and parses
# ctl container. The missing container half is recorded as a gap in
# notes.md -- never faked.
if [ "$LOOT17" = 1 ]; then
    say "barrel-only proof of pyramid_custom (no carried container references it)"
    read -r PX PY PZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null

    ROLL_ID="mostructures:pyramid_custom"
    if [ "$UNKNOWN" = 1 ]; then ROLL_ID="mostructures:not_a_table"; fi
    BX=$PX; BY=$PY; BZ=$((PZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$ROLL_ID\"}" | chat_of
    ctl wait 5

    dg=$(ctl command "data get block $BX $BY $BZ" 2>&1 || true)
    line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
    echo "data get block $BX $BY $BZ -> $line"
    TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
    echo "assigned barrel container -> LootTable $TABLE"
    [ "$TABLE" = "$ROLL_ID" ] \
        || fail "assigned barrel did not read back LootTable $ROLL_ID"

    say "roll $ROLL_ID in the assigned barrel and read the parsed stack count"
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$UNKNOWN" = 1 ]; then
        [ "$COUNT" -eq 0 ] && [ "$FILLED" -eq 0 ] \
            || fail "an unknown loot table id rolled $COUNT items in $FILLED slots ($CONT)"
        echo "PASS: an unknown loot table id ($ROLL_ID) rolls 0 slots / 0 items (differential)"
        exit 0
    fi
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi

    echo "PASS (barrel-only, container half absent -- recorded gap): the"
    echo "      assigned barrel reads back mostructures:pyramid_custom and"
    echo "      that exact carried table rolls a parsed non-null stack count"
    echo "      in an in-game barrel"
    exit 0
fi

SITE=""
if [ "$NO_SNOWY" = 1 ]; then
    say "counterfactual: without c:is_snowy, ice_tower cannot start"
    reply=$(ctl command "locate structure mostructures:ice_tower" 2>&1 || true)
    line=$(echo "$reply" | chat_of)
    echo "locate ice_tower (c:is_snowy removed) -> $line"
    grep -qE 'Could not find a structure of type|There is no structure with type' <<<"$line" \
        || fail "ice_tower still located with the restored c:is_snowy tag removed: $reply"
    fail "COUNTERFACTUAL (expected FAIL): ice_tower cannot start once c:is_snowy is removed"
fi

if [ "$LOOT_ONLY" != 1 ]; then
    say "carried structure sets resolve from /locate"
    IDS="mostructures:tavern mostructures:pirate_ship mostructures:moai"
    if [ "$NO_SNOWY" != 1 ] && [ "$CONTROL" != 1 ]; then IDS="$IDS mostructures:ice_tower"; fi
    for id in $IDS; do
        reply=$(ctl command "locate structure $id" 2>&1 || true)
        line=$(echo "$reply" | chat_of)
        echo "locate $id -> $line"
        if ! grep -q "The nearest $id is at" <<<"$line"; then
            log_diag
            fail "$id did not locate from its carried structure set: $reply"
        fi
        if [ -z "$SITE" ]; then
            SITE=$(sed -n 's/.*is at \[\([0-9-]*\), ~, \([0-9-]*\)\].*/\1 \2/p' <<<"$line")
        fi
    done
    [ -n "$SITE" ] || fail "could not parse a located site for the placement leg"
    read -r SX SZ <<<"$SITE"

    say "unknown structure id is refused (differential)"
    unknown=$(ctl command "locate structure mostructures:not_a_structure" 2>&1 || true)
    unknown_line=$(echo "$unknown" | chat_of)
    echo "unknown id differential -> $unknown_line"
    grep -qE 'Could not find a structure of type|There is no structure with type' <<<"$unknown_line" \
        || fail "an unknown structure id was not refused: $unknown"

    PX=$((SX + 32)); PZ=$SZ
    say "forceload the Overworld placement area"
    ctl command "forceload add $((PX - 32)) $((PZ - 32)) $((PX + 32)) $((PZ + 32))" >/dev/null
    ctl command "difficulty peaceful" >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
    ctl wait 5

    say "vanilla control: /place structure minecraft:igloo"
    vanilla=$(ctl command "place structure minecraft:igloo $PX 100 $PZ" 2>&1 || true)
    echo "vanilla igloo reply -> $(echo "$vanilla" | chat_of)"
    grep -qi 'Generated structure\|Placed' <<<"$vanilla" \
        || fail "the vanilla structure control did not place: $vanilla"

    # The command refuses a region over 32,768 blocks, so sweep the 7x16x7
    # balloon template as four 31x30x31 boxes and concatenate the replies.
    count_in_box() { # block-id -> all fill replies
        local id=$1 out="" y0
        for y0 in 48 78 108 138; do
            out+="$(ctl command "fill $((PX - 16)) $y0 $((PZ - 16)) $((PX + 15)) $((y0 + 29)) $((PZ + 15)) minecraft:air replace minecraft:$id" | chat_of)"$'\n'
        done
        printf '%s' "$out"
    }

    say "carried structure places the air-balloon template's own blocks"
    before=$(count_in_box spruce_trapdoor)
    echo "spruce_trapdoor before: $(grep -c 'Successfully filled' <<<"$before") box(es)"
    reply=$(ctl command "place structure mostructures:air_balloon $PX 100 $PZ" 2>&1 || true)
    echo "balloon reply -> $(echo "$reply" | chat_of)"
    grep -qi 'Generated structure\|Placed' <<<"$reply" \
        || fail "the carried balloon structure did not place: $reply"
    ctl wait 10
    after=$(count_in_box spruce_trapdoor)
    echo "spruce_trapdoor after: $(grep -c 'Successfully filled' <<<"$after") box(es)"
    if [ "$SELFTEST" = 1 ]; then
        grep -q 'Successfully filled' <<<"$after" \
            && fail "SELFTEST: spruce_trapdoor is present; the inverted assertion expected none"
        echo "SELFTEST: no spruce_trapdoor (unexpected)"
    else
        grep -q 'Successfully filled' <<<"$after" \
            || fail "the carried balloon placed no spruce_trapdoor ($after)"
    fi

    planks=$(count_in_box oak_planks)
    echo "oak_planks after: $(grep -c 'Successfully filled' <<<"$planks") box(es)"
    if [ "$SELFTEST" = 1 ]; then
        grep -q 'Successfully filled' <<<"$planks" \
            && fail "SELFTEST: oak_planks is present; the inverted assertion expected none"
    else
        grep -q 'Successfully filled' <<<"$planks" \
            || fail "the carried balloon placed no oak_planks ($planks)"
    fi

    say "no worldgen problem after placement"
    LOG=$(ctl logs --lines 8000 2>/dev/null || true)
    if grep -qiE "mostructures.*(error|missing|unknown|refus)" <<<"$LOG"; then
        grep -iE "mostructures.*(error|missing|unknown|refus)" <<<"$LOG" >&2
        fail "the log has a mostructures worldgen problem"
    fi
fi

# ---------------- loot leg ----------------
# The pin does not propagate server-placed structure blocks to the client's
# chunk view, so `ctl interact` cannot reach a barrel inside the placed ship.
# Prove the ship carries a mod loot table server-side with `data get block`,
# then roll that exact table in an accessible barrel and read it with
# `ctl container <x> <y> <z>`. The assertion is the parsed stack count.
if [ "$CONTROL" != 1 ] && [ "$NO_SNOWY" != 1 ]; then
    say "placed pirate ship carries a loot table from the .hmod"
    if [ -z "$SITE" ]; then
        tq=$(ctl command "locate structure mostructures:tavern" 2>&1 || true)
        SITE=$(sed -n 's/.*is at \[\([0-9-]*\), ~, \([0-9-]*\)\].*/\1 \2/p' <<<"$(echo "$tq" | chat_of)")
    fi
    read -r SX SZ <<<"$SITE"
    LX=$((SX + 64)); LZ=$SZ
    if [ "$LOOT_ONLY" = 1 ]; then
        ctl command "forceload add $((LX-64)) $((LZ-64)) $((LX+64)) $((LZ+64))" >/dev/null
        ctl command "difficulty peaceful" >/dev/null
        ctl command "gamerule spawn_mobs false" >/dev/null
    fi
    ship=$(ctl command "place structure mostructures:pirate_ship $LX 100 $LZ" 2>&1 || true)
    echo "ship reply -> $(echo "$ship" | chat_of)"
    grep -qi 'Generated structure\|Placed' <<<"$ship" \
        || fail "the carried pirate ship did not place: $ship"
    ctl wait 20

    # Local barrel coords from ship/bottom_lower.nbt; the start piece is rigid
    # at the structure origin with pitch y+57. Try four rotations and y bands.
    TABLE=""
    FOUND=""
    for spec in "12 6 5" "14 6 12" "20 6 9" "21 6 9" "11 7 6" "13 7 7" "13 7 13" "17 7 2" "18 7 3" "20 7 8"; do
        read -r bx by bz <<<"$spec"
        for ri in 0 1 2 3; do
            case "$ri" in
                0) rx=$bx;   rz=$bz ;;
                1) rx=$((-bz)); rz=$bx ;;
                2) rx=$((-bx)); rz=$((-bz)) ;;
                3) rx=$bz;   rz=$((-bx)) ;;
            esac
            for cy in 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72; do
                dg=$(ctl command "data get block $((LX+rx)) $cy $((LZ+rz))" 2>&1 || true)
                line=$(echo "$dg" | jq -r '.chat[0] // ""' 2>/dev/null || echo "")
                if grep -q 'LootTable: "mostructures:' <<<"$line"; then
                    TABLE=$(sed -n 's/.*LootTable: "\([^"]*\)".*/\1/p' <<<"$line")
                    FOUND="$((LX+rx)) $cy $((LZ+rz))"
                    break 3
                fi
            done
        done
    done
    echo "carried container at $FOUND -> LootTable $TABLE"
    grep -q '^mostructures:' <<<"$TABLE" \
        || fail "no carried loot table in the placed pirate ship"

    say "roll $TABLE in an accessible barrel and read the parsed stack count"
    read -r PPX PPY PPZ <<<"$(ctl state | jq -r '.player.position | "\(.[0]|floor) \(.[1]|floor) \(.[2]|floor)"')"
    BX=$PPX; BY=$PPY; BZ=$((PPZ+3))
    ctl command "fill $((BX-2)) $((BY-1)) $((BZ-2)) $((BX+2)) $((BY-1)) $((BZ+2)) minecraft:stone" >/dev/null
    ctl command "fill $((BX-2)) $BY $((BZ-2)) $((BX+2)) $((BY+3)) $((BZ+2)) minecraft:air" >/dev/null
    ctl command "setblock $BX $BY $BZ barrel{LootTable:\"$TABLE\"}" | chat_of
    ctl wait 5
    ctl look-at-block "$BX" "$BY" "$BZ" north >/dev/null
    ctl interact "$BX" "$BY" "$BZ" >/dev/null
    ctl wait 5
    CONT=$(ctl container "$BX" "$BY" "$BZ" 2>&1)
    FILLED=$(jq '[.slots[] | select(. != null)] | length' <<<"$CONT" 2>/dev/null || echo 0)
    COUNT=$(jq '[.slots[] | select(. != null) | .count] | add // 0' <<<"$CONT" 2>/dev/null || echo 0)
    echo "container $BX $BY $BZ -> $FILLED filled slot(s), $COUNT items total"
    echo "container raw: $CONT"
    if [ "$SELFTEST" = 1 ]; then
        [ "$COUNT" -eq 0 ] \
            || fail "SELFTEST: $TABLE rolled $COUNT items; the inverted assertion expected 0"
        echo "SELFTEST: no loot (unexpected)"
    else
        [ "$COUNT" -gt 0 ] && [ "$FILLED" -gt 0 ] \
            || fail "carried loot table $TABLE rolled no items ($CONT)"
    fi
fi

echo "PASS: carried structures locate (incl. ice_tower via c:is_snowy), an unknown"
echo "      id is refused, carried templates place, and a carried loot table rolls"
echo "      a parsed stack count in an in-game container"
