# SPDX-License-Identifier: GPL-3.0-or-later
class_name Race
extends Kade
## Verhaal 3, De race met driehonderd regels: wat de vijf hoofdstukjes delen. Wat het kind in het ene hoofdstukje koos (wat er rijmde, hoe zijn boot heet) is er in het volgende nog.
##   k.weet("naam", "Bad")     k.onthoud("naam", "Eend")     k.rijmde("krijt")
##   k.verzet("badkuip", punt)                een ding van de plek staat nu ergens anders
##   await k.typ(2, 12, true)                 het kind schrijft iets op regel 2 van het papier
##   await k.vaar(["jij", "raaf"], 1.0, 0.1, 3.0)      de boten varen naar de horizon (en terug: van 0.1 naar 1.0)
##   await k.film("spat", ["spat#0", ...])    een rijtje beeldjes, een keer
const HORIZON := Vector2(150, 126)
const BOOT := {"jij": ["badkuip", "vlag", "soldaatje", "tomaat"], "raaf": ["bootraaf", "bootraaf_voor", "vlagraaf"], "otter": ["boototter"]}
const OPVARENDEN := {"jij": ["speler", "puntkomma"], "raaf": ["raaf"], "otter": ["otter"]}
var erbij := {"jij": [], "raaf": [], "otter": []}      ## losse plaatjes die met een boot meevaren
var _thuis := {}

func weet(wat: String, anders: Variant = null) -> Variant: return Staat.gegevens["race"].get(wat, anders)
func onthoud(wat: String, waarde: Variant) -> void:
	Staat.gegevens["race"][wat] = waarde
	Staat.bewaar()
func rijmde(w: String) -> bool: return w in weet("rijm", [])
func naam() -> String: return str(weet("naam", "Bad"))

func verzet(id: String, waar: Vector2) -> void:
	if not r.op_plek() or r.wereld.ding(id).is_empty(): return
	var d: Dictionary = r.wereld.ding(id)
	d["px"] = waar
	d["schuif"] = Vector2.ZERO
	d["s"].position = waar.round()
	d["s"].z_index = r.wereld.laag(waar)
func laag(id: String, z: int) -> void: if r.op_plek() and not r.wereld.ding(id).is_empty(): r.wereld.ding(id)["s"].z_index = z

func film(ding: String, beelden: Array, s := 0.11, blijft := "niets") -> void:
	for b: String in beelden:
		if not r.op_plek(): return
		r.wereld.zet_beeld(ding, b)
		await r.pauze(s)
	if r.op_plek(): r.wereld.zet_beeld(ding, blijft)

## Het kind schrijft iets op regel `nr` van het papier dat voor zijn neus ligt. `zelf`: het kiest zelf of een letter groot is.
func typ(nr: int, hoogstens: int, zelf := false, rust := "Eend") -> String:
	if r.gestopt: return ""
	if Hoofd.rust: return rust
	var t := Toetsen.open(r.handen, hoogstens, zelf)
	var begin: String = r.blad.inhoud[nr]["t"]
	var uit := [""]
	var af := [false]
	t.veranderd.connect(func(q: String) -> void:
		r._stil = 0.0
		r.blad.inhoud[nr]["t"] = begin + " " + q
		r.blad.leg())
	t.klaar.connect(func(q: String) -> void:
		uit[0] = q
		af[0] = q != "")
	r._wacht = {"soort": "schrijf", "wat": "naam"}
	await r.tot(func() -> bool: return af[0])
	r._wacht = {"soort": "", "wat": ""}
	if is_instance_valid(t): t.queue_free()
	if r.op_plek() and not r.blad.inhoud.is_empty():
		r.blad.inhoud[nr]["t"] = begin
		r.blad.leg()
	return uit[0]

## Een klein ding om te vinden, tussendoor: daarna wacht het verhaal weer op wat het vroeg.
func zijpad(f: Callable) -> void:
	if not r.op_plek(): return
	var was: Dictionary = r._wacht
	await f.call()
	if r.op_plek() and r._wacht["soort"] == "": r._wacht = was

# ------------------------------------------------------------------ de boten

## Alles wat bij een boot hoort: het bad, de vlag, wie erin zit.
func boot(wie: String) -> Array:
	var uit := []
	if not r.op_plek(): return uit
	for d: String in BOOT[wie]: if not r.wereld.ding(d).is_empty(): uit.append(r.wereld.ding(d)["s"])
	for d: String in OPVARENDEN[wie]: if r.wereld.dier(d) != null and not aan_wal.has(d): uit.append(r.wereld.dier(d))
	uit.append_array(erbij[wie].filter(func(n: Variant) -> bool: return is_instance_valid(n)))
	return uit
var aan_wal := {}                       ## wie niet (meer) in zijn boot zit

## Ze varen de rivier op: alles wordt kleiner, naar het punt waar de oevers elkaar raken. `van` en `naar`: 1 is hier, 0 is de horizon.
func vaar(wie: Array, van: float, naar: float, s := 3.0) -> void:
	if not r.op_plek(): return
	var alle := []
	for w: String in wie: alle.append_array(boot(w).filter(func(n: Node2D) -> bool: return n.visible or _thuis.has(n)))      # wat er niet hangt (je vlag op de kade) vaart niet mee
	for n: Node2D in alle: if not _thuis.has(n): _thuis[n] = [n.position, n.scale]
	var zet := func(g: float) -> void:
		for n: Variant in alle: if is_instance_valid(n) and _thuis.has(n):
			n.position = HORIZON + (_thuis[n][0] - HORIZON) * g
			n.scale = _thuis[n][1] * g
			n.visible = g > 0.03
	zet.call(van)
	if not Hoofd.rust:
		var t := r.wereld.create_tween()
		t.tween_method(zet, van, naar, s if not Hoofd.vlug else minf(s, 0.8)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if naar < van else Tween.EASE_OUT)
		await t.finished
	else: zet.call(naar)
	if naar >= 1.0: for n: Variant in alle: _thuis.erase(n)

## Een boot een stukje opzij, en blijft daar.
func schuif_boot(wie: String, af: Vector2, s := 0.5) -> void:
	if not r.op_plek(): return
	var alle := boot(wie)
	var van := alle.map(func(n: Node2D) -> Vector2: return n.position)
	var zet := func(g: float) -> void: for i in alle.size(): if is_instance_valid(alle[i]): alle[i].position = (van[i] + af * g).round()
	if Hoofd.rust: zet.call(1.0)
	else:
		var t := r.wereld.create_tween()
		t.tween_method(zet, 0.0, 1.0, s).set_trans(Tween.TRANS_SINE)
		await t.finished

# ------------------------------------------------------------------ plaatjes

## Een los plaatje uit spul3 op de plek.
func plaatje(naam_: String, waar: Vector2, z := -1) -> Sprite2D:
	if not r.op_plek(): return null
	var q := Platen.plaat("spul", naam_)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.offset = q.schuif
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = waar.round()
	s.z_index = z if z >= 0 else r.wereld.laag(waar)
	s.material = r.wereld.licht_voor(false)                           # 's avonds is het ook hier donker
	r.wereld.toneel().add_child(s)
	return s
## Een plaatje van een plek, los.
func plaatje_van(plek: String, naam_: String, waar: Vector2, z := -1) -> Sprite2D:
	var s := plaatje("r_e", waar, z)
	if s == null: return null
	var q := Platen.ding(plek, naam_)
	s.texture = q.tex
	s.offset = q.schuif
	return s
## En een ding uit je zak, los: met de onderkant op het punt.
func plaatje_van_ding(id: String, waar: Vector2, z := -1) -> Sprite2D:
	var s := plaatje("r_e", waar, z)
	if s == null: return null
	var q := Spullen.plaat(id, "rust", 0, true)
	s.texture = q.tex
	s.offset = Vector2(-floorf(q.maat().x * 0.5), -q.maat().y)
	return s
static func wissel(s: Sprite2D, naam_: String) -> void:
	if not is_instance_valid(s): return
	var q := Platen.plaat("spul", naam_)
	s.texture = q.tex
	s.offset = q.schuif

## Van hier naar daar, met een boogje.
func gooi(s: Node2D, naar: Vector2, tijd := 0.5, hoog := 30.0) -> void:
	if r.gestopt or not is_instance_valid(s): return
	if Hoofd.rust:
		s.position = naar
		return
	var van := s.position
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void: s.position = (van.lerp(naar, g) - Vector2(0, sin(g * PI) * hoog)).round(), 0.0, 1.0, tijd)
	await t.finished

## Een wit emaillen plaatje met de naam van je boot erop. `deel`: zoveel letters staan er al.
class Naambord extends Node2D:
	var vak := Rect2(-28, -13, 56, 13)
	var _o: Opschrift
	static func hang(w: Scherm, waar: Vector2, tekst: String, z: int, breed := 56.0) -> Naambord:
		var n := Naambord.new()
		n.vak = Rect2(-breed * 0.5, -13, breed, 13)
		n.position = waar
		n.z_index = z
		n.material = w.licht_voor(false)
		w.toneel().add_child(n)
		n._o = Opschrift.hang_in(w, n.vak.grow_individual(-2, -1, -2, 0), tekst, 13.0, Color("24405c"))
		n._o.reparent(n, false)
		n._o.z_index = 1
		return n
	func zet(t: String) -> void: _o.zet(t)
	func _draw() -> void:
		draw_rect(vak.grow(1.0), Color("24405c"))
		draw_rect(vak, Color("fffdf4"))
		for x: float in [vak.position.x + 1.0, vak.end.x - 2.0]: draw_rect(Rect2(x, vak.position.y + 6.0, 1, 1), Color("9a8a78"))
