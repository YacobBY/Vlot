#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's van een spelletje zonder browser, in een eigen kopie van spel/ (tmp/sp/werk), zodat niemand last van elkaar heeft:
#   foto.sh kopie                       de kopie bijwerken en inlezen
#   foto.sh <scene> <maat> <stappen>    bijvoorbeeld: foto.sh schrappen 720x1280 wacht:1 foto:a
set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; BRON="$(cd "$HIER/../../.." && pwd)"; W="$BRON/tmp/sp/werk"; mkdir -p "$W" "$BRON/tmp/sp/foto"
export XDG_DATA_HOME="$W/xdg" XDG_CONFIG_HOME="$W/xdg" XDG_CACHE_HOME="$W/xdg" LIBGL_ALWAYS_SOFTWARE=1
if [ "$1" = kopie ]; then
  rsync -a --delete --exclude .godot --exclude '*.import' --exclude '*.uid' "$BRON/spel/" "$W/spel/"
  timeout 170 nice -n 10 godot --headless --path "$W/spel" --import 2>&1 | grep -E "ERROR|Error" -A3 | grep -v "^--" | head -${2:-20}; exit 0
fi
if [ "$1" = reken ]; then timeout 100 nice -n 10 godot --headless --path "$W/spel" --script "$HIER/$2" -- "${@:3}" 2>&1 | grep -vE "^(Godot Engine|$)" | head -60; exit 0; fi
if [ "$1" = vel ]; then timeout 100 nice -n 10 xvfb-run -a -s "-screen 0 2000x2400x24" godot --path "$W/spel" --resolution 1060x1520 --audio-driver Dummy --rendering-driver opengl3 --script "$HIER/$2" -- vel "$BRON/tmp/sp/foto/$3.png" "${@:4}" 2>&1 | grep -E "ERROR|at:|GEEN" | head -20; exit 0; fi
S="$1"; M="$2"; shift 2
case "$S" in spelletjes) P="res://schermen/spelletjes/spelletjes.gd";; *) P="res://spelletjes/$S/$S.tscn";; esac
timeout 120 nice -n 10 xvfb-run -a -s "-screen 0 2000x2400x24" godot --path "$W/spel" --resolution "$M" --audio-driver Dummy --rendering-driver opengl3 --script "$HIER/proef.gd" -- "$P" "$M" "$BRON/tmp/sp/foto" "$@" 2>&1 | grep -vE "^(Godot Engine|OpenGL API|$)|MESA|libEGL" | head -40
