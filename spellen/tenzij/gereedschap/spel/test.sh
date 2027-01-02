#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven, naast elkaar:  gereedschap/spel/test.sh        ongeveer een halve minuut
#   scripts   elk script laadt
#   regels    de regelmachine: elke regel heeft minstens drie uitwegen, en elk strookje geldt echt
#   1 2 ...   elk hoofdstukje van begin tot eind, met een kind dat leest en doet; traag = het kind doet eerst lang niets, en dan iets anders
#   90        de vrije straat: bij elk bord twee gaten
#   hervat    het kind houdt bij het derde deel op, en drukt op Verder: het gaat daar verder, en komt uit
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; L=tmp/proef; mkdir -p $L
export DBUS_SESSION_BUS_ADDRESS=unix:path=/nergens      # Godot luistert anders in een eigen draad naar het bureaublad, en struikelt daar op een drukke computer wel eens over
[ -d spel/.godot ] || timeout 100 godot --headless --path spel --import > $L/import.log 2>&1
draai() { local n="$1"; shift; nice -n 10 timeout 50 godot --headless --path spel "$@" > $L/$n.log 2>&1; local c=$?; if grep -qE 'SCRIPT ERROR|Parse Error' $L/$n.log; then c=1; fi; [ $c = 0 ] && echo "goed  $n" || { echo "FOUT  $n"; grep -E -A3 'SCRIPT ERROR|MIS |VAST' $L/$n.log | head -14; }; return $c; }
P=(); draai scripts --script res://tests/lees_alles.gd & P+=($!); draai regels --script res://tests/regels.gd & P+=($!)
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+") 90; do draai "h$n" --script res://tests/speel.gd -- $n & P+=($!); done
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+"); do draai "h$n-traag" --script res://tests/speel.gd -- $n traag & P+=($!); done
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+"); do draai "h$n-hervat" --script res://tests/speel.gd -- $n hervat 2 9 & P+=($!); done
f=0; for p in "${P[@]}"; do wait "$p" || f=1; done; [ $f = 0 ] && echo "ALLES GOED" || echo "ER IS IETS MIS"; exit $f
