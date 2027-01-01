# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een dier op het toneel van een spelletje. `position` is zijn voetpunt in kunstpixels; wie lager staat, staat verder vooraan.
##   var p := Pop.maak("otter", Vector2(60, 300))      p.houding = "praat"        p.doe("blij", 900)
##   await p.ga(Vector2(200, 300))                     p.spring()                 p.zet_op("emmer_leeg", "kop")
##   p.op_kop = true        ondersteboven               p.mopper = true            een donker wolkje boven zijn kop

signal _er(gelukt: bool)

const SPUL := "../spelletjes/beeld/spul"          ## ons eigen vel; Platen zoekt in res://beeld/
const MS := {"praat": 170, "wuif": 190, "blij": 170, "juich": 160, "schrik": 110, "slaapt": 900, "hap": 200, "kwispel": 150, "kauwt": 300, "drijft": 500, "buigt": 400, "leest": 700}
## Van zijn bek naar boven op zijn kop, als hij naar rechts kijkt (bij haas: tussen zijn oren).
const KOP := {"otter": Vector2(-6, -25), "haas": Vector2(-4, -14), "eend": Vector2(-7, -18), "bever": Vector2(-3, -25), "wezel": Vector2(-5, -18), "raaf": Vector2(-8, -18), "reiger": Vector2(-9, -13), "geit": Vector2(-6, -26), "ekster": Vector2(-9, -14), "schildpad": Vector2(-5, -14), "meeuw": Vector2(-7, -14)}

var soort := ""
var kijkt := 0
var houding := "rust"
var snel := 64.0                     ## kunstpixels per tel
var hoog := 0.0                      ## zo ver boven de grond
var tril := 0.0
var op_kop := false
var achteruit := false
var vast := false                    ## stokstijf: ook geen knipperen
var mopper := false
var nat := 0.0:                      ## 0 droog, 1 kletsnat: dan druipt hij
	set(w):
		nat = clampf(w, 0.0, 1.0)
		_lijf.self_modulate = Color.WHITE.lerp(Color(0.72, 0.80, 0.93), nat * 0.8)
var schaduw := true
var ms_keer := 1.0
var _lijf := Sprite2D.new()
var _doel: Variant = null
var _even := ""
var _even_tot := 0.0
var _t := randf() * 3.0
var _gang := 0.0
var _volgende := 1.0
var _spul := {}                      ## plek -> Sprite2D
var _loop: Array = [1.1, 0.35, 1.6]
var _druppel := 0.0
var _druppels: Array = []

static func maak(soort_: String, waar: Vector2, kijkt_ := 0) -> Node2D:
	var p := (load("res://spelletjes/gedeeld/pop.gd") as GDScript).new() as Node2D
	p.soort = soort_ if Platen.heeft("dieren", soort_ + "/rust/0") else soort_.get_slice("@", 0)
	p.position = waar
	p.kijkt = kijkt_
	p._loop = Platen.loop(p.soort, [1.1, 0.35, 1.6])
	return p

func _ready() -> void:
	add_to_group("pop")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lijf.centered = false
	add_child(_lijf)
	_volgende = _t + randf_range(0.5, 3.0)
	_beeld("rust")

func heeft(naam: String) -> bool: return Platen.heeft("dieren", "%s/%s/0" % [soort, naam])
func loopt() -> bool: return _doel != null

## Loopt naar een punt. false = onderweg kreeg hij iets anders te doen.
func ga(naar: Vector2, tempo := 1.0) -> bool:
	if _doel != null: _er.emit(false)
	if Hoofd.rust or position.distance_to(naar) < 1.0:
		_doel = null
		position = naar
		return true
	_doel = naar
	_tempo = tempo
	return await _er
var _tempo := 1.0

func halt() -> void:
	if _doel == null: return
	_doel = null
	_er.emit(false)

func doe(naam: String, ms := 900) -> void:
	_even = naam
	_even_tot = _t + ms / 1000.0

func spring(h := 12.0, s := 0.34) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_method(func(q: float) -> void: hoog = sin(q * PI) * h, 0.0, 1.0, s)

func kijk_naar(x: float) -> void:
	if absf(x - position.x) > 2.0: kijkt = 0 if x > position.x else 3

func vlak() -> Rect2: return Rect2(position + _lijf.position + _lijf.offset, _lijf.texture.get_size() if _lijf.texture != null else Vector2(40, 50))

## Waar hij ophoudt van boven, met alles wat hij op zijn hoofd heeft: daar hoort een ballon boven.
func top() -> float:
	var y := vlak().position.y + (6.0 if not op_kop else -5.0)
	for plek: String in ["kop", "boven", "bek"]: if _spul.has(plek) and _spul[plek].visible: y = minf(y, position.y + _spul[plek].position.y + _spul[plek].offset.y - 1.0)
	return y

# ------------------------------------------------------------------ aantikken

const STEM := {"eend": "eend_kwak", "geit": "blaat", "otter": "piep", "raaf": "krijs", "bever": "brom"}
## Wat iemand zegt als je op hem tikt, om de beurt. Het gaat alleen over hemzelf: dat klopt altijd.
const ZEGT := {
	"otter": ["Stond er iets op dat bord? Ik lees nooit wat.", "Deze tas is vol post. Voor wie, dat staat er vast op.", "Tikt u op mij? Dan moet ik zeker iets bezorgen."],
	"eend": ["Kwak.", "Kwak kwak.", "Dat was geen kwak. Dat was de hik."],
	"haas": ["Ik ben altijd te vroeg. Dus moet ik altijd wachten.", "Voordringen mag niet. Dat heb ik al geprobeerd.", "Nog een tik, en ik spring uit mijn vel."],
	"bever": ["Mijn jas is waterdicht. Maar tikken komt er gewoon doorheen.", "Ik sta hier de hele dag. Dat is mijn werk.", "Nog een keer, en ik vraag naar uw formulier."],
	"raaf": ["Ik heb het nagelezen. Tikken mag.", "Zonder bril lees ik net zo goed. Maar dan gelooft niemand het.", "Er staat nergens dat u mij niet mag kietelen. Jammer."],
	"reiger": ["Hebt u een nummertje?", "Daar hebben wij nog geen regel voor.", "U bent aan de beurt. Ik weet alleen niet waarvoor."],
	"geit": ["Ik heb geen honger. Ik heb trek.", "Dat bord ziet er lekker uit.", "Van tikken krijg ik zin in een hoed."],
	"wezel": ["Mijn naam is Puntkomma; niet Peekaa.", "Ik hoor bij de regels; alleen weet niemand waarvoor.", "Tikt u gerust door; ik heb toch niets te doen."],
	"meeuw": ["Hebt u friet bij u? Nee? Jammer.", "Ik kijk alleen maar.", "En nu dan? Ook geen friet?"]}
var _tikken := 0

## De voorste die op dit punt staat (in de coordinaten van het scherm), of null.
static func onder(wortel: Node, p: Vector2) -> Node2D:
	var beste: Node2D = null
	for q: Node2D in wortel.get_tree().get_nodes_in_group("pop"):
		if not wortel.is_ancestor_of(q) or not q.is_visible_in_tree() or q.modulate.a < 0.5: continue
		var v: Rect2 = (q.get_parent() as CanvasItem).get_global_transform() * (q.vlak() as Rect2).grow(1.0)
		if v.has_point(p) and (beste == null or q.z_index > beste.z_index): beste = q
	return beste

func prik() -> void:
	_tikken += 1
	var s: String = STEM.get(soort.get_slice("@", 0), "")
	if s != "" and Geluid.bestaat(s): Geluid.speel(s, -8.0)
	else: Geluid.toon("plop", _tikken % 5, -8.0)
	if not vast: spring(9.0 if _tikken % 3 else 20.0, 0.3 if _tikken % 3 else 0.5)
	if not loopt(): doe("schrik" if _tikken % 3 == 1 and heeft("schrikA") or heeft("schrik") else "blij", 420)

func grapje() -> String:
	var l: Array = ZEGT.get(soort.get_slice("@", 0), [])
	return l[maxi(0, _tikken - 1) % l.size()] if not l.is_empty() else ""

## Waar iets zit, vanaf zijn voetpunt.
func punt(naam: String) -> Vector2:
	var links := kijkt in [2, 3]
	var b := Platen.anker("dieren", "%s/%s" % [soort, _naam], "bek", kijkt)
	if b == Vector2.INF: b = Platen.anker("dieren", "%s/rust" % soort, "bek", kijkt)
	if b == Vector2.INF: b = Vector2(-8 if links else 8, -30)
	var keer := Vector2(-1 if links else 1, 1)
	match naam:
		"kop": b += KOP.get(soort.get_slice("@", 0), Vector2(-5, -16)) * keer
		"boven": b += KOP.get(soort.get_slice("@", 0), Vector2(-5, -16)) * keer + Vector2(0, -12)
		"hand": b = Vector2((b.x + 4 * keer.x), lerpf(b.y, 0.0, 0.42))
		"bek": b += Vector2(-2, -6) * keer
		"voet": b = Vector2(0, 1)
	return b + Vector2(0, -hoog)

## Iets op zijn kop, in zijn hand of onder zijn voeten: een naam uit spul.json. "" = weg.
func zet_op(ding: String, plek := "kop") -> Sprite2D:
	if _spul.has(plek):
		_spul[plek].queue_free()
		_spul.erase(plek)
	if ding == "" or not Platen.heeft(SPUL, ding): return null
	var q := Platen.plaat(SPUL, ding)
	var s := Sprite2D.new()
	s.centered = false
	s.texture = q.tex
	s.offset = q.schuif
	s.set_meta("ding", ding)
	_spul[plek] = s
	add_child(s)
	_volg()
	return s

func draagt(plek := "kop") -> String: return _spul[plek].get_meta("ding") if _spul.has(plek) else ""
func stuk(plek := "kop") -> Sprite2D: return _spul.get(plek)

var _naam := ""
func _beeld(naam: String) -> void:
	_naam = naam
	var q := Platen.dier(soort, naam, kijkt)
	if q == null: return
	_lijf.texture = q.tex
	_lijf.offset = q.schuif
	_lijf.scale = Vector2(1, -1) if op_kop else Vector2.ONE
	_lijf.position = Vector2(0, -roundf(hoog) + (q.schuif.y if op_kop else 0.0)) + Vector2(roundf(sin(_t * 47.0) * tril), 0)

## Een houding met A en B wisselt; een enkele blijft staan; een die hij niet heeft wordt "rust".
func _wissel(naam: String) -> String:
	if heeft(naam + "A"): return naam + "AB"[int(_t * 1000.0 / (MS.get(naam, 180) * ms_keer)) % 2] if heeft(naam + "B") else naam + "A"
	return naam if heeft(naam) else "rust"

func _process(delta: float) -> void:
	delta = minf(delta, 0.3)                # niet kleiner: dan loopt iedereen op een trage telefoon als door stroop
	_t += delta
	if _doel != null:
		var weg: Vector2 = _doel - position
		var stap := snel * _tempo * delta
		if weg.length() <= stap:
			position = _doel
			_doel = null
			_er.emit(true)
		else:
			position += weg.normalized() * stap
			if absf(weg.x) > 1.5: kijkt = (0 if weg.x > 0.0 else 3) if not achteruit else (3 if weg.x > 0.0 else 0)
			_gang += stap / maxf(6.0, _loop[1] * 36.0) * (-1.0 if achteruit else 1.0)
			_beeld("loop" + ["A", "M", "B", "M"][posmod(int(_gang * 2.0), 4)])
			_lijf.position.y -= roundf(absf(sin(_gang * PI)) * float(_loop[2]))
			_klaar(delta)
			return
	if _even != "" and _t < _even_tot: _beeld(_wissel(_even))
	elif vast: _beeld(_naam if _naam != "" else "rust")
	else:
		_even = ""
		_beeld(_wissel(houding))
		if houding == "rust" and _t > _volgende:
			_volgende = _t + randf_range(1.4, 4.0)
			if randf() < 0.7 or not heeft("kijk"): doe("knipper", 130)
			else: doe("kijk", 900)
	_klaar(delta)

func _klaar(delta: float) -> void:
	z_index = clampi(int(position.y), 0, 800)
	_volg()
	if nat > 0.3:
		_druppel -= delta * nat
		if _druppel <= 0.0:
			_druppel = randf_range(0.10, 0.3)
			var v := vlak()
			_druppels.append([Vector2(randf_range(v.position.x + 8, v.end.x - 8), randf_range(v.position.y + 14, v.end.y - 12)) - position, 0.0])
	for d: Array in _druppels:
		d[1] += delta * 190.0
		d[0].y += d[1] * delta
	_druppels = _druppels.filter(func(d: Array) -> bool: return d[0].y < 1.0)
	queue_redraw()

func _volg() -> void:
	for plek: String in _spul:
		var s: Sprite2D = _spul[plek]
		s.position = punt(plek).round() + Vector2(0, 0 if plek != "kop" else 1)
		if op_kop and plek == "kop": s.visible = false
		else: s.visible = true
		s.flip_h = kijkt in [2, 3]
		if s.flip_h: s.offset.x = -Platen.plaat(SPUL, s.get_meta("ding")).schuif.x - s.texture.get_size().x
		else: s.offset.x = Platen.plaat(SPUL, s.get_meta("ding")).schuif.x

func _draw() -> void:
	if schaduw:
		var b := 13.0 if soort in ["eend", "ekster"] else 17.0
		var d := clampf(1.0 - hoog / 60.0, 0.3, 1.0)
		for i in 5: draw_rect(Rect2(-b * d * [0.62, 0.9, 1.0, 0.9, 0.62][i], -2 + i, 2.0 * b * d * [0.62, 0.9, 1.0, 0.9, 0.62][i], 1), Color(0.24, 0.20, 0.36, 0.26))
	for d: Array in _druppels: draw_rect(Rect2(d[0].round(), Vector2(1, 2)), Color("8DBCE4"))
	if mopper:                                      # een krabbel boven zijn kop
		var k := punt("boven") + Vector2(0, -12 + roundf(sin(_t * 5.0)))
		for q: Vector2 in [Vector2(-6, 1), Vector2(-5, -1), Vector2(-3, -2), Vector2(-2, 0), Vector2(-1, 2), Vector2(1, 1), Vector2(1, -1), Vector2(3, -2), Vector2(5, -1), Vector2(6, 1), Vector2(4, 2), Vector2(-4, 2), Vector2(0, -3)]: draw_rect(Rect2((k + q).round(), Vector2(2, 2)), Color("5b4a55"))
