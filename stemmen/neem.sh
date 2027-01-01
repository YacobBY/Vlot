#!/usr/bin/env bash
# neem.sh <spel> "<regel uit het menu>": neemt de gekozen stemmen over en spreekt al hun zinnen in. Voorbeeld:
#   stemmen/neem.sh hup "Stemmen voor Hup: krul = Krul 2; haas = Haas 1; mier = Mier 3"
# Later nieuwe zinnen erbij in het spel? Nog eens draaien met "" als regel: hij doet alleen wat er nog niet is.
# OVER=hup,nat ervoor: die zinnen nog eens, met veel meer pogingen; de beste van alles wint.
# Eerst de zinnen (neem.py), dan de stukjes en losse woorden uit spel/stem/brokken.json (brok.py), dan een echt hikje in plaats van het woord waar «, hik,» staat (hik.py), dan de vlugge zinnen.
. "$(dirname "${BASH_SOURCE[0]}")/basis.sh"; set -e; M=$T/neem-$1-$(date +%m%d%H%M%S)
[ -z "$2" ] || $PY stemmen/neem.py keuze "$2"
for deel in neem brok; do
  m=$M-$deel; mkdir -p $m; $PY stemmen/$deel.py plan $1 $m/plan.json; [ "$(head -c 2 $m/plan.json)" = "[]" ] && { rm -r $m; continue; }
  flock $SLOT $HUMANENESS/venv/bin/python stemmen/motor.py $m/plan.json $m > $m/motor.log 2>&1 || { tail -3 $m/motor.log; exit 1; }
  flock $SLOT env HF_HOME=$A/foneem/hf HF_HUB_OFFLINE=1 LD_LIBRARY_PATH=$OORPAD $PY stemmen/oor.py $m 2>&1 | grep nageluisterd
  $PY stemmen/$deel.py zet $1 $m $([ "$deel" = neem ] && [ -n "$OVER" ] && ls -d $T/neem-$1-*-neem | grep -v "$(basename $m)")
done
env HF_HOME=$A/foneem/hf HF_HUB_OFFLINE=1 $PY stemmen/hik.py $1 2>&1 | grep -i hik; $PY stemmen/neem.py vlug $1; echo "klaar: $1"
