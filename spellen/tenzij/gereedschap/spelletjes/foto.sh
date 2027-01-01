#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's van een spelletje zonder browser en zonder videokaart:   gereedschap/spelletjes/foto.sh <naam> <360x640> <stap> <stap> ...      (stappen: zie foto.gd; foto's komen in tmp/foto/<naam>/)
# PROJ=<map>  een andere kopie van spel/
set -uo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; PROJ="${PROJ:-$WORTEL/spel}"; NAAM="$1"; MAAT="$2"; shift 2
UIT="$WORTEL/tmp/foto/$NAAM"; mkdir -p "$UIT"; WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT
B="${MAAT%x*}"; H="${MAAT#*x}"; K="${K:-2}"
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" LIBGL_ALWAYS_SOFTWARE=1 timeout "${FOTO_TIJD:-45}" nice -n 10 xvfb-run -a -s "-screen 0 2400x2400x24" godot --path "$PROJ" --rendering-driver opengl3 --audio-driver Dummy --resolution "$((B * K))x$((H * K))" --script "$WORTEL/gereedschap/spelletjes/foto.gd" -- "$NAAM" "$UIT" "$@" > "$WERK/log" 2>&1
code=$?
grep -vE '^(Godot Engine|OpenGL|WARNING: Could not set V-Sync|WARNING: Failed to create wd.xic|     at: (set_use_vsync|_create_xic)|\[proef\]|WARNING: (1 RID|[0-9]+ ObjectDB|Nodes with non)|   at: (_free_rids|cleanup)|ERROR: [0-9]+ RID|If you want to set size|$)' "$WERK/log" | head -${REGELS:-60}
[ $code -ne 124 ] || echo "FOTO: niet klaar op tijd"
