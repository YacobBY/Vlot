#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zitten er fouten in de scripts van de spelletjes?   gereedschap/spelletjes/lees.sh      (een tel)     PROJ=<map> een andere kopie van spel/
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; PROJ="${PROJ:-$WORTEL/spel}"
timeout 40 godot --headless --path "$PROJ" --script "$WORTEL/gereedschap/spelletjes/lees.gd" 2>&1 | grep -A1 -E 'Parse Error|Compile Error|GELEZEN|SCRIPT ERROR' | grep -vE '^--|GDScript backtrace' | awk '!z[$0]++' | head -${REGELS:-24}
