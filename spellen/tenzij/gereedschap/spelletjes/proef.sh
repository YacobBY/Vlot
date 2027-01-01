#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven van de spelletjes, naast elkaar en zonder beeld:   gereedschap/spelletjes/proef.sh [vaart mits raaf dubbelzin wensen tik terug]      PROJ=<map> een andere kopie van spel/
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; PROJ="${PROJ:-$WORTEL/spel}"; WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT; f=0
draai() { XDG_DATA_HOME="$WERK/$1" XDG_CONFIG_HOME="$WERK/$1" timeout 55 nice -n 10 godot --headless --path "$PROJ" --script "$WORTEL/gereedschap/spelletjes/proef.gd" -- "$1" > "$WERK/$1.log" 2>&1; echo $? > "$WERK/$1.code"; }
W=("$@"); [ $# -gt 0 ] || W=(vaart mits raaf dubbelzin wensen tik terug)
for ((i = 0; i < ${#W[@]}; i += 2)); do for w in "${W[@]:i:2}"; do draai "$w" & done; wait; done
for w in "${W[@]}"; do
	grep -vE '^(Godot Engine|$)|\[proef\]|RID|leaked|at: (cleanup|_free|clear)|resources still' "$WERK/$w.log" | head -40
	if [ "$(cat "$WERK/$w.code")" != 0 ] || grep -qE 'SCRIPT ERROR|Parse Error' "$WERK/$w.log"; then echo "FOUT  $w"; f=1; else echo "goed  $w"; fi
done; exit $f
