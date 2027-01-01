#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven, twee tegelijk:  gereedschap/spel/test.sh        ongeveer een halve minuut
#   scripts       elk script laadt zonder fout          zinnen     elke zin die een hoofdstukje laat zeggen bestaat
#   doet stil hardop     elk hoofdstukje van begin tot eind: het kind doet wat er gevraagd wordt, wacht steeds op de hint, of leest de stroken hardop voor
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; L=tmp/proef; mkdir -p $L
[ -d spel/.godot ] || timeout 100 godot --headless --path spel --import > $L/import.log 2>&1
python3 gereedschap/tekst/keur.py || F=1
draai() { local n="$1"; shift; nice -n 5 timeout 55 godot --headless --path spel "$@" > $L/$n.log 2>&1; local c=$?; if grep -qE 'SCRIPT ERROR|Parse Error|bestaat niet' $L/$n.log; then c=1; fi; [ $c = 0 ] && echo "goed  $n" || { echo "FOUT  $n"; grep -E -A2 'SCRIPT ERROR|VAST|bestaat niet' $L/$n.log | head -14; }; return $c; }
export -f draai; export L
{ echo "scripts --script res://tests/lees_alles.gd"; for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+"); do for h in doet stil hardop; do echo "$h-$n --script res://tests/speel.gd -- $h $n"; done; done; } | xargs -P 2 -I{} bash -c 'draai {}' || F=1
[ "${F:-0}" = 0 ] && echo "ALLES GOED" || { echo "ER IS IETS MIS"; exit 1; }
