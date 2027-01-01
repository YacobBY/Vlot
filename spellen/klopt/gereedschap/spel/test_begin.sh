#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Kan een kind elk hoofdstukje verder spelen waar het ophield? Elk beginpunt van elk hoofdstukje, vijf tegelijk:  gereedschap/spel/test_begin.sh [hoofdstuk ...]
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; mkdir -p tmp/proef/begin
een() { timeout 40 nice -n 5 godot --headless --path spel --script res://tests/speel.gd -- doet $1 $2 > tmp/proef/begin/$1-$2.log 2>&1; if [ $? = 0 ] && ! grep -qE "SCRIPT ERROR|bestaat niet" tmp/proef/begin/$1-$2.log; then echo "goed  $1 vanaf $2"; else echo "FOUT  $1 vanaf $2"; grep -E -A2 "SCRIPT ERROR|VAST|bestaat niet" tmp/proef/begin/$1-$2.log | head -6; fi; }
export -f een
for n in ${@:-$(seq 1 15)}; do a=$(grep -m1 "var delen" spel/verhaal/hoofdstuk$n.gd | grep -o "," | wc -l); a=$((a + 1)); for i in $(seq 1 $((a - 1))); do echo "$n $i"; done; done | xargs -P 5 -L 1 bash -c 'een $0 $1'
