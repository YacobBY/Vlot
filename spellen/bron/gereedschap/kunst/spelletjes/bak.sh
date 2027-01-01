#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Het beeld van de vier spelletjes:  bak.sh spul | bak.sh breed <naam> | bak.sh vel      (vel = alles samenvoegen naar spel/spelletjes/beeld)
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; BRON="$(cd "$HIER/../../.." && pwd)"; KUNST="$(cd "$BRON/../../gereedschap/kunst" && pwd)"
UIT="$BRON/tmp/kunst"; mkdir -p "$UIT"
if [ "$1" = vel ]; then exec python3 "$HIER/vel.py"; fi
X="$(mktemp -d)"; trap 'rm -rf "$X"' EXIT; export XDG_DATA_HOME="$X" XDG_CONFIG_HOME="$X" XDG_CACHE_HOME="$X"
timeout 170 nice -n 10 godot --headless --path "$KUNST" --script "$HIER/bak.gd" -- "$1" "$UIT" "${2:-}" 2>&1 | grep -vE '^(Godot Engine|$)' | head -40
