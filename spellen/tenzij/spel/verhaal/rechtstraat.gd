# SPDX-License-Identifier: GPL-3.0-or-later
class_name Rechtstraat
extends RefCounted
## De Rechtstraat: waar je bij welk bord staat, wat erop staat, en wat er beweegt als een regel geldt. Hoofdstukje 2 en de vrije straat gebruiken hem allebei.
const BIJ := {"bord1": Vector2(96, 300), "bord2": Vector2(130, 296), "bord3": Vector2(198, 294), "bord4": Vector2(168, 302), "bord5": Vector2(168, 302), "bord6": Vector2(74, 328), "bord7": Vector2(118, 314), "bord8": Vector2(142, 320), "boom": Vector2(100, 322)}
## Wie op het ding zelf tikt wil bij het bord zijn dat erover gaat.
const OOK := {"slagboom": "bord2", "rondpaal": "bord2", "snackbar": "bord3", "scherm": "bord3", "friet": "bord3", "tram": "bord6", "halte": "bord6", "lantaarn": "bord4", "gras": "bord1", "hekje": "bord1", "duif": "bord8", "paal": "bord8"}
const VELD := Vector2(58, 246)
var r: Regie
var schrift := {}

func _init(regie: Regie) -> void: r = regie

## `teksten`: bord -> wat erop staat. Borden zonder tekst kun je niet aantikken.
func klaarzetten(teksten: Dictionary) -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] == "bloem")}, true)      # de slagboom gaat hier niet voor de grap open
	var tikbaar := []
	for b: String in teksten:
		if b != "boom": schrift[b] = Opschrift.hang(w, b, teksten[b], {"bord1": 0.8, "bord3": 0.84, "bord7": 0.66, "bord8": 0.72, "bord2": 0.78, "bord6": 0.66}.get(b, 0.76), 15.0)
		tikbaar.append(b)
	for d: String in OOK: if teksten.has(OOK[d]): tikbaar.append(d)
	if schrift.has("bord7"): schrift["bord7"].vak = schrift["bord7"].vak.grow_individual(4, 0, -2, 0)      # het is een pijl: in de punt past niets
	if schrift.has("bord6"): schrift["bord6"].vak.position.y -= 3.0
	if schrift.has("bord1"): schrift["bord1"].vak = schrift["bord1"].vak.grow_individual(0, -5, 0, 1)      # bovenaan zitten de haken waar het aan hangt
	for d: String in tikbaar:
		var px: Vector2 = BIJ[OOK.get(d, d)]
		var v := Platen.van_plek(w.plek, px)
		w.sta_bij(d, v)
	w.gegevens["tikbaar"] = tikbaar
	w.maak_tikbaar()

static func bord_van(wat: String) -> String: return OOK.get(wat, wat)

# ------------------------------------------------------------------ bewegen

## Een sprong in een boog, met een andere maat aan het eind als dat verder weg is.
func spring(n: Node2D, naar: Vector2, hoog := 26.0, s := 0.45, maat := 1.0) -> void:
	if r.gestopt or not is_instance_valid(n): return
	var van := n.position
	n.kijk_naar(naar) if absf(naar.x - van.x) > 12.0 else null
	if not Hoofd.rust:
		var m := n.scale.x
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void:
			n.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * hoog)
			n.scale = Vector2.ONE * lerpf(m, maat, g), 0.0, 1.0, s)
		await t.finished
	if r.gestopt or not is_instance_valid(n): return
	n.scale = Vector2.ONE * maat
	n.voxel = Platen.van_plek(r.wereld.plek, naar)
	n.position = naar
	n.z_index = r.wereld.laag(naar)

func slagboom(open: bool) -> void:
	r.hoor("ting", -4.0)
	r.wereld.zet_beeld("slagboom", "slagboom#half")
	await r.pauze(0.16)
	if r.op_plek(): r.wereld.zet_beeld("slagboom", "slagboom#op" if open else "slagboom#neer")

func luik(open: bool) -> void:
	r.hoor("luikje_open" if open else "luikje_dicht")
	r.wereld.zet_beeld("snackbar", "snackbar#kier")
	await r.pauze(0.18)
	if r.op_plek(): r.wereld.zet_beeld("snackbar", "snackbar#open" if open else "snackbar#dicht")

## Het gras op, over het hekje heen, en weer terug.
func gras_op() -> void:
	r.hoor("boing")
	await spring(r.figuur, VELD, 30.0, 0.6, 0.9)
	if r.gestopt: return
	r.hoor("ritsel")
	r.deeltjes("blad", VELD, 6, 14.0)
	r.wereld.zet_beeld("gras", "gras#spoor")
func gras_af(waar := Vector2(96, 300)) -> void:
	r.hoor("boing")
	await spring(r.figuur, waar, 30.0, 0.55)

## De weg op, op iets wat rolt of glijdt: heel klein worden in de verte, omkeren bij de tram, en met een noodgang weer terug.
func rit() -> void:
	var f := r.figuur
	var van := f.position
	r.hoor("roeispaan")
	if not Hoofd.rust:
		var t := f.create_tween()
		t.tween_method(func(g: float) -> void:
			f.position = van.lerp(Vector2(126, 204), g)
			f.scale = Vector2.ONE * lerpf(1.0, 0.42, g)
			f.z_index = r.wereld.laag(f.position), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await t.finished
	if r.gestopt: return
	r.hoor("ting")
	r.wereld.zet_beeld("tram", "tram#aan")
	await r.pauze(0.5)
	if r.gestopt: return
	r.wereld.zet_beeld("tram", "tram#0")
	if not Hoofd.rust:
		var t := f.create_tween()
		t.tween_method(func(g: float) -> void:
			f.position = Vector2(126, 204).lerp(van + Vector2(6, 14), g)
			f.scale = Vector2.ONE * lerpf(0.42, 1.06, g)
			f.z_index = r.wereld.laag(f.position), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
		if r.gestopt: return
		r.deeltjes("stof", f.position, 14, 24.0)
		r.hoor("zwiep")
		r.wereld.beef(Vector2(0, 2), 0.25)
	f.scale = Vector2.ONE
	f.position = van
	f.z_index = r.wereld.laag(van)

## De tram komt aan, groot en bellend, jij stapt in, en hij rijdt een rondje.
func tram_rit() -> void:
	var s: Sprite2D = r.wereld.ding("tram")["s"]
	var ver := s.position
	var was_z := s.z_index
	r.wereld.ding("tram")["bezig"] = true
	await slagboom(true)
	r.hoor("ting")
	await _tram(s, ver, Vector2(112, 286), 1.0, 2.3, 1.5)
	if r.gestopt: return
	r.hoor("ting")
	await spring(r.figuur, Vector2(112, 288), 22.0, 0.4)
	if r.gestopt: return
	r.figuur.visible = false
	r.hoor("deur")
	r.dan(func() -> void: await r.loop("maatje", Platen.van_plek(r.wereld.plek, Vector2(128, 284))))      # Puntkomma rent ernaast
	await _tram(s, Vector2(112, 286), ver, 2.3, 1.0, 1.3)
	r.hoor("ting")
	await r.pauze(0.4)
	await _tram(s, ver, Vector2(112, 286), 1.0, 2.3, 1.2)
	if r.gestopt: return
	r.figuur.visible = true
	await spring(r.figuur, BIJ["bord6"], 22.0, 0.45)
	if r.gestopt: return
	await _tram(s, Vector2(112, 286), ver, 2.3, 1.0, 1.1)
	if r.gestopt: return
	s.z_index = was_z
	r.wereld.ding("tram")["bezig"] = false
	r.wereld.zet_beeld("tram", "tram#0")
	await slagboom(false)

func _tram(s: Sprite2D, van: Vector2, naar: Vector2, a: float, b: float, sec: float) -> void:
	if r.gestopt: return
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void:
			s.position = van.lerp(naar, g) + Vector2(sin(g * PI) * 8.0, absf(sin(g * 22.0)) * -1.0)
			s.scale = Vector2.ONE * lerpf(a, b, g * g if b > a else 1.0 - (1.0 - g) * (1.0 - g))
			s.z_index = r.wereld.laag(s.position) if s.scale.x > 1.25 else 0, 0.0, 1.0, sec)
		await t.finished
	if is_instance_valid(s):
		s.position = naar
		s.scale = Vector2.ONE * b

## Reiger komt uit de lucht en landt naast je. En weg is hij weer.
func reiger_komt() -> Node2D:
	var f := r.figuur
	var kant := -1.0 if f.position.x > 150.0 else 1.0
	var waar := Vector2(clampf(f.position.x + 62.0 * kant, 34.0, 240.0), clampf(f.position.y + 6.0, 292.0, 334.0))
	var v := Platen.van_plek(r.wereld.plek, waar)
	var n: Node2D = r.wereld.zet_dier({"id": "reiger", "plaat": "reiger@sok", "x": v.x, "z": v.y, "kijkt": 3 if kant > 0.0 else 0})
	r.hoor("vleugels")
	if not Hoofd.rust:
		n.vlieg_in(Vector2(70.0 * kant, -230.0), 0.55)
		await r.pauze(0.6)
	return n

func reiger_gaat(n: Node2D) -> void:
	if r.gestopt or not is_instance_valid(n): return
	r.hoor("vleugels", -4.0)
	if Hoofd.rust: r.wereld.haal_weg("reiger")
	else: r.wereld.vlieg_weg("reiger", Vector2(90.0 if n.position.x > r.figuur.position.x else -90.0, -260.0), 0.6)

## Hij plakt een strookje op het bord over wat jij net deed.
func ambtenaar(regel: String, s: Dictionary, zin: String) -> void:
	if r.gestopt or not s.has("ding") and not s.has("benen"): return
	var n := await reiger_komt()
	await r.leer(regel, s, zin)
	await reiger_gaat(n)
