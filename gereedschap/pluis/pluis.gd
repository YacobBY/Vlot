# SPDX-License-Identifier: GPL-3.0-or-later
class_name Pluis
extends RefCounted
## De beestjes van het lege bord (Los). Legt een kind letters neer die geen woord zijn, dan komt er een pluizig beestje dat zo heet. Er zijn duizenden verzonnen woorden, dus een
## beestje is een recept: uit de letters volgt hoe hij eruitziet, en bij hetzelfde woord is dat altijd hetzelfde. Hangt nergens van af; een bestand, klaar om in een spel te zetten.
##
##   var r := Pluis.recept("zoot")          # {"lijf": "zak", "kleur": "rood", "kop": "takjes", "ogen": "rond", ...}
##   var v := Pluis.vel("zoot")             # {"img": Image, "platen": {"staan#0": {x, y, b, h, dx, dy}, ...}, "anker", "recept"}: alle houdingen op een vel
##   var i := Pluis.beeld("zoot", "blij", 1)        # een beeldje van VAK groot; zijn voetpunt is de pixel VOET
##   Pluis.beeld("zoot", "lopen", 0, 3)             # en hij kijkt naar linksonder (het licht blijft van rechts komen)
##
## EEN PLUISJE SPELT ZICHZELF. De eerste letter is zijn lijf, en zo'n vorm begint ook met die letter: b = bol, p = peer, w = wolk. De klinker is zijn kleur, en die klinker zit in het
## woord voor die kleur: oo = rood, ee = geel, oe = groen, aa = paars. De laatste letter draagt hij op zijn kop of aan zijn staart: k = konijnenoren, t = takjes, p = pluimstaart.
## Hoe langer het woord, hoe groter hij is. Een *miep* en een *niep* hebben dus een ander lijf, en verder is alles hetzelfde. De hele lijst staat in LEESMIJ.md.
##
## Hoe hij getekend wordt: gladde bollen (_bol) die in elkaar overvloeien, met daarop plukjes haar (_haar). Per pixel telt wat het dichtst bij de kijker is. Maten, licht, tinten en
## randen zijn die van de andere dieren (gereedschap/kunst/kern/dier_rond.gd): schuin van boven gezien, licht van rechtsboven, lila schaduw, en een donkerder randje in zijn eigen kleur.

const VAK := Vector2i(64, 64)          ## zo groot is een beeldje. Het beestje zelf is meestal tussen de 30 en 45 groot; de rest is ruimte voor oren, een staart en een sprong
const VOET := Vector2i(34, 52)         ## hier staat hij op de grond, midden tussen zijn voeten
const HOUDINGEN := {"staan": 2, "knipper": 1, "lopen": 4, "blij": 2, "slapen": 2, "verlegen": 2, "weg": 2, "aaien": 1}

# ------------------------------------------------------------------------------------------------ het recept

const TWEE := ["aa", "ee", "oo", "uu", "oe", "eu", "ie", "ui", "ou", "au", "ei", "ij"]
const LANG := {"a": "aa", "e": "ee", "i": "ie", "o": "oo", "u": "uu"}          ## in "mi-la" klinkt de i als ie
const KAAL := {"a": "àáâãäåāæ", "c": "çčć", "d": "ðď", "e": "èéêëēėę", "g": "ğ", "i": "ìíîïīı", "l": "ł", "n": "ñńň", "o": "òóôõöøōœ", "r": "ř", "s": "śšşß", "t": "ťþ", "u": "ùúûüūů", "y": "ýÿ", "z": "źżž"}
const LOS := "äëïöüéèêáàíóú"                  ## een trema of een accent hoort niet bij de klinker ervoor: zo-ë, chlo-é

## De eerste letter -> zijn lijf.
const LIJVEN := {
	"a": "appel", "b": "bol", "c": "citroen", "d": "doos", "e": "ei", "f": "framboos", "g": "graspol", "h": "hooiberg", "i": "iglo", "j": "jurk", "k": "kussen", "l": "lat", "m": "muffin",
	"n": "nest", "o": "oliebol", "p": "peer", "q": "kwal", "r": "rups", "s": "sliert", "t": "ton", "u": "ufo", "v": "vaas", "w": "wolk", "x": "x-benen", "y": "yeti", "z": "zak"}
## De klinker -> zijn kleur. Zonder klinker is hij bleek, en heeft hij geen mond: zo'n woord kun je niet zeggen.
const KLEUREN := {
	"a": "zalm", "aa": "paars", "e": "melk", "ee": "geel", "i": "mint", "ie": "biet", "o": "vos", "oo": "rood", "u": "purper", "uu": "azuur", "oe": "groen", "ui": "bruin", "au": "blauw",
	"ou": "goud", "ij": "grijs", "ei": "eierschaal", "eu": "kleurig", "": "stil"}
## De laatste letter -> wat hij op zijn kop of aan zijn lijf heeft.
const KOPPEN := {
	"a": "alpacakuif", "b": "berenoren", "c": "cactusbloem", "d": "dinokam", "e": "eekhoornoren", "f": "flaporen", "g": "geitenhoorntjes", "h": "hertenoren", "i": "i-stip", "j": "jakhalsoren",
	"k": "konijnenoren", "l": "langoren", "m": "muizenoren", "n": "neushoorntje", "o": "octopuspootjes", "p": "pluimstaart", "q": "kwaststaart", "r": "ramshoorns", "s": "sprieten", "t": "takjes",
	"u": "uilenpluimen", "v": "vleugeltjes", "w": "wasbeerstaart", "x": "axolotlveertjes", "y": "yakhoorns", "z": "zebramanen", "ng": "slangenstaart", "ch": "zachte kraag"}
const OGEN := {"a": "groot", "aa": "groot", "e": "dromerig", "ee": "dromerig", "i": "kraal", "ie": "kraal", "o": "rond", "oo": "rond", "u": "puppy", "uu": "puppy", "oe": "gewoon", "ui": "wimpers", "au": "gewoon",
	"ou": "glans", "ij": "stippen", "ei": "gewoon", "eu": "glans", "": "gewoon"}
## Zijn mond staat in de stand van zijn klinker: bij aa open, bij oo rond, bij ie breed.
const MONDSTAND := {"a": "aa", "aa": "aa", "i": "ie", "ie": "ie", "o": "oo", "oo": "oo", "u": "uu", "uu": "uu", "oe": "uu", "eu": "uu"}
## De eerste medeklinker die over is (de r van bram, de l van mila) -> een tekening in zijn vacht.
const MERKEN := {"r": "strepen", "v": "strepen", "z": "strepen", "l": "punten", "j": "punten", "w": "punten", "s": "stippen", "c": "stippen", "f": "stippen", "h": "stippen", "n": "sokjes", "m": "sokjes",
	"t": "masker", "d": "masker", "p": "zadel", "b": "zadel", "k": "vlek", "g": "vlek", "x": "vlek", "q": "vlek"}

static func recept(woord: String) -> Dictionary:
	var k := klanken(woord)
	var eerste := ""
	var laatste := ""
	var kleuren: Array[String] = []
	var over: Array[String] = []
	var n := 0
	for i in k.size():
		var q: Array = k[i]
		n += (q[0] as String).length()
		if i == 0: eerste = (q[0] as String).left(1)
		if i == k.size() - 1: laatste = q[0] if q[0] in ["ng", "ch"] else (q[0] as String).right(1)
		if q[1]: kleuren.append(q[2])
		elif i > 0 and i < k.size() - 1: over.append((q[0] as String).left(1))
	var a := "" if kleuren.is_empty() else kleuren[0]
	var b := a if kleuren.is_empty() else kleuren[-1]
	return {
		"woord": woord, "eerste": eerste, "klinker": a, "tweede": b, "laatste": laatste, "lengte": n,
		"lijf": LIJVEN.get(eerste, "bol"), "kleur": KLEUREN[a], "buik": KLEUREN[b] if b != a else "", "ogen": OGEN[a], "kop": KOPPEN.get(laatste, "berenoren"),
		"merk": ("stippen" if laatste == "h" or a == "ui" else "") if over.is_empty() else MERKEN.get(over[0], "vlek"), "maat": [0.76, 0.76, 0.81, 0.90, 0.99, 1.05, 1.08, 1.10, 1.10][clampi(n, 0, 8)],
		"zaad": hash("".join(k.map(func(q: Array) -> String: return q[0]))) & 0xFFFFFF}

## Een woord in klanken: [[letters, is het een klinker, hoe die klinkt], ...]. "mila" -> m, i (ie), l, a (aa).
static func klanken(woord: String) -> Array:
	var ls: Array = []                         # [letter, hoort niet bij de vorige]
	for t in woord.to_lower():
		var l := t
		for kaal: String in KAAL: if t in (KAAL[kaal] as String): l = kaal
		if l >= "a" and l <= "z": ls.append([l, t in LOS and not (not ls.is_empty() and ls[-1][0] == l)])          # maar "één" is gewoon ee
		elif l.to_upper() != l.to_lower() or l.unicode_at(0) > 0x24F: ls.append(["abcdefghijklmnopqrstuvwxyz"[l.unicode_at(0) % 26], true])          # een letter van ver
	var uit: Array = []
	var i := 0
	while i < ls.size():
		var l: String = ls[i][0]
		var twee := l + (ls[i + 1][0] as String) if i + 1 < ls.size() and not ls[i + 1][1] else ""
		if twee in TWEE: uit.append([twee, true, twee]); i += 2; continue
		if twee in ["ng", "ch"]: uit.append([twee, false, ""]); i += 2; continue
		var klinkt: bool = l in "aeiou" or (l == "y" and not (i + 1 < ls.size() and ls[i + 1][0] in "aeiou"))
		uit.append([l, klinkt, ("i" if l == "y" else l) if klinkt else ""])
		i += 1
	for j in uit.size():                       # een korte klinker aan het eind van een lettergreep klinkt lang
		var q: Array = uit[j]
		if not q[1] or not LANG.has(q[2]): continue
		var eind := j == uit.size() - 1
		if eind and q[2] == "e": continue
		if eind or uit[j + 1][1] or (j + 2 < uit.size() and uit[j + 2][1] and not uit[j + 1][0] in ["ng", "ch", "x"]): q[2] = LANG[q[2]]
	return uit

# ------------------------------------------------------------------------------------------------ kleuren

## kleur -> [vacht, licht (buik, snoet, oren van binnen), pootjes]
const VERF := {
	"zalm": [Color("#F5B197"), Color("#FFE4D4"), Color("#D98C78")],
	"paars": [Color("#B29BDB"), Color("#EADFF7"), Color("#8C76B6")],
	"melk": [Color("#F7EEDF"), Color("#FFFDF8"), Color("#DDBFA6")],
	"geel": [Color("#FAD469"), Color("#FFF3C4"), Color("#DFA24C")],
	"mint": [Color("#A2DCC5"), Color("#E6F8EE"), Color("#6DB29D")],
	"biet": [Color("#CB6697"), Color("#F8CCDD"), Color("#934270")],
	"vos": [Color("#EF9C58"), Color("#FFE8CA"), Color("#BE6B41")],
	"rood": [Color("#E4786B"), Color("#FBCDBE"), Color("#AC4E52")],
	"purper": [Color("#9A70A6"), Color("#DEC6E4"), Color("#6E4C80")],
	"azuur": [Color("#8FCDEB"), Color("#E0F3FB"), Color("#5E9CC4")],
	"groen": [Color("#95CB79"), Color("#E3F2BC"), Color("#64995F")],
	"bruin": [Color("#C59468"), Color("#FBEBD0"), Color("#8E664C")],
	"blauw": [Color("#739FD7"), Color("#CCE2F6"), Color("#4C6FA6")],
	"goud": [Color("#E3AE48"), Color("#FFE8A6"), Color("#A97648")],
	"grijs": [Color("#AEA9BC"), Color("#E9E5EC"), Color("#7D768F")],
	"eierschaal": [Color("#F1DDC3"), Color("#FFF8EA"), Color("#C79F7C")],
	"kleurig": [Color("#F5B3C3"), Color("#FFF1E2"), Color("#9F8AC8")],
	"stil": [Color("#E3E2F1"), Color("#FBFAFF"), Color("#B3AECB")]}
const KLEURIG := [Color("#F5A9BB"), Color("#FBD673"), Color("#9DD5BF"), Color("#8FC7EA"), Color("#BEAADF")]
const OOG := Color("#4F3D37")
const WIT := Color("#FFFFFF")
const BLOS := Color("#F59C9C")
const TAK := Color("#A98260")
const BLAD := Color("#97C680")

# ------------------------------------------------------------------------------------------------ de vormen

## Elk lijf: b = bollen [opzij, hoogte, naar voren, straal opzij, straal hoogte, straal naar voren] in beeldpunten (een hoogte telt op het beeld voor driekwart),
## kop = het midden van waaruit het gezicht en de oren gemeten worden, g = hoe hoog het gezicht zit (hoek), ogen = hoe ver ze uit elkaar staan (beeldpunten),
## vacht = welk haar, voet = [opzij, naar voren, maat], buik = [hoogte, half zo breed, half zo hoog] van de lichte plek.
const VORMEN := {
	"appel": {"b": [[-5.0, 12.5, 0, 9.4, 13, 11], [5.0, 12.5, 0, 9.4, 13, 11]], "kop": [0, 12.5, 0], "g": 0.22, "vacht": "pluche", "buik": [5.5, 7.5, 6.5]},
	"bol": {"b": [[0, 14, 0, 12.4, 14.6, 12]], "kop": [0, 14, 0], "g": 0.14, "vacht": "dons", "buik": [6.5, 7, 7]},
	"citroen": {"b": [[0, 12.5, 0, 11.6, 12.5, 10.6], [-9.5, 12.5, 0, 6.0, 6.6, 5.4], [9.5, 12.5, 0, 6.0, 6.6, 5.4], [-14.5, 12.5, 0, 2.6, 3.0, 2.6], [14.5, 12.5, 0, 2.6, 3.0, 2.6]], "kop": [0, 12.5, 0], "g": 0.14, "vacht": "fluweel", "buik": [5.5, 7, 6]},
	"doos": {"b": [[0, 13.4, 0, 12.6, 14.6, 12.6]], "kop": [0, 13.4, 0], "g": 0.10, "vacht": "rafel", "buik": [5.0, 6.5, 6]},
	"ei": {"b": [[0, 12, 0, 12, 12.6, 11.6], [0, 20, 0, 9.2, 12.5, 9]], "kop": [0, 14, 0], "g": 0.18, "vacht": "fluweel", "buik": [6.5, 7, 7.5]},
	"framboos": {"b": [[0, 20, 0, 11.6, 9.5, 11.2], [0, 11, 0, 8.4, 10.5, 8.2]], "kop": [0, 17, 0], "g": 0.06, "vacht": "krul", "buik": [0, 0, 0], "voet": [3.6, 4.5, 0.9]},
	"graspol": {"b": [[0, 10.0, 0, 11.6, 10.5, 11]], "kop": [0, 10.0, 0], "g": 0.30, "vacht": "spriet", "buik": [4.0, 6.0, 4.4], "voet": [5.2, 7.4, 1.0]},
	"hooiberg": {"b": [[0, 8.5, 0, 13.4, 9.5, 12.8], [0, 18, 0, 9.6, 10, 9.2], [0, 28, 0, 5.0, 8, 4.8]], "kop": [0, 14, 0], "g": 0.14, "vacht": "lang", "buik": [0, 0, 0]},
	"iglo": {"b": [[0, 2.0, 0, 15.5, 19.5, 14]], "kop": [0, 7, 0], "g": 0.24, "vacht": "pluche", "buik": [3.5, 7.5, 6], "voet": [6.2, 11.6, 0.9]},
	"jurk": {"b": [[0, 26, 0, 9.8, 10, 9.4], [0, 17.5, 0, 7.4, 8, 7.2], [0, 11.5, 0, 9.4, 8, 9.0], [0, 5.5, 0, 12.4, 6.0, 11.8]], "kop": [0, 24, 0], "g": 0.02, "vacht": "fluweel", "buik": [0, 0, 0], "voet": [4.4, 7.6, 0.9]},
	"kussen": {"b": [[0, 14, 0, 12.6, 11.5, 8.0], [-9.5, 20.5, 0, 5.0, 5.0, 4.4], [9.5, 20.5, 0, 5.0, 5.0, 4.4], [-9.5, 7.5, 0, 5.0, 5.0, 4.4], [9.5, 7.5, 0, 5.0, 5.0, 4.4],
		[-13.4, 24.5, 0, 2.4, 2.4, 2.2], [13.4, 24.5, 0, 2.4, 2.4, 2.2], [-13.4, 4, 0, 2.4, 2.4, 2.2], [13.4, 4, 0, 2.4, 2.4, 2.2]], "kop": [0, 14, 0], "g": 0.14, "vacht": "fluweel", "buik": [0, 0, 0], "voet": [5.4, 3.4, 0.9]},
	"lat": {"b": [[0, 9, 0, 7.6, 10, 7.4], [0, 18, 0, 7.8, 11, 7.6], [0, 27, 0, 9.2, 10.5, 8.8]], "kop": [0, 26, 0], "g": 0.04, "vacht": "pluche", "buik": [12, 4.6, 10], "voet": [3.6, 4.4, 0.9]},
	"muffin": {"b": [[0, 21, 0, 13.4, 9.5, 12.8], [0, 11, 0, 8.8, 9, 8.6], [0, 5, 0, 8.0, 5, 7.8]], "kop": [0, 13, 0], "g": 0.02, "vacht": "krul", "kaal": 15.0, "buik": [0, 0, 0], "voet": [4.0, 4.6, 0.9]},
	"nest": {"b": [[0, 8.5, 0, 14.2, 9, 13.4]], "kop": [0, 8.5, 0], "g": 0.36, "vacht": "rand", "buik": [0, 0, 0], "voet": [5.6, 10.0, 1.0]},
	"oliebol": {"b": [[0, 13, 0, 12.0, 13, 11.6], [-6.5, 19, 2, 6, 6.5, 6], [7, 18, -1, 6.2, 6.5, 6], [8.5, 8, 3, 5, 5.5, 5], [-8.5, 7.5, 2, 5.5, 5.5, 5]], "kop": [0, 13, 0], "g": 0.12, "vacht": "fluweel", "buik": [0, 0, 0]},
	"peer": {"b": [[0, 10, 0, 13.2, 10.5, 12.6], [0, 24, 0, 7.4, 10.5, 7.2]], "kop": [0, 13, 0], "g": 0.16, "vacht": "pluche", "buik": [4.5, 8, 6], "voet": [5.4, 7.8, 1.0]},
	"kwal": {"b": [[0, 21, 0, 13.6, 11, 13], [0, 16, 0, 11, 6, 10.5]], "kop": [0, 18, 0], "g": 0.06, "vacht": "fluweel", "buik": [0, 0, 0], "voet": []},
	"rups": {"b": [[5.5, 12.5, 4, 9.6, 12, 9.4], [-5, 9.5, -3, 8.4, 9.6, 8.2], [-13.5, 7.5, -8, 6.6, 7.4, 6.4]], "kop": [5.5, 12.5, 4], "g": 0.14, "vacht": "pluche", "buik": [0, 0, 0]},
	"sliert": {"b": [[4.5, 23, 3, 9.8, 11.4, 9.4], [3.6, 13, 2, 7.6, 10, 7.4], [-4, 6.5, -2, 6.6, 7, 6.4], [-11, 7, -5, 5.6, 6.4, 5.4], [-15, 13, -7, 4.2, 5.5, 4.0]], "kop": [4.5, 23, 3], "g": 0.06, "vacht": "dons", "buik": [0, 0, 0]},
	"ton": {"b": [[0, 8, 0, 10.0, 8.5, 9.6], [0, 15, 0, 11.6, 10, 11.2], [0, 22.5, 0, 10.0, 7.5, 9.6]], "kop": [0, 15, 0], "g": 0.14, "vacht": "fluweel", "buik": [0, 0, 0]},
	"ufo": {"b": [[0, 8.5, 0, 16.4, 5.6, 15], [0, 15, 0, 9.6, 11, 9.2]], "kop": [0, 13, 0], "g": 0.18, "vacht": "fluweel", "buik": [0, 0, 0], "voet": [6.4, 7.0, 0.85]},
	"vaas": {"b": [[0, 23, 0, 12.6, 11, 12], [0, 10, 0, 6.6, 10, 6.4]], "kop": [0, 22, 0], "g": 0.06, "vacht": "dons", "buik": [8, 4.6, 8], "voet": [3.6, 4.2, 0.9]},
	"wolk": {"b": [[0, 12, 0, 11.4, 11.5, 10.6], [-11, 9.5, 0, 7.0, 8, 6.8], [11, 10, 0, 7.0, 8, 6.8], [-5, 20, 0, 8.0, 8.5, 7.6], [6, 18.5, 0, 6.8, 7.4, 6.6]], "kop": [0, 12, 0], "g": 0.14, "vacht": "fluweel", "buik": [0, 0, 0]},
	"x-benen": {"b": [[0, 23, 0, 11.4, 12.5, 11]], "kop": [0, 23, 0], "g": 0.12, "vacht": "dons", "buik": [15.5, 6.4, 6], "voet": []},
	"yeti": {"b": [[0, 10.5, 0, 13.4, 11, 12], [0, 21, 0, 11.4, 12, 10.8]], "kop": [0, 19, 0], "g": 0.06, "vacht": "ruig", "buik": [0, 0, 0]},
	"zak": {"b": [[0, 7.5, 0, 14.4, 8.5, 13.4], [-1.5, 15, 0, 10.6, 9.5, 10], [-3.5, 23, 0, 5.4, 6.5, 5.2]], "kop": [0, 11, 0], "g": 0.18, "vacht": "pluche", "buik": [4.5, 8, 5.5], "voet": [5.6, 9.6, 1.0]}}

## Wat breed of hoog is wordt een tikje kleiner getekend, zodat ook het langste woord in zijn vak past.
const KRAP := {"sliert": 0.93, "rups": 0.93, "iglo": 0.96, "yeti": 0.96, "lat": 0.97, "jurk": 0.97, "x-benen": 0.97, "pluimstaart": 0.94, "wasbeerstaart": 0.96, "kwaststaart": 0.97, "langoren": 0.97,
	"zachte kraag": 0.96, "flaporen": 0.97, "hertenoren": 0.98, "sliert+pluimstaart": 0.91, "sliert+wasbeerstaart": 0.94, "sliert+kwaststaart": 0.94, "sliert+slangenstaart": 0.97, "iglo+pluimstaart": 0.94,
	"ufo+pluimstaart": 0.97, "hooiberg+pluimstaart": 0.97, "iglo+langoren": 0.84, "nest+langoren": 0.91, "graspol+langoren": 0.93, "muffin+flaporen": 0.96, "rups+flaporen": 0.97, "muffin+hertenoren": 0.97, "rups+hertenoren": 0.96,
	"lat+sprieten": 0.96, "lat+i-stip": 0.97, "rups+pluimstaart": 0.87, "rups+wasbeerstaart": 0.88, "rups+slangenstaart": 0.91, "rups+kwaststaart": 0.94}

## Het haar: [afstand tussen plukjes, half zo lang, half zo dik, hoeveel naar buiten, hoeveel naar beneden, hoe rommelig, hoe rustig het licht erop blijft]
const VACHTEN := {
	"dons": [5.2, 3.0, 1.9, 0.55, 0.80, 0.18, 0.5],
	"pluche": [5.0, 2.2, 1.8, 0.45, 0.75, 0.15, 0.7],
	"fluweel": [5.6, 1.7, 1.7, 0.40, 0.70, 0.12, 0.9],
	"krul": [5.8, 3.0, 3.0, 1.00, 0.00, 0.20, 0.2],
	"lang": [4.6, 6.4, 1.9, 0.16, 1.00, 0.08, 0.4],
	"ruig": [5.4, 6.0, 2.3, 0.34, 1.00, 0.30, 0.3],
	"spriet": [4.6, 6.6, 1.6, 0.45, -1.00, 0.22, 0.4],
	"rand": [4.8, 4.2, 1.6, 0.85, -0.35, 0.35, 0.4],
	"rafel": [5.0, 1.6, 1.6, 0.60, 0.50, 0.20, 1.2]}

# ------------------------------------------------------------------------------------------------ houdingen

const STIL := {"hoog": 1.0, "breed": 1.0, "lucht": 0.0, "leun": 0.0, "knik": 0.0, "draai": 0.33, "oog": "open", "mond": "lach", "arm": "rust", "oor": 0.0, "zwiep": 0.0, "voeten": [Vector2.ZERO, Vector2.ZERO], "rood": 0.0}
const DOE := {
	"staan#0": {},
	"staan#1": {"hoog": 0.955, "breed": 1.025, "oor": -0.35, "zwiep": 0.5},
	"knipper#0": {"oog": "dicht"},
	"lopen#0": {"voeten": [Vector2(5.0, 0.0), Vector2(-4.0, 0.0)], "leun": 0.05, "hoog": 0.97, "oor": -0.3, "zwiep": -0.6},
	"lopen#1": {"voeten": [Vector2(0.5, 0.0), Vector2(1.0, 3.6)], "leun": 0.0, "lucht": 1.6, "hoog": 1.02, "oor": 0.3, "zwiep": 0.0},
	"lopen#2": {"voeten": [Vector2(-4.0, 0.0), Vector2(5.0, 0.0)], "leun": -0.05, "hoog": 0.97, "oor": -0.3, "zwiep": 0.6},
	"lopen#3": {"voeten": [Vector2(1.0, 3.6), Vector2(0.5, 0.0)], "leun": 0.0, "lucht": 1.6, "hoog": 1.02, "oor": 0.3, "zwiep": 0.0},
	"blij#0": {"hoog": 0.90, "breed": 1.07, "oog": "blij", "mond": "open", "arm": "half", "oor": -0.5, "zwiep": -1.0},
	"blij#1": {"hoog": 1.06, "breed": 0.97, "lucht": 6.0, "oog": "blij", "mond": "open", "arm": "op", "oor": 0.8, "zwiep": 1.0, "voeten": [Vector2(-1.0, -1.0), Vector2(1.0, -1.0)]},
	"slapen#0": {"hoog": 0.80, "breed": 1.08, "oog": "slaap", "mond": "slaap", "arm": "wang", "oor": -1.0, "zwiep": -0.3, "leun": 0.0},
	"slapen#1": {"hoog": 0.84, "breed": 1.06, "oog": "slaap", "mond": "slaap", "arm": "wang", "oor": -1.0, "zwiep": -0.3, "leun": 0.0},
	"verlegen#0": {"hoog": 0.94, "breed": 1.03, "oog": "zorg", "mond": "klein", "arm": "mond", "oor": -0.8, "zwiep": -0.8, "rood": 1.0, "leun": -0.05},
	"verlegen#1": {"hoog": 0.90, "breed": 1.05, "oog": "dicht", "mond": "klein", "arm": "ogen", "oor": -1.0, "zwiep": -1.0, "rood": 1.0, "leun": -0.02},
	"aaien#0": {"hoog": 0.92, "breed": 1.02, "leun": 0.06, "oog": "geniet", "mond": "geniet", "oor": -0.6, "zwiep": 0.9},
	"weg#0": {"draai": 0.95, "voeten": [Vector2(7.0, 0.0), Vector2(-6.0, 1.5)], "knik": 0.16, "hoog": 0.96, "lucht": 1.0, "oog": "knijp", "mond": "klein", "arm": "ren", "oor": -0.7, "zwiep": -0.8, "rood": 1.0},
	"weg#1": {"draai": 0.95, "voeten": [Vector2(-6.0, 1.5), Vector2(7.0, 0.0)], "knik": 0.16, "hoog": 1.03, "lucht": 3.0, "oog": "knijp", "mond": "klein", "arm": "ren2", "oor": 0.4, "zwiep": 0.8, "rood": 1.0}}

# ------------------------------------------------------------------------------------------------ het doek: per pixel wat het dichtst bij is

const SX := 0.70710678                 ## een maat opzij is een beeldpunt; een maat omhoog is er driekwart
const SY := 0.35355339
const KIJK := Vector3(0.57735, 0.57735, 0.57735)          ## naar de kijker toe; op het beeld is BOVEN omhoog en RECHTS naar rechts
const BOVEN := Vector3(-0.408248, 0.816497, -0.408248)
const RECHTS := Vector3(0.70710678, 0, -0.70710678)
const LIJF := 0
const VOETEN := 1
const ARM := 2
const OOR := 3
const STAART := 4
const HOORNS := 5
const KUIF := 6
const DING := 7

var r := {}                            ## het recept
var p := {}                            ## de houding
var _vak := VAK
var _t := PackedFloat32Array()
var _g := PackedInt32Array()
var _n := PackedVector3Array()
var _k := PackedColorArray()
var _stuk := Rect2i()                 ## het stuk van het doek waar iets staat
var _m := 1.0                          ## hoe groot hij is
var _til := 0.0                        ## zoveel hoger staat zijn lijf op zijn poten
var _kant := 1.0                       ## 1 = hij kijkt naar rechts, -1 = naar links
var _rug := false                      ## we kijken tegen zijn rug
var _voor := Vector3.ZERO
var _opzij := Vector3.ZERO
var _lijf: Array = []                  ## [midden, stralen, basis] in de wereld
var _kop := Vector3.ZERO
var _vorm := {}
var _verf: Array = []
var _buik := Color.WHITE
var _rollen: Array = []                ## [midden op het beeld, straal, draairichting]: waar een draai in een hoorn zit

## `kijkt` is hetzelfde als bij de andere dieren: 0 naar rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder. Bij 1 en 2 zie je zijn rug.
static func beeld(woord: String, houding: String, nr := 0, kijkt := 0) -> Image: return maak(recept(woord), "%s#%d" % [houding, nr], kijkt)

## De namen van alle beeldjes: "staan#0", "staan#1", "knipper#0" ...
static func alle() -> Array[String]:
	var uit: Array[String] = []
	for h: String in HOUDINGEN: for nr in HOUDINGEN[h]: uit.append("%s#%d" % [h, nr])
	return uit

static func maak(rec: Dictionary, houding: String, kijkt := 0) -> Image:
	var q = new()
	q.r = rec
	q._kant = 1.0 if kijkt in [0, 1] else -1.0
	q._rug = kijkt in [1, 2]
	return q._teken(houding)

## Alle houdingen op een vel van vier bij vier (256 x 256). In "platen" staat waar elk beeldje zit, zoals bij de andere vellen: {x, y, b, h, dx, dy}, met dx en dy vanaf zijn voetpunt.
## In "anker" staan twee plekken als hij staat, in beeldpunten vanaf zijn voetpunt: "kruin" (daar aai je hem) en "bek" (daar komt zijn woord uit).
## Een vel tekenen kost ongeveer een tiende tel. In een browser is dat meer: teken dan eerst "staan" met beeld(), en de rest in de tellen erna.
static func vel(woord: String, kijkt := 0) -> Dictionary:
	var rec := recept(woord)
	var img := Image.create_empty(VAK.x * 4, VAK.y * 4, false, Image.FORMAT_RGBA8)
	var platen := {}
	var anker := {}
	var namen := alle()
	for i in namen.size():
		var q = new()
		q.r = rec
		q._kant = 1.0 if kijkt in [0, 1] else -1.0
		q._rug = kijkt in [1, 2]
		var heel: Image = q._teken(namen[i])
		var stuk := heel.get_used_rect()
		var o := Vector2i(i % 4, i / 4) * VAK
		img.blit_rect(heel, stuk, o)
		platen[namen[i]] = {"x": o.x, "y": o.y, "b": stuk.size.x, "h": stuk.size.y, "dx": stuk.position.x - VOET.x, "dy": stuk.position.y - VOET.y}
		if i == 0: anker = {"kruin": Vector2i((q._px(q._op(0.1, 1.3)[0]) as Vector2).round()) - VOET, "bek": Vector2i((q._px(q._op(0.0, q._vorm["g"] - 0.35)[0]) as Vector2).round()) - VOET}
	return {"img": img, "platen": platen, "anker": anker, "recept": rec}

## Van zijn eigen maten (opzij, hoogte, naar voren) naar de wereld, met de houding erin.
func _w(q: Vector3) -> Vector3:
	var y: float = q.y * _m * p["hoog"] + _til
	return _opzij * (q.x * _m * p["breed"] + p["leun"] * y) + _voor * (q.z * _m * p["breed"] + p["knik"] * y) + Vector3.UP * (y + p["lucht"])

func _px(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * SX + VOET.x, (q.x + q.z - 2.0 * q.y) * SY + VOET.y)

func _eigen() -> Basis: return Basis(_opzij, Vector3.UP, _voor)

static func _langs(d: Vector3, breed: Vector3) -> Basis:
	d = d.normalized()
	var z := d.cross(breed)
	z = z.normalized() if z.length() > 0.01 else d.cross(Vector3(0.3, 0.2, 0.9)).normalized()
	return Basis(d, z.cross(d), z)

## Een bol in de wereld: midden, stralen en assen. Een bol van dezelfde groep vloeit over in wat er al staat. `rust` trekt het licht naar die kant: zo blijft een plukje haar rustig.
func _bol(c: Vector3, s: Vector3, as_: Basis, kl: Color, gr: int, vloei := 0.0, rust := Vector3.ZERO) -> void:
	var m := Basis.from_scale(Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)) * as_.transposed()
	var ex := (Vector3(as_.x.x - as_.x.z, as_.y.x - as_.y.z, as_.z.x - as_.z.z) * s).length() * SX
	var ey := (Vector3(as_.x.x + as_.x.z - 2.0 * as_.x.y, as_.y.x + as_.y.z - 2.0 * as_.y.y, as_.z.x + as_.z.z - 2.0 * as_.z.y) * s).length() * SY
	var q := _px(c)
	var x0 := maxi(0, floori(q.x - ex))
	var x1 := mini(_vak.x - 1, ceili(q.x + ex))
	var y0 := maxi(0, floori(q.y - ey))
	var y1 := mini(_vak.y - 1, ceili(q.y + ey))
	if x1 < x0 or y1 < y0: return
	_stuk = _stuk.merge(Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1))
	var d := m * Vector3.ONE
	var dd := d.dot(d)
	var dx := m * Vector3(0.5 / SX, 0, -0.5 / SX)
	var dy := m * Vector3(0.5 / SY, 0, 0.5 / SY)
	var o0 := m * -c
	for y in range(y0, y1 + 1):
		var o := o0 + dy * (y + 0.5 - VOET.y) + dx * (x0 + 0.5 - VOET.x)
		var j := y * _vak.x + x0
		for x in range(x0, x1 + 1):
			var b := o.dot(d)
			var disc := b * b - dd * (o.dot(o) - 1.0)
			if disc > 0.0:
				var t := (sqrt(disc) - b) / dd
				if t > -0.4:                                    # onder de vloer is niets
					if _g[j] == gr and vloei > 0.0:
						var w := clampf(0.5 + 0.5 * (t - _t[j]) / vloei, 0.0, 1.0)
						_n[j] = _n[j].lerp((((o + d * t) * m).normalized() + rust).normalized(), w).normalized()
						if w > 0.5: _k[j] = kl
						_t[j] = lerpf(_t[j], t, w) + vloei * w * (1.0 - w)
					elif t > _t[j]:
						_t[j] = t
						_g[j] = gr
						_n[j] = (((o + d * t) * m).normalized() + rust).normalized()
						_k[j] = kl
			o += dx
			j += 1

## Een blok met ronde randen, voor een doos: `h` = halve maten.
func _blok(c: Vector3, h: Vector3, as_: Basis, rond: float, kl: Color, gr: int) -> void:
	var m := as_.transposed()
	var ex := (absf(as_.x.x - as_.x.z) * h.x + absf(as_.y.x - as_.y.z) * h.y + absf(as_.z.x - as_.z.z) * h.z) * SX
	var ey := (absf(as_.x.x + as_.x.z - 2.0 * as_.x.y) * h.x + absf(as_.y.x + as_.y.z - 2.0 * as_.y.y) * h.y + absf(as_.z.x + as_.z.z - 2.0 * as_.z.y) * h.z) * SY
	var q := _px(c)
	var d := m * Vector3.ONE
	_stuk = _stuk.merge(Rect2i(Rect2(q.x - ex - 1, q.y - ey - 1, ex * 2 + 2, ey * 2 + 2)).intersection(Rect2i(Vector2i.ZERO, _vak)))
	for y in range(maxi(0, floori(q.y - ey)), mini(_vak.y - 1, ceili(q.y + ey)) + 1):
		for x in range(maxi(0, floori(q.x - ex)), mini(_vak.x - 1, ceili(q.x + ex)) + 1):
			var u := (x + 0.5 - VOET.x) / SX
			var i := (y + 0.5 - VOET.y) / SY
			var o := m * (Vector3((i + u) * 0.5, 0.0, (i - u) * 0.5) - c)
			var in_ := -1e9
			var uit := 1e9
			var wie := 0
			for z in 3:
				var t1 := (-h[z] - o[z]) / d[z]
				var t2 := (h[z] - o[z]) / d[z]
				in_ = maxf(in_, minf(t1, t2))
				if maxf(t1, t2) < uit: uit = maxf(t1, t2); wie = z
			var j := y * _vak.x + x
			if in_ > uit or uit <= _t[j] or uit < -0.4: continue
			var l := o + d * uit
			var n := Vector3.ZERO
			n[wie] = signf(d[wie])
			var hoek := 0.0
			for z in 3:
				if z == wie: continue
				var e := clampf((absf(l[z]) - h[z] + rond) / rond, 0.0, 1.0)
				n[z] = e * e * signf(l[z]) * 0.8
				hoek += e * e
			if hoek > 1.55: continue                                # de punten zijn eraf
			_t[j] = uit
			_g[j] = gr
			_n[j] = (as_ * n).normalized()
			_k[j] = kl

## Een rijtje bollen langs een lijn: een staart, een hoorn, een hangend oor. `punten` in de wereld. Een rij kleuren komt om de beurt (ringen), of van begin tot punt.
func _keten(punten: Array, dik: Array, kl, gr: int, stap := 1.6, vloei := 1.5, ringen := true) -> void:
	var nr := 0
	for i in punten.size() - 1:
		var a: Vector3 = punten[i]
		var b: Vector3 = punten[i + 1]
		var n := maxi(1, ceili(a.distance_to(b) / stap))
		for j in n + (1 if i == punten.size() - 2 else 0):
			var u := float(j) / n
			# een vloeiende bocht door de punten
			var v: Vector3 = punten[i - 1] if i > 0 else a * 2.0 - b
			var w: Vector3 = punten[i + 2] if i + 2 < punten.size() else b * 2.0 - a
			var q := a.cubic_interpolate(b, v, w, u)
			var k := Color.WHITE
			if not kl is Array: k = kl
			elif ringen: k = kl[nr % kl.size()]
			else: k = kl[mini(kl.size() - 1, int((i + u) / (punten.size() - 1) * kl.size()))]
			_bol(q, Vector3.ONE * lerpf(dik[i], dik[i + 1], u), Basis.IDENTITY, k, gr, vloei)
			nr += 1

## Zijn huid in een richting vanuit zijn kop: [punt, normaal].
func _raak(d: Vector3) -> Array:
	var ver := 0.0
	var n := d
	for q: Array in _lijf:
		var s: Vector3 = q[1]
		var m := Basis.from_scale(Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)) * (q[2] as Basis).transposed()
		var o: Vector3 = m * (_kop - (q[0] as Vector3))
		var e := m * d
		var b := o.dot(e)
		var disc := b * b - e.dot(e) * (o.dot(o) - 1.0)
		if disc < 0.0: continue
		var t := (sqrt(disc) - b) / e.dot(e)
		if t > ver:
			ver = t
			n = ((o + e * t) * m).normalized()
	return [_kop + d * ver, n]

## `zij` = hoek vanaf zijn neus (+ is de kant die van je af zit), `hoog` = hoek omhoog.
func _op(zij: float, hoog: float) -> Array: return _raak((_voor * cos(zij) + _opzij * sin(zij)) * cos(hoog) + Vector3.UP * sin(hoog))

## Waar een staart begint: links achter. Bij de rups is dat zijn laatste bol.
func _stuitje(zij: float, hoog: float) -> Vector3: return _op(zij, hoog)[0] if r["lijf"] != "rups" else _w(Vector3(-17.0, 8.0, -9.0))

## Hetzelfde, voor wat boven op zijn kop staat: waar het haar recht omhoog staat begint een oor of een hoorn ook hoger, anders verdrinkt hij erin.
func _kruin(zij: float, hoog: float) -> Array:
	var q := _op(zij, hoog)
	var h: float = {"spriet": 4.6, "rand": 1.6}.get(_vorm["vacht"], 0.0)
	return [(q[0] as Vector3) + Vector3.UP * h * _m, q[1]]

## Langs zijn omtrek, zoals je hem op het beeld ziet: 0 = bovenop, + naar voren, - over zijn rug naar beneden.
func _om(h: float) -> Array: return _raak(BOVEN * cos(h) + RECHTS * _kant * sin(h))

# ------------------------------------------------------------------------------------------------ zo wordt hij getekend

## Vast toeval: dezelfde plek in hetzelfde woord geeft altijd hetzelfde getal, 0 tot 1.
func _ruis(a: int, b: int, c: int) -> float:
	var n: int = a * 374761393 + b * 668265263 + c * 1274126177 + r["zaad"] * 69069
	n = ((n ^ ((n >> 13) & 0x7FFFFFFFFFFFF)) * 1274126177) & 0x7FFFFFFFFFFFFFFF
	return float((n ^ (n >> 16)) & 0xFFFF) / 65536.0

func _teken(houding: String) -> Image:
	p = STIL.merged(DOE.get(houding, {}), true)
	_m = r["maat"] * KRAP.get(r["lijf"], 1.0) * KRAP.get(r["kop"], 1.0) * KRAP.get("%s+%s" % [r["lijf"], r["kop"]], 1.0)
	_vorm = VORMEN[r["lijf"]]
	_til = (4.8 - _onder()[0]) * _m if r["kop"] == "octopuspootjes" else 0.0
	_verf = VERF[r["kleur"]]
	_buik = VERF[r["buik"]][0].lerp(VERF[r["buik"]][1], 0.45) if r["buik"] != "" else _verf[1]
	var n := _vak.x * _vak.y
	_t.resize(n); _t.fill(-1e9)
	_g.resize(n); _g.fill(-1)
	_n.resize(n)
	_k.resize(n)
	_stuk = Rect2i(VOET.x, VOET.y - 8, 1, 1)
	var f: float = (PI - p["draai"] if _rug else p["draai"]) * _kant
	var hh := Vector3(0.70710678, 0, 0.70710678)
	var rr := Vector3(0.70710678, 0, -0.70710678)
	_voor = hh * cos(f) + rr * sin(f)
	_opzij = (rr * cos(f) - hh * sin(f)) * _kant
	var as_ := _eigen()
	_rollen = []
	_lijf = []
	for q: Array in _vorm["b"]:
		_lijf.append([_w(Vector3(q[0], q[1], q[2])), Vector3(q[3] * p["breed"], q[4] * p["hoog"], q[5] * p["breed"]) * _m, as_])
	_kop = _w(Vector3(_vorm["kop"][0], _vorm["kop"][1], _vorm["kop"][2]))
	if r["lijf"] == "doos": _blok(_w(Vector3(0, 13.4, 0)), Vector3(10.6 * p["breed"], 12.4 * p["hoog"], 10.6 * p["breed"]) * _m, as_, 3.2 * _m, Color(0, 0, 0, 0), LIJF)
	else: for q: Array in _lijf: _bol(q[0], q[1], q[2], Color(0, 0, 0, 0), LIJF, 3.0 * _m)
	_haar()
	_pootjes()
	_armen()
	var trekje := "_lijf_" + (r["lijf"] as String).replace("-", "_")
	if has_method(trekje) and (_til == 0.0 or r["lijf"] in ["jurk", "ufo"]): call(trekje)
	var maker := "_kop_" + (r["kop"] as String).replace("-", "_").replace(" ", "_")
	if has_method(maker): call(maker)
	if _rug: _staartje()
	var img := _af()
	if not _rug: _gezicht(img)
	return img

func _haar() -> void:
	var v: Array = VACHTEN[_vorm["vacht"]]
	var gez: Vector3 = _op(0.05, _vorm["g"] - 0.14)[0]
	var ruim := 7.6 * _m
	var kaal: float = _w(Vector3(0, _vorm.get("kaal", 1.0), 0)).y
	var hoog: float = _top() * _m * p["hoog"] + p["lucht"]
	for i in _lijf.size():
		var c: Vector3 = _lijf[i][0]
		var s: Vector3 = _lijf[i][1]
		var as_: Basis = _lijf[i][2]
		var straal := (s.x + s.y + s.z) / 3.0
		var aantal := int(12.566 * straal * straal / (v[0] * v[0] * _m * _m))
		for j in aantal:
			var y := 1.0 - 2.0 * (j + 0.5) / aantal
			var a := j * 2.39996 + i * 1.3
			var e := Vector3(sqrt(1.0 - y * y) * cos(a), y, sqrt(1.0 - y * y) * sin(a))
			var q := c + as_ * (e * s)
			var n := (as_ * (e / s)).normalized()
			var kijk := n.dot(KIJK)
			if kijk < -0.45 or q.y < kaal: continue
			if q.distance_to(gez) < ruim: continue
			var binnen := false
			for w in _lijf.size():
				if w == i: continue
				var l: Vector3 = ((_lijf[w][2] as Basis).transposed() * (q - (_lijf[w][0] as Vector3))) / (_lijf[w][1] as Vector3)
				if l.length() < 0.96: binnen = true; break
			if binnen: continue
			var uit: float = v[3]
			var neer: float = v[4]
			var lang: float = v[1] * _m * (0.85 + 0.35 * _ruis(i, j, 4))
			if _vorm["vacht"] == "spriet" and q.y < 0.42 * hoog: uit = 0.5; neer = 0.8; lang *= 0.45
			if _vorm["vacht"] == "rand" and n.y > 0.72: lang *= 0.4
			var zw := Vector3.DOWN + n * n.y
			zw = zw.normalized() if zw.length() > 0.06 else -_voor
			if neer < 0.0: zw = Vector3.DOWN
			var d: Vector3 = n * uit + zw * neer
			d += Vector3(_ruis(i, j, 1) - 0.5, _ruis(i, j, 2) - 0.5, _ruis(i, j, 3) - 0.5) * 2.0 * v[5]
			d = d.normalized()
			var dik: float = v[2] * _m
			var diep := clampf(kijk - 0.35, 0.0, 1.0) * 1.1 * _m          # recht voor je liggen de plukjes platter
			_bol(q + d * lang * 0.30 - n * diep, Vector3(lang, dik, dik), _langs(d, n), _patroon(q, i * 97 + j), LIJF, 0.9, n * v[6])

func _pootjes() -> void:
	var vt: Array = _vorm.get("voet", [5.4, 6.0, 1.0])
	if vt.is_empty() or _til != 0.0: return
	for i in 2:
		var o: Vector2 = p["voeten"][i]
		_poot((-1.0 if i == 0 else 1.0) * vt[0], (-vt[1] - 1.0 if _rug else vt[1]) + o.x, o.y, vt[2])

func _poot(s: float, f: float, hoog: float, maat: float) -> void:
	var c := _w(Vector3(s, 0, f)) + Vector3.UP * (2.0 + hoog) * _m
	if p["lucht"] > 0.0 and p["lucht"] < 3.0 and hoog == 0.0: c.y -= p["lucht"]          # de voet waar hij op staat blijft op de grond
	_bol(c, Vector3(3.3, 2.5, 4.1) * _m * maat, _eigen(), _pootverf(), VOETEN)

## Wie van zijn laatste letter geen staart krijgt, heeft van achteren een klein pluizig staartje.
func _staartje() -> void:
	if r["kop"] in ["pluimstaart", "wasbeerstaart", "kwaststaart", "slangenstaart", "octopuspootjes"] or r["lijf"] in ["rups", "sliert"]: return
	var q := _op(PI, -0.30)
	var a: Vector3 = (q[0] as Vector3) + (q[1] as Vector3) * 1.8 * _m
	_bol(a, Vector3.ONE * 3.0 * _m, Basis.IDENTITY, _accent(), STAART)
	for i in 6: _pluk(a, RECHTS * cos(i * TAU / 6 + 0.3 + 0.2 * p["zwiep"]) + BOVEN * sin(i * TAU / 6 + 0.3) + KIJK * 0.4, 2.6, 1.7, _accent(), STAART, 0.8, KIJK * 0.3)

# ------------------------------------------------------------------------------------------------ wat alleen dit lijf heeft

## Wat rondom zijn lijf zit (een strook, sliertjes, lampjes) tekenen we alleen aan de kant die je ziet: van voren, of op zijn rug.
func _rondom(h: float) -> float: return -cos(h) if _rug else cos(h)

func _lijf_kwal() -> void:
	for i in 9:
		var h := -2.0 + i * 0.46
		var z: float = sin(i * 2.3 + p["zwiep"] * 1.6) * 1.4
		var a := _w(Vector3(sin(h) * 9.0, 14.0, _rondom(h) * 8.6))
		var b := _w(Vector3(sin(h) * 10.0 + z, 7.5, _rondom(h) * 9.5))
		var c := _w(Vector3(sin(h) * 10.0 - z, 2.0 + 1.2 * _ruis(i, 3, 3), _rondom(h) * 9.5))
		_keten([a, b, c], [2.2 * _m, 2.0 * _m, 1.5 * _m], _verf[1] if i % 2 == 0 else _verf[0], VOETEN, 1.5, 1.2)

func _lijf_x_benen() -> void:
	for i in 2:
		var z := -1.0 if i == 0 else 1.0
		var o: Vector2 = p["voeten"][i]
		var v := _w(Vector3(z * 5.6, 0, 1.5 + o.x)) + Vector3.UP * (1.8 + o.y) * _m
		_keten([_w(Vector3(z * 5.0, 13.5, 0)), _w(Vector3(z * 1.3, 7.4, 1.5 + o.x * 0.5)), v], [2.3 * _m, 1.9 * _m, 1.9 * _m], _verf[0].lerp(_verf[2], 0.5), VOETEN, 1.5, 1.2)
		_bol(v + _voor * 1.4 * _m, Vector3(2.9, 2.1, 3.7) * _m, _eigen(), _pootverf(), VOETEN)

func _lijf_ufo() -> void:
	for i in 9:
		var h := -1.75 + i * 0.44
		_bol(_w(Vector3(sin(h) * 16.2, 8.2, _rondom(h) * 14.8)), Vector3.ONE * 1.9 * _m, Basis.IDENTITY, _verf[1] if (i + int(p["zwiep"] != 0.0)) % 2 == 0 else Color("#FFEBAA"), DING)

func _lijf_jurk() -> void:
	for rok: Array in [[11.5, 9.2, 11, 2.5], [3.6, 12.6, 15, 2.9]]:                 # twee stroken
		for i in rok[2]:
			var h: float = lerpf(-2.1, 2.1, float(i) / (rok[2] - 1))
			_bol(_w(Vector3(sin(h) * rok[1], rok[0], _rondom(h) * rok[1] * 0.95)), Vector3(rok[3], rok[3], rok[3]) * _m, Basis.IDENTITY, _buik, LIJF, 0.5)

func _lijf_rups() -> void:
	for q: Array in [[-3.5, -1.5, 1], [4.0, -6.0, 0], [-13.0, -4.0, 0], [-6.5, -11.0, 1]]:
		var o: Vector2 = p["voeten"][q[2]]
		_poot(q[0], q[1] + o.x * 0.5, o.y * 0.6, 0.85)

func _lijf_sliert() -> void:
	for q: Array in [[-7.0, 2.0, 1], [-12.0, -6.0, 0]]:
		var o: Vector2 = p["voeten"][q[2]]
		_poot(q[0], q[1] + o.x * 0.5, o.y * 0.6, 0.85)

func _pootverf() -> Color: return _verf[2] if r["merk"] != "sokjes" else _verf[1]

## Zijn armpjes zitten in zijn vacht, en komen er alleen uit als hij er iets mee doet.
func _armen() -> void:
	if p["arm"] == "rust" or _rug and p["arm"] in ["mond", "ogen", "wang"]: return
	var oog := _oogplek()
	for i in 2:
		var z := -1.0 if i == 0 else 1.0
		var c: Vector3 = _op(z * 1.15, -0.25)[0]
		var d := _naar(Vector3(z * 0.25, -0.9, 0.35))
		var l := Vector3(3.9, 2.3, 2.3) * _m
		var bij: Vector3 = oog[i]
		match p["arm"]:
			"half": d = _naar(Vector3(z * 0.9, 0.35, 0.3)); c += d.normalized() * 1.6 * _m
			"op":
				d = _naar(Vector3(z * 0.55, 1.0, 0))
				c = (_op(z * 1.2, 0.05)[0] as Vector3) + d.normalized() * 2.4 * _m
			"mond":                                             # voor zijn mond: zijn ogen kijken er net overheen
				d = RECHTS * _kant * z * -0.55 + BOVEN
				c = bij + KIJK * 5.0 * _m + (BOVEN * -5.6 + RECHTS * _kant * z * -0.4) * _m
				l = Vector3(3.9, 2.7, 2.3) * _m
			"ogen":                                             # voor zijn ogen
				d = RECHTS * _kant * z * -0.55 + BOVEN
				c = bij + KIJK * 5.0 * _m + (BOVEN * -1.2 + RECHTS * _kant * z * -0.2) * _m
				l = Vector3(4.3, 3.0, 2.3) * _m
			"wang":                                             # onder zijn wang
				d = RECHTS * _kant * z + BOVEN * 0.1
				c = bij + KIJK * 4.0 * _m + (BOVEN * -7.0 + RECHTS * _kant * z * -1.4) * _m
				l = Vector3(3.6, 2.2, 2.2) * _m
			"ren", "ren2":
				d = (_voor if (i == 0) == (p["arm"] == "ren") else -_voor) + Vector3.UP * 0.2
				c += d.normalized() * 1.8 * _m
		_bol(c, l, _langs(d, _opzij), _verf[0].lerp(_verf[1], 0.45) if p["arm"] in ["mond", "ogen", "wang"] else _pootverf().lerp(_verf[0], 0.45), ARM)

# ------------------------------------------------------------------------------------------------ tekening in zijn vacht

func _patroon(q: Vector3, nr := -1) -> Color:
	var y: float = (q.y - p["lucht"] - _til) / (_m * p["hoog"])
	var s: float = (q.dot(_opzij) - p["leun"] * (q.y - p["lucht"])) / (_m * p["breed"])
	var f: float = (q.dot(_voor) - p["knik"] * (q.y - p["lucht"])) / (_m * p["breed"])
	var top := _top()
	var bk: Array = _vorm["buik"]
	if bk[1] > 0.0 and f > 0.0 and Vector2(s / bk[1], (y - bk[0]) / bk[2]).length() < 1.0: return _buik
	var k: Color = _verf[0]
	if r["kleur"] == "kleurig":
		var c := nr if nr >= 0 else int(floor(s / 4.0)) * 7 + int(floor(y / 4.0)) * 3 + int(floor(f / 4.0))
		k = KLEURIG[posmod(c, 5)]
	if r["kleur"] == "eierschaal" and _ruis(int(floor(s / 2.2)) + 40, int(floor(y / 2.2)) + 40, int(floor(f / 2.2)) + 40) > 0.86: return Color("#CFA582")
	match r["lijf"]:
		"ton": if absf(y - 5.5) < 1.5 or absf(y - 23.0) < 1.5: return k.lerp(_verf[2], 0.55) if r["buik"] == "" else _buik
		"muffin": if y < 12.5: return _buik if fposmod(atan2(s, f) * 9.0, 2.0) < 1.25 else _buik.lerp(k, 0.55)
		"oliebol":
			if y > 22.5: return k.lerp(Color.WHITE, 0.72)
			if Vector2(s, y - 5.5).length() < 6.0 and f > 0.0: return _buik
			if _ruis(int(floor((s + 30.0) / 3.4)), int(floor((y + 1.3) / 3.4)), int(floor((f + 30.0) / 5.0))) > 0.87: return _verf[2]
		"kussen": if absf(s) > 11.4: return _buik
		"citroen": if absf(s) > 13.4: return _buik
		"rups": if s < 0.5 and s > -9.0: k = k.lerp(_buik, 0.5)
		"yeti", "hooiberg":                                     # een licht gezicht tussen al dat haar
			if f > 0.0 and Vector2(s / 7.0, (y - _vorm["kop"][1] - (0.0 if r["lijf"] == "yeti" else 1.0)) / 7.0).length() < 1.0: return k.lerp(_verf[1], 0.62)
		"wolk": if y < 5.0: k = k.lerp(_buik, 0.55)
	match r["merk"]:
		"strepen":                                              # als een tijgertje, maar niet over zijn gezicht
			if (f < 0.0 or Vector2(s / 9.0, (y - _vorm["kop"][1] - 0.5) / 7.4).length() > 1.0) and fposmod(y + 0.30 * absf(s) + 2.5, 8.6) < 3.9: return k.lerp(_verf[2], 0.66)
		"stippen":
			if y > 0.34 * top and nr < 0 or nr >= 0 and y > 0.34 * top:
				var h := atan2(s, f)                                    # kleine ronde stippen, om en om
				var hoger: float = y + r["zaad"] % 5
				var rij := floorf(hoger / 5.4)
				var d := Vector2(fposmod(h * 9.5 + rij * 3.1 + r["zaad"] % 7, 6.2) - 3.1, fposmod(hoger, 5.4) - 2.7)
				if absf(h) > 0.75 and d.length() < 1.55: return k.lerp(_verf[1], 0.85)
		"punten":
			if nr >= 0 and nr % 2 == 0: return k.lerp(_verf[1], 0.5)
		"masker":                                               # een licht gezicht
			if f > 0.0 and Vector2(s / 9.0, (y - _vorm["kop"][1] - 1.5) / 8.0).length() < 1.0: return k.lerp(_verf[1], 0.62)
		"zadel":                                                # donker over zijn rug
			if f < 0.42 * _breed() and y > 0.42 * top: return k.lerp(_verf[2], 0.58)
		"vlek":
			var waar: Vector3 = [Vector3(-0.5, 0.78, 0.0), Vector3(0.55, 0.80, 0.1), Vector3(-0.75, 0.35, -0.1), Vector3(0.0, 0.95, -0.2)][r["zaad"] % 4]
			if Vector3(s - waar.x * _breed(), y - waar.y * top, (f - waar.z * _breed()) * 0.5).length() < 0.48 * _breed(): return k.lerp(_verf[2], 0.55)
	return k

var _topmaat := {}
## Van de onderste bollen: [hoe hoog ze beginnen, hoe breed ze zijn].
func _onder() -> Array:
	var laag := 99.0
	var breed := 0.0
	for q: Array in _vorm["b"]: laag = minf(laag, q[1] - q[4])
	for q: Array in _vorm["b"]: if q[1] - q[4] < laag + 3.0: breed = maxf(breed, absf(q[0]) + q[3])
	return [maxf(laag, 0.0), breed]

func _top() -> float: return _maten()[0]
func _breed() -> float: return _maten()[1]
func _maten() -> Array:
	if not _topmaat.has(r["lijf"]):
		var a := 0.0
		var b := 0.0
		for q: Array in _vorm["b"]:
			a = maxf(a, q[1] + q[4])
			b = maxf(b, absf(q[0]) + q[3])
		_topmaat[r["lijf"]] = [a, b]
	return _topmaat[r["lijf"]]

# ------------------------------------------------------------------------------------------------ licht, lijntjes en rand

static func _bloos(k: Color, hoe: float) -> Color: return k.lerp(Color("#B8404C").lerp(Color("#FFA596"), clampf(k.get_luminance() * 1.30 - 0.28, 0.0, 1.0)), hoe)

static func _toon(c: Color, l: float) -> Color:
	if l > 0.80: return c.lerp(Color.WHITE, 0.20)
	if l > 0.52: return c.lerp(Color.WHITE, 0.10)
	if l > 0.12: return c * Color(0.97, 0.97, 0.97)
	if l > -0.28: return c * Color(0.90, 0.89, 0.92)
	if l > -0.70: return c * Color(0.82, 0.80, 0.88)
	return c * Color(0.74, 0.71, 0.81)

## Een streepje van minder dan vier beeldpunten is geen lijn maar een vlekje: weg ermee.
static func _zeef(lijn: Dictionary, b: int) -> void:
	var gezien := {}
	for j: int in lijn.keys():
		if gezien.has(j): continue
		var rij: Array[int] = [j]
		gezien[j] = true
		var i := 0
		while i < rij.size():
			for o: int in [1, -1, b, -b, b + 1, b - 1, -b + 1, -b - 1]:
				var q := rij[i] + o
				if lijn.has(q) and not gezien.has(q): gezien[q] = true; rij.append(q)
			i += 1
		if rij.size() < 4: for q in rij: lijn.erase(q)

func _af() -> Image:
	var b := _vak.x
	var h := _vak.y
	var v := _stuk.grow(1).intersection(Rect2i(Vector2i.ZERO, _vak))
	for y in range(maxi(1, v.position.y), mini(h - 1, v.end.y)):          # een los puntje gaat weg, een gaatje gaat dicht
		var j := y * b + maxi(1, v.position.x) - 1
		for x in range(maxi(1, v.position.x), mini(b - 1, v.end.x)):
			j += 1
			var tel := int(_g[j + 1] >= 0) + int(_g[j - 1] >= 0) + int(_g[j + b] >= 0) + int(_g[j - b] >= 0)
			if _g[j] >= 0:
				if tel <= 1: _g[j] = -1; _t[j] = -1e9
			elif tel == 4: _g[j] = _g[j - 1]; _t[j] = _t[j - 1]; _n[j] = _n[j - 1]; _k[j] = _k[j - 1]
	var lijn := {}                                               # waar iets voor langs gaat komt een lijntje
	for y in range(maxi(1, v.position.y), mini(h - 1, v.end.y)):
		for x in range(maxi(1, v.position.x), mini(b - 1, v.end.x)):
			var j := y * b + x
			var g := _g[j]
			if g < 0: continue
			var t := _t[j] + 1.3
			if (_g[j + 1] != g and _g[j + 1] >= 0 and _t[j + 1] > t) or (_g[j - 1] != g and _g[j - 1] >= 0 and _t[j - 1] > t) or (_g[j + b] != g and _g[j + b] >= 0 and _t[j + b] > t) or (_g[j - b] != g and _g[j - b] >= 0 and _t[j - b] > t):
				lijn[j] = true
	_zeef(lijn, b)
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var rood: float = p["rood"]
	for y in range(v.position.y, v.end.y):
		for x in range(v.position.x, v.end.x):
			var j := y * b + x
			var g := _g[j]
			if g < 0: continue
			var k := _k[j]
			if k.a < 0.5:
				var u := (x + 0.5 - VOET.x) / SX
				var i := (y + 0.5 - VOET.y) / SY
				k = _patroon(Vector3((i + u) * 0.5, 0.0, (i - u) * 0.5) + Vector3.ONE * _t[j])
			if g == HOORNS:
				for q: Array in _rollen:
					var w := Vector2(x + 0.5, y + 0.5) - (q[0] as Vector2)
					if w.length() < q[1] and w.length() > 0.7 and fposmod(w.length() / 2.9 - q[2] * w.angle() / TAU + 0.15, 1.0) < 0.36: k = HOORNRING[2] * Color(0.84, 0.78, 0.76)
			if rood > 0.0: k = _bloos(k, rood * (0.35 if g in [HOORNS, DING] else 0.86))
			var n := _n[j]
			var c := _toon(k, n.y * 0.72 + n.x * 0.52 - n.z * 0.58)
			if lijn.has(j): c = k * Color(0.70, 0.66, 0.74)
			c.a = 1.0
			img.set_pixel(x, y, c)
	var uit := img.duplicate() as Image
	for y in range(v.position.y, v.end.y):                       # de rand: de kleur van wat ernaast zit, een stuk donkerder
		for x in range(v.position.x, v.end.x):
			var j := y * b + x
			if _g[j] >= 0: continue
			var q := Vector2i(x, y)
			if y + 1 < h and _g[j + b] >= 0: q.y += 1
			elif y > 0 and _g[j - b] >= 0: q.y -= 1
			elif x + 1 < b and _g[j + 1] >= 0: q.x += 1
			elif x > 0 and _g[j - 1] >= 0: q.x -= 1
			else: continue
			var c := img.get_pixelv(q)
			uit.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58, 1.0))
	return uit

# ------------------------------------------------------------------------------------------------ het gezicht, in losse pixels

## X donker, o glans, w oogwit, l lichte ring, h ooglid, g gouden glans. Steeds [het oog dichtbij, het oog dat verder weg is].
const KIJKERS := {
	"gewoon": [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	"groot": [[".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XXXXXX", "XooXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XXXXX", "XoXXX", ".XXX."]],
	"dromerig": [["..hhhh", "hhXXXX", "XXXooX", "XXXooX", "XoXXXX", ".XXXX."], ["hhh..", "XXXhh", "XooXX", "XooXX", "XXXXX", ".XXX."]],
	"kraal": [[".XX.", "XXoX", "XXXX", ".XX."], [".XX.", "XXoX", "XXXX", ".XX."]],
	"rond": [["..lll..", ".lXXXl.", "lXXooXl", "lXXooXl", "lXXXXXl", ".lXXXl.", "..lll.."], ["..ll..", ".lXXl.", "lXXoXl", "lXXoXl", "lXXXXl", ".lXXl.", "..ll.."]],
	"puppy": [[".XXX.", "XXooX", "XXooX", "XXXXX", "wXXXw", ".www."], [".XX.", "XXoX", "XXoX", "XXXX", "wXXw", ".ww."]],
	"glans": [[".XXXX.", "XXXooX", "XoXooX", "XXXXXX", "XgXXXX", "XggXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XgXXX", "XggXX", ".XXX."]],
	"wimpers": [["..XXX.", ".XXooX", "XXXooX", ".XXXXX", ".XoXXX", "..XXX."], [".XX..", "XXoX.", "XXoXX", "XXXX.", "XXXX.", ".XX.."]]}
## Op een smalle kop (sliert, lat, jurk) zijn grote ogen een maatje kleiner; anders raken ze elkaar.
const SMAL := {
	"groot": [[".XXX.", "XXooX", "XXooX", "XXXXX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", "XoXX", ".XX."]],
	"dromerig": [["..hhh", "hhXXX", "XXooX", "XXooX", "XXXXX", ".XXX."], ["hh..", "XXhh", "XoXX", "XoXX", "XXXX", ".XX."]],
	"rond": [[".lll.", "lXXXl", "XXooX", "XXooX", "XXXXX", "lXXXl", ".lll."], [".ll.", "lXXl", "XXoX", "XXoX", "XXXX", "lXXl", ".ll."]],
	"glans": [[".XXX.", "XXooX", "XXooX", "XXXXX", "XgXXX", "XggXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XgXX", "XggX", ".XX."]]}
const SMALLE := ["sliert", "lat", "jurk"]
const TOE := {
	"dicht": [["X...X", "XX.XX", ".XXX."], ["X..X", "XXXX", ".XX."]],
	"blij": [[".XXX.", "XX.XX", "X...X"], [".XX.", "XXXX", "X..X"]],
	"slaap": [["X...X", ".XXX."], ["X..X", ".XX."]],
	"geniet": [["X....X", "XX..XX", ".XXXX."], ["X...X", "XX.XX", ".XXX."]],
	"knijp": [["XX..", "..XX", "XX.."], ["..XX", "XX..", "..XX"]]}
const MONDEN := {
	"aa": ["mmmm", "mttm", ".mm."], "ie": ["m....m", ".mmmm."], "oo": [".mm.", "mttm", ".mm."], "uu": ["mm", "mm"],
	"lach": ["m...m", ".mmm."], "kat": ["m..m", ".mm."], "open": ["mmmmm", "mtttm", ".mmm."], "slaap": ["m.m", ".m."], "geniet": ["m....m", "mm..mm", ".mmmm."], "klein": [".m.", "m.m"]}

var _img: Image
var mond_past := true                 ## voor keur.gd: staat zijn hele mond op zijn kop?
var _diep := 0.0

func _stempel(rijen: Array, op: Vector2i, kl: Dictionary, om := false) -> void:
	var b := (rijen[0] as String).length()
	for j in rijen.size():
		for i in b:
			var l: String = rijen[j][b - 1 - i if om else i]
			if l != ".": _stip(op + Vector2i(i - b / 2, j - rijen.size() / 2), kl[l])

## Past dit plaatje hier helemaal op zijn kop, met een beeldpunt over?
func _past(rijen: Array, op: Vector2i) -> bool:
	var b := (rijen[0] as String).length()
	for j in rijen.size():
		for i in b:
			if rijen[j][i] == ".": continue
			var q := op + Vector2i(i - b / 2, j - rijen.size() / 2)
			if q.x < 2 or q.x > _vak.x - 3 or q.y < 1 or q.y > _vak.y - 2: return false
			for x in [-2, 0, 2]: if _g[q.y * _vak.x + q.x + x] < 0: return false
	return true

## Een pixel op zijn gezicht: niet buiten hem, niet op de rand, en niet over iets heen dat ervoor zit.
func _stip(q: Vector2i, k: Color) -> void:
	if q.x < 1 or q.y < 1 or q.x >= _vak.x - 1 or q.y >= _vak.y - 1: return
	var j := q.y * _vak.x + q.x
	if _g[j] < 0 or _g[j + 1] < 0 or _g[j - 1] < 0: return
	if _g[j] != LIJF and _t[j] > _diep + 0.6: return
	_img.set_pixelv(q, k if k.a > 0.99 else _img.get_pixelv(q).lerp(Color(k, 1.0), k.a))

## Waar zijn ogen zitten: [dichtbij, verder weg, hoe zijn huid daar staat].
func _oogplek() -> Array:
	var g: float = _vorm["g"]
	var ver: float = (_vorm.get("ogen", 9.6) + (0.9 if r["ogen"] in ["groot", "glans", "rond"] else 0.0)) * lerpf(1.0, _m, 0.7)
	var a := _op(-0.5, g)
	var b := _op(0.5, g)
	if p["draai"] > 0.6: return [a[0], b[0], b[1]]
	for i in 9:                                                 # op een smal lijf staan ze verder om de hoek
		a = _op(-0.34 - i * 0.035, g)
		b = _op(0.34 + i * 0.035, g)
		if absf(_px(b[0]).x - _px(a[0]).x) >= ver: break
	return [a[0], b[0], b[1]]

func _gezicht(img: Image) -> void:
	_img = img
	var ab := _oogplek()
	var a: Vector3 = ab[0]
	var b: Vector3 = ab[1]
	var pa := Vector2i(_px(a).floor())
	var pb := Vector2i(_px(b).floor())
	var tweede: bool = p["draai"] < 0.6 or (ab[2] as Vector3).dot(KIJK) > 0.30          # rent hij weg, dan zit het verre oog om de hoek
	var smal: bool = r["lijf"] in SMALLE
	for i in 5:                                                 # het verre oog schuift op tot het helemaal op zijn kop past, maar nooit tegen het andere aan
		if absi(pb.x - pa.x) <= 8: break
		var past := true
		for y in range(-2, 3) if smal else range(-3, 4):
			var q := pb + Vector2i(int(_kant) * (2 if smal else 3), y)
			if q.x < 0 or q.x >= _vak.x or _g[clampi(q.y, 0, _vak.y - 1) * _vak.x + q.x] < 0: past = false
		if past: break
		pb.x -= int(_kant)
	var vacht := _patroon(a)
	if p["rood"] > 0.0: vacht = _bloos(vacht, 0.86 * p["rood"])
	var donker: bool = (_verf[0] if p["rood"] == 0.0 else _bloos(_verf[0], 0.86 * p["rood"])).get_luminance() < 0.62
	var kl := {"X": OOG, "o": WIT, "w": WIT, "l": vacht.lerp(WIT, 0.62), "h": vacht * Color(0.86, 0.84, 0.90), "g": Color("#E8B45A") if r["kleur"] == "goud" else vacht.lerp(WIT, 0.2),
		"m": OOG if donker else Color("#8A5A55"), "t": Color("#F08C86")}
	var soort: String = r["ogen"]
	var mid := Vector2i((Vector2(pa + pb) * 0.5).round())
	var zo := Vector2i(1, 0) if _kant > 0 else Vector2i(-1, 0)
	_diep = a.y
	match r["klinker"]:
		"oe":                                                   # een lichte vlek om een oog, zoals bij een hondje
			for y in range(-5, 6):
				for x in range(-5, 6):
					if Vector2(x + 0.3, y * 0.95).length() < 4.9: _stip(pa + Vector2i(x, y), Color(vacht.lerp(WIT, 0.62), 0.62))
		"au": _stempel(["ss....", "sssPs.", ".sPPPs", "..sPss", "....ss"], Vector2i(_px(_op(-0.30, 0.95)[0]).floor()), {"s": Color("#F6D8B4"), "P": Color("#FFF3DF")}, _kant < 0)          # au! een pleister
		"ou":                                                   # goud glinstert
			for q: Array in [[-0.55, 0.85, 0], [0.75, 0.70, 1], [-1.0, 0.25, 1]]:
				var g := Vector2i(_px(_op(q[0], q[1])[0]).floor())
				if q[2] == int(p["zwiep"] != 0.0): _stempel(["..y..", "..w..", "ywwwy", "..w..", "..y.."], g, {"w": WIT, "y": Color("#FFF0B8")})
				else: _stip(g, Color("#FFF0B8"))
	# wangen
	var blos := Color(Color("#F0A0BA") if r["kleur"] in ["biet", "purper"] and p["rood"] == 0.0 else (BLOS if not donker else Color("#F08A90")), 0.75 if p["rood"] == 0.0 else 0.95)
	for q: Vector2i in [Vector2i(-2, 4), Vector2i(-1, 4), Vector2i(0, 4), Vector2i(-2, 5), Vector2i(-1, 5), Vector2i(0, 5)]: _stip(pa + Vector2i(q.x * zo.x, q.y), blos)
	if tweede: for q: Vector2i in [Vector2i(1, 4), Vector2i(2, 4), Vector2i(1, 5), Vector2i(2, 5)]: _stip(pb + Vector2i((q.x - int(r["lijf"] in SMALLE)) * zo.x, q.y), blos)
	# ogen
	var stand: String = p["oog"]
	var paar: Array = TOE[stand] if TOE.has(stand) else (SMAL[soort] if r["lijf"] in SMALLE and SMAL.has(soort) else KIJKERS.get(soort, KIJKERS["gewoon"]))
	var om := _kant < 0 and (stand == "knijp" or soort in ["wimpers", "dromerig"])
	if tweede: _stempel(paar[1], pb, kl, om)
	_stempel(paar[0], pa, kl, om)
	if soort in ["kraal", "stippen"] and not stand in ["knijp", "zorg"]:                     # de stip op de i
		for q: Vector2i in [pa + Vector2i(0, -5), pb + Vector2i(0, -5)] if tweede else [pa + Vector2i(0, -5)]:
			for o: Vector2i in [Vector2i.ZERO, Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)]: _stip(q + o, kl["l"])
	if stand == "zorg":                                          # bezorgde wenkbrauwen: naar het midden toe omhoog
		for o: Vector2i in [Vector2i(-2, -4), Vector2i(-1, -5), Vector2i(0, -5)]: _stip(pa + Vector2i(o.x * zo.x, o.y), Color(OOG, 0.7))
		for o: Vector2i in [Vector2i(1, -4), Vector2i(0, -5), Vector2i(-1, -5)]: _stip(pb + Vector2i(o.x * zo.x, o.y), Color(OOG, 0.7))
	# neus en mond
	if r["klinker"] == "": return
	var mond: String = p["mond"]
	var neus: bool = (r["klinker"] as String).length() == 1              # een korte klinker heeft een neusje
	if mond == "lach": mond = MONDSTAND.get(r["klinker"], "kat" if neus else "lach")
	var waar := mid + Vector2i(zo.x * (1 if tweede else 2), 5 if neus and mond != "open" else 4)
	var schuif := 0
	if tweede and not _past(MONDEN[mond], waar):                         # past hij er niet helemaal op, dan een stukje omhoog of opzij; lukt dat ook niet, dan blijft hij staan
		for o: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(1, -1), Vector2i(2, 0), Vector2i(2, -1), Vector2i(3, 0)]:
			if _past(MONDEN[mond], waar + Vector2i(-o.x * zo.x, o.y)):
				waar += Vector2i(-o.x * zo.x, o.y)
				schuif = o.x
				break
	if neus and mond != "open": _stempel(["nn"], mid + Vector2i(zo.x * (1 - mini(schuif, 1)), 2), {"n": Color("#C8707C") if not donker else Color("#F4B3B5")})
	mond_past = _past(MONDEN[mond], waar)
	_stempel(MONDEN[mond], waar, kl)

# ------------------------------------------------------------------------------------------------ de laatste letter

const ROZE := Color("#F4B3B5")
const HOORNRING := [Color("#F8EBD2"), Color("#F8EBD2"), Color("#DCC6A8")]

func _binnen() -> Color: return _buik if r["buik"] != "" else (_verf[1] if r["kleur"] in ["biet", "zalm", "rood"] else ROZE)          ## roze in roze lijkt op een varken
func _accent() -> Color: return _verf[1] if r["buik"] == "" else _buik

func _paar(f: Callable) -> void:
	for z: float in [1.0, -1.0]: f.call(z)

func _naar(q: Vector3) -> Vector3: return _opzij * q.x + Vector3.UP * q.y + _voor * q.z          ## van zijn eigen richtingen naar de wereld

## Een oor: een plat blad vanaf zijn kop. `langs` is de richting (opzij, omhoog, naar voren), maten zijn lengte, breedte en dikte. Geeft waar de punt zit.
func _oor(zij: float, hoog: float, langs: Vector3, maten: Vector3, kl: Color, binnen = null, punt := 0.0) -> Vector3:
	var b: Vector3 = _kruin(zij, hoog)[0]
	var d := _naar(langs).normalized()
	var l := maten.x * _m
	var z := (_voor + KIJK * 0.6 - d * d.dot(_voor + KIJK * 0.6)).normalized()          # het blad staat recht voor de kijker
	var as_ := Basis(d, z.cross(d), z)
	var c := b + d * l * 0.40
	_bol(c, Vector3(l * 0.5, maten.y * _m, maten.z * _m), as_, kl, OOR, 1.0)
	if punt > 0.0: _bol(c + d * l * 0.36, Vector3(l * 0.32, maten.y * _m * 0.45, maten.z * _m), as_, kl, OOR, 1.2)
	if binnen != null: _bol(c + z * maten.z * _m * 0.62 + d * l * 0.02, Vector3(l * 0.37, maten.y * _m * 0.56, maten.z * _m * 0.7), as_, binnen, OOR)
	return b + d * l * 0.88

## Een plukje haar ergens op: van `a` in de richting `d`.
func _pluk(a: Vector3, d: Vector3, lang: float, dik: float, kl: Color, gr := LIJF, vloei := 0.6, rust := Vector3.ZERO) -> void:
	d = d.normalized()
	_bol(a + d * lang * 0.6 * _m, Vector3(lang, dik, dik) * _m, _langs(d, KIJK), kl, gr, vloei, rust)

## Een pluizige staart langs een lijn: bollen, met plukjes aan de randen die naar de punt wijzen.
func _pluim(pt: Array, dk: Array, kl: Array, lang: float) -> void:
	_keten(pt, dk, kl, STAART, 1.7, 1.6, false)
	for i in range(1, pt.size()):
		var a: Vector3 = pt[i]
		var t: Vector3 = (a - (pt[i - 1] as Vector3)).normalized()
		var zij := t.cross(KIJK).normalized()
		for j in 2:
			var b: Vector3 = (pt[i - 1] as Vector3).lerp(a, 0.35 + 0.5 * j)
			var dik: float = lerpf(dk[i - 1], dk[i], 0.35 + 0.5 * j)
			var k: Color = kl[mini(kl.size() - 1, int((i - 1 + 0.35 + 0.5 * j) / (pt.size() - 1) * kl.size()))]
			for z: float in [-1.0, 1.0]: _pluk(b + zij * z * dik * 0.55, zij * z * 0.75 + t * 0.8, lang, 1.9, k, STAART, 0.8, zij * z * 0.3)

func _kop_konijnenoren() -> void:
	var e: float = minf(p["oor"], 0.0)
	_paar(func(z: float) -> void: _oor(z * 0.50, 1.20, Vector3(z * (0.26 - 0.35 * e), 1.0 + 0.55 * e, -0.20 + 0.3 * e), Vector3(21, 3.5, 1.8), _verf[0], _binnen()))

func _kop_muizenoren() -> void:
	_paar(func(z: float) -> void: _oor(z * 1.0, 0.95, Vector3(z * 0.60, 1.0 + 0.3 * p["oor"], -0.1), Vector3(13.6, 6.6, 1.8), _verf[0], _binnen()))

func _kop_berenoren() -> void:
	_paar(func(z: float) -> void: _oor(z * 0.90, 1.02, Vector3(z * 0.5, 1.0 + 0.2 * p["oor"], -0.05), Vector3(9.4, 4.6, 2.4), _verf[0], _binnen()))

func _kop_flaporen() -> void:
	_paar(func(z: float) -> void: _oor(z * 1.15, 0.62, Vector3(z * 1.0, 0.62 + 0.5 * p["oor"], -0.15), Vector3(17, 7.4, 1.8), _verf[0], _binnen()))

func _kop_jakhalsoren() -> void:
	_paar(func(z: float) -> void: _oor(z * 0.78, 1.05, Vector3(z * (0.32 - 0.3 * minf(p["oor"], 0.0)), 1.0, -0.1), Vector3(15, 4.6, 1.9), _verf[0], _binnen(), 1.0))

func _kop_eekhoornoren() -> void:
	_paar(func(z: float) -> void:
		var q := _oor(z * 0.78, 1.14, Vector3(z * 0.30, 1.0, -0.05), Vector3(12.5, 3.9, 1.9), _verf[0], _binnen(), 1.0)
		for i in 3: _pluk(q, _naar(Vector3(z * 0.30 + (i - 1) * 0.38, 1.0 + 0.3 * p["oor"], 0)), 3.6 if i == 1 else 3.0, 1.1, _verf[2], OOR, 0.3))

func _kop_hertenoren() -> void:
	_paar(func(z: float) -> void: _oor(z * 1.10, 0.75, Vector3(z * 1.0, 0.50 + 0.35 * p["oor"], -0.05), Vector3(15, 3.7, 1.7), _verf[0], _accent(), 1.0))

func _kop_langoren() -> void:
	var oog := _oogplek()
	var e: float = p["oor"]
	for i in 2:
		var z := -1.0 if i == 0 else 1.0
		var u := RECHTS * _kant * z
		var h := 1.02
		var a: Vector3 = _op(z * 1.20, h)[0]
		while h > 0.35 and _px(oog[i]).y - _px(a).y > 13.0 * _m: h -= 0.08; a = _op(z * 1.20, h)[0]
		var pt := [a, a + _naar(Vector3(z * 5.0, 0.6 + 2.0 * e, 0)) * _m, a + _naar(Vector3(z * 7.6, -7.0 + 3.0 * e, 0)) * _m, a + _naar(Vector3(z * 8.0, -15.0 + 3.0 * e, 0)) * _m]
		if not _rug and p["draai"] < 0.6:                       # ze hangen naast zijn ogen, nooit ervoor
			var o: Vector3 = oog[i] + KIJK * (8.0 if i == 0 else 3.0) * _m
			pt = [a + KIJK * (4.0 if i == 0 else 1.5) * _m, o + (u * (5.4 + maxf(e, 0.0)) + BOVEN * (9.5 + 1.5 * e)) * _m, o + (u * (7.8 + 1.5 * maxf(e, 0.0)) + BOVEN * (2.0 + 2.5 * e)) * _m, o + (u * (7.4 + 2.5 * maxf(e, 0.0)) + BOVEN * (-6.5 + 3.5 * e)) * _m]
		_keten(pt, [2.3 * _m, 3.0 * _m, 3.8 * _m, 3.4 * _m], _verf[0].lerp(_verf[2], 0.60) if r["kleur"] != "kleurig" else KLEURIG[0], OOR, 1.4, 1.8)
		

func _kop_uilenpluimen() -> void:
	_paar(func(z: float) -> void:
		var q: Vector3 = _kruin(z * 0.80, 1.05)[0]
		for i in 4: _pluk(q, _naar(Vector3(z * (0.20 + 0.30 * i), 1.0 + 0.25 * p["oor"], -0.1)), 8.6 - 1.0 * i, 2.1, [_verf[2].lerp(_verf[0], 0.35), _accent(), _verf[2].lerp(_verf[0], 0.35), _accent()][i], OOR, 0.0))

func _kop_takjes() -> void:
	_paar(func(z: float) -> void:
		var a: Vector3 = _kruin(z * 0.62, 1.12)[0]
		var b := a + _naar(Vector3(z * 2.0, 8.0, 0)) * _m
		var c := a + _naar(Vector3(z * 6.0, 13.0, 0)) * _m
		var e := b + _naar(Vector3(z * -1.8, 6.5, 0)) * _m
		_keten([a, b, c], [1.6 * _m, 1.4 * _m, 1.1 * _m], TAK, HOORNS, 1.2, 1.0)
		_keten([b, e], [1.2 * _m, 1.0 * _m], TAK, HOORNS, 1.2, 1.0)
		var d := _naar(Vector3(z, 0.6, 0)).normalized()
		_bol(c + d * 1.9 * _m, Vector3(3.3, 2.0, 1.1) * _m, _langs(d, KIJK), BLAD, DING)
		_bol(e + Vector3.UP * 1.0 * _m, Vector3(1.9, 2.3, 1.1) * _m, _eigen(), BLAD, DING))

func _kop_geitenhoorntjes() -> void:
	_paar(func(z: float) -> void:
		var a: Vector3 = _kruin(z * 0.60, 1.15)[0]
		_keten([a, a + _naar(Vector3(z * 1.4, 6.0, -0.4)) * _m, a + _naar(Vector3(z * 3.6, 10.5, -2.6)) * _m, a + _naar(Vector3(z * 6.8, 12.5, -5.0)) * _m], [2.6 * _m, 2.2 * _m, 1.6 * _m, 0.8 * _m], HOORNRING, HOORNS, 1.5, 0.8))

func _kop_ramshoorns() -> void:
	var oog := _oogplek()
	for i in 2:
		var z := -1.0 if i == 0 else 1.0
		var u := RECHTS * _kant * z
		var q := _op(z * 1.05, 0.72)
		var c: Vector3 = (q[0] as Vector3) + ((q[1] as Vector3) * 0.8 + KIJK * 1.5) * _m
		if not _rug and p["draai"] < 0.6:                       # naast zijn ogen, nooit ervoor
			var mis := (absf(_px(oog[i]).x - _px(_kop).x) + 7.0 * _m) - absf(_px(c).x - _px(_kop).x)
			if mis > 0.0: c += u * mis * (0.9 if i == 0 else 0.5) + BOVEN * mis * (0.35 if i == 0 else 0.6)
		var plat := Basis(u, BOVEN, KIJK)
		_keten([c + (u * 1.0 - BOVEN * 4.2) * _m, c + (u * 4.8 - BOVEN * 4.6) * _m, c + (u * 7.6 - BOVEN * 1.6) * _m], [2.0 * _m, 1.7 * _m, 0.8 * _m], HOORNRING[0], HOORNS, 1.2, 0.8)
		_bol(c, Vector3(5.4, 5.8, 2.6) * _m, plat, HOORNRING[0], HOORNS, 0.6)
		_rollen.append([_px(c + KIJK * 2.6 * _m), 5.0 * _m, z * _kant])

func _kop_neushoorntje() -> void:
	var a: Vector3 = _kruin(0.0, 1.22)[0]
	_keten([a, a + _naar(Vector3(0, 7.0, 1.8)) * _m, a + _naar(Vector3(0, 14.0, 2.2)) * _m], [3.3 * _m, 2.3 * _m, 0.9 * _m], HOORNRING, HOORNS, 1.6, 0.8)

func _kop_yakhoorns() -> void:
	_paar(func(z: float) -> void:
		var a: Vector3 = _kruin(z * 1.05, 0.95)[0]
		_keten([a, a + _naar(Vector3(z * 5.4, 1.4, 0)) * _m, a + _naar(Vector3(z * 8.4, 6.0, 0)) * _m, a + _naar(Vector3(z * 7.4, 12.0, 0)) * _m], [2.8 * _m, 2.5 * _m, 1.9 * _m, 0.9 * _m], HOORNRING, HOORNS, 1.6, 0.8))

func _kop_sprieten() -> void:
	_paar(func(z: float) -> void:
		var a: Vector3 = _kruin(z * 0.46, 1.25)[0]
		var w: float = p["zwiep"]
		var b := a + _naar(Vector3(z * 1.6 + 0.8 * w, 8.0, 0)) * _m
		var c := a + _naar(Vector3(z * 5.4 + 2.0 * w, 14.0 + p["oor"], 0)) * _m
		_keten([a, b, c], [0.95 * _m, 0.85 * _m, 0.85 * _m], _verf[2], HOORNS, 1.0, 0.6)
		_bol(c, Vector3.ONE * 3.0 * _m, Basis.IDENTITY, _accent(), DING))

func _kop_i_stip() -> void:
	var a: Vector3 = _kruin(0.0, 1.5)[0]
	var w: float = p["zwiep"]
	var b := a + _naar(Vector3(0.8 * w, 8.0, 0)) * _m
	_keten([a, b], [1.7 * _m, 1.5 * _m], _verf[2], HOORNS, 1.0, 0.8)
	_bol(b + _naar(Vector3(0.8 * w, 6.6 + 1.5 * p["oor"], 0)) * _m, Vector3.ONE * 3.1 * _m, Basis.IDENTITY, _accent(), DING)

func _kop_alpacakuif() -> void:
	_paar(func(z: float) -> void: _oor(z * 0.95, 0.92, Vector3(z * 0.55, 1.0 + 0.3 * p["oor"], -0.1), Vector3(13, 2.9, 1.6), _verf[0], _binnen(), 1.0))
	var a: Vector3 = _kruin(0.15, 1.28)[0]
	for i in 12:
		var h := i * 2.39996
		var st := 1.45 * sqrt(float(i)) * _m
		_bol(a + _opzij * cos(h) * st * 1.35 + _voor * (sin(h) * st * 1.15 + 1.2 * _m) + Vector3.UP * (4.6 - 0.42 * i) * _m, Vector3.ONE * 3.3 * _m, Basis.IDENTITY, _accent(), KUIF, 0.5)

func _kop_zebramanen() -> void:
	for i in 12:
		var q := _om(0.62 - i * 0.235)
		var d: Vector3 = (q[1] as Vector3) + BOVEN * 0.3 + RECHTS * _kant * 0.25 * p["zwiep"]
		_pluk((q[0] as Vector3) + KIJK * (3.4 - 0.35 * i) * _m, d, 5.2 if i < 9 else 4.0, 2.0, _verf[1] if i % 2 == 0 else _verf[2], KUIF, 0.0)

func _kop_dinokam() -> void:
	var kl: Color = _accent() if _verf[0].get_luminance() < 0.78 or r["buik"] != "" else _verf[2]          # licht op donker, donker op licht
	for i in 7:
		var q := _om(0.42 - i * 0.40)
		var n: Vector3 = (q[1] as Vector3)
		n = (n - KIJK * n.dot(KIJK)).normalized()
		var g: float = [4.0, 5.4, 6.4, 6.4, 5.6, 4.6, 3.6][i] * (1.0 + 0.05 * p["oor"])
		var as_ := Basis(n, KIJK.cross(n), KIJK)
		var a: Vector3 = (q[0] as Vector3) + KIJK * 1.5 * _m + n * 0.8 * _m
		_bol(a + n * g * 0.20 * _m, Vector3(g * 0.70, g * 0.62, 1.5) * _m, as_, kl, HOORNS if i % 2 == 0 else DING, 0.0)
		_bol(a + n * g * 0.72 * _m, Vector3(g * 0.56, g * 0.30, 1.3) * _m, as_, kl, HOORNS if i % 2 == 0 else DING, 0.9)

func _kop_cactusbloem() -> void:
	var q := _kruin(-0.40, 1.15)
	var n: Vector3 = ((q[1] as Vector3) + KIJK * 1.2).normalized()
	var a: Vector3 = (q[0] as Vector3) + n * 2.0 * _m
	var u := n.cross(Vector3.UP).normalized()
	var v := u.cross(n)
	var kl := Color("#F8B6C8") if not r["kleur"] in ["biet", "rood", "kleurig", "zalm"] else Color("#FFF3E6")
	for z: float in [-1.0, 1.0]: _pluk(a - n * 1.8 * _m, RECHTS * z + BOVEN * 0.45, 5.4, 1.9, BLAD, HOORNS, 0.2)
	for i in 5: _bol(a + (u * cos(i * TAU / 5 + 0.3) + v * sin(i * TAU / 5 + 0.3)) * 3.4 * _m, Vector3.ONE * 2.5 * _m, Basis.IDENTITY, kl, DING, 0.3)
	_bol(a + n * 1.5 * _m, Vector3.ONE * 2.0 * _m, Basis.IDENTITY, Color("#FBD673"), KUIF)

func _kop_octopuspootjes() -> void:
	var b := clampf(_onder()[1] * 1.05, 9.0, 12.5)
	var z: float = p["zwiep"]
	for i in 7:
		var h := -2.1 + i * 0.62
		var op := 1.5 * maxf(0.0, sin(i * 2.1 + z * 2.0)) * absf(z)
		var a := _w(Vector3(sin(h) * b * 0.45, 0, _rondom(h) * b * 0.45))
		a.y = 5.4 * _m + p["lucht"]
		var c := _w(Vector3(sin(h) * b * 0.80, 0, _rondom(h) * b * 0.80))
		c.y = (2.0 + op) * _m + p["lucht"] * 0.7
		var e := _w(Vector3(sin(h) * (b + 2.5), 0, _rondom(h) * (b + 1.2)))
		e.y = (3.4 + op * 1.6) * _m + p["lucht"] * 0.5
		_keten([a, c, e], [3.0 * _m, 2.5 * _m, 1.6 * _m], [_verf[0], _verf[0], _verf[2].lerp(_verf[0], 0.35)], VOETEN, 1.5, 1.4)
	_kuifje()

func _kop_pluimstaart() -> void:
	_kuifje()
	var a: Vector3 = _stuitje(-2.1, -0.5)
	var z: float = p["zwiep"]
	var pt := [a, a + _naar(Vector3(-4.5, 1.0, -2.0)) * _m, a + _naar(Vector3(-8.0 + 0.8 * z, 8.0, -3.0)) * _m, a + _naar(Vector3(-7.5 + 1.6 * z, 16.0, -3.0)) * _m, a + _naar(Vector3(-10.5 + 2.4 * z, 22.0, -3.0)) * _m]
	_pluim(pt, [2.4 * _m, 4.0 * _m, 5.4 * _m, 4.8 * _m, 1.9 * _m], [_verf[0], _verf[0], _verf[0], _verf[0], _verf[0], _verf[0], _accent(), _accent()], 3.4)

func _kop_wasbeerstaart() -> void:
	_kuifje()
	var a: Vector3 = _stuitje(-2.0, -0.6)
	var z: float = p["zwiep"]
	var d: Color = _verf[2].lerp(_verf[0], 0.15)
	_pluim([a, a + _naar(Vector3(-5.0, 0.6, -1.0)) * _m, a + _naar(Vector3(-10.0, 5.0 + z, -2.0)) * _m, a + _naar(Vector3(-11.5, 14.0 + 2.0 * z, -2.0)) * _m], [3.0 * _m, 3.8 * _m, 4.4 * _m, 2.6 * _m],
		[_verf[0], _verf[0], d, _accent(), d, _accent(), d], 2.6)

func _kop_slangenstaart() -> void:
	_kuifje()
	var a: Vector3 = _stuitje(-2.1, -0.60)
	var z: float = p["zwiep"]
	var pt: Array = [a]
	for q: Vector2 in [Vector2(5.5, 0.5), Vector2(10.5, 4.0), Vector2(10.5 + z, 10.0), Vector2(7.5 - z, 15.0), Vector2(8.5 - z, 21.0), Vector2(13.0 + z, 24.0)]: pt.append(a + (RECHTS * (_kant if _rug else -_kant) * q.x + BOVEN * q.y * 0.86) * _m)
	var d: Color = _verf[2].lerp(_verf[0], 0.25)
	_keten(pt, [2.3 * _m, 2.3 * _m, 2.3 * _m, 2.2 * _m, 2.1 * _m, 1.9 * _m, 1.5 * _m], [_verf[0], _verf[0], d, _verf[0], d, _verf[0], d, _verf[0], d, _accent(), _accent()], STAART, 1.3, 0.8, false)

func _kop_kwaststaart() -> void:
	_kuifje()
	var a: Vector3 = _stuitje(-2.1, -0.4)
	var z: float = p["zwiep"]
	var e := a + _naar(Vector3(-10.0, 12.0 + 2.0 * z, 0)) * _m
	_keten([a, a + _naar(Vector3(-6.5, 0.4, 0)) * _m, a + _naar(Vector3(-10.5, 5.0, 0)) * _m, e], [1.6 * _m, 1.5 * _m, 1.4 * _m, 1.4 * _m], _verf[0], STAART, 1.2, 1.0)
	for i in 5: _pluk(e, _naar(Vector3((i - 2) * -0.38, 1.0, 0)), 4.4 if i == 2 else 3.6, 2.0, _verf[2], KUIF, 0.5)

func _kop_vleugeltjes() -> void:
	_kuifje()
	_paar(func(z: float) -> void:
		var a: Vector3 = _op(z * 1.70, 0.20)[0]
		for i in 4:
			var h: float = 1.0 - i * 0.44 + 0.40 * p["oor"]
			_pluk(a, _naar(Vector3(z * cos(h), sin(h), -0.25)), 8.0 - 1.1 * i, 2.5, _accent().lerp(Color.WHITE, 0.3), KUIF, 0.0))

func _kop_axolotlveertjes() -> void:
	_kuifje()
	_paar(func(z: float) -> void:
		for i in 3:
			var q: Vector3 = _op(z * 1.20, 0.85 - i * 0.42)[0]
			var h: float = 0.95 - i * 0.55 + 0.2 * p["oor"]
			var d := _naar(Vector3(z * cos(h), sin(h), 0)).normalized()
			_bol(q + d * 4.0 * _m, Vector3(6.0, 1.5, 1.3) * _m, _langs(d, KIJK), Color("#EE8FA0"), OOR)
			for j in 4: _bol(q + d * (2.4 + 2.1 * j) * _m + (BOVEN * 1.4 + KIJK * 0.4) * _m, Vector3.ONE * 1.35 * _m, Basis.IDENTITY, Color("#FBC9CE"), OOR))

func _kop_zachte_kraag() -> void:
	_kuifje()
	var oog := _oogplek()
	var ma: Vector3 = ((oog[0] as Vector3) + (oog[1] as Vector3)) * 0.5
	var b := absf(_px(oog[1]).x - _px(oog[0]).x) * 0.5 + 6.4 * _m
	for i in 18:
		var h := i * TAU / 18.0 + 0.1
		if p["draai"] > 0.6 and not _rug and cos(h) > 0.30: continue          # van opzij zit de krans achter zijn gezicht
		var uit := RECHTS * _kant * cos(h) + BOVEN * sin(h)
		var c: Vector3 = ma + RECHTS * _kant * cos(h) * b + BOVEN * (sin(h) * (11.2 if sin(h) > 0.0 else 9.0) - 1.8) * _m + KIJK * (4.6 - 2.2 * absf(cos(h))) * _m
		if _rug or p["draai"] > 0.6:
			var q := _op(0.05 + cos(h) * 0.85, _vorm["g"] + sin(h) * 0.68)
			c = (q[0] as Vector3) + (q[1] as Vector3) * 0.6 * _m
		if _rug and c.y < 1.0 * _m: continue
		var laag := _px(c).y - (VOET.y + 2.5)                     # onderaan wordt de krans plat, in plaats van door de vloer te zakken
		if laag > 0.0 and VOET.y + 2.5 - _px(ma).y < 7.0 * _m: continue           # zit zijn gezicht vlak bij de vloer, dan is er onder zijn kin geen plaats
		if laag > 0.0: c += BOVEN * laag / 0.866
		_pluk(c - uit * 1.2 * _m, uit + Vector3.DOWN * 0.15, 4.4, 2.5, _accent(), KUIF, 0.5, KIJK * 0.35)

## Een plukje dat boven uit zijn kruin steekt en naar voren waait, voor wie niets op zijn kop heeft. Van dezelfde groep als het lijf: dan komt er geen lijntje omheen.
func _kuifje() -> void:
	var a: Vector3 = _op(0.15, 1.40)[0]
	_pluk(a, _naar(Vector3(0.20, 1.0, 0.1)), 5.6, 1.8, _verf[0], LIJF, 0.6)
	_pluk(a + _opzij * 1.6 * _m, _naar(Vector3(0.95, 0.75, 0.1)), 4.4, 1.6, _verf[0], LIJF, 0.6)
	_pluk(a - _opzij * 1.4 * _m, _naar(Vector3(-0.15, 1.0, 0.1)), 3.6, 1.6, _verf[0], LIJF, 0.6)
