#!/usr/bin/env bash
# speelhoek.sh [alleen namen …]: bouwt elk spel en zet ze met het startblad bij elkaar in tmp/speel/, om thuis te proberen. Niets gaat online.
#   Openen:  node spellen/hup/gereedschap/spel/serveer.js tmp/speel 8700      dan http://localhost:8700/      (met --lan erachter ook op een telefoon of tablet in huis)
# Lukt een bouw niet, dan blijft de vorige van dat spel staan.
cd "$(dirname "${BASH_SOURCE[0]}")/.."; S=$PWD/tmp/speel; mkdir -p $S; LOS=${LOS:-$(readlink -f spellen/los)}
bouw() { n=$1; d=$2; [ -x "$d/gereedschap/spel/bouw.sh" ] || return; if (cd "$d" && nice -n 10 gereedschap/spel/bouw.sh "$S/.$n" release > "$S/.$n.log" 2>&1 || nice -n 10 gereedschap/spel/bouw.sh "$S/.$n" > "$S/.$n.log" 2>&1) && [ -f "$S/.$n/index.html" ]; then rm -rf "$S/$n"; mv "$S/.$n" "$S/$n"; echo "goed  $n"; else echo "FOUT  $n: $(tail -1 "$S/.$n.log" | cut -c1-140)"; fi; }
export -f bouw; export S
printf '%s\n' "los $LOS" "hup $PWD/spellen/hup" "klopt $PWD/spellen/klopt" "tenzij $PWD/spellen/tenzij" "bron $PWD/spellen/bron" | { if [ $# -gt 0 ]; then grep -E "^($(IFS='|'; echo "$*")) "; else cat; fi; } | xargs -P 3 -L 1 bash -c 'bouw "$0" "$1"'
rsync -a --delete --exclude maak --exclude '*.md' startblad/ $S/.start/; cp -r $S/.start/. $S/
python3 - "$S" <<'P'
import json, os, re, sys
S = sys.argv[1]; p = S + '/plaatsen.json'; d = json.load(open(p)); h = open(S + '/index.html').read()
for q in d['plaatsen']:
    if os.path.exists(f"{S}/{q['id']}/index.html"): oud = q['adres']; q.update(adres=q['id'] + '/', klaar='ja'); h = h.replace(oud, q['adres']) if oud else h
json.dump(d, open(p, 'w'), ensure_ascii=False, indent=1); open(S + '/index.html', 'w').write(h); print('startblad:', ', '.join(q['id'] for q in d['plaatsen'] if q['klaar'] == 'ja'))
P
