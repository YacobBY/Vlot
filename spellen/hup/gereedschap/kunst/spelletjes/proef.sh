#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Speelt de spelletjes zonder beeld, naast elkaar (ongeveer een halve minuut):  gereedschap/kunst/spelletjes/proef.sh [map van het spel]
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; SPEL="$(realpath "${1:-$HIER/../../../spel}")"; f=0; P=()
een() { local u; u=$(timeout 55 nice -n 10 godot --headless --path "$SPEL" --audio-driver Dummy --script "$HIER/proef.gd" -- "$1" 2>&1); local c=$?; echo "$u" | grep -E "^(goed|FOUT) "; if echo "$u" | grep -qE "SCRIPT ERROR|Parse Error"; then echo "$u" | grep -E -A2 "SCRIPT ERROR|Parse Error" | head -6; c=1; fi; [ $c = 0 ] || echo "FOUT $1 (code $c)"; return $c; }
for n in stapstenen waslijn plakspoor put aftellen; do een $n & P+=($!); done
for p in "${P[@]}"; do wait "$p" || f=1; done; [ $f = 0 ] && echo "ALLES GOED"; exit $f
