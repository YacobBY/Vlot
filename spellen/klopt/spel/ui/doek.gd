# SPDX-License-Identifier: GPL-3.0-or-later
class_name Doek
extends Control
## De plek, twee keer: hoe het echt is, en daaroverheen een vel papier met hoe een getuige het vertelt. Met een veeg schuif je de rand van dat vel heen en weer.
##   d.echt / d.versie                 de twee tonelen (kern/toneel.gd)         d.voor     wat er voor het papier blijft (Haak)
##   await d.leg_vel()                 het vel schuift eroverheen               await d.naar(120.0, 0.6)   de scheurlijn gaat naar deze kunstpixel
##   await d.kijk_op(p, 2.0)           kom dichterbij; kijk_op() = weer alles   await d.scheur_kapot(p)   het vel scheurt vanaf hier doormidden en valt
##   getikt(p, in_versie)              een tik, in kunstpixels: op het vel, of ernaast op de echte plek?

signal getikt(p: Vector2, in_versie: bool)
signal geschoven()                       ## het kind schoof het vel zelf

const SCHIL := preload("res://ui/doek.gdshader")
const MAAT := Toneel.MAAT
const SLEEP := 9.0                       ## eenheden: verder is slepen, en geen tik
const DICHT := 292.0                     ## dan ligt het vel over alles heen
const WEG := -22.0                       ## en dan is het er niet
const GREEP := Vector2(46, 64)
const NIVEAU := {"praatplein@avond": Vector2(0.25, 0.80), "klokkamer@avond": Vector2(0.10, 0.66)}      ## gemeten: zo donker en zo licht is die plaat

var echt := Toneel.new()
var versie := Toneel.new()
var voor := Node2D.new()
var aan := false                         ## er ligt een vel
var vast := false                        ## nu even niet schuiven
var tril := 0.0                          ## zo hard trilt het papier, in eenheden
var scheur := WEG:
	set(w):
		scheur = clampf(w, WEG, DICHT)
var schaal := 4.0 / 3.0                  ## eenheden per kunstpixel
var _blad := Control.new()               ## alles wat mee vergroot
var _beeld := ColorRect.new()
var _mat := ShaderMaterial.new()
var _ramen: Array[SubViewport] = []
var _greep := Control.new()
var _rijen := 360.0
var _v := 0.0
var _wapper := 0.0
var _gelegd := 0.0                       ## zoveel kunstpixels geschoven sinds het laatste geritsel
var _druk := {}
var _vinger := Vinger.new()
var _t := 0.0
var _zoom := 1.0
var _om := Vector2(135, 180)             ## hier kijken we naar, als we dichterbij zijn
var _glijdt: Tween
var _ver := 0.0                          ## hoe ver het kind in totaal schoof

func _init() -> void:
	name = "doek"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for t: Toneel in [echt, versie]:
		var r := SubViewport.new()
		r.size = Vector2i(MAAT)
		r.transparent_bg = false
		r.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		r.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		r.gui_disable_input = true
		r.add_child(t)
		add_child(r)
		_ramen.append(r)
	_mat.shader = SCHIL
	_beeld.material = _mat
	for c: Control in [_blad, _beeld, _greep]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_blad)
	_blad.add_child(_beeld)
	_blad.add_child(voor)
	add_child(_greep)
	_greep.size = GREEP
	_greep.draw.connect(_teken_greep)
	_greep.hide()

func _ready() -> void:
	_mat.set_shader_parameter("echt", _ramen[0].get_texture())
	_mat.set_shader_parameter("versie", _ramen[1].get_texture())

## `rijen` kunstpixels hoog, met `schaal_` eenheden per kunstpixel; midden in de breedte.
func leg(vlak: Rect2, schaal_: float, rijen: float) -> void:
	position = vlak.position
	size = vlak.size
	schaal = schaal_
	_rijen = rijen
	_beeld.size = Vector2(MAAT.x, rijen) * schaal
	_mat.set_shader_parameter("stuk", Vector4(0.0, MAAT.y - rijen, MAAT.x, rijen))
	voor.scale = Vector2(schaal, schaal)
	voor.position = Vector2(0.0, (rijen - 360.0) * schaal)
	_zet_blad()

func _zet_blad() -> void:
	_blad.scale = Vector2(_zoom, _zoom)
	var vol := _beeld.size * _zoom
	var om := (_om + Vector2(0.0, _rijen - 360.0)) * schaal * _zoom
	var p := size * Vector2(0.5, _hoogte) - om
	p.x = clampf(p.x, size.x - vol.x, 0.0) if vol.x > size.x else (size.x - vol.x) * 0.5
	p.y = clampf(p.y, size.y * _zicht - vol.y, 0.0) if vol.y > size.y else size.y - vol.y
	_blad.position = p if _zoom > 1.0 else Vector2((size.x - vol.x) * 0.5, size.y - vol.y)

func naar_kunst(p: Vector2) -> Vector2: return (p - _blad.position) / (schaal * _zoom) - Vector2(0.0, _rijen - 360.0)
func op_scherm(p: Vector2) -> Vector2: return global_position + _blad.position + (p + Vector2(0.0, _rijen - 360.0)) * schaal * _zoom
func vlak_op_scherm(r: Rect2) -> Rect2: return Rect2(op_scherm(r.position), r.size * schaal * _zoom)
func in_versie(p: Vector2) -> bool: return aan and p.x < scheur

# ------------------------------------------------------------------ dichterbij

var _hoogte := 0.5                       ## waar in het vlak (0 boven, 1 onder) dat punt dan komt
var _zicht := 1.0                        ## zoveel van het vlak is te zien: de stroken liggen over de rest heen, dus daar hoeft geen beeld onder
func kijk_op(p := Vector2.INF, keer := 1.0, hoogte := 0.5, s := 0.45, zicht := 1.0) -> void:
	var van := [_zoom, _om, _hoogte, _zicht]
	var naar_ := [keer if p != Vector2.INF else 1.0, p if p != Vector2.INF else _om, hoogte]
	var stap := func(t: float) -> void:
		_zoom = lerpf(van[0], naar_[0], t)
		_om = van[1].lerp(naar_[1], t) if van[0] > 1.01 else naar_[1]
		_hoogte = lerpf(van[2], naar_[2], t)
		_zicht = lerpf(van[3], zicht, t)
		_zet_blad()
	if Hoofd.rust or not is_inside_tree():
		stap.call(1.0)
		return
	var t := create_tween()
	t.tween_method(stap, 0.0, 1.0, s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished

# ------------------------------------------------------------------ het vel

## Het vel schuift er van links overheen.
func leg_vel() -> void:
	aan = true
	zet_niveau()
	scheur = WEG
	Geluid.speel("vel_over")
	await naar(DICHT, 1.15)

func zet_niveau() -> void: _mat.set_shader_parameter("niveau", NIVEAU.get(str(versie.plek.get("id", "")) + ("@avond" if versie.avond else ""), Vector2(0.14, 0.98)))

func haal_vel_weg(s := 0.7) -> void:
	await naar(WEG, s)
	aan = false
	_greep.hide()

func naar(x: float, s := 0.6) -> void:
	_v = 0.0
	if _glijdt != null and _glijdt.is_valid(): _glijdt.kill()
	if Hoofd.rust or not is_inside_tree():
		scheur = x
		return
	_glijdt = create_tween()
	var t := _glijdt
	t.tween_property(self, "scheur", clampf(x, WEG, DICHT), s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(s + 0.02).timeout          # niet op de tween zelf: die houdt op als het kind het vel vastpakt
	if t.is_valid() and t == _glijdt:                         # op een traag toestel is hij dan nog niet klaar, en zou hij het vel straks weer terugschuiven
		t.kill()
		scheur = clampf(x, WEG, DICHT)

## Vanaf dit punt scheurt het vel van boven tot onder, en de twee helften vallen eraf.
func scheur_kapot(p: Vector2) -> void:
	vast = true
	_greep.hide()
	await naar(DICHT, 0.25)
	var helften: Array[ColorRect] = []
	for i in 2:
		var h := ColorRect.new()
		h.size = _beeld.size
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.material = _mat.duplicate()
		h.material.set_shader_parameter("echt", _ramen[0].get_texture())
		h.material.set_shader_parameter("versie", _ramen[1].get_texture())
		h.material.set_shader_parameter("soort", i + 1)
		h.material.set_shader_parameter("punt", p + Vector2(0, Toneel.LUCHT))
		h.material.set_shader_parameter("scheur", DICHT)
		h.pivot_offset = (p + Vector2(0, _rijen - 360.0)) * schaal + Vector2(0, 200)
		_blad.add_child(h)
		_blad.move_child(h, 1 + i)
		helften.append(h)
	scheur = WEG
	aan = false
	Geluid.speel("scheur")
	if not Hoofd.rust and is_inside_tree():
		var t := create_tween()
		t.tween_method(func(o: float) -> void: for h in helften: h.material.set_shader_parameter("open", o), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_interval(0.08)
		t.tween_callback(func() -> void: Geluid.speel("vel_valt"))
		t.set_parallel()
		for i in 2:
			var kant := -1.0 if i == 0 else 1.0
			t.chain().tween_interval(0.0)
			for h: Array in [[helften[i], "position", Vector2(kant * 150.0, _beeld.size.y * 1.15)], [helften[i], "rotation", kant * 0.55]]:
				t.tween_property(h[0], h[1], h[2], 0.95 + 0.12 * i).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await get_tree().create_timer(1.75).timeout
	for h in helften: h.queue_free()
	vast = false

## Het papier bolt op, maar het scheurt niet.
func bol() -> void:
	if Hoofd.rust or not is_inside_tree(): return
	_beeld.pivot_offset = _beeld.size * 0.5
	var t := create_tween()
	for w: Vector2 in [Vector2(1.03, 1.05), Vector2(0.985, 0.98), Vector2(1.01, 1.015), Vector2.ONE]: t.tween_property(_beeld, "scale", w, 0.11).set_trans(Tween.TRANS_SINE)
	await t.finished

var _wieg := Vector2.INF                 ## {om welke x, hoe ver}: de scheurlijn gaat er rustig overheen en weer terug, tot het kind hem pakt
func wieg(om := INF, ver := 0.0) -> void:
	_wieg = Vector2(om, ver) if om != INF else Vector2.INF
	_wieg_t = 0.0
var _wieg_t := 0.0

# ------------------------------------------------------------------ de vinger

var pak := Callable()                    ## f(p, "neer" | "sleep" | "op") -> bool: is dit een ding dat het kind mag verslepen? p in kunstpixels

func _gui_input(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	if w in ["neer", "op"]:
		if w == "neer":
			_druk = {"p": e.position, "x": e.position.x, "t": Time.get_ticks_msec(), "sleept": false}
			if pak.is_valid() and pak.call(naar_kunst(e.position), "neer"): _druk["ding"] = true
		elif not _druk.is_empty():
			var d := _druk
			_druk = {}
			if d.has("ding"):
				if pak.is_valid(): pak.call(naar_kunst(e.position), "op")
				accept_event()
				return
			if not d["sleept"]:
				var p := naar_kunst(e.position)
				getikt.emit(p, in_versie(p))
			else: _los()
		accept_event()
	elif w == "sleep" and _druk.has("ding"):
		if pak.is_valid(): pak.call(naar_kunst(e.position), "sleep")
		accept_event()
	elif w == "sleep" and not _druk.is_empty():
		if not _druk["sleept"] and absf(e.position.x - _druk["p"].x) > SLEEP:
			_druk["sleept"] = true
			_wieg = Vector2.INF
			_druk["x"] = e.position.x
			if _glijdt != null and _glijdt.is_valid(): _glijdt.kill()
		if _druk["sleept"] and aan and not vast:
			var dx: float = (e.position.x - _druk["x"]) / (schaal * _zoom)
			_druk["x"] = e.position.x
			var nu := Time.get_ticks_msec()
			var dt := maxf(0.004, (nu - int(_druk["t"])) / 1000.0)
			_druk["t"] = nu
			_v = lerpf(_v, clampf(dx / dt, -1400.0, 1400.0), 0.5)
			scheur += dx
			_ver += absf(dx)
			_ritsel(absf(dx))
			if _ver > 40.0:
				geschoven.emit()
				_ver = 0.0
		accept_event()

## Losgelaten: het vel glijdt nog even door, en bij de rand valt het op zijn plek.
func _los() -> void:
	if absf(_v) < 60.0: _v = 0.0

func _ritsel(af: float) -> void:
	_gelegd += af
	if _gelegd < 30.0: return
	_gelegd = 0.0
	Geluid.speel("schuif", clampf(-16.0 + absf(_v) * 0.016, -16.0, -3.0))

func _process(delta: float) -> void:
	_t += delta
	var was := scheur
	if _wieg != Vector2.INF and aan and not Hoofd.rust:
		_wieg_t += delta
		scheur = _wieg.x + sin(_wieg_t * 1.7) * _wieg.y * minf(1.0, _wieg_t)
	if _druk.is_empty() or not _druk.get("sleept", false):
		if absf(_v) > 4.0 and aan and not vast:
			scheur += _v * delta
			_ritsel(absf(_v) * delta)
			_v *= pow(0.03, delta)
		else: _v = 0.0
		if aan and not vast and absf(_v) < 120.0 and (_glijdt == null or not _glijdt.is_valid() or not _glijdt.is_running()):      # vlak bij de rand valt het vel op zijn plek
			if scheur < 16.0 and scheur > WEG + 0.5: scheur = move_toward(scheur, WEG, delta * 130.0)
			elif scheur > 262.0 and scheur < DICHT - 0.5: scheur = move_toward(scheur, DICHT, delta * 130.0)
	else: _v *= pow(0.02, delta)                              # de vinger ligt stil
	var hard := clampf(absf(scheur - was) / maxf(delta, 0.001) / 260.0, 0.0, 1.0)
	_wapper = lerpf(_wapper, hard * 5.0, minf(1.0, delta * (12.0 if hard * 5.0 > _wapper else 3.0)))
	if tril > 0.0 and not Hoofd.rust: _beeld.position = Vector2(sin(_t * 61.0), cos(_t * 47.0)) * tril
	elif _beeld.position != Vector2.ZERO: _beeld.position = Vector2.ZERO
	var nodig := SubViewport.UPDATE_ALWAYS if aan else SubViewport.UPDATE_DISABLED      # ligt er geen vel, dan hoeft de versie niet elk beeld opnieuw getekend
	if _ramen[1].render_target_update_mode != nodig: _ramen[1].render_target_update_mode = nodig
	_mat.set_shader_parameter("scheur", scheur)
	_mat.set_shader_parameter("wapper", _wapper)
	_mat.set_shader_parameter("tijd", _t)
	_greep.visible = aan and not vast
	if _greep.visible:
		var x := op_scherm(Vector2(clampf(scheur, 0.0, MAAT.x), 0)).x - global_position.x
		_greep.position = Vector2(clampf(x - GREEP.x * 0.5, 2.0 - (GREEP.x * 0.3 if scheur < 1.0 else 0.0), size.x - GREEP.x - 2.0 + (GREEP.x * 0.3 if scheur > 269.0 else 0.0)), size.y * 0.60 - GREEP.y * 0.5)
		_greep.queue_redraw()

## Het lipje aan het vel: hier pak je het vast. Ligt het vel stil aan de kant, dan wenkt het zachtjes.
func _teken_greep() -> void:
	var m := GREEP
	var wenk := sin(_t * 3.2) * 2.5 if _ver == 0.0 and _druk.is_empty() and not Hoofd.rust else 0.0
	var r := Rect2(Vector2(5, 8), m - Vector2(10, 16))
	var px := PixelVak.PX
	_greep.draw_rect(Rect2(r.position + Vector2(px * 1.5, px * 2.0), r.size), Color(0.2, 0.12, 0.1, 0.30))
	_greep.draw_rect(Rect2(r.position.x + px, r.position.y - px, r.size.x - 2.0 * px, r.size.y + 2.0 * px), Color("6b4a35"))
	_greep.draw_rect(Rect2(r.position.x - px, r.position.y + px, r.size.x + 2.0 * px, r.size.y - 2.0 * px), Color("6b4a35"))
	_greep.draw_rect(r, Color("fff3d6"))
	_greep.draw_rect(Rect2(r.position, Vector2(r.size.x, px * 2.0)), Color("fffdf4"))
	var c := r.get_center()
	for kant: float in [-1.0, 1.0]:
		var x := c.x + kant * (8.0 + wenk * (1.0 if kant > 0.0 else 1.0))
		_greep.draw_colored_polygon(PackedVector2Array([Vector2(x + kant * 7.0, c.y), Vector2(x, c.y - 8.0), Vector2(x, c.y + 8.0)]), Color("8a5a3c"))
	for i in 3: _greep.draw_rect(Rect2(c.x - 1.0, c.y - 11.0 + i * 9.0, 2.0, 4.0), Color("c79a6a"))

func greep_vlak() -> Rect2: return Rect2(_greep.global_position, GREEP)
