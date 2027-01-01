# SPDX-License-Identifier: GPL-3.0-or-later
class_name BrugOchtend
extends RefCounted
## De ochtend in verhaal 2: uit het raam van de redactie zie je de brug. Links het rode huis van Huib, rechts het blauwe van Siem. Achter hun ramen zie je wat ze van je krant vinden, op de brug loopt de stad,
## op de vensterbank zit iemand die er iets van vindt, en daar liggen ook hun briefjes en een stukje krant: wat er vandaag in de stad gebeurt.
##   await BrugOchtend.speel(regie, krant)            Regie.ochtend() doet dit vanzelf in hoofdstuk 6 tot en met 10
## Wat er te zien is bedenkt Stad2.toneel(). De brug zelf (ook bij nacht, met de broers erop) is BrugOchtend.zet_brug(), voor hoofdstuk 10.
const RAAM := {"k": "krant", "g": "gordijn", "d": "donker", "l": "licht", "o": "open"}
const ZEGT := {                          ## wat iemand op de brug zegt als je hem aantikt: te ver weg om te horen, dus het staat op een bordje
	"lopen": ["Is dit de brug?", "Mooi weer, hè.", "Ik kom hier elke dag langs."], "kijken": ["Links! Nee,|rechts.", "Ik zag een gordijn.", "Beweegt er iets?"], "dringen": ["Ik kan er|niet door.", "Wat is er te zien?", "Niet duwen."],
	"tellen": ["398 … 399 … 400.", "Ik ben de tel kwijt.", "Ik ga naar huis."], "rij": ["Ik sta hier|voor de rij.", "Is dit het eind?", "Het duurt even."], "wachten": ["Het kan nu|elk moment.", "Ik heb brood bij me.", "Wie begint er?"],
	"wijzen": ["Hij!", "Nee, hij!", "Zij daar."], "paraplu": ["Het komt zo.", "Stond in de krant.", "Ik voel al iets."], "omhoog": ["Daar. En daar.|En daar.", "Ik ben al bij 31.", "Die beweegt!"], "een": ["Ik blijf nog even."],
	"uitleggen": ["De ene nacht hier …", "… en de andere|daar.", "Nog één keer dan."], "haven": ["Ik moet naar|mijn boot.", "Twee knopen.|Of drie.", "Even kijken, hoor."], "otter": ["Ik vaar. Ik knoop|niet."], "zeehond": ["Mijn vlag|hangt buiten."], "kind": ["Dat is toch|hetzelfde verhaal?"]}
const WIE := ["geit", "haas", "das", "hamster", "ezel", "bever", "krantenmuis"]
var r: Regie
var t := {}
var u := {}
var _mensen: Array = []

static func dek(x: float) -> float: return 224.0 - 18.0 * maxf(0.0, 1.0 - pow((x - 135.0) / 104.0, 2))      ## de bovenkant van de brug; de leuning is 16 hoog
static func leuning(x: float) -> float: return dek(x) - 16.0

static func speel(regie: Regie, krant: Dictionary, knop := "verder") -> void:
	var o := BrugOchtend.new()
	o.r = regie
	o.u = krant["uitslag"]
	o.t = Stad2.toneel(o.u, regie.nummer)
	await regie.begin("brug", {"avond": o.t.has("a")}, func() -> void: o._zet(krant))
	regie.stap("ochtend_brug")
	if not regie.op_plek(): return
	await KrantVal.laat(regie._boven, krant, regie)
	if regie.op_plek() and not krant.get("stil", false): regie.paneel.leg_krant(krant)
	await regie.rondkijken(knop)

## De brug zoals hij nu is. `raam` = het raam van de redactie eromheen.
static func zet_brug(regie: Regie, ramen := "dd", lantaarn := "", raam := true) -> void:
	regie.toon("map", false)
	regie.toon("lijst", raam)
	regie.toon("boot", bool(Staat.weet("strik", false)))
	regie.beeld("raam_links", "links#" + RAAM[ramen[0]])
	regie.beeld("raam_rechts", "rechts#" + RAAM[ramen[1]])
	regie.beeld("lantaarn", "lantaarn#" + (lantaarn if lantaarn != "" else "aan" if regie.wereld.avond else "uit"))

func _zet(krant: Dictionary) -> void:
	if t.has("boot"): Staat.onthoud("strik", true)               # hij ligt er de rest van het verhaal
	zet_brug(r, t["r"], "uit" if t.has("u") else "")
	r.zet("enzo", Vector2(62, 30), 0)                             # hij hangt aan de rand van het raam
	r.vrij("enzo", "brug_ze_kijken")
	for z: String in ["links", "rechts"]: r.raakvlak("raam_" + z, Rect2(17 if z == "links" else 225, 130, 28, 40), _gordijn.bind(z))
	if r.wereld.avond: r.raakvlak("lantaarn", Rect2(122, 132, 26, 56), _flikker)
	if not r.wereld.ding("boot").get("weg", true): r.raakvlak("boot", Rect2(142, 250, 78, 42), func() -> void:
		r.hoor("plonsje_1", -8.0)
		r.even_bord("Twee knopen.", Vector2(180, 246)))
	_zet_volk(str(t["v"]))
	var b: Array = t.get("b", [])
	if not b.is_empty():
		r.zet(b[0], Vector2(212, 350), 3)
		r.vrij(b[0], b[1])
	var x := 96.0                                                 # de briefjes van de broers, op de vensterbank
	for kleur: String in t.get("n", {}):
		var tekst: String = t["n"][kleur]
		var d := Papiertje.maak("rood" if kleur == "rood" else "blauw")
		d.position = Vector2(x, 347)
		d.z_index = r.wereld.laag(Vector2(x, 352))
		r.wereld.toneel().add_child(d)
		r.raakvlak("briefje_" + kleur, Rect2(x - 15, 326, 30, 30), func() -> void: r.lees("briefje_" + kleur, {"soort": "huib" if kleur == "rood" else "siem", "tab": "", "tekst": [tekst]}))
		x += 40.0
	if t.has("touw"):
		r.spul("touw_knopen", Vector2(150, 348), 60.0)
	var eerder: Array = Staat.weet("berichten", [])
	var tekst := Stad.gevolg(u, r.nummer, eerder)
	if tekst != "":
		if Stad.sjabloon != "": Staat.onthoud("berichten", (eerder + [Stad.sjabloon]).slice(-14))
		var k := r.spul("spul_krantje", Vector2(50, 354), 60.0)
		k.name = "bord_vandaag"
		k.scale = Vector2(1.5, 1.5)
		k.position = Vector2(32, 324)
		r.raakvlak("vandaag", Rect2(30, 318, 40, 40), func() -> void: r.lees("vandaag", Tafereel.bericht(tekst, str(krant.get("dag", "")))))

## Tik op een raam: het gordijn beweegt. Het andere beweegt ook, net iets later.
var _bezig := false
func _gordijn(z: String) -> void:
	if _bezig: return
	_bezig = true
	for q: String in [z, "rechts" if z == "links" else "links"]:
		if not r.op_plek(): return
		var nu: String = RAAM[t["r"][0 if q == "links" else 1]]
		r.hoor("wapper", -12.0)
		for b: String in ["donker" if nu == "gordijn" else "gordijn", nu, "donker" if nu == "gordijn" else "gordijn", nu]:
			r.beeld("raam_" + q, q + "#" + b)
			await r.pauze(0.16)
			if not r.op_plek(): return
		await r.pauze(0.5)
	_bezig = false
	if r.op_plek() and r._spreekt == "" and not Staat.weet("gordijnen", false):
		Staat.onthoud("gordijnen", true)
		r.zeg("brug_gordijnen")

func _flikker() -> void:
	for b: String in ["zwak", "aan", "zwak", "uit", "aan"]:
		if not r.op_plek(): return
		r.beeld("lantaarn", "lantaarn#" + b)
		await r.pauze(0.09)

# ------------------------------------------------------------------ wie er op de brug is

func _zet_volk(soort: String) -> void:
	var n: int = {"geen": 0, "een": 1, "kind": 1, "otter": 1, "zeehond": 1, "tellen": 3, "wijzen": 3, "omhoog": 4, "wachten": 3, "kijken": 4, "lopen": 3, "haven": 5, "paraplu": 4, "rij": 6, "uitleggen": 4, "dringen": 8}.get(soort, 3)
	var wie := WIE.duplicate()
	wie.append_array(["eend", "reiger", "zeehond"])
	var i0 := absi(hash(str(u["kop"])))
	for i in n:
		var m := Volkje.new()
		m.wie = {"otter": "otter", "zeehond": "zeehond", "kind": "hamster"}.get(soort, ["hamster", "krantenmuis", "eend"][i] if soort == "tellen" else wie[(i0 + i * 3) % wie.size()])
		m.soort = soort
		m.nr = i
		m.x = {"rij": 74.0 + i * 22.0, "dringen": 62.0 + i * 20.5, "uitleggen": 88.0 + i * 26.0 + (i / 2) * 16.0, "wijzen": 88.0 + i * 44.0, "kijken": 84.0 + i * 33.0, "tellen": 104.0 + i * 30.0, "omhoog": 82.0 + i * 34.0, "wachten": 92.0 + i * 42.0}.get(soort, 78.0 + i * 41.0)
		if n == 1: m.x = 128.0
		m.z_index = 6 + i % 3
		m.avond = r.wereld.avond
		r.wereld.toneel().add_child(m)
		_mensen.append(m)
	if n == 0: return
	var zegt: Array = ZEGT.get(soort, ZEGT["lopen"])
	var keer := [0]
	r.raakvlak("volk", Rect2(70, 168, 130, 46), func() -> void:
		var m: Volkje = _mensen[keer[0] % _mensen.size()]
		var s: String = zegt[keer[0] % zegt.size()]
		keer[0] += 1
		r.even_bord(s, Vector2(clampf(m.x, 66.0, 204.0), leuning(m.x) - 24.0), 2.4))

## Een klein dier achter de leuning.
class Volkje extends Node2D:
	const ONDER := 12                                            ## zoveel van hem zit achter de leuning
	var wie := "geit"
	var soort := "lopen"
	var nr := 0
	var x := 100.0
	var avond := false
	var _t := 0.0
	var _s := Sprite2D.new()
	var _p: Sprite2D
	func _ready() -> void:
		_s.centered = false
		add_child(_s)
		_t = nr * 0.73
		if soort == "paraplu":
			_p = Sprite2D.new()
			_p.centered = false
			var q := Platen.plaat("klein", "paraplu/" + ["rood", "blauw", "geel", "groen"][nr % 4])
			_p.texture = q.tex
			_p.offset = q.schuif
			add_child(_p)
		if avond: modulate = Color(0.60, 0.63, 0.88)
		_zet()
	func _process(delta: float) -> void:
		_t += delta if not Hoofd.rust else 0.0
		_zet()
	func _zet() -> void:
		var h := "rust"
		var k := 0 if nr % 2 == 0 else 3
		var px := x
		match soort:
			"lopen", "paraplu", "haven", "otter", "zeehond":      # heen en weer, of allemaal dezelfde kant op, naar de haven (links)
				var heen := soort == "haven" or nr % 2 == 1
				var ver := 190.0
				var v := 9.0 + nr * 1.7
				px = 40.0 + fposmod((x - 40.0) + (-v if heen else v) * _t, ver)
				h = ["loopA", "loopM", "loopB", "loopM"][int(_t * 7.0) % 4]
				k = 3 if heen else 0
			"kijken": k = 0 if fmod(_t + nr * 0.2, 3.2) < 1.6 else 3      # van het ene raam naar het andere
			"dringen":
				h = "kijk" if int(_t * 1.3 + nr) % 3 == 0 else "rust"
				px += sin(_t * 2.0 + nr) * 1.5
			"rij": k = 0
			"wijzen":
				h = "wijs" if fmod(_t + nr * 1.1, 3.3) < 1.3 else "rust"
				k = 0 if nr == 0 else 3
			"uitleggen":
				k = 0 if nr % 2 == 0 else 3
				h = "praatA" if fmod(_t, 2.4) < 1.2 and nr % 2 == 0 and int(_t * 6.0) % 2 == 0 or fmod(_t, 2.4) >= 1.2 and nr % 2 == 1 and int(_t * 6.0) % 2 == 0 else "rust"
			"omhoog", "een": h = "kijk"
			"tellen": h = "praatA" if int(_t * 1.0 + nr * 0.4) % 2 == 0 and fmod(_t, 0.5) < 0.25 else "rust"
		var naam := "%s/%s/%d" % [wie, h, k]
		if not Platen.heeft("klein", naam): naam = "%s/rust/%d" % [wie, k]
		var q := Platen.plaat("klein", naam)
		if q == null: return
		var r := q.tex.region
		_s.texture = q.tex.atlas
		_s.region_enabled = true
		_s.region_rect = Rect2(r.position, Vector2(r.size.x, minf(r.size.y, maxf(4.0, -q.schuif.y - ONDER))))      # wat achter de leuning zit zie je niet
		_s.offset = Vector2(q.schuif.x, -_s.region_rect.size.y)
		position = Vector2(roundf(px), roundf(BrugOchtend.leuning(px)))
		if _p != null: _p.position = Vector2(5 if k == 0 else -5, -12)

## Een van de broers, klein, met zijn voeten op de bovenkant van de leuning.
class Broertje extends Node2D:
	const PLEK := {"huib": [[70, 197], [98, 193], [121, 191]], "siem": [[200, 197], [172, 193], [149, 191]]}
	var wie := "huib"
	var houding := "weg":
		set(w):
			houding = w
			_zet()
	var _s := Sprite2D.new()
	var _t := 0.0
	var _loopt := false
	static func maak(wie_: String, plek := 0, avond := true) -> Broertje:
		var b := Broertje.new()
		b.wie = wie_
		b.set_meta("avond", avond)
		b.position = Vector2(PLEK[wie_][plek][0], PLEK[wie_][plek][1])
		b.z_index = 8
		return b
	func _ready() -> void:
		_s.centered = false
		add_child(_s)
		_zet()
	func _zet() -> void:
		if not is_inside_tree(): return
		var n := houding if not _loopt else ("loopA" if fmod(_t, 0.7) < 0.35 else "loopB")
		var q := Platen.ding("brug", "%s/%s%s" % [wie, n, "@avond" if get_meta("avond") else ""])
		if q == null: return
		_s.texture = q.tex
		_s.offset = q.schuif
	func _process(delta: float) -> void:
		_t += delta
		if _loopt: _zet()
	## Langzaam, want het zijn schildpadden.
	func loop(naar: int, s: float, erna := "naar") -> void:
		var van := position
		var doel := Vector2(PLEK[wie][naar][0], PLEK[wie][naar][1])
		_loopt = true
		if not Hoofd.rust:
			var t := create_tween()
			t.tween_method(func(g: float) -> void: position = van.lerp(doel, snappedf(g, 0.02)).round(), 0.0, 1.0, s if not Hoofd.vlug else 0.4)
			await t.finished
		position = doel
		_loopt = false
		houding = erna

## Een gevouwen papiertje: rood, blauw of wit.
class Papiertje extends Node2D:
	var kleur := Color("c4483f")
	static func maak(k: String) -> Papiertje:
		var p := Papiertje.new()
		p.kleur = {"rood": Color("d2584c"), "blauw": Color("5c86c0"), "wit": Color("f4ecd8")}[k]
		return p
	func _draw() -> void:
		draw_rect(Rect2(-12, -8, 24, 16), Color("2a1f2b"))
		draw_rect(Rect2(-11, -7, 22, 14), kleur)
		draw_rect(Rect2(-11, -7, 22, 2), kleur.lightened(0.3))
		draw_line(Vector2(-11, -6), Vector2(0, 2), kleur.darkened(0.3), 1.0)
		draw_line(Vector2(11, -6), Vector2(0, 2), kleur.darkened(0.3), 1.0)
