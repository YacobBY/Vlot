# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kade
extends RefCounted
## De Sluiskade, verhaal 2 (Artikel 9): vier bordjes die een voor een aan de palen komen te hangen, en wat iedereen dan doet. Hoofdstukje 6, 7 en 8 delen hem.
##   k.klaarzetten(2)                    er hangen er twee                     await k.hang(2)      vannacht komt het derde erbij
##   await k.ga("raaf", px, true)        loopt ergens heen, achteruit          k.emmer("reiger")    hij heeft een emmer over zijn kop; k.emmer("reiger", false) = af
##   await k.nacht(1)                    het wordt avond, drie tikken van een hamer, en dan is het weer dag, met een bordje erbij
const BORD := ["bord6", "bord5", "bord2", "bord3"]      ## de vier palen, vanaf waar je de kade op komt
const REGEL := ["kade1", "kade2", "kade3", "kade4"]
const MAAT := [0.74, 0.7, 0.78, 0.66]
const STREEP := Vector2(64, 284)        ## hier houdt het op: de rij lichte stenen
const DEUR := Vector2(82, 244)          ## vlak bij de deur, langs het water
## Waar de bovenkant van iemands kop zit, vanaf zijn bek (die staat als anker bij elk beeldje).
const KOP := {"wezel": Vector2(-2, -20), "wezel@open": Vector2(-2, -20), "otter": Vector2(-6, -27), "raaf": Vector2(-14, -19), "reiger@sok": Vector2(-12, -26), "schildpad": Vector2(-12, -14), "bever@sluis": Vector2(-6, -34),
	"otter@duwt": Vector2(-6, -28), "reiger@duwt": Vector2(-12, -28), "schildpad@duwt": Vector2(-14, -24), "wezel@duwt": Vector2(-1, -22), "raaf@duwt": Vector2(-14, -21)}
var r: Regie
var schrift := {}
var hoeden := {}

func _init(regie: Regie) -> void: r = regie

func px(v: Vector2) -> Vector2: return Platen.van_plek(r.wereld.plek, v)

func klaarzetten(hangt: int, nacht := false) -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] in ["eenden", "kraan"])}, true)      # de rest doet hier mee in het verhaal
	w.toon_ding("bord1", false)
	r.zet_ding("plaat9", "k_steenplaat#klein", Vector2(64, 96))
	w.ding("plaat9")["s"].z_index = 0
	Krabbels.hang(w, "bord4")
	for i in BORD.size():
		if i < hangt: _letters(i)
		else: w.toon_ding(BORD[i], false)
	if nacht:
		w.zet_licht("avond")
		w.zet_beeld("lantaarn", "lantaarn#uit")

func _letters(i: int) -> void:
	schrift[i] = Opschrift.hang(r.wereld, BORD[i], zonder(Regels.regel(REGEL[i])["tekst"]), MAAT[i], 11.0)
	schrift[i].strookjes = mini(Regels.geleerd.get(Regels.regel(REGEL[i])["leert"], []).size(), 3) if i == 0 else 0

## De zin zonder haken: "{sluis|kade_sluis}" is gewoon sluis.
static func zonder(t: String) -> String:
	var uit := ""
	for s in t.split("{"):
		if not s.contains("}"): uit += s
		else: uit += s.get_slice("}", 0).get_slice("|", 0) + s.substr(s.find("}") + 1)
	return uit

## Er hangt er een bij: nog licht hout, en hij wiebelt na.
func hang(i: int) -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding(BORD[i], true)
	_letters(i)
	r.wereld._schok(r.wereld.ding(BORD[i]))
	r.hoor("regel_hangt", -4.0)
	r.deeltjes("stof", r.wereld.ding_px(BORD[i]) + Vector2(0, -40), 5, 14.0)

## In je lege zak staat wat er nu geldt: de eerste zoveel bordjes.
func wat_hangt(aantal: int) -> void:
	if not r.op_plek(): return
	r.tas.hangt = range(aantal).map(func(i: int) -> Array: return [zonder(Regels.regel(REGEL[i])["tekst"]), Regels.regel(REGEL[i])["kleur"]])
	r.tas.queue_redraw()

func haal_bord(i: int) -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding(BORD[i], false)
	if schrift.has(i): schrift[i].queue_free()
	schrift.erase(i)

## Avond, drie tikken van een hamer, en dan de ochtend, met een bordje erbij. `bord` = welk (0 is het eerste); -1 = geen.
func nacht(bord: int) -> void:
	if not r.op_plek(): return
	r.wereld.zet_licht("avond")
	r.hoor("uil", -8.0)
	await r.pauze(0.9)
	if not r.op_plek(): return
	r.wereld.zet_beeld("lantaarn", "lantaarn#aan")
	r.hoor("klik")
	for i in 3:
		await r.pauze(0.45)
		r.hoor("klop", -2.0)
	if bord >= 0: hang(bord)
	await r.pauze(0.9)
	if not r.op_plek(): return
	r.wereld.zet_beeld("lantaarn", "lantaarn#uit")
	r.wereld.zet_licht("dag")
	r.hoor("haan_kraait", -12.0)
	await r.pauze(0.7)

# ------------------------------------------------------------------ wie er is, en hoe hij gaat

func zet(id: String, plaat: String, waar: Vector2, kijkt := 0, houding := "") -> Node2D:
	if not r.op_plek(): return null
	var v := px(waar)
	var n: Node2D = r.wereld.zet_dier({"id": id, "plaat": plaat, "x": v.x, "z": v.y, "kijkt": kijkt, "houding": houding})
	return n

func weg(id: String) -> void:
	emmer(id, false)
	if r.op_plek(): r.wereld.haal_weg(id)

func dier(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Recht ergens heen. Achteruit = met zijn rug vooruit.
func ga(id: String, waar: Vector2, achteruit := false) -> void:
	var n := dier(id)
	if n == null: return
	n.achteruit = achteruit
	await n.ga(PackedVector2Array([px(waar)]))
	if is_instance_valid(n): n.achteruit = false

## Plat, om zijn eigen as, als een boomstam.
func rol(n: Node2D, waar: Vector2, s := 1.1, keer := 3.0) -> void:
	if r.gestopt or n == null: return
	if not Hoofd.rust:
		var van := n.position
		var l: Sprite2D = n.lijf()
		var h := l.texture.get_size().y
		n.set_process(false)
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void:
			var c := cos(g * TAU * keer)
			n.position = van.lerp(waar, g)
			l.rotation = 0.0
			l.scale.y = signf(c) * maxf(0.3, absf(c)) if c != 0.0 else 0.3
			l.position = Vector2(0, -h * 0.5 * (1.0 - l.scale.y))
			n.z_index = r.wereld.laag(n.position) if r.op_plek() else 0, 0.0, 1.0, s)
		await t.finished
		if not is_instance_valid(n): return
		l.scale = Vector2.ONE
		l.position = Vector2.ZERO
		n.set_process(true)
	if r.gestopt or not is_instance_valid(n): return
	n.zet_neer(px(waar))

## De stenen plaat in de muur, groot. Met `krabben` haal je er eerst het mos af.
var _steen: Steen
func steen(krabben := false, hints: Array = []) -> void:
	if not r.op_plek(): return
	_steen = Steen.new()
	r.wereld.hang_op(_steen)
	_steen.leg(Vector2(r.wereld.size.x * 0.5, r.tas.position.y * 0.45), minf(r.wereld.size.x - 20.0, 460.0))
	r.hoor("klop", -6.0)
	r.hoor("steentoon", -6.0)
	if krabben:
		r._wacht = {"soort": "eigen", "wat": "mos"}
		var n := [0]
		r.handen.veeg = func(p: Vector2, ver: float) -> void:
			if not is_instance_valid(_steen) or not _steen.get_global_rect().grow(20.0).has_point(p): return
			r._stil = 0.0
			_steen.krab(ver)
			n[0] += 1
			if n[0] % 5 == 0:
				r.hoor("veeg", -8.0)
				r.deeltjes("blad", r.wereld.van_scherm(p), 2, 6.0)
		await r.wacht_op(func() -> bool: return not is_instance_valid(_steen) or _steen.stand == "schoon", hints + [func() -> void: if is_instance_valid(_steen): r.handen.doe_voor(_steen.global_position + _steen.size * Vector2(0.2, 0.7), _steen.global_position + _steen.size * Vector2(0.8, 0.7))])
		r.handen.veeg = Callable()
		r._wacht = {"soort": "", "wat": ""}
		await r.pauze(0.8)
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "blad"}
	r._getikt = ""
	await r.pauze(0.5)
	r._getikt = ""
	if r.gestopt: return
	r.handen.overal = true
	await r.wacht_op(func() -> bool: return r._getikt == "blad", [func() -> void: r.handen.wijs_tik(Vector2(r.wereld.size.x * 0.5, r.tas.position.y - 40.0))])
	if r.gestopt: return
	r.handen.overal = false
	r._wacht = {"soort": "", "wat": ""}
	if is_instance_valid(_steen): _steen.queue_free()
	_steen = null

## Een bordje om te lezen: het kind tikt het aan, en het komt voor zijn neus.
func lees_bordje(i: int, hints: Array = []) -> void:
	await r.tik(BORD[i], hints)
	await r.lees_regel(REGEL[i])
	wat_hangt(i + 1)

## Met de emmer over je ogen zie je alleen wat er in het gaatje past. Het volgt je figuur vanzelf: k.kijk_door_emmer() in r.bij_verandering.
var _gat: Roestgat
func kijk_door_emmer() -> void:
	if not r.op_plek(): return
	var op: bool = r.figuur.t["boven"] == "emmer"
	if op and _gat == null:
		_gat = Roestgat.new()
		r.wereld.hang_op(_gat)
		_gat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_gat._nu = r.handen._scherm(r.figuur.vlak()).get_center()
		_gat.naar = _gat._nu
		r.handen.vangt = func(p: Vector2) -> bool:
			if _gat != null and p.y < r.tas.position.y: _gat.naar = p
			return false
	elif not op and _gat != null:
		_gat.queue_free()
		_gat = null
		r.handen.vangt = Callable()

## Omdraaien, emmer op, en kijken door het gaatje: je ziet geen sluis, alleen het oudste bordje. `moet` = dit woord moet open. Geeft wat het kind allemaal aantikte.
var _oud: OudBord
func oud_bord(moet := "", hints: Array = []) -> Dictionary:
	if not r.op_plek(): return {}
	if _gat != null: _gat.hide()
	_oud = OudBord.new()
	r.wereld.hang_op(_oud)
	_oud.leg(r.tas.position.y)
	var deed := {}
	var weg := [false]
	r.handen.vangt = func(p: Vector2) -> bool:
		if not is_instance_valid(_oud) or p.y > r.tas.position.y: return false
		r._stil = 0.0
		var w := _oud.tik(p)
		deed[w] = true
		if w in ["", "in"] and (moet == "" or _oud.gelezen.has(moet)): weg[0] = deed.size() > 0 and _oud._t > 1.2
		return true
	r._wacht = {"soort": "eigen", "wat": "oudbord"}
	await r.wacht_op(func() -> bool: return weg[0] or moet != "" and deed.has(moet), hints + [func() -> void:
		if not is_instance_valid(_oud): return
		r.handen.wijs_tik(_oud.vlak(moet).get_center() if moet != "" else _oud._midden() + Vector2(0, _oud._straal() * 0.3))])
	r._wacht = {"soort": "", "wat": ""}
	return deed

func oud_bord_weg() -> void:
	r.handen.vangt = Callable()
	if is_instance_valid(_oud): _oud.queue_free()
	_oud = null
	if _gat != null:
		_gat.queue_free()
		_gat = null
	kijk_door_emmer()

## De kaart van Puntkomma, met zoveel punaises.
var kaart: KadeKaart
func toon_kaart(prikken: int) -> void:
	if not r.op_plek(): return
	kaart = KadeKaart.new()
	kaart.prikken = prikken
	r.wereld.hang_op(kaart)
	kaart.leg(Rect2(8, Hoofd.randen[1] + 6.0, r.wereld.size.x - 16.0, r.tas.position.y - Hoofd.randen[1] - 12.0))
	r.hoor("papier")
	kaart.prik()
func kaart_weg() -> void:
	if is_instance_valid(kaart): kaart.queue_free()
	kaart = null
	r.hoor("papier", -6.0)

## Hij glijdt, rolt of hupt ergens heen, zonder te lopen. `draait` = zoveel keer om.
func schuif(n: Node2D, waar: Vector2, s := 0.8, hoog := 0.0, sprongen := 1, draait := 0.0) -> void:
	if r.gestopt or n == null or not is_instance_valid(n): return
	var van := n.position
	if not Hoofd.rust:
		if draait != 0.0: n.set_process(false)
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void:
			n.position = van.lerp(waar, g) - Vector2(0, absf(sin(g * PI * sprongen)) * hoog)
			if draait != 0.0: n.lijf().rotation = g * TAU * draait
			n.z_index = r.wereld.laag(n.position + Vector2(0, absf(sin(g * PI * sprongen)) * hoog)) if r.op_plek() else 0, 0.0, 1.0, s)
		await t.finished
	if not is_instance_valid(n): return
	n.set_process(true)
	n.lijf().rotation = 0.0
	if not r.gestopt: n.zet_neer(px(waar))

## Een emmer over zijn kop, of iets anders.
func emmer(id: String, op := true, plaat := "k_emmer#boven", af := Vector2(0, 13)) -> void:
	if hoeden.has(id):
		if is_instance_valid(hoeden[id]): hoeden[id].queue_free()
		hoeden.erase(id)
	var n := dier(id) if op else null
	if n == null: return
	var h := Hoedje.new()
	h.n = n
	h.af = af
	var q := Platen.plaat("spul", plaat)
	h.texture = q.tex
	h.offset = q.schuif
	n.lijf().add_child(h)
	hoeden[id] = h

class Hoedje extends Sprite2D:
	var n: Node2D
	var af := Vector2.ZERO
	func _init() -> void:
		centered = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _ready() -> void: _process(0.0)
	func _process(_d: float) -> void:
		var q: Vector2 = Platen.anker("dieren", n.atlas() + "/" + n.beeld(), "bek", n.kant())
		if q == Vector2.INF: q = Platen.anker("dieren", n.atlas() + "/rust", "bek", n.kant())
		var k: Vector2 = Kade.KOP.get(n.plaat, Vector2(-6, -22))
		if q != Vector2.INF: position = q + Vector2(k.x if n.kant() in [0, 1] else -k.x, k.y) + af
		material = n.lijf().material

## Wat je van ver niet kunt lezen: streepjes op het oude bordje.
class Krabbels extends Node2D:
	var vak := Rect2()
	static func hang(w: Scherm, ding: String) -> Krabbels:
		var k := Krabbels.new()
		var v: Rect2 = w.vlak_van(ding)
		k.vak = Rect2(v.position + v.size * Vector2(0.14, 0.24), v.size * Vector2(0.72, 0.5))
		k.z_index = w.ding(ding)["s"].z_index + 1
		w.toneel().add_child(k)
		return k
	func _draw() -> void:
		for i in 3:
			var x := vak.position.x
			var y := vak.position.y + 3.0 + i * 7.0
			for b: float in [[9, 14, 7, 12], [12, 6, 15, 8], [7, 13, 11, 0]][i]:
				if x + b > vak.end.x: break
				draw_rect(Rect2(roundf(x), y, b, 2), Color("8a7250"))
				x += b + 3.0
