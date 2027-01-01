#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Tekent de kaart van de rivier opnieuw en zet hem klaar voor het startblad.
#   startblad/maak/bak.sh                  alles (een halve minuut)
#   startblad/maak/bak.sh staand liggend   alleen die delen: staand, liggend, leven
# De tekening zelf staat in gereedschap/kunst/onderdelen/rivier*.gd. Nodig: Godot 4.7.2 en Python met Pillow en fontTools.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
KLAD="$WORTEL/tmp/rivier/bak"
mkdir -p "$KLAD"
DELEN=("$@"); [ ${#DELEN[@]} -gt 0 ] || DELEN=(staand liggend leven)
P=()
for d in "${DELEN[@]}"; do RIVIER="$d" BAK_UIT="$KLAD" nice -n 10 "$WORTEL/gereedschap/kunst/bak.sh" rivier & P+=($!); done
for p in "${P[@]}"; do wait "$p"; done
nice -n 10 python3 "$WORTEL/startblad/maak/inpakken.py" "$KLAD" "$WORTEL/startblad" "${DELEN[@]}"
