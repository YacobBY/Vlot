# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt alles wat een kind leest en hoort uit het verhaal, woord voor woord:  python3 gereedschap/tekst/uit_verhaal.py
   verhalen/uitgeschreven/bron-1.md en bron-2.md  ->  spel/verhaal/stukken.json (de blokken met `lees`) en spel/verhaal/zinnen.json (het JSON-blok onderaan, met de zinnen van de bouwer erbij)
   Hoofdstuk 1 tot en met 5 is verhaal 1, 6 tot en met 10 verhaal 2."""
import json, os, re
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = HIER + '/../../spel/verhaal/'
t, t2 = (open(HIER + f'/../../../../verhalen/uitgeschreven/bron-{n}.md', encoding='utf-8').read() for n in (1, 2))
blok = [b.strip('\n') for b in re.findall(r'```lees\n(.*?)```', t + t2, re.S)]
def zoek(begin):
    r = [b for b in blok if b.startswith(begin)]; assert len(r) == 1, (begin, len(r)); return r[0]
# id: [begin van het blok, soort papier, wat er op de map staat, hoofdstuk, eerste regel is de kop?]
STUK = {
 'foto': ['GROOT NIEUWS', 'foto', 'foto', 1, 0, {'foto': 'bult'}], 'hotel': ['Geachte redactie,\n\nVergeeft', 'brief', 'hotel', 1, 0, {'kop': 'Hotel De Luifel'}], 'stadhuis': ['VERKLARING VAN HET', 'stadhuis', 'stadhuis', 1, 1, {}], 'krat': ['Aan de krant.\n', 'krat', '???', 1, 0, {}],
 'gastenboek': ['GASTENBOEK VAN', 'brief', 'gasten', 2, 1, {}], 'friet': ['NIEUW! MONSTERFRIET', 'menu', 'friet', 2, 1, {}], 'stadhuis2': ['TWEEDE VERKLARING', 'stadhuis', 'stadhuis', 2, 1, {}], 'havenboek': ['HAVENBOEK VAN MONDING\n', 'boek', 'haven', 2, 1, {}],
 'havenboek2': ['Pont niet gevaren.', 'boek', 'haven', 3, 0, {'kop': 'HAVENBOEK VAN MONDING'}], 'wulp': ['Beste pontbaas,', 'behang', 'Wulp', 3, 0, {}], 'school': ['Aan de krant van de overkant', 'schrift', 'school', 3, 0, {}], 'bakker': ['VOOR DE OVERKANT', 'plank', 'bakker', 3, 1, {}], 'advertentie': ['Hierbij bied ik aan', 'advertentie', 'Meeuw', 3, 0, {}],
 'gesprek': ['GESPREK MET MEEUW', 'blok', 'Meeuw', 4, 1, {}], 'helling': ['SCHEEPSWERF DE HELLING', 'nat', 'werf', 4, 1, {}],
 'hotel2': ['Geachte redactie,\n\nIk zag', 'brief', 'hotel', 5, 0, {'kop': 'Hotel De Luifel'}], 'kamer7': ['Hij wilde dat ik', 'schrift', 'kamer 7', 5, 0, {}], 'stadhuis4': ['VIERDE VERKLARING', 'stadhuis', 'stadhuis', 5, 1, {}], 'havenboek3': ['Stam uit de gracht', 'boek', 'haven', 5, 0, {'kop': 'HAVENBOEK VAN MONDING'}], 'kraampje': ['Krant, ik heb nog', 'bon', 'kraam', 5, 0, {}],
}
# verhaal 2. `handen` = per alinea wiens letter het is; `tab2` = zo heet het bij wie er al meer van heeft
STUK |= {
 'huib_brief': ['Aan De Bron.\nU heeft', 'huib', 'Huib', 6, 0, {}], 'huib_blad': ['Ruzie met Siem', 'huib', 'Huib 41', 6, 0, {'dagboek': 1}], 'siem_brief': ['Geachte krant,', 'siem', 'Siem', 6, 0, {}], 'siem_blad': ['Men heeft ruzie gehad', 'siem', 'Siem, lint', 6, 0, {'dagboek': 1}],
 'huishoudboek': ['HUISHOUDBOEK', 'moeder', 'moeder', 7, 1, {}], 'tram_voor': ['MONDINGSE TRAM', 'kaartje', 'tram', 7, 1, {}], 'tram_achter': ['Uitgestapt bij de brug', 'siem', 'achterop', 7, 0, {}],
 'havenboek31': ['HAVENBOEK VAN MONDING, deel 31', 'boek', 'deel 31', 8, 1, {}], 'knipsel': ['DE BRON\nROEIBOOT OP DRIFT', 'knipsel', 'toen', 8, 1, {}], 'stempel': ['DINSDAG 23.50', 'stempel', 'stempel', 8, 0, {}], 'havenboek32': ['woensdag. Droog.', 'boek', 'deel 31', 8, 0, {'kop': 'HAVENBOEK, onder de duim'}],
 'briefje': ["Dinsdag, twaalf uur 's nachts, op de brug.\nS.", 'siemnat', 'briefje', 9, 0, {}], 'pogingen': ['Eerste poging.', 'siem', 'pogingen', 9, 0, {}],
 'moeder2': ['Ze eten aan dezelfde tafel', 'moeder', 'moeder', 10, 0, {}], 'zonder_naam': ['Aan de krant. Niet met mijn naam', 'bon', '???', 10, 0, {}], 'gevraagd': ['GEVRAAGD:', 'gevraagd', 'gevraagd', 10, 0, {'handen': ['gevraagd', 'siem', 'huib', 'siem', 'huib', 'siem']}],      # de eerste regel is gedrukt, de andere zijn om en om geschreven
}
uit = {}
for id_, (begin, soort, tab, hoofdstuk, kop, meer) in STUK.items():
    regels = [r.strip() for r in zoek(begin).split('\n')]; s = {'soort': soort, 'tab': tab, 'hoofdstuk': hoofdstuk, **meer}
    if kop: s['kop'] = regels.pop(0)
    s['tekst'] = [r for r in regels if r]
    uit[id_] = s
LOS = {'ruiten': zoek('... krokodil').split('\n'), 'oude_kranten': zoek('Weer blijft').split('\n'), 'gerucht1': zoek('Een gast zag een bult'), 'gerucht2': zoek('Een gast zag een beest'), 'eerste_letters': zoek('HET IS EEN TAK'), 'strook': zoek('Burgemeester bij ophalen'), 'pont_kop': zoek('Pont vaart weer').split('\n')[0], 'pont': zoek('Pont vaart weer').split('\n', 1)[1].strip()}
# waar een zin van verhaal 2 over gaat, zoals het ding in het spel heet (de schrijver noemt het in gewone woorden)
WIJST = {'twee_op_de_trap': 'pakjes', 'allebei_beneden': 'deur', 'een_tegelijk': 'deur', 'ik_stond_er': 'jas', 'nooit_meer_zacht': 'jas', 'van_moeder': 'schrift', 'jas_blijft': 'jas', 'men_was_er': 'trommel', 'men_gaat_weer': 'kaartje', 'allebei_waar': 'jas', 'jij_was_erbij': 'raam', 'staat_in_het_boek': 'kist', 'deel_31': 'kist', 'lees_jij_2': 'boek', 'tegen_het_licht': 'kaartje',
    'staat_ook_nog': 'boek', 'opa': 'boek', 'kraakt': 'jas', 'dat_is_van_mij': 'briefje', 'wat_is_onduidelijk': 'briefje', 'lag_om_elf_uur': 'briefje', 'zestig_minuten': 'briefje', 'van_wie': 'prikbord', 'map_of_pers': 'map', 'al_een_krant': 'krant', 'zeg_het_maar': 'vraagkaart', 'regende_het': 'vraagkaart'}
# het gerucht van de mussen: wat het kind ervan maakt -> wat mus 6 roept, en wat de stad doet (zonder wat iemand er zelf bij zegt: dat staat bij de zinnen)
LOS['gerucht_einde'] = {m[0]: {'roept': m[1], 'stad': re.sub(r' (Hij denkt lang na\. )?`\w+` \w+: «.*?»', '', m[2]).replace('*', '').strip()} for m in re.findall(r'^\| \w+ → \*\*(\w+)\*\* \|[^|]*\| `([^`]+)` \| (.+) \|$', t, re.M)}
LOS['samen'] = ''.join(r.lstrip('(')[0] for r in uit['gevraagd']['tekst'][1:])      # de eerste letters van de advertentie van de broers
assert LOS['samen'] == 'SAMEN', LOS['samen']
LOS['verklaring'] = zoek('IK WAS ERBIJ').split('\n')
assert set(LOS['gerucht_einde']) >= {'ving', 'aaide', 'monster', 'eend'}, LOS['gerucht_einde'].keys()
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py: niet met de hand veranderen. Wat het kind leest en waar het uit knipt. soort = hoe het papier eruitziet (ui/papier.gd en ui/vel.gd); tab = wat er op de map staat; elke regel in tekst is een alinea.', 'stukken': uit, 'los': LOS}, open(SPEL + 'stukken.json', 'w'), ensure_ascii=False, indent=1)
# de tabellen: per hoofdstuk twaalf koppen, en wat de stad dan doet
def sleutel(k): return re.sub(r'\s+', ' ', re.sub(r'\(.*?\)', '', k).replace('„', '"').replace('“', '"').replace('”', '"').replace(',', '').replace('.', '').replace(':', '')).strip().lower()
# de schrijver praat in een paar van die vakjes ook tegen de maker ("met de dubbele tekening eronder", "als je die hebt"): zo staat het op het bord in de stad
KORT = {(8, 'wie heeft de knoop gelegd?'): 'Een vraag van vijftig jaar oud. Op de kade kijkt iedereen naar zijn eigen handen. Eén iemand loopt wel erg vlug door.',
 (10, 'twee nachten en een briefje'): 'De stad legt het elkaar de hele dag uit, met de handen: de ene nacht hier, de andere daar. Op de markt snapt de visboer het als laatste, en dan het best.',
 (10, 'vijftig jaar om een briefje'): 'De stad wil het briefje zien. Vier woorden te weinig, meer was het niet. Dan wordt het stil in Monding. Siem zegt de krant op. Huib koopt er twee.',
 (10, 'hij is gekomen'): 'Eén woord minder dan vijftig jaar lang. Iedereen begrijpt het, en niemand lacht. Allebei de broers hangen hem achter het raam. Nu om dezelfde reden.',
 (10, 'twee verhalen'): 'De krant kiest niet, en dat staat er ook. De stad leest ze allebei en kiest dan toch. Ongeveer half om half.',
 (10, 'ik heb het nooit gezegd'): 'De halve stad bekent die dag iets van vroeger: een ruit, een appel, een roeiboot. Otter schrijft ze op. Het worden twee bladzijden.',
 (10, 'gevraagd een roeiboot voor twee'): 'Er worden elf roeiboten aangeboden, één met een strik, die er al lag. Ze nemen die.',
 (10, 'welk huis? dinsdag of woensdag?'): 'In Monding vraagt men sindsdien alles na: welke dag, welke brug, hoe laat precies. Afspraken duren twee keer zo lang om te maken, en er komt iedereen.'}
gevolg, hoofdstuk, verhaal = {}, 0, 0
for regel in t.split('\n') + ['# verhaal 2'] + t2.split('\n'):
    if regel == '# verhaal 2': verhaal, hoofdstuk = 5, 0
    m = re.match(r'## Hoofdstukje (\d)', regel)
    if m: hoofdstuk = int(m[1]) + verhaal
    m = re.match(r'\| \*\*(.+?)\*\*(.*?) \| (.+) \|$', regel)
    if m and hoofdstuk == 8 and sleutel(m[1]) in ('huib', 'siem'): continue      # wat de tekening doet, geen kop
    if m and hoofdstuk and 'wat blijft staan' not in regel and not m[2].strip().startswith('→') and len(m[3]) > 40 and sleutel(m[1]) not in ('ving', 'aaide', 'monster', 'eend'):
        w = re.sub(r'`\w+` (\w+): «(.*?)»', r'\1 zegt: „\2”', m[3]).replace('*', '')
        gevolg.setdefault(str(hoofdstuk), {})[sleutel(m[1])] = re.sub(r' \(`\w+`\)', '', re.sub(r' Dit is de snelste weg naar hoofdstukje \d\.', '', re.sub(r' Dan gaat Enzo de stad rond.*$| \(zie hieronder\).*$', '', w)))
for (h, k), w in KORT.items(): assert k in gevolg[str(h)], k; gevolg[str(h)][k] = w
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py uit de tabellen van de schrijver: per hoofdstuk een kop, en wat de stad dan doet.', 'gevolgen': gevolg}, open(SPEL + 'gevolgen.json', 'w'), ensure_ascii=False, indent=1)
print({k: len(v) for k, v in gevolg.items()}, 'gevolgen')
z = json.loads(t[t.rindex('```json') + 7:t.rindex('```')])
for q in z.values(): q.pop('regie', None); q['kijk'] = q.get('kijk') or ''
z2 = json.loads(t2[t2.rindex('```json') + 7:t2.rindex('```')])
for k, q in z2.items(): assert k not in z, k; q['kijk'] = WIJST.get(k, '')      # in verhaal 2 blijft de regie staan: neem.py speelt de zin zo
z.update(z2)
eigen = json.load(open(HIER + '/zinnen_bouwer.json'))
for k in eigen: assert k not in z, k
z.update(eigen)
json.dump({'uitleg': 'Gemaakt door gereedschap/tekst/uit_verhaal.py uit verhalen/uitgeschreven/bron-1.md, plus gereedschap/tekst/zinnen_bouwer.json. wie = wie het zegt; kijk = waar het over gaat (daar komt een ring). Een zin zonder opname (stem/nl/<id>.ogg) blijft zo lang in beeld als je erover leest.', 'zinnen': z}, open(SPEL + 'zinnen.json', 'w'), ensure_ascii=False, indent=1)
print(len(uit), 'stukken,', len(z), 'zinnen,', len(eigen), 'van de bouwer')
