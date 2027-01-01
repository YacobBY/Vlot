#!/bin/sh
# twee tegelijk, elk de helft; zonder namen: alles waar een omschrijving bij staat
cd "$(dirname "$0")"; P=${OREN_PYTHON:-python3}; T=$(mktemp -d); [ $# -gt 0 ] || set -- $(python3 -c "import json;print(*[k for k in json.load(open('oren.json')) if k[0]!='_'])")
A=""; B=""; for n in "$@"; do if [ "${#A}" -le "${#B}" ]; then A="$A $n"; else B="$B $n"; fi; done
nice -n 10 $P -B oren.py $A > $T/a 2>&1 & [ -n "$B" ] && nice -n 10 $P -B oren.py $B > $T/b 2>&1; wait; cat $T/a $T/b 2>/dev/null | cut -c1-${BREED:-330}; rm -r $T
