#!/usr/bin/env bash
# alles2.sh: maakt de vier keuzemenu's af, ook als er niemand kijkt: de bedachte stemmen naluisteren en kiezen, de zinnen zeggen, naluisteren, menu's; daarna een ronde met meer opnamen van wat nog zwak is.
# Elke stap die al af is slaat hij over, dus na een onderbreking gaat hij verder waar hij was. Twee tegelijk kan niet: de tweede wacht, en heeft dan niets meer te doen. Klaar = tmp/stemmen/KLAAR bestaat. Logboek: tmp/stemmen/alles.log
#   systemd-run --user --unit stemmen --collect -p RuntimeMaxSec=10800 --working-directory=$PWD bash -c "stemmen/alles2.sh >> tmp/stemmen/alles.log 2>&1"
. "$(dirname "${BASH_SOURCE[0]}")/basis.sh"; exec 9> $T/alles.slot; flock 9
[ -f $T/KLAAR ] && { meld "was al klaar"; exit 0; }
motor d2; oor h2 d2; kies menu hup h1 h2
for s in klopt bron; do kies anker $s b1 d2; done; [ -f $T/d3/luister.json ] && kies anker tenzij d2 d3 || kies anker tenzij d2; kies anker hup t0 b1 d1 d2; kies zwak hup h1 h2
if [ ! -f $T/n3/plan.json ]; then mkdir -p $T/n3; N_R=1 N=4 $PY stemmen/plan.py zeg $T/n3a.json 1 klopt tenzij bron; N_R=2 N=6 $PY stemmen/plan.py zeg $T/n3b.json 3 $(cat $T/zwak-hup.txt); $PY -c "import json,sys; json.dump(sum((json.load(open(p)) for p in sys.argv[2:]), []), open(sys.argv[1], 'w'), ensure_ascii=False)" $T/n3/plan.half $T/n3a.json $T/n3b.json && mv $T/n3/plan.half $T/n3/plan.json; fi
motor n3; oor n3; for s in klopt tenzij bron; do kies menu $s n3; done; kies menu hup h1 h2 n3
# twee stemmen die niet klonken zoals ze beschreven zijn: opnieuw bedacht
if [ ! -f $T/d3/plan.json ]; then mkdir -p $T/d3; $PY stemmen/plan.py bedenk $T/d3/plan.half 31 42 puntkomma-3 otter-2 && mv $T/d3/plan.half $T/d3/plan.json; fi
motor d3; oor d3; kies anker tenzij d2 d3; kies zwak tenzij n3
if [ ! -f $T/r3/plan.json ]; then mkdir -p $T/r3; N_R=3 N=8 $PY stemmen/plan.py zeg $T/r3/plan.half 4 $(cat $T/zwak-{hup,klopt,tenzij,bron}.txt) && mv $T/r3/plan.half $T/r3/plan.json; fi
motor r3; oor r3; for s in klopt tenzij bron; do kies menu $s n3 r3; done; kies menu hup h1 h2 n3 r3
n=0; for s in hup klopt tenzij bron; do [ -f stemmen/keuze-$s.html ] && n=$((n+1)); done; [ $n = 4 ] || fout "er zijn maar $n van de 4 menu's"
touch $T/KLAAR; meld "alles klaar: 4 menu's"
