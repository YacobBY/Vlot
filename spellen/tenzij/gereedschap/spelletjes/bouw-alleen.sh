#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt een webversie met alleen de spelletjes, los van het verhaal:   gereedschap/spelletjes/bouw-alleen.sh [uitvoer]      (standaard tmp/uit-spelletjes)
# Begint meteen bij de wegwijzer. Handig zolang er aan het verhaal gewerkt wordt. De motor komt uit Los (alleen lezen), de spelletjes uit spel/.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; LOS="$(readlink -f "$WORTEL/../los")"; UIT="${1:-$WORTEL/tmp/uit-spelletjes}"; W="$WORTEL/tmp/alleen"
mkdir -p "$W/spel"
rsync -a --delete --exclude .godot --exclude stem --exclude tests --exclude spelletjes --exclude 'plekken/*/' --exclude 'hoofdstuk*' --exclude '*.import' "$LOS/spel/" "$W/spel/"
mkdir -p "$W/spel/schermen"; rsync -a --delete --exclude '*.import' "$WORTEL/spel/spelletjes" "$W/spel/"; rsync -a --delete "$WORTEL/spel/schermen/spelletjes" "$W/spel/schermen/"
for m in dieren portretten; do for d in eend geit haas bever@sluis meeuw raaf raaf@emmer otter reiger reiger@sok wezel schildpad; do for e in png json; do [ ! -e "$WORTEL/spel/beeld/$m/$d.$e" ] || cp "$WORTEL/spel/beeld/$m/$d.$e" "$W/spel/beeld/$m/"; done; done; done
sed -i 's/await ga("titel")/await ga("spelletjes")/; s/func naar_titel() -> void:/func naar_titel() -> void:\n\tif naam == "spelletjes": return/' "$W/spel/hoofd.gd"
sed -i 's/^config\/name=.*/config\/name="Tenzij: de spelletjes"/' "$W/spel/project.godot"
python3 - "$W/spel/start.gd" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p).read()
s = re.sub(r'const STUKKEN: Array\[String\] = \[.*?\]\n', 'const STUKKEN: Array[String] = ["res://ui/stijl.gd", "res://hoofd.gd", "res://schermen/spelletjes/spelletjes.gd"]\n', s, flags=re.S)
open(p, 'w').write(s)
PY
ln -sfn "$WORTEL/gereedschap" "$W/gereedschap"; ln -sfn "$WORTEL/oor" "$W/oor"; ln -sfn "$WORTEL/LICENSE" "$W/LICENSE"
nice -n 10 "$W/gereedschap/spel/bouw.sh" "$UIT"
