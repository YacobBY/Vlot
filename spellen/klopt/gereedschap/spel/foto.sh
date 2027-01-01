#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's van een hoofdstukje, zonder browser en zonder videokaart:  gereedschap/spel/foto.sh <hoofdstuk> <map> [vanaf] [360x640] [tellen] [vlug 0|1] [vondst]
# (hoofdstuk 0 = alleen het beginscherm). Eerst `gereedschap/spel/lees_in.sh` als er nieuwe bestanden zijn.
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; M="$(realpath -m "$2")"; rm -rf "$M"; mkdir -p "$M" tmp
R="$(echo "${4:-360x640}" | awk -Fx '{print $1*2 "x" $2*2}')"
LIBGL_ALWAYS_SOFTWARE=1 nice -n 10 timeout 110 xvfb-run -a -s "-screen 0 1400x1700x24" godot --path spel --rendering-driver opengl3 --audio-driver Dummy --resolution "$R" --script res://tests/foto.gd -- "$1" "$M" "${3:-0}" "${4:-360x640}" "${5:-40}" "${6:-0}" ${7:-} > "$M.log" 2>&1
grep -E "SCRIPT ERROR|ERROR|WARNING: Platen|GDScript::|Regie\.|\[proef\]" "$M.log" | grep -v "gl_manager\|resources still\|Vulkan" | head -30; ls "$M" | tr '\n' ' '
