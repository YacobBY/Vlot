#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's van een spelletje, zonder scherm (Xvfb) en zonder videokaart:  foto.sh <breed>x<hoog> <spel|menu> <uitmap> <opdrachten...>     (opdrachten: zie foto.gd)
#   foto.sh 540x960 waslijn tmp/foto/was Wbezig=false "Vrijmt>lijn" w0.5 f01        telefoon van 360 x 640; 540x1170 = 360 x 780
#   BREED=480 foto.sh 720x960 put tmp/foto/put w1 f01                                tablet
#   SPEL=<map> foto.sh ...                                                           een andere kopie van spel/
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; M=$1; S=$2; mkdir -p "$3"; U="$(realpath "$3")"; shift 3
export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe LP_NUM_THREADS=4
timeout 100 nice -n 10 xvfb-run -a -s "-screen 0 1600x1700x24" godot --path "${SPEL:-$HIER/../../../spel}" --audio-driver Dummy --rendering-driver opengl3 --resolution "$M" --script "$HIER/foto.gd" -- "$S" "$U" "$@" 2>&1 | grep -vE '^$|Godot Engine|OpenGL API|V-Sync|set_use_vsync|leaked at exit|resources still in use|at: (cleanup|clear)'
