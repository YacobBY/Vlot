#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet alles om het spel heen op zijn plaats, na de export van Godot (bouw.sh roept hem):   gereedschap/spel/pagina.sh <uitvoer>
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; SPEL="$WORTEL/spel"; UIT="$(cd "${1:?geef de map met de export}" && pwd)"
grep -q los-schil "$UIT/index.html" || { echo "PAGINA FOUT: index.html is niet onze schil (spel/web/shell.html)"; exit 1; }
rm -f "$UIT/index.png"
cp "$SPEL"/web/{brug,nep-oor,waker,toestel}.js "$SPEL/web/manifest.json" "$SPEL"/web/icoon-*.png "$UIT/"
cp "$SPEL/letters/Nunito-Bold.ttf" "$UIT/Knopletter.ttf"; cp "$SPEL/letters/Leesletter-Regular.ttf" "$UIT/Leesletter.ttf"
mkdir -p "$UIT/licenties"; cp "$WORTEL/LICENSE" "$UIT/licenties/Los-GPL-3.0.txt"; cp "$WORTEL/gereedschap/godot/LICENTIE-Godot.txt" "$UIT/licenties/Godot-MIT.txt"; cp "$WORTEL/gereedschap/godot/LICENTIES-in-Godot.txt" "$UIT/licenties/in-Godot.txt"
cp "$SPEL"/letters/OFL-*.txt "$UIT/licenties/"
"$WORTEL/oor/zet-klaar.sh" "$UIT/oor"; cp "$UIT/oor/BRON.txt" "$UIT/licenties/oor.txt"

# elk bestand krijgt een merk van zijn inhoud, in bestanden.js en sw.js: zo haalt een toestel alleen op wat het nog niet heeft
python3 - "$UIT" "$SPEL/web/sw.js" <<'PY'
import gzip, hashlib, json, os, sys
uit, sw = sys.argv[1:]
lees = lambda n: open(os.path.join(uit, n), 'rb').read()
merk = lambda n: hashlib.sha256(lees(n)).hexdigest()[:12]
groot = {n: merk(n) for n in ('index.wasm', 'index.pck')}
open(os.path.join(uit, 'bestanden.js'), 'w').write('// Gemaakt door gereedschap/spel/pagina.sh\nexport const GROOT = %s;\n' % json.dumps(groot))
alles = sorted(os.path.relpath(os.path.join(m, n), uit).replace(os.sep, '/') for m, _, namen in os.walk(uit) for n in namen)
klein = {n: merk(n) for n in alles if n not in groot and n != 'sw.js' and not n.startswith('licenties/') and not (n.startswith('oor/') and len(lees(n)) > 400000)}
bron = open(sw).read()
for naam, l in (('KLEIN', klein), ('GROOT', groot)):
    plek = '/*%s*/{}' % naam; assert bron.count(plek) == 1, plek
    bron = bron.replace(plek, json.dumps(l))
open(os.path.join(uit, 'sw.js'), 'w').write(bron)
print('eerste bezoek: %.1f MB, en het oor %.1f MB' % (sum(len(gzip.compress(lees(n), 6)) for n in [*groot, *klein]) / 1e6, sum(len(lees(n)) for n in alles if n.startswith('oor/') and n not in klein and not n.startswith('oor/lib')) / 1e6))
PY
