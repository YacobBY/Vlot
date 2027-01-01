#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Leest nieuwe plaatjes, geluiden en klassen in, en laadt elk script een keer: elke fout staat er meteen.   gereedschap/spel/lees_in.sh
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; mkdir -p tmp
nice -n 5 timeout 90 godot --headless --path spel --import > tmp/import.log 2>&1
nice -n 5 timeout 40 godot --headless --path spel --script res://tests/lees_alles.gd > tmp/lees.log 2>&1
grep -hE -A2 "SCRIPT ERROR|Parse Error|^ERROR" tmp/import.log tmp/lees.log | grep -v "^--" | head -${1:-24}; echo ingelezen
