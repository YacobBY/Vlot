#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Echte tikken door het hele venster, op een onzichtbaar scherm van 360 x 640 (spel/tests/tik.gd).
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
LIBGL_ALWAYS_SOFTWARE=1 nice -n 3 timeout 100 xvfb-run -a -s "-screen 0 1400x1400x24" godot --path spel --rendering-driver opengl3 --audio-driver Dummy --script res://tests/tik.gd > tmp/tik.log 2>&1; c=$?
grep -E "^goed|^MIS|TIK|maat|SCRIPT ERROR|res://" tmp/tik.log | cut -c1-200; exit $c
