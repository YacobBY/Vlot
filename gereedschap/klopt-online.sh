#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Geeft de site precies wat er gemaakt is?   gereedschap/klopt-online.sh <map> <adres>      acht bestanden tegelijk, tot ze allemaal kloppen (hoogstens tien minuten)
cd "${1:?map}" && WEB="${2:?adres}"; export WEB
een() { curl -s "$WEB/$1?x=$RANDOM$RANDOM" | cmp -s - "$1" || echo "$1"; }; export -f een
for i in $(seq 1 40); do MIS=$(find . -type f -not -path './.git/*' -not -name '.*' -printf '%P\n' | xargs -P 8 -I{} bash -c 'een "$1"' _ {}); [ -z "$MIS" ] && { echo "ONLINE GOED: $WEB/"; exit 0; }; sleep 15; done
echo "ONLINE FOUT, de site geeft iets anders voor:" $(echo "$MIS" | head -5); exit 1
