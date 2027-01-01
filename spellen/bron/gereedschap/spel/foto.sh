#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's zonder browser:  gereedschap/spel/foto.sh 360x640 tmp/foto/x krant      (zie spel/tests/foto.gd)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; mkdir -p "$2"; M="$1"; U="$(cd "$2" && pwd)"; shift 2
LIBGL_ALWAYS_SOFTWARE=1 nice -n 5 timeout "${DUUR:-70}" xvfb-run -a -s "-screen 0 2400x2400x24" godot --path spel --rendering-driver opengl3 --audio-driver Dummy --script res://tests/foto.gd -- "$M" "$U" "$@" > tmp/foto.log 2>&1 || true
grep -E "SCRIPT ERROR|res://.*gd:|Parse Error" tmp/foto.log | head -12 || true
ls "$U" | wc -l
