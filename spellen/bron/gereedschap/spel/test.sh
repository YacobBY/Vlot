#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven, naast elkaar:  gereedschap/spel/test.sh
#   vinger    knippen, slepen, plakken en drukken met echte vingerbewegingen
#   draad     het prikbord: een paar uit de tabel geeft een vraag, een andere tegenspraak een leeg kaartje, en de rest valt slap
#   scripts   elk script laadt zonder fout          stad   het rekenwerk: de koppen van de schrijver, en 6000 willekeurige
#   stad2     hetzelfde voor verhaal 2: wat de twee broers en de stad met een kop doen
#   stad3     en voor verhaal 3: waar de stad heen gaat omdat het in de krant staat
#   echt      elk hoofdstuk met alle beweging, zoals een kind het ziet
#   hervat    elk hoofdstuk, en bij elk deel houdt het kind op en komt terug met de knop verder: het gaat bij dat deel verder, en komt uit
#   eng eerlijk leeg stil     elk hoofdstuk van begin tot eind: een enge kop, een eerlijke, een lege krant, en een kind dat bijna niets doet
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; L=tmp/proef; mkdir -p $L
[ -d spel/.godot ] || timeout 100 godot --headless --path spel --import > $L/import.log 2>&1
draai() { local n="$1"; shift; timeout 100 godot --headless --path spel "$@" > $L/$n.log 2>&1; local c=$?; if grep -qE 'SCRIPT ERROR|Parse Error' $L/$n.log; then c=1; fi; [ $c = 0 ] && echo "goed  $n" || { echo "FOUT  $n"; grep -E -A2 'SCRIPT ERROR|MIS |VAST' $L/$n.log | head -14; }; return $c; }
P=(); draai draad --script res://tests/draad.gd & P+=($!); draai karig --script res://tests/karig.gd & P+=($!); draai terug --script res://tests/terug.gd & P+=($!); draai vinger --script res://tests/vinger.gd & P+=($!); draai scripts --script res://tests/lees_alles.gd & P+=($!); draai stad --script res://tests/stad.gd & P+=($!); draai stad2 --script res://tests/stad2.gd & P+=($!); draai stad3 --script res://tests/stad3.gd & P+=($!)
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+\.gd" | grep -oE "[0-9]+"); do for h in eng eerlijk leeg stil; do draai "$h-$n" --script res://tests/speel.gd -- $n $h & P+=($!); done; wait "${P[@]: -4}"; done
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+\.gd" | grep -oE "[0-9]+"); do draai "echt-$n" --script res://tests/speel.gd -- $n eng echt & P+=($!); done
for n in $(seq 1 15); do draai "hervat-$n" --script res://tests/speel.gd -- $n eng hervat & P+=($!); [ $((n % 5)) = 0 ] && wait "${P[@]: -5}"; done
draai "hervat-10-pers" --script res://tests/speel.gd -- 10 eerlijk hervat & P+=($!)
f=0; for p in "${P[@]}"; do wait "$p" || f=1; done; [ $f = 0 ] && echo "ALLES GOED" || echo "ER IS IETS MIS"; exit $f
