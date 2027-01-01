#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven van Hup:  gereedschap/spel/test.sh [hoofdstuk]        TEGELIJK=2 = minder naast elkaar (gewoon zes)
#   scripts             elk script laadt zonder fout (de spelletjes zijn van een ander: daar zegt hij het alleen van)
#   bollen              doen de bollen wat een vinger verwacht: kleven, omdraaien, lostrekken, erlangs, een tikje, en Haas met een en met twee vingers
#   goed anders stil    elk hoofdstukje van begin tot eind: het kind plakt meteen het goede, plakt eerst elke andere volgorde, of doet lang niets
#   weg                 het kind tikt op allerlei momenten op het huisje: wat nog liep moet stil ophouden
# Los te draaien: tests/kluns.gd (wild trekken met twee vingers), tests/harmonica.gd (foto's van alleen de bollen), tests/mondjes.gd (tekent beeld/mondjes.png opnieuw)
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; L=tmp/proef; mkdir -p $L/spel; rsync -a --delete --exclude .godot spel/ $L/spel/
nice -n 10 timeout 100 godot --headless --path $L/spel --import > $L/import.log 2>&1
draai() { local n="$1"; shift; timeout 50 nice -n 10 godot --headless --path $L/spel "$@" > $L/$n.log 2>&1; local c=$?; if grep -E -A1 'SCRIPT ERROR|Parse Error' $L/$n.log | grep -vE 'spelletjes|^--' | grep -q 'at:'; then c=1; fi; [ $c = 0 ] && echo "goed  $n" || { echo "FOUT  $n"; grep -E -A2 'SCRIPT ERROR|VAST' $L/$n.log | head -14; }; return $c; }
f=0; W=("scripts --script res://tests/lees_alles.gd" "bollen --script res://tests/bollen.gd"); for n in ${1:-$(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+")}; do [ "$n" = 0 ] && { W+=("weg-0 --script res://tests/weg.gd -- 0 snel"); continue; }      # het losse spelen heeft geen eind
for h in goed anders stil; do W+=("$h-$n --script res://tests/speel.gd -- $h $n"); done; W+=("weg-$n --script res://tests/weg.gd -- $n snel"); done
T="${TEGELIJK:-6}"; P=(); for w in "${W[@]}"; do while [ "$(jobs -rp | wc -l)" -ge "$T" ]; do sleep 0.1; done; draai $w & P+=($!); done; for p in "${P[@]}"; do wait "$p" || f=1; done
[ $f = 0 ] && echo "ALLES GOED" || echo "ER IS IETS MIS"; exit $f
