#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Foto's van het spel zonder te bouwen, in een onzichtbaar venster en zonder videokaart:   gereedschap/spel/foto.sh <map> <360x640[@2]> <opdracht> ...     (opdrachten: spel/tests/foto.gd)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; U="$1"; M="${2%@*}"; S="${2#*@}"; [ "$S" = "$2" ] && S=2; shift 2; mkdir -p "$U"; U="$(cd "$U" && pwd)"
B=$((${M%x*} * S)); H=$((${M#*x} * S)); W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
export DBUS_SESSION_BUS_ADDRESS=unix:path=/nergens LIBGL_ALWAYS_SOFTWARE=1 __GLX_VENDOR_LIBRARY_NAME=mesa GALLIUM_DRIVER=llvmpipe LP_NUM_THREADS=4 XDG_DATA_HOME="$W"
nice -n 10 timeout 58 xvfb-run -a -s "-screen 0 ${B}x${H}x24" godot --path spel --rendering-driver opengl3 --audio-driver Dummy --resolution "${B}x${H}" --script res://tests/foto.gd -- "$U" "$@" 2>&1 | grep -vE "^(Godot Engine|OpenGL|$)|MESA|XDG|leaked|still in use|cleanup|clear \(core" | grep -E "FOTO|WAAR|ERROR|at: |{" | head -30 || true
