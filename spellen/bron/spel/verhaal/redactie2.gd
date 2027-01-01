# SPDX-License-Identifier: GPL-3.0-or-later
class_name Redactie2
extends RefCounted
## De redactie in verhaal 2: de belkoorden van Huib en Siem, de jas aan de lamp, het trommeltje op het bureau. Gedeeld door hoofdstuk 6 tot en met 10.
##   var k := Redactie2.new(r)      await k.begin(true)        's avonds, met de lamp aan
##   k.koorden()   k.jas()   await k.komt("huib", "jas")   await k.geef("vraagkaart", "Wie stond|er echt?")   await k.gaat("huib")
const DEUR := Vector2(-34, 322)          ## hier komen ze binnen, buiten beeld
const STAAT := Vector2(74, 318)
const HAAK := Vector2(182, 158)          ## het haakje van de lamp
var r: Regie
var jas_: Sprite2D
var schaduw: Sprite2D
var koord := {}                          ## "rood" en "blauw" -> Koord
var _jas_tik := 0

func _init(regie: Regie) -> void: r = regie

## `hangt`: aan de kap van de lamp, of (als daar de jas hangt) aan de rand van het prikbord.
const LAMP := Vector2(164, 142)
const BORD := Vector2(188, 15)
func begin(avond: bool, erbij := Callable(), hangt := LAMP) -> void:
	await r.begin("redactie", {"avond": avond}, func() -> void:
		r.beeld("lamp", "lamp#aan" if avond else "lamp#uit")
		r.beeld("raam", "raam#nacht" if avond else "raam#dag")
		r.beeld("stapel", "stapel#hoog")
		r.beeld("prikbord", "prikbord#vol")
		r.toon("camera", false)
		if avond: r.toon("straal", false)
		r.punt("deur", Vector2(14, 268))
		r.punt("raam", Vector2(237, 100))
		r.punt("bord", Vector2(108, 90))
		r.zet("enzo", hangt, 3)
		if erbij.is_valid(): erbij.call())

func koorden() -> void:
	if not r.op_plek(): return
	for kl: String in ["rood", "blauw"]:
		var k := Koord.new()
		k.kleur = kl
		k.position = Vector2(12 if kl == "rood" else 32, 0)
		k.z_index = r.wereld.laag(Vector2(20, 120))
		r.wereld.toneel().add_child(k)
		koord[kl] = k

## De stijve wollen jas, alsof er iemand in zit.  (Tik erop: hij draait, wijst naar het raam, en er valt een beetje zand uit.)
func jas(met_schaduw := false) -> void:
	if not r.op_plek(): return
	if met_schaduw:
		schaduw = r.spul("jas_schaduw#0", Vector2(108, 112))
		schaduw.z_index = 3
		r.raakvlak("schaduw", Rect2(78, 92, 58, 70), func() -> void:
			r.hoor("windvlaag", -14.0)
			for b in [1, 0, 1, 0]:
				if is_instance_valid(schaduw): r.wissel(schaduw, "jas_schaduw#%d" % b)
				await r.pauze(0.28))
	jas_ = r.spul("jas_lamp", HAAK, 40.0)
	r.raakvlak("jas", Rect2(152, 160, 60, 52), _tik_jas)
func _tik_jas() -> void:
	if not is_instance_valid(jas_): return
	_jas_tik += 1
	r.hoor("hout", -8.0)
	if _jas_tik % 2 == 1:
		for b: String in ["draait", "wijst"]:
			r.wissel(jas_, "jas_lamp#" + b)
			await r.pauze(0.35 if b == "draait" else 1.3)
			if not is_instance_valid(jas_): return
	else:
		var z := r.spul("zand#0", HAAK + Vector2(6, 56), 50.0)
		for i in 6:
			if is_instance_valid(z): r.wissel(z, "zand#%d" % (i % 3))
			await r.pauze(0.13)
		if is_instance_valid(z): z.queue_free()
	if is_instance_valid(jas_): r.wissel(jas_, "jas_lamp")

## Hij komt binnen, stap voor stap.   `als` = schildpad@<als>, met iets in zijn armen
func komt(wie: String, als := "", s := 3.4) -> void:
	if not r.op_plek(): return
	r.hoor("deur", -4.0)
	r.zet(wie, DEUR, 0, "", 0.0, "schildpad@" + (als if als != "" else "rood" if wie == "huib" else "blauw"))
	await r.loop(wie, STAAT, s, 0)
func wordt(wie: String, houding := "", als := "") -> void:
	if not r.op_plek() or r.wereld.dier(wie) == null: return
	var p: Vector2 = r.wereld.dier(wie).position
	r.haal_weg(wie)
	r.zet(wie, p, 0, houding, 0.0, "schildpad@" + (als if als != "" else "rood" if wie == "huib" else "blauw"))
func gaat(wie: String, s := 3.0) -> void:
	if not r.op_plek() or r.wereld.dier(wie) == null: return
	await r.loop(wie, DEUR, s)
	r.haal_weg(wie)
	r.hoor("deur", -8.0)

## Een kaartje of een papier dat het kind geeft aan wie er staat.
func geef(id: String, tekst := "", plaat := "", waar := Vector2(138, 318)) -> void:
	if not r.op_plek(): return
	var d: Node2D
	if tekst != "":
		d = Bordje.maak(tekst, "wit", 0.0)
		d.position = waar
		r.wereld.toneel().add_child(d)
	else: d = r.spul(plaat, waar, 60.0)
	d.z_index = 3000
	r.hoor("plak", -6.0)
	await r.pak(id, Rect2(waar - Vector2(36, 34), Vector2(72, 42)), [], d)
	if not r.op_plek() or not is_instance_valid(d): return
	if not Hoofd.rust:
		var t := d.create_tween().set_parallel()
		t.tween_property(d, "position", STAAT + Vector2(10, -16), 0.4).set_trans(Tween.TRANS_QUAD)
		t.tween_property(d, "scale", Vector2(0.5, 0.5), 0.4)
		await t.finished
	if is_instance_valid(d): d.queue_free()
	r.hoor("papier", -8.0)

## Op de trap: twee paar poten, heel langzaam, precies in de maat.
func trap(n := 6) -> void:
	for i in n:
		r.hoor("stap_hout_1", -12.0 + i % 2)
		await r.pauze(0.1)
		r.hoor("stap_hout_2", -16.0)
		await r.pauze(0.42)

## Een belkoord, van het plafond tot op schouderhoogte.
class Koord extends Node2D:
	var kleur := "rood"
	var _t := 0.0
	var _trek := 0.0
	var _zwaai := 0.0
	var _s := Sprite2D.new()
	func _ready() -> void:
		_s.centered = false
		add_child(_s)
		_zet("0")
	func trek() -> void: _trek = 1.0
	func zwaai(s := 2.0) -> void: _zwaai = s
	func _zet(n: String) -> void:
		var q := Platen.plaat("bron_broers", "koord_%s#%s" % [kleur, n])
		_s.texture = q.tex
		_s.offset = q.schuif
	func _process(delta: float) -> void:
		_t += delta
		_trek = move_toward(_trek, 0.0, delta * 2.0)
		_zwaai = move_toward(_zwaai, 0.0, delta)
		_zet("3" if _trek > 0.3 else ("1" if (sin(_t * 7.0) > 0.0) == (kleur == "rood") else "2") if _zwaai > 0.0 else "0")
		queue_redraw()
	func _draw() -> void:                                        # op een lange telefoon is er nog meer muur: het koord loopt gewoon door
		draw_rect(Rect2(-2, -130, 4, 131), Color("7a2a2a") if kleur == "rood" else Color("2c4a7a"))
		draw_rect(Rect2(-1, -130, 2, 131), Color("c65a50") if kleur == "rood" else Color("6d9bd0"))
