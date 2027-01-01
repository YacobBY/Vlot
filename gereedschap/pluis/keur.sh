#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Kijkt alle lijven met alle koppen na (8008 beeldjes, een halve minuut), en of het recept nog klopt. Eindigt met GOED, of met wat er mis is. Zie LEESMIJ.md.
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT
GODOT="${GODOT:-godot}"
timeout 20 "$GODOT" --headless --path "$HIER" --check-only --script res://pluis.gd >"$WERK/code" 2>&1
if grep -qE 'Parse Error|SCRIPT ERROR' "$WERK/code"; then grep -A1 -E 'Parse Error|SCRIPT ERROR' "$WERK/code" | head -20; echo "FOUT: de code klopt niet"; exit 1; fi
DELEN=8
for ((d = 0; d < DELEN; d++)); do nice -n 12 timeout 120 "$GODOT" --headless --path "$HIER" --script res://keur.gd -- "$d" "$DELEN" >"$WERK/deel$d" 2>&1 & done
timeout 60 "$GODOT" --headless --path "$HIER" --script res://toets.gd >"$WERK/toets" 2>&1 &
wait
fout=0
grep -h '^MIS' "$WERK"/deel? "$WERK/toets" | sort && fout=1
grep -h 'SCRIPT ERROR' "$WERK"/deel? "$WERK/toets" | sort -u | head -5 | grep . && fout=1
[ "$(grep -lh '^KLAAR' "$WERK"/deel? "$WERK/toets" | wc -l)" = $((DELEN + 1)) ] || { echo "niet alles kwam klaar"; fout=1; }
[ $fout = 0 ] && echo "GOED: $(grep -h '^KLAAR' "$WERK"/deel? | awk '{n += $2} END {print n}') beeldjes nagekeken, en het recept klopt"
exit $fout
