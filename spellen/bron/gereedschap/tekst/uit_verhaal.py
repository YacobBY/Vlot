# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt alles wat een kind leest en hoort uit het verhaal, woord voor woord:  python3 gereedschap/tekst/uit_verhaal.py
   verhalen/uitgeschreven/bron-1.md  ->  spel/verhaal/stukken.json (de blokken met `lees`) en spel/verhaal/zinnen.json (het JSON-blok onderaan, met de paar zinnen van de bouwer erbij)"""
import json, os, re
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = HIER + '/../../spel/verhaal/'
t = open(HIER + '/../../../../verhalen/uitgeschreven/bron-1.md', encoding='utf-8').read()
blok = [b.strip('\n') for b in re.findall(r'```lees\n(.*?)```', t, re.S)]
def zoek(begin):
    r = [b for b in blok if b.startswith(begin)]; assert len(r) == 1, (begin, len(r)); return r[0]
# id: [begin van het blok, soort papier, wat er op de map staat, hoofdstuk, eerste regel is de kop?]
STUK = {
 'foto': ['GROOT NIEUWS', 'foto', 'foto', 1, 0, {'foto': 'bult'}], 'hotel': ['Geachte redactie,\n\nVergeeft', 'brief', 'hotel', 1, 0, {'kop': 'Hotel De Luifel'}], 'stadhuis': ['VERKLARING VAN HET', 'stadhuis', 'stadhuis', 1, 1, {}], 'krat': ['Aan de krant.', 'krat', '???', 1, 0, {}],
 'gastenboek': ['GASTENBOEK VAN', 'brief', 'gasten', 2, 1, {}], 'friet': ['NIEUW! MONSTERFRIET', 'menu', 'friet', 2, 1, {}], 'stadhuis2': ['TWEEDE VERKLARING', 'stadhuis', 'stadhuis', 2, 1, {}], 'havenboek': ['HAVENBOEK VAN MONDING', 'boek', 'haven', 2, 1, {}],
 'havenboek2': ['Pont niet gevaren.', 'boek', 'haven', 3, 0, {'kop': 'HAVENBOEK VAN MONDING'}], 'wulp': ['Beste pontbaas,', 'behang', 'Wulp', 3, 0, {}], 'school': ['Aan de krant van de overkant', 'schrift', 'school', 3, 0, {}], 'bakker': ['VOOR DE OVERKANT', 'plank', 'bakker', 3, 1, {}], 'advertentie': ['Hierbij bied ik aan', 'advertentie', 'Meeuw', 3, 0, {}],
 'gesprek': ['GESPREK MET MEEUW', 'blok', 'Meeuw', 4, 1, {}], 'helling': ['SCHEEPSWERF DE HELLING', 'nat', 'werf', 4, 1, {}],
 'hotel2': ['Geachte redactie,\n\nIk zag', 'brief', 'hotel', 5, 0, {'kop': 'Hotel De Luifel'}], 'kamer7': ['Hij wilde dat ik', 'schrift', 'kamer 7', 5, 0, {}], 'stadhuis4': ['VIERDE VERKLARING', 'stadhuis', 'stadhuis', 5, 1, {}], 'havenboek3': ['Stam uit de gracht', 'boek', 'haven', 5, 0, {'kop': 'HAVENBOEK VAN MONDING'}], 'kraampje': ['Krant, ik heb nog', 'bon', 'kraam', 5, 0, {}],
}
uit = {}
for id_, (begin, soort, tab, hoofdstuk, kop, meer) in STUK.items():
    regels = [r.strip() for r in zoek(begin).split('\n')]; s = {'soort': soort, 'tab': tab, 'hoofdstuk': hoofdstuk, **meer}
    if kop: s['kop'] = regels.pop(0)
    s['tekst'] = [r for r in regels if r]
    uit[id_] = s
LOS = {'ruiten': zoek('... krokodil').split('\n'), 'oude_kranten': zoek('Weer blijft').split('\n'), 'gerucht1': zoek('Een gast zag een bult'), 'gerucht2': zoek('Een gast zag een beest'), 'eerste_letters': zoek('HET IS EEN TAK'), 'strook': zoek('Burgemeester bij ophalen'), 'pont_kop': zoek('Pont vaart weer').split('\n')[0], 'pont': zoek('Pont vaart weer').split('\n', 1)[1].strip()}
# het gerucht van de mussen: wat het kind ervan maakt -> wat mus 6 roept, en wat de stad doet (zonder wat iemand er zelf bij zegt: dat staat bij de zinnen)
LOS['gerucht_einde'] = {m[0]: {'roept': m[1], 'stad': re.sub(r' (Hij denkt lang na\. )?`\w+` \w+: «.*?»', '', m[2]).replace('*', '').strip()} for m in re.findall(r'^\| \w+ → \*\*(\w+)\*\* \|[^|]*\| `([^`]+)` \| (.+) \|$', t, re.M)}
assert set(LOS['gerucht_einde']) >= {'ving', 'aaide', 'monster', 'eend'}, LOS['gerucht_einde'].keys()
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py: niet met de hand veranderen. Wat het kind leest en waar het uit knipt. soort = hoe het papier eruitziet (ui/papier.gd en ui/vel.gd); tab = wat er op de map staat; elke regel in tekst is een alinea.', 'stukken': uit, 'los': LOS}, open(SPEL + 'stukken.json', 'w'), ensure_ascii=False, indent=1)
# de tabellen: per hoofdstuk twaalf koppen, en wat de stad dan doet
def sleutel(k): return re.sub(r'\s+', ' ', re.sub(r'\(.*?\)', '', k).replace('„', '"').replace('“', '"').replace('”', '"').replace(',', '').replace('.', '')).strip().lower()
gevolg, hoofdstuk = {}, 0
for regel in t.split('\n'):
    m = re.match(r'## Hoofdstukje (\d)', regel)
    if m: hoofdstuk = int(m[1])
    m = re.match(r'\| \*\*(.+?)\*\*(.*?) \| (.+) \|$', regel)
    if m and hoofdstuk and 'wat blijft staan' not in regel and not m[2].strip().startswith('→') and len(m[3]) > 40 and sleutel(m[1]) not in ('ving', 'aaide', 'monster', 'eend'):
        w = re.sub(r'`\w+` (\w+): «(.*?)»', r'\1 zegt: „\2”', m[3]).replace('*', '')
        gevolg.setdefault(str(hoofdstuk), {})[sleutel(m[1])] = re.sub(r' \(`\w+`\)', '', re.sub(r' Dit is de snelste weg naar hoofdstukje \d\.', '', re.sub(r' Dan gaat Enzo de stad rond.*$| \(zie hieronder\).*$', '', w)))
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py uit de tabellen van de schrijver: per hoofdstuk een kop, en wat de stad dan doet.', 'gevolgen': gevolg}, open(SPEL + 'gevolgen.json', 'w'), ensure_ascii=False, indent=1)
print({k: len(v) for k, v in gevolg.items()}, 'gevolgen')
z = json.loads(t[t.rindex('```json') + 7:t.rindex('```')])
for q in z.values(): q.pop('regie', None); q['kijk'] = q.get('kijk') or ''
eigen = json.load(open(HIER + '/zinnen_bouwer.json'))
for k in eigen: assert k not in z, k
z.update(eigen)
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py uit verhalen/uitgeschreven/bron-1.md, plus gereedschap/tekst/zinnen_bouwer.json. wie = wie het zegt; kijk = waar het over gaat (daar komt een ring). Een zin zonder opname (stem/nl/<id>.ogg) blijft zo lang in beeld als je erover leest.', 'zinnen': z}, open(SPEL + 'zinnen.json', 'w'), ensure_ascii=False, indent=1)
print(len(uit), 'stukken,', len(z), 'zinnen,', len(eigen), 'van de bouwer')
