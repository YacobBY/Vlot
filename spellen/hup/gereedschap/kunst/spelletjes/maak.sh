#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt het beeld van de spelletjes van Hup opnieuw (een paar tellen):  gereedschap/kunst/spelletjes/maak.sh [geluid]     met "geluid" ook de woorden en de geluidjes
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../../.."; LOS="$(realpath ../los)"
godot --headless --path gereedschap/kunst/spelletjes --script res://dingen.gd -- "$LOS/spel/beeld/gemeen.png" "$LOS/spel/beeld/gemeen.json" "$PWD/spel/spelletjes/beeld" 2>&1 | grep -v '^$\|Godot Engine' || true
python3 gereedschap/kunst/spelletjes/dieren.py; python3 gereedschap/kunst/spelletjes/tuin.py
if [ "${1:-}" = geluid ]; then python3 gereedschap/kunst/spelletjes/geluid.py; fi
