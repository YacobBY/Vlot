#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Tekent beeld voor de spelletjes en pakt de losse plaatjes in een vel:   gereedschap/kunst/spelletjes/teken.sh poort poortspul ...
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; KUNST="$(cd "$HIER/../../../../../gereedschap/kunst" && pwd)"
WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT
export XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK"
[ $# = 0 ] || timeout 200 nice -n 10 godot --headless --path "$KUNST" --script "$HIER/tekenen.gd" -- "$@" 2>&1 | grep -vE '^(Godot Engine|$)'
python3 "$HIER/pak.py"
