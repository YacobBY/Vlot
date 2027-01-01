# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De koppen van Schrappen. Bij elke kop hoort een functie die uit de woorden die er nog staan uitrekent wat er op de foto gebeurt: de kop is wat er gebeurt.
##   "kop"    de hele kop         "soort"  per woord: N naam, W werkwoord, P voorzetsel, L lidwoord, A hoe het is, B ander woord, X hoort bij het werkwoord (op, terug)
##   "mooi"   een vondst die je makkelijk mist, en "tip" wat Enzo daar na het drukken over laat vallen
##   "regels" zoveel regels passen er, in letters van "px" (28 als er niets staat)      "beeld"  func(w: Dictionary) -> {"decor", "delen", "weer", "lezer": [wie, tekst, gevoel]}
## In `w` staan de woorden die er nog zijn, in kleine letters. Zo'n functie moet met elke greep uit de woorden iets laten zien, ook met de gekste.

const ZEE := {"plaat": "zeekant"}
const KAMER := {"plaat": "binnen"}
const KEUKEN := {"plaat": "keuken"}
const VAART := {"plaat": "vaart"}
const MARKT := {"plaat": "breedmarkt", "x": 142, "y": 112}
const PLEIN := {"plaat": "breedgracht", "x": 128, "y": 176}


static func lijst() -> Array: return [
	{"id": "water", "kop": "Burgemeester bijna in het water gevallen", "soort": "NBPLNW", "regels": 2, "px": 30, "beeld": _water, "mooi": "Water gevallen", "tip": "Misschien is er helemaal niemand gevallen. Misschien is er alleen...", "enzo": "Die kop past niet. Streep er maar een woord uit, dan..."},
	{"id": "brood", "kop": "Bakker gooit oud brood naar hongerige meeuwen", "soort": "NWANPAN", "regels": 2, "px": 30, "beeld": _brood, "mooi": "Bakker gooit meeuwen", "tip": "En als hij nou geen brood gooit, maar de...", "enzo": "De bakker gooit iets naar de meeuwen. Of hij gooit de..."},
	{"id": "krant", "kop": "Geit eet hele krant van buurman op", "soort": "NWANPNX", "regels": 1, "px": 28, "beeld": _krant, "mooi": "Geit eet buurman op", "tip": "Zonder krant eet ze nog steeds door. Alleen eet ze dan de...", "enzo": "Een regel, meer plek is er niet. Als je nu alleen de krant weghaalt, dan eet ze..."},
	{"id": "reiger", "kop": "Reiger zegt drie uur lang helemaal niets", "soort": "NWANBBB", "regels": 1, "px": 28, "beeld": _reiger, "mooi": "Reiger lang", "tip": "Hij is trouwens ook heel...", "enzo": "Ik was erbij. Hij zei..."},
	{"id": "piano", "kop": "Wezel tilt zware piano met een poot op", "soort": "NWANPLNX", "regels": 2, "px": 33, "beeld": _piano, "mooi": "Wezel tilt een poot op", "tip": "Laat die piano eens weg. Dan tilt hij alleen nog maar zijn...", "enzo": "Sterk beest. Pas wel op dat hij niet alleen zijn poot..."},
	{"id": "ring", "kop": "Ekster steelt ring uit etalage maar brengt hem netjes terug", "soort": "NWNPNBWNBX", "regels": 2, "px": 30, "beeld": _ring, "mooi": "Ekster steelt etalage", "tip": "Een ring is klein. Ze kan ook gewoon de hele...", "enzo": "Dat ze hem terugbracht, past er niet meer bij. Dus dan staat er..."},
	{"id": "brug", "kop": "Brug gaat vandaag niet open voor grote boot", "soort": "NWBBXPAN", "regels": 2, "px": 32, "beeld": _brug, "mooi": "Brug gaat", "tip": "Hij gaat niet open. Misschien gaat hij dan gewoon...", "enzo": "Ik hoorde dat de brug vandaag niet..."},
	{"id": "zeehond", "kop": "Zeehond slaapt al dagen in bed van burgemeester", "soort": "NWBNPNPN", "regels": 2, "px": 32, "beeld": _zeehond, "mooi": "Zeehond burgemeester", "tip": "Twee woorden zijn genoeg. Dan is hij opeens de...", "enzo": "Het hotel was vol. Dus toen ging hij maar in..."},
	{"id": "storm", "kop": "Storm blaast hoeden van hele markt de zee in", "soort": "NWNPANLNX", "regels": 2, "px": 33, "beeld": _storm, "mooi": "Storm blaast hele markt de zee in", "tip": "Het waren niet alleen de hoeden. Als je goed kijkt, was het de hele...", "enzo": "Waaide dat even! Alle hoeden de..."},
	{"id": "kaas", "kop": "Vos vindt verloren koffer vol kaas terug", "soort": "NWANANX", "regels": 1, "px": 28, "beeld": _kaas, "mooi": "Vos vol kaas", "tip": "Wie was er nou vol? De koffer, of de...", "enzo": "Ik ruik iets. Dat kan alleen maar..."},
	{"id": "friet", "kop": "Meeuw pikt zak friet van tafel bij snackbar", "soort": "NWANPNPN", "regels": 1, "px": 28, "beeld": _friet, "mooi": "Meeuw pikt snackbar", "tip": "Friet is maar een hapje. Hij kan ook de hele...", "enzo": "Dat doen ze nou altijd, die..."},
	{"id": "band", "kop": "Otter vaart nooit meer zonder zwemband", "soort": "NWBBPN", "regels": 2, "px": 34, "beeld": _band, "mooi": "Otter vaart zwemband", "tip": "Een boot heb je niet nodig. Je vaart gewoon in je...", "enzo": "Hij is ook een keer bijna..."},
	{"id": "pan", "kop": "Kok laat boze vis uit grote pan ontsnappen", "soort": "NWANPANX", "regels": 2, "px": 33, "beeld": _pan, "mooi": "Kok laat pan ontsnappen", "tip": "En als die vis nou braaf blijft zitten, wat loopt er dan...", "enzo": "Het was heel stil in de keuken, en toen hoorde ik..."},
	{"id": "broek", "kop": "Agent zoekt eigenaar van heel grote onderbroek", "soort": "NWNPBAN", "regels": 2, "px": 32, "beeld": _broek, "mooi": "Agent zoekt onderbroek", "tip": "Laat de eigenaar eens weg. Wat is die agent dan kwijt? Zijn...", "enzo": "Hij hing aan de lijn bij de kade. Hij is zo groot als een..."},
	{"id": "kat", "kop": "Kat na drie dagen zoeken onder eigen bed gevonden", "soort": "NPANWPANW", "regels": 2, "px": 32, "beeld": _kat, "mooi": "Kat drie", "tip": "Hoeveel dagen waren het? Of hoeveel...", "enzo": "De hele stad liep te roepen, en al die tijd lag ze gewoon..."},
]

# ------------------------------------------------------------------ hulpjes

static func dier(wie: String, h: String, x: float, y: float, k := 0, meer := {}) -> Dictionary: return {"dier": wie, "h": h, "x": x, "y": y, "k": k}.merged(meer, true)
static func ding(wat: String, x: float, y: float, meer := {}) -> Dictionary: return {"ding": wat, "x": x, "y": y}.merged(meer, true)
## Iemand, maar wie? Het staat er niet meer.
static func iemand(x: float, y: float, meer := {}) -> Dictionary: return {"id": "schim", "dier": "poes", "h": "rust", "x": x, "y": y, "k": 0, "schim": true, "uit": "vraag"}.merged(meer, true)
static func een(w: Dictionary, woorden: Array) -> bool: return woorden.any(func(q: String) -> bool: return w.has(q))
static func al(w: Dictionary, woorden: Array) -> bool: return woorden.all(func(q: String) -> bool: return w.has(q))
static func uit(decor: Dictionary, delen: Array, lezer: Array, meer := {}) -> Dictionary: return {"decor": decor, "delen": delen, "lezer": lezer}.merged(meer, true)

## Is het nog een zin, of houdt hij ergens midden in op? Na een lidwoord, een voorzetsel of een woord als "grote" moet nog iets komen.
static func stuk(soorten: String) -> bool:
	for i in soorten.length():
		var s := soorten[i]
		var na := soorten[i + 1] if i + 1 < soorten.length() else ""
		if s in ["L", "P"] and not na in ["N", "A", "L", "B"]: return true
		if s == "A" and not na in ["N", "A"]: return true
	return soorten == ""

# ------------------------------------------------------------------ 1. de burgemeester en het water

static func _water(w: Dictionary) -> Dictionary:
	var wie := w.has("burgemeester")
	var bijna := w.has("bijna")
	var val := w.has("gevallen")
	var water := w.has("water")
	var in_ := w.has("in") and water
	var b := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("olifant", h, x, y, 0, {"id": "b"}.merged(meer, true)) if wie else iemand(x, y, {"id": "b", "h": h}.merged(meer, true))
	if not wie and not in_ and not bijna and water and val: return uit(ZEE, [dier("eend", "blij", 70, 118, 0), dier("meeuw", "kijk", 30, 98, 0)], ["eend", "Water gevallen? Ja, dat heet regen. Heerlijk!", "blij"], {"weer": "regen"})
	if not wie and not val and water: return uit(ZEE, [ding("hoed", 168, 92, {"diep": 3, "wieg": 1.5})] + ([dier("eend", "drijft", 196, 84, 3, {"diep": 2, "wieg": 1.0})] if in_ else []), ["meeuw", "Ik zie een hoed in het water. Is dat nieuws? Waar is de rest?", "neutraal"])
	if in_ and not bijna:
		if val: return uit(ZEE, [b.call("schrik", 180, 92, {"diep": 24, "wieg": 1.5, "uit": "schrik"}), dier("meeuw@foto", "foto", 62, 112, 0), ding("zwemband", 98, 136, {"ga": [18, -14, 1.6, "weer"]})], ["olifant", "Ik sta hier kurkdroog mijn krant te lezen! En ik lig in het water?" if wie else "Wie ligt er dan in het water? Ik toch niet?", "boos"])
		return uit(ZEE, [b.call("blij", 170, 96, {"diep": 24, "wieg": 2.0}), dier("eend", "drijft", 224, 78, 3, {"diep": 2, "wieg": 1.0}), dier("poes@speler", "wuif", 66, 120, 0)], ["zeehond", "Hij zwemt! Wat sportief van onze burgemeester." if wie else "Er zwemt iemand. Heerlijk. Ik ga ook.", "blij"])
	if bijna and water: return uit(ZEE, [b.call("schrik", 118, 116, {"draai": 17.0, "tril": 0.7, "uit": "zweet"}), dier("zeehond", "schrik", 48, 122, 0), dier("meeuw@foto", "foto", 92, 142, 0)], ["olifant", "Bijna! Er is niets gebeurd. Maar fijn dat iedereen het nu weet.", "neutraal"])
	if val and bijna: return uit(ZEE, [b.call("schrik", 76, 124, {"draai": -14.0, "tril": 0.7}), ding("koek", 92, 132, {"plat": true})], ["poes", "Bijna gevallen. Waar? Waarover? Ik wil alles weten!", "blij"])
	if val: return uit(ZEE, [b.call("schrik", 66, 128, {"draai": -82.0, "as": -14.0, "uit": "sterren", "wolkje": [-30, -34]}), dier("hond@postbode", "schrik", 132, 148, 3)], ["hond", "Is hij gevallen? Van de trap? Uit een boom? Ik durf het niet te vragen.", "schrik"])
	if water: return uit(ZEE, [b.call("blij", 70, 122), ding("emmer_vol", 112, 134)], ["geit", "Burgemeester water? Ik snap het niet, maar ik krijg er dorst van.", "neutraal"])
	if bijna: return uit(ZEE, [b.call("rust", -14, 124, {"k": 0})] if wie else [], ["kip", "Hij is er bijna. Ik zie zijn slurf al.", "blij"] if wie else ["uil", "Bijna. Bijna wat?", "neutraal"])
	if wie: return uit(ZEE, [b.call("blij", 78, 122), ding("vlag_rood", 30, 104), ding("vlag_blauw", 128, 140)], ["olifant", "Mooi. Kort. Over mij. Dit is de beste kop die jullie ooit hadden.", "blij"])
	return uit(ZEE, [dier("meeuw", "kijk", 64, 112)], ["uil", "Er staat eigenlijk niets. En toch heb ik het twee keer gelezen.", "neutraal"])

# ------------------------------------------------------------------ 2. de bakker en de meeuwen

static func _brood(w: Dictionary) -> Dictionary:
	var wie := w.has("bakker")
	var gooit := w.has("gooit")
	var brood := w.has("brood")
	var naar := w.has("naar")
	var meeuw := w.has("meeuwen")
	var honger := w.has("hongerige")
	var oud := w.has("oud")
	var d: Array = []
	if wie:
		if gooit: d.append(dier("kangoeroe@bakker", "wuif", 52, 126, 0, {"id": "bakker"}))
		elif oud and not brood: d.append(dier("kangoeroe@bakker", "sip", 92, 130, 0, {"id": "bakker", "kleur": Color(0.78, 0.78, 0.84), "draai": 7.0}))
		else: d.append(dier("kangoeroe@bakker", "blij", 52, 126, 0, {"id": "bakker"}))
	elif gooit: d.append(iemand(52, 124, {"id": "bakker", "h": "wuif"}))
	var gooit_ze := gooit and meeuw and not naar and not brood
	if meeuw:
		var n := 5 if honger else 3
		for i in n:
			var m := {"id": "m%d" % i}
			if oud and not brood: m["kleur"] = Color(0.80, 0.78, 0.74)
			if gooit_ze: d.append(dier("meeuw", "schrik", 88 + i * 33, [84, 62, 54, 66, 92][i], 3, m.merged({"draai": -40.0 + i * 55.0, "plat": true, "tril": 0.6}, true)))
			elif honger and (brood or naar or gooit): d.append(dier("meeuw", "krijst", [134, 170, 206, 150, 228][i], [112, 130, 108, 148, 140][i], 3, m.merged({"hop": 4.0}, true)))
			elif honger: d.append(dier("meeuw", "krijst", [110, 150, 190, 130, 214][i], [116, 132, 112, 150, 140][i], 3, m))
			else: d.append(dier("meeuw", "kijk", [150, 186, 214][i], [118, 136, 114][i], 3, m))
	if brood:
		var kleur := Color(0.62, 0.72, 0.52) if oud else Color.WHITE
		if gooit:
			for i in 3: d.append(ding("brood", 84 + i * 26, 88 - [0, 12, 4][i], {"id": "brood%d" % i, "kleur": kleur, "plat": true, "ga": [22, -5, 0.8, "weer"], "draai": [-20.0, 10.0, 34.0][i]}))
		elif naar and meeuw: for i in 3: d.append(ding("brood", 74 + i * 20, 130 - i * 2, {"id": "brood%d" % i, "kleur": kleur, "hop": 5.0}))
		else: for i in 3: d.append(ding("brood", 92 + i * 9, 142 - (7 if i == 1 else 0), {"id": "brood%d" % i, "kleur": kleur, "z": 142 + i}))
	elif gooit and naar: d.append(ding("hoed", 102, 84, {"plat": true, "ga": [30, -6, 0.9, "weer"], "draai": 24.0}))
	var lezer: Array = ["meeuw", "Eindelijk iemand die aan ons denkt. Het mag wel verser.", "blij"]
	if gooit_ze: lezer = ["meeuw", "Ik ben gegooid? Dat wist ik niet! Ik dacht dat ik vloog.", "schrik"]
	elif brood and gooit and not meeuw: lezer = ["geit", "Hij gooit brood. Waar? Zeg waar! Ik heb mijn servet al om.", "blij"]
	elif brood and gooit and not oud: lezer = ["kangoeroe", "Vers brood? Ik gooi alleen oud brood. Nu wil iedereen dat ik gooi!", "boos"]
	elif gooit and naar and not brood: lezer = ["meeuw", "Hij gooit naar ons! Wat hebben wij nu weer gedaan?", "boos"]
	elif gooit: lezer = ["ekster", "De bakker gooit. Prima. Ik blijf vandaag wel binnen.", "neutraal"]
	elif wie and oud and not brood: lezer = ["kangoeroe", "Oud? Ik? Kneed jij maar eens tien kilo deeg, dan praten we verder.", "boos"]
	elif wie and meeuw: lezer = ["kangoeroe", "Nu denken ze dat ik meeuwen verkoop. Per stuk of per ons?", "neutraal"]
	elif wie and brood: lezer = ["geit", "De bakker heeft brood. Dat is toch geen nieuws?", "neutraal"]
	elif brood: lezer = ["muis", "Brood! Meer hoef ik niet te weten.", "blij"]
	elif meeuw: lezer = ["haas", "Meeuwen? Hongerig? Ik hou mijn boterham binnen." if honger else "Meeuwen. Tja. Die zijn er altijd.", "schrik" if honger else "neutraal"]
	elif d.is_empty(): lezer = ["uil", "Ik mis iets. Alles, om precies te zijn.", "neutraal"]
	return uit(PLEIN, d, lezer)

# ------------------------------------------------------------------ 3. de geit en de krant

static func _krant(w: Dictionary) -> Dictionary:
	var geit := w.has("geit")
	var eet := w.has("eet")
	var krant := w.has("krant")
	var hele := w.has("hele")
	var buur := w.has("buurman")
	var van := w.has("van")
	var op := w.has("op")
	var d: Array = []
	var eet_buur := eet and buur and not krant and not van
	var g := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("geit", h, x, y, 0, {"id": "geit"}.merged(meer, true)) if geit else iemand(x, y, {"id": "geit", "h": h, "dier": "haas"}.merged(meer, true))
	if eet_buur:
		d.append(g.call("rust", 118, 130, {"sx": 1.75, "sy": 1.3, "tril": 0.35, "zegt": "Hallo? Het is hier donker!", "wolkje": [-58, -40]}))
		d.append(ding("hoed", 196, 142))
		d.append(ding("bril", 222, 130, {"plat": true}))
		return uit(MARKT, d, ["ezel", "Ik ben de buurman! Ik sta hier gewoon! Kijk dan!", "schrik"])
	if eet and krant:
		d.append(g.call("hap", 104, 128))
		d.append(ding("krant", 142, 124, {"id": "k", "uit": "kruimels", "plat": true, "wolkje": [-4, 0]} if not hele else {"id": "k", "uit": "kruimels", "s": 0.5, "plat": true, "wolkje": [-4, 0]}))
		if buur: d.append(dier("ezel", "schrik", 196, 132, 3, {"id": "buur"}))
		return uit(MARKT, d, ["geit", "Het sportkatern was taai. De weersverwachting was droog.", "blij"] if geit else ["ezel", "Mijn krant is op! En niemand schrijft op wie het deed.", "boos"])
	if eet:
		d.append(g.call("hap", 116, 130, {"uit": "kruimels", "wolkje": [22, -22]}))
		if buur: d.append(dier("ezel", "sip", 192, 132, 3, {"id": "buur"}))
		return uit(MARKT, d, ["wezel", "Geit eet. Ja. Dat deed ze gisteren ook al.", "neutraal"] if geit else ["geit", "Eet? Is dat een vraag? Dan is mijn antwoord ja.", "blij"])
	if op and not krant:                                       # op = moe
		if geit: d.append(g.call("slaapt", 92, 134, {"uit": "zzz"}))
		if buur: d.append(dier("ezel", "slaapt", 176, 136, 3, {"id": "buur", "uit": "zzz"}))
		return uit(MARKT, d, ["ezel", "Ik ben op, ja. Al weken. Fijn dat iemand het eens opschrijft.", "sip"] if buur else ["geit", "Ik ben niet op! Ik deed even mijn ogen dicht.", "boos"]) if geit or buur else uit(MARKT, d, ["uil", "Op? Waarop? Waarvan? Waarheen?", "neutraal"])
	if krant and op:
		if geit: return uit(MARKT, [g.call("blij", 110, 130), ding("krant", 124, 92, {"id": "k", "z": 200, "plat": true, "draai": -8.0})] + ([dier("ezel", "blij", 184, 132, 3, {"id": "buur"})] if buur else []), ["geit", "Met een krant op? Dat is een hoed, hoor. Van papier, met mode erin.", "blij"])
		return uit(MARKT, [ding("bordje", 120, 126), dier("ezel", "sip", 168, 134, 3, {"id": "buur"})], ["ezel", "De krant is op. Uitverkocht! En ik had net zin in een puzzel.", "sip"])
	if krant:
		if geit: d.append(g.call("rust", 96, 130))
		if buur: d.append(dier("ezel", "blij", 176, 132, 3, {"id": "buur"}))
		d.append(ding("krant", 134, 140, {"id": "k", "s": 2.0 if hele else 1.0}))
		return uit(MARKT, d, ["ezel", "Ja, dat is mijn krant. En van wie is het nieuws?", "blij"] if buur else ["haas", "Het nieuws van vandaag: er is een krant. Wat een vondst.", "neutraal"])
	if geit: d.append(g.call("blij", 104, 130))
	if buur: d.append(dier("ezel", "blij" if not geit else "wuif", 176, 132, 3, {"id": "buur"}))
	return uit(MARKT, d, ["geit", "De hele geit staat erin! Van mijn hoorns tot mijn staart.", "blij"] if geit and hele else ["ezel", "Is Geit van mij? Sinds wanneer? Wat eet ze?", "schrik"] if geit and buur else ["geit", "Kijk, ik sta in de krant. En ik eet hem niet eens op.", "blij"] if geit else ["ezel", "Hoi.", "blij"] if buur else ["uil", "Een lege foto van een leeg plein. Ik knip hem uit.", "blij"])

# ------------------------------------------------------------------ 4. de reiger zegt iets

static func _reiger(w: Dictionary) -> Dictionary:
	var r := w.has("reiger")
	var zegt := w.has("zegt")
	var drie := w.has("drie")
	var uur := w.has("uur")
	var lang := w.has("lang")
	var helemaal := w.has("helemaal")
	var niets := w.has("niets")
	var d: Array = [ding("podium", 72, 154, {"z": 152}), ding("microfoon", 82, 117, {"z": 153, "plat": true})]
	var m := {"id": "r", "z": 100}
	var publiek := "kijk"
	var lezer: Array = ["ekster", "Ik heb elk woord opgeschreven. Kijk maar: niets.", "neutraal"]
	var meer := {}
	if not r and not zegt and niets: return uit({"kleur": Color("e9dfc8")}, [], ["uil", "Niets. Helemaal niets. Het mooiste nieuws van het jaar." if helemaal else "Niets. Dat kan ik iedereen aanraden.", "blij"])
	if zegt and niets:
		m["denkt"] = "..."
		if uur and lang:
			publiek = "slaapt"
			meer["weer"] = "nacht"
			lezer = ["zeehond", "Ik werd wakker, en hij was nog steeds aan het niets zeggen.", "neutraal"]
		elif uur and drie: lezer = ["haas", "Om drie uur zegt hij niets. En om vier uur? Dat moet erbij!", "schrik"]
	elif zegt:
		if uur and lang:
			m["zegt"] = "Bla bla bla bla bla bla bla bla bla bla bla..."
			publiek = "slaapt"
			lezer = ["reiger", "Drie uur lang, en elk woord was nodig. Ik zal het uitleggen.", "blij"]
		elif uur: 
			m["zegt"] = "Drie uur." if drie else "Uur."
			d.append(ding("tv_klok", 206, 70, {"plat": true}))
			lezer = ["haas", "Drie uur! Is het al drie uur? Ik ben te laat!", "schrik"] if drie else ["uil", "Uur. Hij zegt: uur. Diep.", "neutraal"]
		elif drie:
			m["zegt"] = "Drie."
			lezer = ["mier", "Drie. Duidelijk. Zo moet hij altijd praten.", "blij"]
		elif lang:
			m["zegt"] = "Goeoeoeoeoeoedemorgen." if not helemaal else "Helemaaaaaaaaal."
			lezer = ["geit", "Hij was nog niet klaar met goedemorgen, toen was het middag.", "neutraal"]
		elif helemaal:
			m["zegt"] = "Helemaal."
			lezer = ["reiger", "Ik zei helemaal. En daar sta ik helemaal achter.", "blij"]
		else:
			m["zegt"] = "Dank u voor uw vraag."
			lezer = ["reiger", "Ik zeg! Precies. Dat is mijn werk.", "blij"]
	elif r:
		if niets:
			m["a"] = 0.28
			publiek = "schrik"
			lezer = ["reiger", "Reiger niets? Ik ben er! Ik ben er helemaal!", "boos"] if helemaal else ["reiger", "Niets? Ik? Ik ben woordvoerder!", "boos"]
		elif lang:
			m.merge({"sy": 1.75, "sx": 0.95})
			publiek = "schrik"
			lezer = ["reiger", "Het klopt. Ik ben lang. Dank u wel, eindelijk een eerlijke krant.", "blij"]
		elif uur or drie:
			d.append(ding("tv_klok", 196, 78, {"plat": true}))
			lezer = ["wezel", "Reiger om drie uur. Prima, dan kom ik om vier uur.", "blij"]
		else: lezer = ["reiger", "Mijn naam. Groot. Meer hoeft er echt niet in.", "blij"]
	elif niets: pass
	else: lezer = ["uil", "Ik lees het nog een keer. Nee. Ik weet het niet.", "neutraal"]
	if r: d.append(dier("reiger", "praat" if m.has("zegt") else "rust", 64, 138, 0, m))
	elif zegt: d.append(iemand(64, 134, {"id": "r", "z": 100}.merged({"zegt": m.get("zegt", m.get("denkt", "..."))}, true)))
	for q: Array in [["wezel", 134, 138], ["eend", 162, 154], ["ekster", 196, 134], ["geit", 222, 156]]:
		var p := {"id": "p_" + str(q[0])}
		if publiek == "slaapt": p["uit"] = "zzz"
		d.append(dier(q[0], publiek, q[1], q[2], 3, p))
	return uit(MARKT, d, lezer, meer)

# ------------------------------------------------------------------ 5. de wezel en de piano

static func _piano(w: Dictionary) -> Dictionary:
	var wezel := w.has("wezel")
	var tilt := w.has("tilt")
	var piano := w.has("piano")
	var zwaar := w.has("zware")
	var een_poot := al(w, ["met", "een", "poot"])
	var poot := w.has("poot")
	var d: Array = []
	var z := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("wezel", h, x, y, 0, {"id": "wezel"}.merged(meer, true)) if wezel else iemand(x, y, {"id": "wezel", "h": h}.merged(meer, true))
	if tilt and piano:
		d.append(z.call("wuif" if een_poot else "schrik", 130, 162, {"uit": "zweet"} if not een_poot or zwaar and not poot else {}))
		d.append(ding("band_piano", 100, 92, {"id": "piano", "z": 100, "plat": true, "draai": -7.0 if een_poot else 0.0, "tril": 0.0 if een_poot else 0.8}))
		d.append(dier("haas", "juich" if een_poot else "schrik", 198, 142, 3))
		d.append(dier("kip", "schrik", 40, 148, 0))
		return uit(PLEIN, d, ["wezel", "Met een poot, ja. Met de andere hield ik mijn jas vast.", "blij"] if een_poot and wezel else ["wezel", "Zwaar? Nou. Ik heb er nu drie lange armen van.", "neutraal"] if wezel else ["beer", "Wie was dat? Ik wil hem huren. Ik ga zaterdag verhuizen.", "blij"])
	if tilt and poot:
		d.append(z.call("rust", 128, 134, {"draai": -16.0, "as": 0.0}))
		d.append(ding("lantaarnpaal", 102, 128))
		d.append(dier("das", "rust", 186, 128, 1))
		d.append(dier("kip", "rust", 212, 146, 1))
		return uit(PLEIN, d, ["wezel", "Ik... nee! Ik controleerde die lantaarn. Met mijn poot. Omhoog.", "schrik"] if wezel else ["hond", "Poot op bij de lantaarn. Heel gewoon. Wat is hier het nieuws?", "neutraal"])
	if tilt: return uit(PLEIN, [z.call("schrik", 118, 138, {"uit": "zweet"}), ding("kist" if zwaar else "krukje", 122, 102, {"id": "last", "z": 200, "plat": true})], ["haas", "Hij tilt. Wat tilt hij? Schiet op, ik moet zo weg!", "schrik"])
	if piano:
		if poot: d.append(ding("band_piano", 92, 126, {"id": "piano", "draai": -14.0, "as": 0.0}))
		else: d.append(ding("band_piano", 86, 126, {"id": "piano", "uit": "noten" if wezel else "", "wolkje": [30, -66]} if wezel else {"id": "piano"}))
		if wezel: d.append(z.call("blij", 148, 138, {"k": 2}))
		if wezel: d.append(dier("haas", "blij", 204, 138, 3))
		return uit(PLEIN, d, ["wezel", "Een piano voor mij? En ik kan alleen maar Vader Jacob.", "blij"] if wezel else ["beer", "Piano met een poot. Het zijn er vier, hoor. Ik heb ze geteld.", "neutraal"] if poot else ["beer", "Er staat een piano op straat. Is hij van iemand?", "neutraal"])
	if wezel: return uit(PLEIN, [z.call("wuif" if poot else "blij", 122, 136)], ["wezel", "Met een poot? Ik heb er vier! Dit ga ik uitzoeken." if poot else "Dat ben ik. Ik zwaai nooit, maar nu even wel.", "schrik" if poot else "blij"])
	return uit(PLEIN, [dier("kip", "kijk", 122, 138)], ["kip", "Ik stond er toevallig. Ik sta nooit in de krant!", "blij"])

# ------------------------------------------------------------------ 6. de ekster en de ring

static func _ring(w: Dictionary) -> Dictionary:
	var e := w.has("ekster")
	var steelt := w.has("steelt")
	var ring := w.has("ring")
	var raam := w.has("etalage")
	var terug_ := w.has("brengt") and w.has("terug")
	var hem := w.has("hem")
	var v := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("ekster", h, x, y, 0, {"id": "ekster"}.merged(meer, true)) if e else iemand(x, y, {"id": "ekster", "h": h, "dier": "meeuw"}.merged(meer, true))
	var d: Array = []
	if steelt and not ring and raam and not w.has("uit"):
		d = [v.call("vlieg", 146, 54, {"plat": true, "hop": 2.0, "z": 89}), ding("etalage", 146, 122, {"id": "raam", "plat": true, "wieg": 2.0, "z": 90, "s": 0.8}), dier("das", "schrik", 62, 142, 0, {"uit": "schrik"}), dier("poes", "schrik", 218, 150, 3)]
		return uit(MARKT, d, ["zeehond", "Het hele winkelraam? Met de gordijnen? Hoe sterk is die vogel?", "schrik"])
	if steelt and not ring and hem:
		d = [v.call("vlieg", 166, 66, {"plat": true, "hop": 2.0, "z": 89}), dier("das", "schrik", 166, 116, 0, {"id": "das", "plat": true, "wieg": 2.0, "z": 90, "wolkje": [40, 30], "zegt": "Zet mij neer!" if not terug_ else "Dank je."}), ding("etalage", 62, 124, {"id": "raam"})]
		return uit(MARKT, d, ["das", "Gestolen en weer teruggebracht. En niemand miste mij." if terug_ else "Hem? Mij? Ik ben agent! Je kunt mij niet stelen!", "boos"])
	if ring and steelt and not terug_:
		d = [ding("etalage_leeg", 84, 118, {"id": "raam"}), v.call("vlieg", 176, 70, {"plat": true, "ga": [30, -14, 1.5, "weer"]}), ding("ring", 198, 76, {"id": "ring", "plat": true, "z": 300, "ga": [30, -14, 1.5, "weer"]}), dier("das", "loop", 136, 146, 0, {"id": "das", "roept": "Houd de dief!"})]
		return uit(MARKT, d, ["ekster", "En dat ik hem terugbracht? Waar staat dat? Waar staat dat?!", "boos"] if e else ["das", "Gestolen! Door wie? Dat had er toch wel even bij gemogen.", "boos"])
	if steelt and not ring:
		d = [ding("etalage", 84, 118, {"id": "raam"}), v.call("loop", 158, 138, {}), dier("das", "kijk", 214, 140, 3, {"id": "das"})]
		return uit(MARKT, d, ["das", "Ze steelt. Wat steelt ze? Ik heb mijn boekje al klaar.", "neutraal"])
	if ring and terug_ or w.has("brengt") and (ring or hem):
		d = [ding("etalage", 84, 118, {"id": "raam"}), v.call("blij", 142, 134, {"k": 3}), ding("ring", 126, 110, {"id": "ring", "plat": true, "z": 300, "hop": 2.0}), dier("das", "blij", 196, 142, 3, {"id": "das"})]
		return uit(MARKT, d, ["ekster", "Zo is het goed. Netjes teruggebracht, staat er. En de rest... tja.", "blij"] if not steelt else ["ekster", "Alles staat erin. Ook dat van dat stelen. Jammer.", "sip"])
	if ring:
		d = [ding("etalage", 84, 118, {"id": "raam"})] if raam else []
		if e: d.append(v.call("blij", 158, 138, {"k": 3}))
		d.append(ding("ring", 126, 142, {"id": "ring", "s": 2.0}))
		return uit(MARKT, d, ["muis", "Ring uit etalage! Nou, dan zoek ik er wel een met kaas erop.", "blij"])
	if e: return uit(MARKT, [v.call("blij" if not w.has("terug") else "wuif", 128, 138, {}), ding("koffer_rood", 166, 142)] if w.has("terug") else [v.call("blij", 128, 138, {})] + ([ding("etalage", 74, 112, {"id": "raam"})] if raam else []), ["ekster", "Ekster terug! Ik was niet eens weg. Maar dank je wel." if w.has("terug") else "Alleen mijn naam? Dat klinkt alsof ik iets gedaan heb.", "blij" if w.has("terug") else "boos"])
	return uit(MARKT, [ding("etalage", 120, 124, {"id": "raam"})] if raam else [dier("das", "kijk", 120, 138, 0, {"id": "das"})], ["das", "Netjes. Dat is het enige wat ik ervan begrijp.", "neutraal"])

# ------------------------------------------------------------------ 7. de brug

static func _brug(w: Dictionary) -> Dictionary:
	var brug := w.has("brug")
	var gaat := w.has("gaat")
	var niet := w.has("niet")
	var open := w.has("open")
	var voor := w.has("voor")
	var boot := w.has("boot")
	var groot := w.has("grote")
	var d: Array = []
	var naam := "stoomboot" if groot else "boot_rood"
	var bx := 62.0
	var by := 82.0
	var is_open := open and not niet
	var loopt := brug and gaat and not open and not niet and not (voor and boot)
	if brug and loopt: d.append(ding("brug_dicht", 176, 138, {"id": "brug", "draai": 8.0, "hop": 5.0, "ga": [26, 12, 1.8, "weer"], "z": 120}))
	elif brug: d.append(ding("brug_open" if is_open else "brug_dicht", 142, 96, {"id": "brug", "plat": true, "z": 96}))
	if boot:
		if is_open and brug: d.append(ding(naam, 148, 124, {"id": "boot", "diep": 3, "wieg": 1.0, "z": 104, "ga": [34, 17, 3.0, "weer"]}))
		elif brug and not loopt: d.append(ding(naam, bx, by, {"id": "boot", "diep": 3, "wieg": 1.2, "z": 60, "zegt": "TOET!" if niet or voor else ""} if niet or voor else {"id": "boot", "diep": 3, "wieg": 1.2, "z": 60}))
		else: d.append(ding(naam, 118, 104, {"id": "boot", "diep": 3, "wieg": 1.4, "z": 80, "ga": [40, 20, 4.0, "weer"]}))
	d.append(dier("otter@pont", "schrik" if loopt else "blij" if is_open else "kijk", 72, 158, 0, {"id": "otter"}))
	d.append(dier("bever", "schrik" if loopt else "rust", 32, 142, 0, {"id": "bever"}))
	var lezer: Array = ["otter", "Niet open. Daar gaan mijn plannen. En mijn boterhammen liggen op de boot.", "sip"]
	if loopt: lezer = ["bever", "De brug gaat? Waarheen? Hij heeft niet eens gedag gezegd!", "schrik"]
	elif is_open and boot and brug: lezer = ["otter", "Open! Ik ben er meteen heen gevaren. Hij was dicht.", "boos"] if w.has("vandaag") else ["otter", "De brug gaat open? Dat stond er gisteren heel anders!", "blij"]
	elif is_open: lezer = ["haas", "Brug open! Dan moet ik dus omlopen. Rennen!", "schrik"]
	elif brug and niet and not open: lezer = ["bever", "De brug gaat niet. Goed zo. Een brug hoort te blijven staan.", "blij"]
	elif brug and voor and boot: lezer = ["bever", "Brug gaat voor. Zo hoort het. De boot wacht maar.", "blij"]
	elif brug and boot: lezer = ["otter", "Brug. Boot. Ja, zo kan ik het ook.", "neutraal"]
	elif boot: lezer = ["otter", "Een boot! Een grote! Zijn ze mij vergeten te bellen?" if groot else "Een bootje. Lief.", "blij"]
	elif brug: lezer = ["bever", "Brug. Mooi woord. Ik heb hem gebouwd.", "blij"]
	elif niet: lezer = ["uil", "Niet. Wat niet? Alles niet?", "neutraal"]
	return uit(VAART, d, lezer)

# ------------------------------------------------------------------ 8. de zeehond en het bed

static func _zeehond(w: Dictionary) -> Dictionary:
	var z := w.has("zeehond")
	var slaapt := w.has("slaapt")
	var lang := w.has("al") or w.has("dagen")
	var in_ := w.has("in")
	var bed := w.has("bed")
	var b := w.has("burgemeester")
	var van := w.has("van")
	var s := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("zeehond", h, x, y, 0, {"id": "z"}.merged(meer, true)) if z else iemand(x, y, {"id": "z", "h": h}.merged(meer, true))
	var d: Array = []
	if in_ and not bed and b and (z or slaapt) and not van:
		d = [dier("olifant", "schrik", 132, 130, 0, {"id": "b", "sx": 1.35, "sy": 1.12, "tril": 0.3, "zegt": "Zzzzz..." if slaapt else "Ik ben hierbinnen!", "wolkje": [-52, -26]})]
		return uit(KAMER, d, ["olifant", "In mij? Ik heb alleen een boterham gegeten. Denk ik.", "schrik"])
	if bed:
		d.append(ding("bed", 126, 126, {"id": "bed", "s": 1.35}))
		if (z or slaapt) and (in_ or slaapt): d.append(s.call("slaapt" if slaapt else "wuif", 112, 112, {"z": 200, "plat": true, "uit": "zzz"} if slaapt else {"z": 200, "plat": true}))
		elif z: d.append(s.call("kijk", 54, 126, {}))
		if b: d.append(dier("olifant", "sip" if z or slaapt else "blij", 208, 146, 3, {"id": "b"}))
		if lang and slaapt: 
			d.append(ding("stapel_kranten", 58, 140, {}))
			d.append(ding("leeg_bord", 82, 152, {"plat": true}))
		if z and b and in_: return uit(KAMER, d, ["olifant", "Ik slaap al drie nachten in de badkuip. Nu weet je waarom.", "sip"] if van else ["zeehond", "Het klopt niet helemaal, maar het ligt heerlijk.", "blij"])
		if z and in_: return uit(KAMER, d, ["zeehond", "In bed. Nou en? Ik heb nachtdienst." if slaapt else "Ik lag te lezen. Goed boek. Met een vis erin.", "neutraal"])
		return uit(KAMER, d, ["olifant", "Mijn bed staat in de krant! En niet eens opgemaakt.", "schrik"] if b else ["haas", "Een bed. Ik heb geen tijd voor een bed.", "schrik"])
	if slaapt:
		d.append(s.call("slaapt", 128, 134, {"uit": "zzz"}))
		if b: d.append(dier("olifant", "sip", 208, 144, 3, {"id": "b"}))
		if lang: d.append(ding("stapel_kranten", 70, 140))
		return uit(KAMER, d, ["zeehond", "Dagen? Ik dacht dat het een dutje was." if lang else "Slaapt? Ik rustte mijn ogen uit. Met mijn lijf erbij.", "schrik"])
	if z and b and not van and not in_:
		d = [ding("trap", 120, 132, {}), dier("zeehond", "juich", 112, 106, 0, {"id": "z", "z": 200}), dier("olifant", "sip", 206, 146, 3, {"id": "b"}), ding("vlag_rood", 52, 132), ding("vlag_geel", 168, 152)]
		return uit(KAMER, d, ["zeehond", "Ik? Burgemeester? Goed! Iedereen krijgt een bad en een haring.", "blij"])
	if z and b: return uit(KAMER, [s.call("blij", 92, 134), dier("olifant", "blij", 196, 144, 3, {"id": "b"})], ["olifant", "Die is van mij? Dan had hij wel eens mogen opruimen.", "neutraal"])
	if z: return uit(KAMER, [s.call("blij", 128, 134)], ["zeehond", "Al dagen zeehond. Al jaren, eigenlijk." if lang else "Dag. Kamer nodig? We zitten vol.", "blij"])
	if b: return uit(KAMER, [dier("olifant", "blij", 128, 134, 0, {"id": "b"})], ["olifant", "Kijk, zo hoort het. Groot, en met mijn hoed op.", "blij"])
	return uit(KAMER, [], ["uil", "Een lege kamer. Daar kan ik uren naar kijken.", "blij"])

# ------------------------------------------------------------------ 9. de storm

static func _storm(w: Dictionary) -> Dictionary:
	var storm := w.has("storm")
	var hoeden := w.has("hoeden")
	var markt := w.has("markt")
	var zee := al(w, ["zee", "in"])
	var blaast := w.has("blaast")
	var hele := w.has("hele")
	var d: Array = []
	var meer := {"weer": "storm"} if storm else {}
	if markt and not hoeden and (zee or blaast):
		var n := 3 if hele else 2
		for i in n: d.append(ding(["sjaalkraam", "souvenirkraam", "schoenenkraam"][i], [170, 218, 128][i], [92, 124, 74][i], {"id": "kraam%d" % i, "diep": 10, "wieg": 2.0, "draai": [-9.0, 11.0, 6.0][i]} if zee else {"id": "kraam%d" % i, "draai": [-22.0, 25.0, 12.0][i], "plat": true, "tril": 1.0, "hop": 9.0, "y": [96, 118, 120][i], "x": [60, 120, 22][i]}))
		if not storm and zee: for q: Array in [["geit", 196, 78], ["haas", 148, 82], ["ezel", 232, 98]]: d.append(dier(q[0], "blij", q[1], q[2], 3, {"diep": 16, "wieg": 1.5}))
		d.append(dier("kip", "schrik", 62, 124, 0))
		return uit(ZEE, d, ["haas", "De hele markt in zee? Ik moest nog wortels hebben!", "schrik"] if zee else ["kip", "De markt waait weg! Houd je kraam vast!", "schrik"], meer)
	if hoeden:
		for i in 6:
			var w2 := zee and not blaast or zee and i > 2
			d.append(ding(["hoed", "hoed", "hoed"][i % 3], [184, 212, 158, 96, 122, 140][i], [84, 108, 94, 74, 92, 64][i], {"id": "hoed%d" % i, "kleur": [Color.WHITE, Color(1, 0.72, 0.6), Color(0.7, 1, 0.8), Color(1, 0.95, 0.6), Color(0.7, 0.85, 1), Color(1, 0.8, 0.95)][i], "diep": 3, "wieg": 1.5} if w2 else
				{"id": "hoed%d" % i, "kleur": [Color.WHITE, Color(1, 0.72, 0.6), Color(0.7, 1, 0.8), Color(1, 0.95, 0.6), Color(0.7, 0.85, 1), Color(1, 0.8, 0.95)][i], "plat": true, "draai": i * 50.0, "ga": [26, -12, 1.1 + i * 0.1, "weer"]} if blaast or storm else
				{"id": "hoed%d" % i, "x": 40 + i * 15, "y": 108 + i * 8, "kleur": [Color.WHITE, Color(1, 0.72, 0.6), Color(0.7, 1, 0.8), Color(1, 0.95, 0.6), Color(0.7, 0.85, 1), Color(1, 0.8, 0.95)][i], "hop": 3.0}))
		if markt: for q: Array in [["geit", 40, 112], ["ezel", 74, 142], ["kip", 24, 142]]: d.append(dier(q[0], "schrik", q[1], q[2], 0))
		return uit(ZEE, d, ["ezel", "Mijn hoed! Die met het veertje! Hij kan niet eens zwemmen.", "sip"] if zee else ["geit", "Hoeden die wegwaaien. En niemand vraagt of de geit een hoed heeft.", "neutraal"], meer)
	if storm and zee: return uit(ZEE, [dier("meeuw", "schrik", 176, 88, 3, {"diep": 8, "wieg": 4.0}), dier("kip", "blij", 62, 124, 0)], ["kip", "De storm is de zee in. Opgeruimd staat netjes.", "blij"], meer)
	if markt: d = [ding("sjaalkraam", 66, 128), dier("geit", "blij", 110, 142, 3)]
	if storm: d.append(dier("meeuw", "schrik", 150, 70, 3, {"plat": true, "draai": -24.0, "tril": 1.0}))
	return uit(ZEE, d if not d.is_empty() else [dier("meeuw", "kijk", 70, 118)], ["otter", "Storm? Dan blijf ik binnen. Met soep.", "neutraal"] if storm else ["kip", "Kijk, de zee. Die is er nog.", "blij"], meer)

# ------------------------------------------------------------------ 10. de vos en de kaas

static func _kaas(w: Dictionary) -> Dictionary:
	var vos := w.has("vos")
	var vindt := w.has("vindt")
	var weg := w.has("verloren")
	var koffer := w.has("koffer")
	var vol := w.has("vol")
	var kaas := w.has("kaas")
	var terug_ := w.has("terug")
	var d: Array = []
	var v := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("vos", h, x, y, 0, {"id": "vos"}.merged(meer, true)) if vos else iemand(x, y, {"id": "vos", "h": h}.merged(meer, true))
	if vos and vol and not koffer and not vindt or vos and vol and kaas and not koffer:
		d = [v.call("blij", 124, 134, {"sx": 1.8, "sy": 1.25}), ding("kaas", 52, 130), ding("kaas", 206, 142, {"id": "k2"}), ding("leeg_bord", 180, 150, {"plat": true})] if kaas else [v.call("sip", 124, 134, {"sx": 1.8, "sy": 1.25}), ding("leeg_bord", 196, 146, {"plat": true}), ding("leeg_bord", 198, 142, {"id": "b2", "plat": true})]
		return uit(PLEIN, d, ["vos", "Vol kaas, ja. Het was lekker. En jij schrijft het op!" if kaas else "Vol. Er kan echt niets meer bij. Nou ja, een klein hapje.", "sip"])
	if koffer:
		d.append(ding("koffer_geel", 158, 136, {"id": "koffer", "s": 1.5}))
		if kaas: for i in (4 if vol else 1): d.append(ding("kaas", [158, 146, 172, 160][i], [112, 116, 116, 102][i], {"id": "k%d" % i, "z": 200 + i, "plat": true}))
		if vos: d.append(v.call("juich" if vindt else "rust", 92, 132))
		elif vindt: d.append(v.call("wijs", 92, 132))
		if weg and not vindt and not terug_: d.append(dier("muis", "sip", 210, 142, 3))
		return uit(PLEIN, d, ["muis", "Mijn koffer! Met al mijn kaas! En hij is er nog!" if kaas else "Mijn koffer! En wat erin zat? Dat stond er niet bij...", "blij" if kaas else "schrik"] if vindt else ["muis", "Ja, die koffer is van mij. Vraag maar wat erin zit.", "blij"])
	if kaas:
		if vos or vindt: d.append(v.call("juich" if vindt else "blij", 92, 132))
		d.append(ding("kaas", 152, 138, {"s": 2.0, "id": "k0"}))
		return uit(PLEIN, d, ["muis", "Kaas gevonden! Van wie? Van mij! Ik zeg gewoon van mij.", "blij"])
	if vos and weg and not vindt: return uit(PLEIN, [v.call("sip", 124, 136, {"uit": "vraag"}), ding("bordje", 186, 130)], ["vos", "Ik ben niet verloren. Ik weet alleen niet waar ik ben.", "sip"])
	if vos and terug_: return uit(PLEIN, [v.call("wuif", 124, 136), ding("koffer_blauw", 164, 142)], ["kip", "Vos is terug? Ik doe vanavond de deur op slot.", "schrik"])
	if vos: return uit(PLEIN, [v.call("juich" if vindt else "blij", 124, 136)], ["vos", "Ik vind. Dat is waar. Ik vind van alles wat." if vindt else "Alleen: vos. Klinkt goed. Klinkt slim.", "blij"])
	return uit(PLEIN, [iemand(124, 136)] if vindt or terug_ else [], ["uil", "Vol? Terug? Verloren? Dit is geen kop, dit is een puzzel.", "blij"])

# ------------------------------------------------------------------ 11. de meeuw en de friet

static func _friet(w: Dictionary) -> Dictionary:
	var m := w.has("meeuw")
	var pikt := w.has("pikt")
	var friet := w.has("friet")
	var tafel := w.has("tafel")
	var van := w.has("van")
	var bij := w.has("bij")
	var bar := w.has("snackbar")
	var zak := w.has("zak")
	var d: Array = []
	var g := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("meeuw", h, x, y, 0, {"id": "m"}.merged(meer, true)) if m else iemand(x, y, {"id": "m", "h": h, "dier": "raaf"}.merged(meer, true))
	var kraam := ding("snackbar", 44, 108, {"id": "kraam", "s": 0.9, "z": 92})
	var eters := [dier("geit", "schrik", 152, 158, 3, {"id": "geit"}), dier("haas", "schrik", 78, 156, 0, {"id": "haas"})]
	if bar and (bij or not pikt or friet or tafel or van): eters.append(kraam)
	if pikt and friet:
		d = [ding("tafel", 116, 142, {"id": "tafel"}), g.call("vlieg", 148, 72, {"plat": true, "ga": [26, -12, 1.4, "weer"]}), ding("friet", 170, 86, {"id": "friet", "plat": true, "z": 300, "ga": [26, -12, 1.4, "weer"], "s": 1.3 if zak else 1.0})] + eters
		return uit(ZEE, d, ["meeuw", "Gepikt? Die friet lag daar heel alleen. Ik hielp hem." if m else "Een of andere vogel, zeggen ze. Ik weet van niets.", "blij"])
	if pikt and tafel and not van:
		d = [g.call("vlieg", 166, 56, {"plat": true, "hop": 2.0}), ding("tafel", 166, 96, {"id": "tafel", "plat": true, "wieg": 2.0, "z": 90})] + eters
		return uit(ZEE, d, ["geit", "Mijn tafel! Ik had mijn ellebogen er nog op!", "schrik"])
	if pikt and bar and not bij and not van:
		d = [g.call("vlieg", 164, 46, {"plat": true, "hop": 2.0, "z": 89}), ding("snackbar", 168, 118, {"id": "kraam", "plat": true, "wieg": 2.0, "z": 90, "s": 0.9})] + eters
		return uit(ZEE, d, ["meeuw", "Een hele snackbar! Waarom heb ik daar nooit eerder aan gedacht?", "blij"])
	if pikt and zak and not friet:
		return uit(ZEE, [ding("tafel", 116, 142, {"id": "tafel"}), g.call("vlieg", 148, 72, {"plat": true, "ga": [26, -12, 1.4, "weer"]}), ding("krat", 170, 88, {"id": "friet", "plat": true, "z": 300, "ga": [26, -12, 1.4, "weer"]})] + eters, ["ekster", "Een zak. Zat er iets in? Dat is toch het hele punt?", "neutraal"])
	if pikt:
		d = [g.call("krijst", 120, 118, {})]
		if tafel: d.append(ding("tafel", 116, 148, {"id": "tafel"}))
		return uit(ZEE, d + eters, ["meeuw", "Ik pik. Ik ben een meeuw. Wat is het nieuws?", "neutraal"])
	if bar: d.append(kraam)
	if tafel: d.append(ding("tafel", 116, 142, {"id": "tafel"}))
	if friet: d.append(ding("friet", 116, 124 if tafel else 140, {"id": "friet", "z": 300, "plat": tafel, "s": 1.4 if zak else 1.0}))
	if m: d.append(g.call("blij", 112 if tafel and not friet else 74, 116 if tafel and not friet else 148, {"z": 290} if tafel and not friet else {}))
	if friet or bar: d.append(dier("geit", "blij", 156, 156, 3, {"id": "geit"}))
	return uit(ZEE, d, ["geit", "Friet! Waar? Bij de snackbar. Logisch. Ik ren.", "blij"] if friet else ["meeuw", "Ik stond daar gewoon. Ik keek alleen. Echt." if m else "Bij de snackbar is het altijd gezellig. Voor mij.", "blij"])

# ------------------------------------------------------------------ 12. de otter en de zwemband

static func _band(w: Dictionary) -> Dictionary:
	var o := w.has("otter")
	var vaart := w.has("vaart")
	var nooit := w.has("nooit")
	var meer_ := w.has("meer")
	var zonder := w.has("zonder")
	var band := w.has("zwemband")
	var d: Array = []
	var t := func(h: String, x: float, y: float, m := {}) -> Dictionary: return dier("otter@pont", h, x, y, 0, {"id": "o"}.merged(m, true)) if o else iemand(x, y, {"id": "o", "h": h}.merged(m, true))
	if not o and not vaart:
		if band: return uit(ZEE, [ding("zwemband", 170, 94, {"id": "band", "wieg": 1.5, "plat": true})] if not zonder else [dier("eend", "drijft", 178, 92, 3, {"diep": 2, "wieg": 1.5})], ["eend", "Zonder zwemband. Heb ik nooit gehad. Ik ben een eend.", "blij"] if zonder else ["eend", "Een zwemband. Is hij van iemand? Ik pas erin.", "blij"])
		return uit(ZEE, [dier("meeuw", "kijk", 66, 116)], ["uil", "Nooit meer. Wat nooit meer? Spannend.", "schrik"] if nooit else ["uil", "Meer. Altijd maar meer.", "neutraal"])
	if vaart and nooit and zonder:
		d = [ding("roeiboot", 174, 98, {"id": "boot", "diep": 2, "wieg": 1.4, "z": 90}), t.call("blij", 172, 92, {"z": 91, "plat": true, "wieg": 1.4}), ding("zwemband", 172, 92, {"id": "band", "z": 92, "plat": true, "wieg": 1.4, "helft": "onder", "s": 1.15})] if band else [ding("roeiboot", 60, 124, {"id": "boot"}), t.call("sip", 104, 138)]
		return uit(ZEE, d, ["otter", "Nooit meer. Hij kietelt wel, die band. Maar ik blijf drijven.", "blij"] if band else ["otter", "Zonder wat? Zonder boot? Ik snap het zelf niet meer.", "schrik"])
	if vaart and nooit:
		d = [ding("roeiboot", 70, 124, {"id": "boot"}), t.call("sip", 116, 140)]
		if band: d.append(ding("zwemband", 42, 142, {"id": "band", "plat": true}))
		return uit(ZEE, d, ["otter", "Ik vaar nooit meer? Wie zegt dat? Wie moet de pont dan doen?", "schrik"])
	if vaart and band and not zonder:
		d = [ding("zwemband", 172, 100, {"id": "band", "wieg": 1.6, "plat": true, "s": 1.5, "z": 90}), t.call("blij", 172, 96, {"z": 91, "plat": true, "wieg": 1.6}), ding("zwemband", 172, 100, {"id": "band2", "wieg": 1.6, "plat": true, "s": 1.5, "z": 92, "helft": "onder"})]
		return uit(ZEE, d, ["otter", "Varen in een zwemband! Hij draait alleen steeds rondjes.", "blij"] if o else ["eend", "Ja hoor. Iedereen ligt tegenwoordig in mijn water.", "neutraal"])
	if vaart:
		d = [ding("roeiboot", 174, 98, {"id": "boot", "diep": 2, "wieg": 1.4, "z": 90}), t.call("juich" if not zonder else "schrik", 172, 92, {"z": 91, "plat": true, "wieg": 1.4})]
		if zonder and band: d.append(ding("zwemband", 62, 124, {"id": "band", "plat": true}))
		return uit(ZEE, d, ["otter", "Zonder zwemband? Nu belt mijn moeder. Dank je wel, krant.", "sip"] if zonder and band else ["otter", "Otter vaart. Elk uur. Kaartje kopen bij de paal.", "blij"])
	d = [t.call("blij" if band and not zonder else "kijk", 84, 128)]
	if band: d.append(ding("zwemband", 86 if not zonder else 168, 120 if not zonder else 94, {"id": "band", "z": 200, "plat": true} if not zonder else {"id": "band", "plat": true, "wieg": 1.5}))
	return uit(ZEE, d, ["otter", "Ik sta hier met een zwemband om, en dat is het nieuws? Goed." if band and not zonder else "Ik ben het. De otter van de pont. Hallo.", "blij"])

# ------------------------------------------------------------------ 13. de kok en de pan

static func _pan(w: Dictionary) -> Dictionary:
	var kok := w.has("kok")
	var laat := w.has("laat") and w.has("ontsnappen")
	var vis := w.has("vis")
	var pan := w.has("pan")
	var uit_ := w.has("uit")
	var boos := w.has("boze")
	var groot := w.has("grote")
	var d: Array = []
	var k := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("kangoeroe@bakker", h, x, y, 0, {"id": "kok"}.merged(meer, true)) if kok else iemand(x, y, {"id": "kok", "h": h}.merged(meer, true))
	var weg := w.has("ontsnappen")
	if pan and not vis and not uit_ and weg:
		d = [k.call("schrik", 62, 138), {"id": "pan", "ding": "pan_loopt#0", "x": 150, "y": 140, "s": 1.5 if groot else 1.0, "hop": 5.0, "ga": [44, 10, 1.3, "weer"]}]
		if boos: d[1]["roept"] = "GRRR!"
		return uit(KEUKEN, d, ["kangoeroe", "Mijn pan! Hij had altijd al van die korte beentjes.", "schrik"])
	if vis and weg:
		if pan: d.append(ding("pan", 120, 132, {"id": "pan", "s": 1.5 if groot else 1.0}))
		if kok or laat: d.append(k.call("schrik", 58, 136))
		d.append(ding("vis_groot" if boos else "vis", 180, 118, {"id": "vis", "plat": true, "draai": -24.0, "hop": 12.0, "ga": [26, 8, 1.1, "weer"]}.merged({"roept": "Nooit meer!"} if boos else {"zegt": "Dag!"}, true)))
		return uit(KEUKEN, d, ["zeehond", "Er zwom vanmorgen een vis door de hal. Hij wilde uitchecken.", "schrik"])
	if kok and weg: return uit(KEUKEN, [k.call("loop", 140, 140, {"ga": [50, 12, 1.4, "weer"]}), ding("hoed", 64, 138)], ["kangoeroe", "Ik ben niet ontsnapt. Ik had pauze.", "blij"])
	if pan: d.append(ding("pan", 128, 136, {"id": "pan", "s": 1.5 if groot else 1.0}))
	if vis: d.append(ding("vis_groot" if boos else "vis", 130, 108 if groot and pan else 116 if pan else 140, {"id": "vis", "z": 130 if pan else 140, "plat": true}.merged({"roept": "Hmpf!"} if boos else {}, true)))
	if kok: d.append(k.call("blij" if not boos else "schrik", 62, 136))
	return uit(KEUKEN, d, ["zeehond", "Vis uit de pan. Graag. Tafel zes." if vis and pan else "Vandaag op de kaart: vis. Hij kijkt niet blij." if vis else "De kok kookt. Dat mag ik hopen." if kok else "Een pan. Zit er iets in?", "neutraal"])

# ------------------------------------------------------------------ 14. de onderbroek

static func _broek(w: Dictionary) -> Dictionary:
	var a := w.has("agent")
	var zoekt := w.has("zoekt")
	var eig := w.has("eigenaar")
	var broek := w.has("onderbroek")
	var groot := w.has("grote")
	var heel := w.has("heel")
	var s := 1.55 if heel and groot else 1.15 if groot else 0.55
	var d: Array = []
	var g := func(h: String, x: float, y: float, meer := {}) -> Dictionary: return dier("das", h, x, y, 0, {"id": "das"}.merged(meer, true)) if a else iemand(x, y, {"id": "das", "h": h}.merged(meer, true))
	if zoekt and broek and not eig:
		d = [g.call("schrik", 92, 116, {"z": 130, "plat": true}), ding("ton", 92, 138, {"z": 140, "s": 1.25}), dier("meeuw@foto", "foto", 178, 146, 3), dier("kip", "schrik", 216, 132, 3)]
		return uit(ZEE, d, ["das", "Niet MIJN onderbroek! Ik heb hem aan! Ik zocht de eigenaar!", "boos"] if a else ["kip", "Iemand zoekt zijn onderbroek. Ik keek meteen de andere kant op.", "schrik"])
	if broek and eig and not zoekt and not a:
		d = [dier("olifant", "schrik", 92, 126, 0, {"id": "b"}), ding("onderbroek", 80, 126, {"id": "broek", "z": 200, "plat": true, "s": 0.66}), dier("meeuw@foto", "foto", 176, 148, 3)]
		return uit(ZEE, d, ["olifant", "Dat is privé. En hij zat heerlijk.", "boos"])
	if broek and a and not zoekt:
		d = [ding("onderbroek", 92, 128 if groot else 122, {"id": "broek", "s": s, "z": 131, "plat": true}), g.call("sip", 92, 126 - (s - 0.55) * 60.0, {"z": 130, "plat": groot})]
		return uit(ZEE, d, ["das", "Ik ben in functie. Dit is mijn uniform. Nieuw.", "sip"])
	if broek:
		d = [ding("ladder", 30, 112, {"s": 1.0}), ding("ladder_om", 142, 150, {"s": 1.0}), ding("touw", 90, 78, {"id": "lijn", "plat": true, "s": 1.05, "z": 60}), ding("onderbroek", 88, 84 + 22 * s, {"id": "broek", "s": s, "plat": true, "wieg": 1.0, "z": 61})]
		if zoekt: d.append(g.call("wijs", 66, 152)); d.append(ding("vergrootglas", 96, 144, {"id": "glas", "plat": true, "z": 300}))
		if eig and zoekt: d.append(dier("olifant", "kijk", 206, 164, 1, {"id": "b"}))
		return uit(ZEE, d, ["olifant", "Van wie zou die nou zijn. Geen idee. Ik moet weg.", "schrik"] if groot else ["muis", "Die kleine? O. Die is van mij.", "schrik"])
	if zoekt and eig: return uit(ZEE, [g.call("kijk", 92, 132), ding("vergrootglas", 122, 126, {"id": "glas", "plat": true, "z": 300})], ["das", "Ik zoek een eigenaar. Waarvan? Dat is geheim. Nu wel.", "neutraal"])
	if zoekt: return uit(ZEE, [g.call("loop", 84, 132, {"ga": [34, 14, 2.0, "weer"]})], ["das", "Ik zoek. En ik vind. Meestal iets anders.", "neutraal"])
	if a: return uit(ZEE, [g.call("blij", 88, 130)], ["das", "Een agent in de krant, en ik heb niets fout gedaan. Mooi.", "blij"])
	return uit(ZEE, [dier("olifant", "kijk", 88, 130, 0, {"id": "b"})], ["olifant", "Eigenaar? Van wat? Ik zeg niets.", "schrik"])

# ------------------------------------------------------------------ 15. de kat en het bed

static func _kat(w: Dictionary) -> Dictionary:
	var kat := w.has("kat")
	var drie := w.has("drie")
	var dagen := w.has("dagen")
	var zoeken := w.has("zoeken")
	var onder := w.has("onder") and w.has("bed")
	var bed := w.has("bed")
	var gev := w.has("gevonden")
	var d: Array = []
	if bed: d.append(ding("bed", 130, 126, {"id": "bed", "s": 1.35, "z": 126}))
	if kat and drie and not dagen:
		for i in 3: d.append(dier("poes", ["slaapt", "blij", "kijk"][i], [84, 128, 176][i], [142, 152, 148][i], [0, 3, 3][i], {"id": "kat%d" % i, "z": 200 + i}))
		return uit(KAMER, d, ["hond", "Drie katten? Ik had er een al genoeg gevonden.", "schrik"])
	if kat and onder:
		if gev: d.append(dier("poes", "blij", 92, 152, 0, {"id": "kat0", "z": 130}))
		else: d.append({"id": "kat0", "teken": _ogen, "x": 118, "y": 138, "z": 300})
		if zoeken or dagen: for q: Array in [["hond", 196, 150, 3], ["das", 48, 140, 0]]: d.append(dier(q[0], "blij" if gev else "kijk", q[1], q[2], q[3]))
		return uit(KAMER, d, ["poes", "Drie dagen? Ik lag een middagje te denken. Wat een drukte.", "neutraal"] if gev else ["poes", "Ik zit hier. Ik hoor jullie roepen. Ik kom niet.", "blij"])
	if kat and zoeken and not gev:
		for q: Array in [["hond", 196, 148, 3], ["das", 52, 138, 0], ["kip", 128, 154, 3]]: d.append(dier(q[0], "kijk", q[1], q[2], q[3], {"uit": "vraag"}))
		return uit(KAMER, d, ["hond", "We zoeken nog. Ik heb al een sok gevonden, en een oom.", "neutraal"])
	if gev and bed and not kat:
		d.append(dier("das", "wijs", 50, 138, 0))
		return uit(KAMER, d, ["das", "We hebben een bed gevonden. Onder het dekbed. Zaak gesloten.", "blij"])
	if kat:
		d.append(dier("poes", "blij" if gev else "rust", 92 if bed else 128, 148, 0, {"id": "kat0", "z": 200}))
		if gev: d.append(dier("hond", "juich", 190, 150, 3))
		return uit(KAMER, d, ["poes", "Gevonden? Ik was niet kwijt. Jullie waren kwijt." if gev else "Kat. Ja. Meer hoef je niet te weten.", "blij"])
	if zoeken: for q: Array in [["hond", 196, 148, 3], ["das", 52, 138, 0]]: d.append(dier(q[0], "kijk", q[1], q[2], q[3], {"uit": "vraag"}))
	return uit(KAMER, d, ["hond", "Zoeken! Ik ben al begonnen. Wat zoeken we?", "blij"] if zoeken else ["uil", "Onder het bed. Daar kijk ik nooit. Daar is het te leuk.", "neutraal"])

## Twee ogen in het donker, onder het bed.
static func _ogen(t: Control, q: Dictionary) -> void:
	var p := Vector2(q["nu"]["x"], q["nu"]["y"])
	if fmod(t.tijd, 2.6) < 0.14: return
	for x: int in [0, 9]:
		t.draw_rect(Rect2(p + Vector2(x, 0), Vector2(5, 4)), Color("f4e36c"))
		t.draw_rect(Rect2(p + Vector2(x + 2, 0), Vector2(1, 4)), Color("2b2833"))
