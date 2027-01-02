# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het bureau van De Bron. Je leest wat er die dag binnenkwam, knipt er woorden uit, plakt ze op de voorpagina, en trekt aan de hendel van de pers.
##   var k := await Hoofd.nu.ga("krant", {"dag": "donderdag", "stukken": ["foto", "hotel"], "dicht": ["hotel"], "foto": "bult"})
##   k.gebeurd        wat het kind deed: "open" id, "geknipt" Strook, "geplakt" vak, "teken" "?", "gedrukt" de krant
##   await k.zeg("nog_leeg")      iemand zegt iets (verhaal/zinnen.json); een tik op de ballon en het gaat door
## Boven: een map per stuk. Midden: het vel dat bovenop ligt. Daaronder je hand, met de strookjes die je knipte. Onderaan het bakje leestekens (gratis), de schaar en de hendel.
## Knippen: veeg over woorden, tik op een woord, of tik op een punt voor de hele zin. Plakken: sleep een strookje naar een vak, of tik erop. Tik nog eens en het laat los. Een woord te veel past
## niet en glijdt eraf. Er staat nergens dat iets fout is: wat de stad ervan vindt zie je de volgende ochtend. Alleen Enzo laat het al een beetje merken, aan zijn oren.
signal gebeurd(wat: String, waarde: Variant)

const SCHAAR := preload("res://beeld/krant/schaar.png")
const LETTER_S := 0.06                  ## een zin zonder opname blijft zo lang per letter in beeld
var dag := ""
var volgorde: Array[String] = []        ## de stukken, op volgorde van de mappen
var vellen := {}
var dicht := {}                         ## nog in de envelop
var nu := "krant"
var kop: Array[Strook] = []             ## ook "?" en "!" staan hierin, op hun plek
var tekst: Array[Strook] = []
var naam: Strook
var kader: Strook
var hand: Array[Strook] = []
var knippen := true                     ## de schaar ligt klaar
var drukken := true                     ## de hendel doet het
var recht := false                      ## rechtzetten: een kader op dezelfde plek, even groot
var oude: Strook                        ## de oude kop die je rechtzet: doorgestreept, boven je nieuwe
var uitslag := {}                       ## wat de stad er nu van zou vinden
var hoek := {}                          ## verhaal 3: rechtsonder is een hoek voor iemand anders, {"titel", "tekst"}

var _plak := PlakBlad.new()
var _strepen := Control.new()           ## wat je in je hand hebt
var _rand := Control.new()              ## mappen, bakje, schaar en hendel
var _enzo := Hanger.new()
var _ballon := PanelContainer.new()
var _ballon_tekst := Label.new()
var _hoofd := PratendPortret.new()
var _blad := Rect2()
var _vak_hand := Rect2()
var _balk := Rect2()
var _mappen := {}
var _lood := {}
var _hendel := Rect2()
var _hendel_op := 0.0                   ## 0 = boven, 1 = helemaal naar beneden
var _schaar := Vector2.ZERO             ## waar de punt nu is
var _schaar_open := 1.0
var _schaar_kant := 1.0
var _knipt := false
var _vinger := Vector2.INF
var _begin := Vector2.ZERO
var _begin_t := 0.0
var _sleep: Strook
var _uit := ""                          ## waar het strookje dat je vasthebt vandaan kwam
var _veeg := -1                         ## het woord waar het vegen begon
var _trekt := false
var _la := 0                            ## welke vier mappen er nu staan: er passen er vier, de rest zit in de la
var _boven_map := ""
var _boven_s := 0.0
var _t := 0.0
var _bezig := false                     ## de pers draait, of er wordt een blad gewisseld
var _praat := 0
var _verder := false
var _leeg_gevraagd := false
var _karig_gevraagd := false
var _terug_t := -9.0
var _praat_tot := -9.0                  ## tot dan praat er nog iemand: een volgende zin wacht zo lang
var _wijs := ""                         ## een hint: "strook", "hendel", "schaar", "kader", "map:<id>"

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	dag = str(g.get("dag", ""))
	recht = bool(g.get("recht", false))
	drukken = bool(g.get("drukken", true))
	knippen = bool(g.get("knippen", true))
	hoek = g.get("hoek", {})
	var hout := TextureRect.new()
	hout.texture = load("res://beeld/krant/bureau.png")
	hout.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hout.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hout)
	hout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_plak.dag = dag
	_plak.recht = recht
	_plak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plak)
	for id: String in g.get("stukken", []): voeg_toe(id, id in g.get("dicht", []))
	for c: Control in [_strepen, _rand]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rand.draw.connect(_teken_rand)
	_rand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rand.add_child(_enzo)
	_maak_ballon()
	if str(g.get("foto", "")) != "": geef_foto(g["foto"])
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Geluid.sfeer(str(g.get("sfeer", "binnen")))
	_leg()
	toon(str(g.get("nu", "krant")), true)
	_reken()

func voeg_toe(id: String, in_envelop := false) -> void:
	if vellen.has(id): return
	var v := Vel.open(id)
	v.visible = false
	vellen[id] = v
	volgorde.append(id)
	if in_envelop: dicht[id] = true
	add_child(v)
	move_child(v, _plak.get_index() + 1)
	if _blad.size.x > 0.0: _leg()

func geef_foto(f: String) -> void:
	var s := Strook.plaatje(f)
	_strepen.add_child(s)
	hand.append(s)
	if _blad.size.x > 0.0: _leg_hand()

## Een kop die je eerder drukte en die niet klopte: hij ligt nog op het bureau. Leg je hem op het blad, dan zet je hem recht.
func geef_oude_kop(krant: Dictionary) -> void:
	if str(krant.get("kop", "")) == "": return
	var s := Strook.oude_kop(krant)
	_strepen.add_child(s)
	hand.append(s)
	if _blad.size.x > 0.0: _leg_hand()

## Een strookje dat je al had: de eerste letters van de advertentie.
func geef_strook(soort: String, woorden: Array) -> void:
	var s := Strook.knip("", soort, woorden.map(func(w: String) -> Dictionary: return {"t": w, "nr": -1}))
	_strepen.add_child(s)
	hand.append(s)
	if _blad.size.x > 0.0: _leg_hand()

func _zet_recht(s: Strook) -> void:
	oude = s
	recht = s != null
	_plak.recht = recht
	_plak.queue_redraw()

# ------------------------------------------------------------------ waar alles ligt

func _leg() -> void:
	var v := veilig()
	var w := size.x
	var bw := minf(w - 16.0, 540.0)
	var x := (w - bw) * 0.5
	_balk = Rect2(x, v.end.y - 60.0, bw, 56.0)
	var hand_h := clampf(size.y * 0.195, 118.0, 190.0)
	var boven := v.position.y + 50.0
	_blad = Rect2(x, boven, bw, _balk.position.y - 6.0 - hand_h - 6.0 - boven)
	_vak_hand = Rect2(x + 2.0, _blad.end.y + 8.0, bw - 76.0, hand_h - 6.0)
	_leg_mappen()
	var lx := x + 52.0
	_lood = {}
	for t: String in ["?", "!", "„”"]:
		_lood[t] = Rect2(lx, _balk.position.y + 5.0, 46, 46)
		lx += 51.0
	_hendel = Rect2(x + bw - 70.0, _balk.position.y - 30.0, 68, 86)
	_plak.position = _blad.position
	_plak.leg(_blad.size)
	for q: Vel in vellen.values():
		q.position = _blad.position
		q.leg(_blad.size)
	_enzo.position = Vector2(x + bw - 38.0, _blad.end.y - 1.0)
	_schaar = _schaar_thuis()
	_leg_ballon()
	_leg_pagina(true)
	_leg_hand()
	_rand.queue_redraw()

## Vier mappen naast De Bron; zijn er meer stukken, dan is de laatste de la: een tik en er staan vier andere.
const PER := 4
func _leg_mappen() -> void:
	var v := veilig()
	var bw := minf(size.x - 16.0, 540.0)
	var x := (size.x - bw) * 0.5
	var vol: Array = ["krant"]
	var met_la := volgorde.size() > PER + 1
	if met_la: vol += volgorde.slice(_la * PER, _la * PER + PER) + ["la"]
	else: vol += volgorde
	_mappen = {}
	var eerst := 78.0
	var la := 40.0 if met_la else 0.0
	var n := vol.size() - 1 - (1 if met_la else 0)
	var b := minf((bw - eerst - la) / maxf(1.0, PER if met_la else n), 110.0)
	for i in vol.size():
		if vol[i] == "la": _mappen["la"] = Rect2(x + bw - la + 1.0, v.position.y + 4.0, la - 1.0, 48.0)
		else: _mappen[vol[i]] = Rect2(x + (0.0 if i == 0 else eerst + (i - 1) * b), v.position.y + 4.0, eerst - 4.0 if i == 0 else b - 4.0, 48.0)
	_rand.queue_redraw()

func _volgende_la() -> void:
	_la = (_la + 1) % ceili(volgorde.size() / float(PER))
	Geluid.speel("luikje_open", -8.0)
	_leg_mappen()

func _schaar_thuis() -> Vector2: return Vector2(_lood["„”"].end.x + 62.0, _balk.position.y + 27.0)

## De strookjes in je hand: zo groot als past, op rijen, allemaal een beetje scheef.
func _leg_hand() -> void:
	var fs := 21.0 if size.x < 470.0 else 25.0
	while fs > 9.0:
		if _hand_past(fs, false) <= _vak_hand.size.y: break
		fs -= 1.0
	_hand_past(fs, true)

func _hand_past(fs: float, zet: bool) -> float:
	var x := 0.0
	var y := 0.0
	var h := 0.0
	for s in hand:
		if s == _sleep: continue
		var m := s.vorm(fs, _vak_hand.size.x) if zet else _maat(s, fs, _vak_hand.size.x)
		if x > 0.0 and x + m.x > _vak_hand.size.x:
			x = 0.0
			y += h + 6.0
			h = 0.0
		if zet:
			s.ligt = "hand"
			s.groot = 1.0
			s.hoog_doel = 1.0
			s.ga(_vak_hand.position + Vector2(x + m.x * 0.5, y + m.y * 0.5))
		x += m.x + 8.0
		h = maxf(h, m.y)
	return y + h

## Hoe groot het zou zijn, zonder er iets aan te veranderen.
func _maat(s: Strook, fs: float, hoogstens: float) -> Vector2:
	var was := [s._fs, s._max, s.position, s.size]
	var m := s.vorm(fs, hoogstens)
	s.vorm(was[0], was[1])
	s.position = was[2]
	return m

## Wat er op de voorpagina ligt. `spleet` = hier komt het strookje dat je vasthebt: de andere maken plaats.
func _leg_pagina(meteen := false, spleet := -1) -> void:
	var v := Voorpagina.vakken(_blad.size)
	var k: Rect2 = v["kop"]
	if recht:
		k = Rect2(k.position + Vector2(6, 22), k.size - Vector2(12, 26))
		if oude != null:
			var fo := 22.0
			while fo > 9.0 and _maat(oude, fo, INF).x > k.size.x: fo -= 1.0
			var mo := oude.vorm(fo)
			oude.groot = 1.0
			oude.hoog_doel = 0.0
			oude.ga(k.position + Vector2(k.size.x * 0.5, mo.y * 0.5), -0.012, meteen)
			k = Rect2(k.position + Vector2(0, mo.y + 3.0), k.size - Vector2(0, mo.y + 3.0))
	var lijst: Array = kop.duplicate()
	if spleet >= 0: lijst.insert(clampi(spleet, 0, lijst.size()), null)
	if not lijst.is_empty():
		var fs := minf(46.0, k.size.y * 0.5)
		while fs > 12.0:
			if _kop_past(lijst, fs, k, false, meteen): break
			fs -= 1.0
		_kop_past(lijst, fs, k, true, meteen)
	if kader != null:
		var f: Rect2 = v["kader"]
		kader.vorm((f.size.x + 8.0) / 3.2)
		kader.groot = 1.0
		kader.hoog_doel = 1.0
		kader.ga(f.get_center() + Vector2(0, 2), 0.012, meteen)
	if naam != null:
		var b: Rect2 = v["bij"]
		var fs := 17.0
		while fs > 9.0 and _maat(naam, fs, INF).x > b.size.x: fs -= 1.0
		naam.vorm(fs)
		naam.groot = 1.0
		naam.hoog_doel = 0.0
		naam.ga(b.position + Vector2(naam.size.x * 0.5, b.size.y * 0.5), INF, meteen)
	var t: Rect2 = v["tekst"]
	if not tekst.is_empty():
		var fs := 19.0 * float(v["g"])
		while fs > 9.0:
			var som := 0.0
			for s in tekst: som += _maat(s, fs, t.size.x).y + 5.0
			if som <= t.size.y: break
			fs -= 0.5
		var y := t.position.y
		for s in tekst:
			var m := s.vorm(fs, t.size.x)
			s.groot = 1.0
			s.hoog_doel = 0.0
			s.ga(Vector2(t.position.x + m.x * 0.5, y + m.y * 0.5), s.scheef * 0.4, meteen)
			y += m.y + 5.0

func _kop_past(lijst: Array, fs: float, k: Rect2, zet: bool, meteen: bool) -> bool:
	var regels: Array = [[]]
	var x := 0.0
	var h := 0.0
	var hoog: Array = [0.0]
	for i in lijst.size():
		var s: Variant = lijst[i] if lijst[i] != null else _sleep
		var erna: Variant = lijst[i + 1] if i + 1 < lijst.size() else null
		var ruimte := k.size.x - (fs * 0.9 if erna != null and erna.teken != "" else 0.0)
		var m := _maat(s, fs, ruimte) if s != null else Vector2(30, 0)
		var aan_vorige: bool = s != null and s.teken != "" and not (regels[-1] as Array).is_empty()
		var mee := m.x + (fs * 1.0 if erna != null and erna.teken != "" else 0.0)
		if x > 0.0 and not aan_vorige and x + mee > k.size.x:
			regels.append([])
			hoog.append(0.0)
			x = 0.0
		if x + m.x > k.size.x + 1.0 and not zet: return false
		regels[-1].append([lijst[i], x, m])
		hoog[-1] = maxf(hoog[-1], m.y)
		x += m.x + fs * 0.16
	for q: float in hoog: h += q + fs * 0.12
	if not zet: return h <= k.size.y
	var y := k.position.y + (k.size.y - h) * 0.5
	for n in regels.size():
		var r: Array = regels[n]
		if r.is_empty(): continue
		var breed: float = r[-1][1] + r[-1][2].x
		for q: Array in r:
			if q[0] == null: continue
			var s: Strook = q[0]
			s.vorm(fs, k.size.x - fs * 0.9 if q[2].x > k.size.x * 0.6 and r.size() > 1 else k.size.x)
			s.groot = 1.0
			s.hoog_doel = 0.0
			s.ga(Vector2(k.position.x + (k.size.x - breed) * 0.5 + q[1] + q[2].x * 0.5, y + hoog[n] * 0.5 + (2.0 if s.zaad % 2 == 0 else -1.5)), INF, meteen)
		y += hoog[n] + fs * 0.12
	return true

# ------------------------------------------------------------------ mappen

func toon(id: String, meteen := false) -> void:
	if id != "krant" and not _mappen.has(id) and vellen.has(id):  # die zit in de la: dan gaat de la eerst open
		_la = volgorde.find(id) / PER
		_leg_mappen()
	if id == nu and not meteen or not _mappen.has(id): return
	var oud: Control = _plak if nu == "krant" else vellen.get(nu)
	var wie: Control = _plak if id == "krant" else vellen[id]
	var naar := 1.0 if _rang(id) > _rang(nu) else -1.0
	var was_dicht := dicht.has(id)
	dicht.erase(id)
	nu = id
	for v: Vel in vellen.values(): if v != oud and v != wie: v.visible = false
	if oud != wie and oud != _plak: oud.visible = true
	_plak.visible = oud == _plak or wie == _plak
	wie.visible = true
	move_child(wie, _strepen.get_index() - 1)
	_rand.queue_redraw()
	if meteen or Hoofd.rust:
		if oud != wie: oud.visible = false
		wie.position = _blad.position
		wie.rotation = 0.0
	else:
		Geluid.speel("envelop" if was_dicht else "papier", -4.0)
		wie.position = _blad.position + (Vector2(naar * size.x, 30) if not was_dicht else Vector2(0, -_blad.size.y * 0.9))
		wie.rotation = naar * 0.08
		var t := wie.create_tween().set_parallel()
		t.tween_property(wie, "position", _blad.position, 0.3).set_trans(Tween.TRANS_BACK if was_dicht else Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(wie, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.chain().tween_callback(func() -> void: if nu == id and is_instance_valid(oud) and oud != wie: oud.visible = false)
	if not meteen: gebeurd.emit("open", id)

func _rang(id: String) -> int: return -1 if id == "krant" else volgorde.find(id)

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _bezig: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _neer(e.position)
		else: _los(e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _vinger != Vector2.INF:
		accept_event()
		_beweeg(e.position)

func _vel() -> Vel: return vellen.get(nu)

func _neer(p: Vector2) -> void:
	for k: Node in _rand.get_children(): if k is Voordoen: k.queue_free()      # het kind doet zelf iets: weg met de hand
	_vinger = p
	_begin = p
	_begin_t = _t
	if _ballon.visible and _ballon.get_global_rect().grow(4.0).has_point(p):
		_verder = true
		_vinger = Vector2.INF
		return
	if _mappen.has("la") and (_mappen["la"] as Rect2).grow_individual(2, 6, 8, 2).has_point(p):
		_vinger = Vector2.INF
		_volgende_la()
		return
	for id: String in _mappen: if (_mappen[id] as Rect2).has_point(p):
		if id == nu: gebeurd.emit("open", id)
		toon(id)
		_vinger = Vector2.INF
		return
	if Rect2(_balk.position - Vector2(4, 4), Vector2(50, 60)).has_point(p):
		_vinger = Vector2.INF
		if _t - _terug_t < 3.0 or kop.is_empty() and tekst.is_empty(): Hoofd.nu.naar_titel()
		else:                                                    # er ligt al iets op het blad, en deze knop zit vlak naast het vraagteken: dus twee keer tikken
			_terug_t = _t
			Geluid.speel("tik", -4.0)
			_rand.queue_redraw()
		return
	if _hendel.grow(4.0).has_point(p) and drukken:
		_trekt = true
		_verder = true
		return
	for t: String in _lood: if (_lood[t] as Rect2).grow(3.0).has_point(p):
		var s := Strook.teken_(t)
		_strepen.add_child(s)
		s.vorm(30.0)
		s.ga((_lood[t] as Rect2).get_center(), INF, true)
		Geluid.speel("lood", -6.0)
		_pak(s, "bakje", p)
		return
	if _kruis_plek() != Vector2.INF and p.distance_to(_kruis_plek()) < 22.0:      # het kruisje: dan pas laat het los
		var s := _kruis
		_kruis = null
		_vinger = Vector2.INF
		Geluid.speel("los", -5.0)
		_haal_van_plek(s)
		if s.teken != "": s.queue_free()
		else: _naar_hand(s)
		_geplakt("los", null)
		return
	for s in _alle_strookjes(): if s.raakt(p - (s.get_parent() as Control).global_position):
		_pak(s, s.ligt, p)
		return
	var v := _vel()
	if v == null or not _blad.grow(6.0).has_point(p): return
	var q := p - _blad.position
	if v.voorkant() or v.hoek_vlak().has_point(q): return          # omslaan: bij het loslaten
	if not knippen: return
	var gat := v.gat_op(q)
	if gat != null: return                                         # een tik op een gat: het woord komt terug
	_veeg = v.woord_op(q)
	if _veeg >= 0:
		v.kies(_veeg, _veeg)
		_schaar_naar(v, _veeg)
		_klik_knip()

func _alle_strookjes() -> Array[Strook]:
	var uit: Array[Strook] = []
	if nu == "krant":
		var l: Array[Strook] = []
		l.append_array(kop)
		l.append_array(tekst)
		for s: Strook in [naam, kader, oude]: if s != null: l.append(s)
		l.reverse()
		uit.append_array(l)
	var h := hand.duplicate()
	h.reverse()
	uit.append_array(h)
	return uit

func _pak(s: Strook, uit: String, p: Vector2) -> void:
	_sleep = s
	_uit = uit
	_verder = true
	if uit in ["kop", "tekst", "naam", "kader"]: Geluid.speel("los", -5.0)
	elif uit == "hand": Geluid.speel("ritsel", -12.0)
	_haal_van_plek(s)
	_verhuis(s, _strepen)
	_strepen.move_child(s, -1)
	s.ligt = "lucht"
	s.hoog_doel = 12.0
	s.groot = 1.08
	s.ga(_in_de_lucht(p), s.scheef * 0.5)
	s.duw(Vector2.ZERO, -s.scheef * 6.0)

## Waar het lag, zodat een tik het daar ook weer neerlegt.
var _stond := -1
var _kruis: Strook
var _kruis_t := -9.0
func _terug_op_plek(s: Strook) -> void:
	match _uit:
		"kop": kop.insert(clampi(_stond, 0, kop.size()), s)
		"tekst": tekst.insert(clampi(_stond, 0, tekst.size()), s)
		"naam": naam = s
		"kader": kader = s
		"oud":
			_zet_recht(s)
			s.doorgestreept = true
	_op_blad(s, _uit)
	_leg_pagina()
	_reken()

func _kruis_plek() -> Vector2:
	if _kruis == null or not is_instance_valid(_kruis) or _t - _kruis_t > 4.0 or nu != "krant" or _kruis.ligt in ["hand", "lucht"]: return Vector2.INF
	return _blad.position + _kruis.doel + Vector2(_kruis.size.x * 0.5 - 4.0, -_kruis.size.y * 0.5 + 2.0).clamp(Vector2(-999, -999), Vector2(_blad.size.x - _kruis.doel.x - 12.0, 999))

func _haal_van_plek(s: Strook) -> void:
	_stond = kop.find(s) if s in kop else tekst.find(s)
	kop.erase(s)
	tekst.erase(s)
	hand.erase(s)
	if naam == s: naam = null
	if kader == s: kader = null
	if oude == s:
		s.doorgestreept = false
		_zet_recht(null)

func _verhuis(s: Strook, naar: Control) -> void:
	var oud := s.get_parent() as Control
	if oud == naar: return
	var af := (oud.global_position if oud != null else Vector2.ZERO) - naar.global_position
	if oud != null: oud.remove_child(s)
	naar.add_child(s)
	s.position += af
	s.doel += af

## Net boven je vinger, anders zie je niet wat je vasthebt.
func _in_de_lucht(p: Vector2) -> Vector2: return Vector2(clampf(p.x, 10.0, size.x - 10.0), p.y - 30.0)

func _beweeg(p: Vector2) -> void:
	_vinger = p
	if _trekt:
		_hendel_op = clampf((p.y - _begin.y) / 48.0, 0.0, 1.0)
		_rand.queue_redraw()
		if _hendel_op >= 0.98: _los(p)
		return
	if _sleep != null:
		_sleep.ga(_in_de_lucht(p), _sleep.scheef * 0.5)
		_zweef(p)
		return
	var v := _vel()
	if _veeg >= 0 and v != null and p.distance_to(_begin) > 7.0:
		var i := v.woord_op(p - _blad.position, true)
		if i >= 0:
			var was := [v.van, v.tot]
			v.kies(_veeg, i)
			if was != [v.van, v.tot]:
				_schaar_naar(v, i)
				_klik_knip()

## Waar hangt het strookje nu boven? Een map gaat open, de kop maakt plaats, een woord wacht op zijn aanhalingstekens.
func _zweef(p: Vector2) -> void:
	var map := ""
	for id: String in _mappen: if (_mappen[id] as Rect2).grow(4.0).has_point(p): map = id
	if map != _boven_map:
		_boven_map = map
		_boven_s = _t
	for s in kop + tekst: s.licht = false
	if nu != "krant": return
	var q := _sleep.doel - _blad.position
	if _sleep.teken == "„”":
		var s := _onder(q)
		if s != null: s.licht = true
		for a in kop + tekst: a.queue_redraw()
		return
	_leg_pagina(false, _plek_in_kop(q, _sleep.teken) if _vak_op(p) == "kop" and _sleep.foto == "" else -1)

func _onder(q: Vector2) -> Strook:
	var best: Strook = null
	var af := 60.0
	for s in kop + tekst:
		if s.teken != "": continue
		var r := Rect2(s.doel - s.size * 0.5, s.size)
		var d := maxf(0.0, maxf(r.position.x - q.x, q.x - r.end.x)) + maxf(0.0, maxf(r.position.y - q.y, q.y - r.end.y))
		if d < af:
			af = d
			best = s
	return best

## De hoeveelste plek in de kop is hier? Een leesteken hoort achter een strookje: het komt achter het eind dat het dichtst bij is, en alleen vooraan als je het echt links ervoor legt.
func _plek_in_kop(q: Vector2, teken := "") -> int:
	if teken != "" and not kop.is_empty():
		var eerste := kop[0]
		var best := 0
		var af := q.distance_to(eerste.doel - Vector2(eerste.size.x * 0.5, 0)) if q.x < eerste.doel.x - eerste.size.x * 0.5 + 6.0 else INF
		for i in kop.size():
			var d := q.distance_to(kop[i].doel + Vector2(kop[i].size.x * 0.5, 0))
			if d < af:
				af = d
				best = i + 1
		return best
	var n := 0
	for s in kop:
		var h := maxf(s.size.y * 0.5, 26.0)                       # een smal strookje in een hoog vak: wie ernaast mikt bedoelt dezelfde regel
		if s.doel.y < q.y - h or absf(s.doel.y - q.y) <= h and s.doel.x < q.x: n += 1
	return n

func _vak_op(p: Vector2, s: Strook = null) -> String:
	if nu != "krant": return "terug" if _blad.grow(-6.0).has_point(p) and p.y < _blad.end.y - 10.0 else "hand"
	if p.y > _blad.end.y + 22.0: return "hand"
	if s == null: s = _sleep
	if s != null and s.foto != "": return "kader"
	var q := p - _blad.position - Vector2(0, 30)
	var v := Voorpagina.vakken(_blad.size)
	if (v["bij"] as Rect2).grow_individual(6, 4, 6, 14).has_point(q + Vector2(0, 10)): return "naam"
	if q.y < (v["kop"] as Rect2).end.y + 4.0: return "kop"
	return "tekst"

func _los(p: Vector2) -> void:
	if _vinger == Vector2.INF: return
	_vinger = Vector2.INF
	var tik := p.distance_to(_begin) < 10.0
	if _trekt:
		_trekt = false
		if _hendel_op > 0.55 or tik: _druk_af()
		else: create_tween().tween_method(func(w: float) -> void: _zet_hendel(w), _hendel_op, 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	if _sleep != null:
		var s := _sleep
		_sleep = null
		_boven_map = ""
		for a in kop + tekst:
			a.licht = false
			a.queue_redraw()
		if tik: _tik_strook(s)
		else: _laat_vallen(s, _vak_op(p, s), s.doel - _blad.position)
		return
	var v := _vel()
	if v == null: return
	var q := p - _blad.position
	if _veeg >= 0:
		_veeg = -1
		if tik:
			var punt := v.punt_op(q)
			if punt >= 0:
				var z := v.zin_van(punt)
				v.kies(punt, z[0])
		_knip_af(v)
		return
	if tik and (v.voorkant() or v.hoek_vlak().has_point(q)):
		_sla_om(v)
		return
	if tik and knippen:
		var gat := v.gat_op(q)
		if gat != null: _stop_terug(gat)

# ------------------------------------------------------------------ knippen

func _schaar_naar(v: Vel, i: int) -> void:
	var r: Rect2 = v.woorden[clampi(i, v.van, v.tot) if v.van >= 0 else i]["r"]
	var naar_links := _veeg >= 0 and i < _veeg
	_schaar_kant = -1.0 if naar_links else 1.0
	_schaar = _blad.position + Vector2(r.position.x - 4.0 if naar_links else r.end.x + 4.0, r.end.y + 3.0)
	_knipt = true
	_schaar_open = 1.0
	_rand.queue_redraw()

func _klik_knip() -> void: Geluid.speel("schaar", -7.0)

## Het strookje laat los: het springt op, er vallen snippers, en het vliegt naar je hand.
func _knip_af(v: Vel) -> void:
	v.netjes()
	var s := v.knip()
	_knipt = false
	_schaar = _schaar_thuis()
	_rand.queue_redraw()
	if s == null: return
	var m := Vector2.ZERO
	var r := Rect2()
	for w: Dictionary in s.woorden:
		var q: Rect2 = v.woorden[w["nr"]]["r"]
		r = q if r.size == Vector2.ZERO else r.merge(q)
	m = _blad.position + r.get_center()
	_strepen.add_child(s)
	s.vorm(v.fs, _blad.size.x - 30.0)
	s.ga(m, 0.0, true)
	s.scale = Vector2(1.14, 1.14)
	s.hoog = 9.0
	Geluid.speel("knip_af", -3.0)
	if not Hoofd.rust: Snippers.strooi(_rand, r.size.x, m, Papier.van(s.soort)["papier"])
	hand.append(s)
	_leg_hand()
	s.duw(Vector2(randf_range(-60, 60), -320), randf_range(-3, 3))
	if hand.size() > 15: _stop_terug(hand.filter(func(q: Strook) -> bool: return q.stuk != "")[0])      # je hand is vol: wat je het langst had gaat terug in zijn gat
	for w: Dictionary in s.woorden: Staat.las(Stad.kaal(w["t"]))
	_wijs = ""
	gebeurd.emit("geknipt", s)

## Terug in het gat waar het uit kwam.
func _stop_terug(s: Strook) -> void:
	_haal_van_plek(s)
	if s.foto != "" or not s.oud.is_empty() or s.stuk == "" and s.teken == "":      # kwam niet uit een stuk: dan blijft het in je hand
		_verhuis(s, _strepen)
		if not s in hand: hand.append(s)
		_leg_hand()
		return
	var v: Vel = vellen.get(s.stuk)
	if v == null or s.teken != "":
		s.queue_free()
		return
	_verhuis(s, _strepen)
	s.ligt = "terug"
	s.vorm(v.fs, _blad.size.x - 30.0)
	var naar := _blad.position + v.terug(s)
	for w: Dictionary in s.woorden: v.woorden[w["nr"]]["weg"] = s       # het gat blijft open tot het strookje er is
	s.ga(naar if nu == s.stuk else (_mappen.get(s.stuk, _mappen.get("la", _mappen["krant"])) as Rect2).get_center(), 0.0)
	Geluid.speel("plak", -6.0)
	_leg_hand()
	_leg_pagina()
	_reken()
	if not Hoofd.rust: await get_tree().create_timer(0.24).timeout
	if is_instance_valid(v): v.terug(s)
	if is_instance_valid(s): s.queue_free()
	gebeurd.emit("terug", null)

func _sla_om(v: Vel) -> void:
	var foto := v.voorkant()
	Geluid.speel("blad", -4.0)
	if Hoofd.rust: v.pagina = (v.pagina + 1) % v.aantal()
	else:
		_bezig = true
		v.pivot_offset = v.size * 0.5
		var t := v.create_tween()
		t.tween_property(v, "scale:x", 0.02, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void:
			v.pagina = (v.pagina + 1) % v.aantal()
			v.queue_redraw())
		t.tween_property(v, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await t.finished
		_bezig = false
	gebeurd.emit("omgeslagen", "foto" if foto else v.id)

# ------------------------------------------------------------------ plakken

func woorden_in_kop() -> int:
	var n := 0
	for s in kop: if s.teken == "": n += s.woorden.size()
	return n

func _tik_strook(s: Strook) -> void:
	if _uit in ["kop", "tekst", "naam", "kader", "oud"]:        # een tik haalt niets weg: het gaat terug op zijn plek, en er komt even een kruisje bij
		_terug_op_plek(s)
		_kruis = s
		_kruis_t = _t
		Geluid.speel("plak", -9.0)
		s.duw(Vector2(0, -90), 2.4)
		_rand.queue_redraw()
		return
	if s.teken == "„”":                                     # een tik: om de hele kop
		var aan := not kop.all(func(q: Strook) -> bool: return q.teken != "" or q.aangehaald)
		for q in kop: if q.teken == "": q.aangehaald = aan
		s.queue_free()
		_geplakt("teken", s.teken)
		return
	if s.teken != "":
		if _uit == "bakje": _laat_vallen(s, "kop", Vector2(9999, 9999))
		else:
			s.queue_free()
			_geplakt("los", null)
		return
	if _uit != "hand": return _laat_vallen(s, "hand", Vector2.ZERO)      # een tik op iets wat vastzit: het laat los
	if nu != "krant": toon("krant")
	if s.foto != "": return _laat_vallen(s, "kader", Vector2.ZERO)
	if not s.oud.is_empty(): return _laat_vallen(s, "kop", Vector2.ZERO)
	if Stad.kaal(s.woorden[0]["t"]) == "foto" and s.woorden.size() <= 3 and naam == null: return _laat_vallen(s, "naam", Vector2.ZERO)
	if s.woorden.size() > Stad.MAX_WOORDEN or (s.zin or s.woorden.size() > Stad.GOED_KORT) and woorden_in_kop() > 0 and tekst.size() < 2: return _laat_vallen(s, "tekst", Vector2(0, 9999))
	_laat_vallen(s, "kop", Vector2(9999, 9999) if kop.is_empty() or kop[-1].teken == "" else kop[-1].doel - Vector2(1, 0))

func _laat_vallen(s: Strook, vak: String, q: Vector2) -> void:
	if s.teken == "„”":
		var o := _onder(q) if vak != "hand" and nu == "krant" else null
		if o != null:
			o.aangehaald = not o.aangehaald
			Geluid.speel("plak", -3.0)
		s.queue_free()
		_geplakt("teken" if o != null else "los", s.teken)
		return
	if s.teken != "" and vak != "kop":
		s.queue_free()
		_geplakt("los", null)
		return
	if not s.oud.is_empty():                                     # een oude kop gaat maar op een plek: bovenaan, met een streep erdoor
		if vak == "hand" or nu != "krant":
			_naar_hand(s)
			_geplakt("los", null)
			return
		if oude != null: _naar_hand(oude)
		_zet_recht(s)
		s.doorgestreept = true
		_op_blad(s, "oud")
		Geluid.speel("stift", -2.0)
		Geluid.speel("plak", -3.0)
		_leg_hand()
		_geplakt("recht", s)
		return
	match vak:
		"terug":
			_stop_terug(s)
			return
		"kop":
			if s.teken == "" and woorden_in_kop() + s.woorden.size() > Stad.MAX_WOORDEN:
				if tekst.size() < 2 and (s.zin or s.woorden.size() > Stad.GOED_KORT):      # past niet meer bij de kop die er al staat: een vak lager
					_glijdt(s, "tekst")
					return
				_glijdt(s, "hand")
				return
			kop.insert(mini(_plek_in_kop(q, s.teken), kop.size()), s)
			_op_blad(s, "kop")
		"tekst":
			if tekst.size() >= 2:
				_glijdt(s, "hand")
				return
			tekst.insert(0 if tekst.size() == 1 and q.y < tekst[0].doel.y else tekst.size(), s)
			_op_blad(s, "tekst")
		"naam":
			if s.woorden.size() > 4: return _laat_vallen(s, "tekst", q)
			if naam != null: _naar_hand(naam)
			naam = s
			_op_blad(s, "naam")
		"kader":
			if kader != null: _naar_hand(kader)
			kader = s
			_op_blad(s, "kader")
		_:
			_naar_hand(s)
			_geplakt("los", null)
			return
	Geluid.speel("plak", -1.0)
	_leg_hand()
	_geplakt("teken" if s.teken != "" else vak, s.teken if s.teken != "" else s)

func _op_blad(s: Strook, vak: String) -> void:
	s.ligt = vak
	_verhuis(s, _plak)
	if vak == "kader": _plak.move_child(s, 0)

func _naar_hand(s: Strook) -> void:
	_haal_van_plek(s)
	s.aangehaald = false
	_verhuis(s, _strepen)
	if not s in hand: hand.append(s)
	_leg_hand()

## Te veel: het schuift van het blad af.
func _glijdt(s: Strook, naar: String) -> void:
	_op_blad(s, "glijdt")
	s.ligt = "kop"
	var k: Rect2 = Voorpagina.vakken(_blad.size)["kop"]
	s.ga(Vector2(clampf(s.doel.x, k.position.x + 30.0, k.end.x - 30.0), k.get_center().y), 0.0)
	_leg_pagina()
	if not Hoofd.rust:
		await get_tree().create_timer(0.28).timeout
		if not is_instance_valid(s): return
		Geluid.speel("glijdt", -4.0)
		s.ga(s.doel + Vector2(34, k.size.y * 0.8), 0.5)
		await get_tree().create_timer(0.3).timeout
		if not is_instance_valid(s) or _sleep == s: return
	gebeurd.emit("te_veel", s)
	if naar == "tekst": _laat_vallen(s, "tekst", Vector2(0, 9999))
	else:
		_naar_hand(s)
		_geplakt("los", null)

func _geplakt(wat: String, waarde: Variant) -> void:
	_leg_pagina()
	_wijs = ""
	_reken()
	_rand.queue_redraw()
	gebeurd.emit("geplakt" if wat != "los" else "losgemaakt", waarde if wat in ["teken", "los"] else wat)

## De kop zoals Stad hem leest.
func lees_kop() -> Array:
	var uit: Array = []
	for s in kop:
		if s.teken != "": uit.append(s.teken)
		else: for w: Dictionary in s.woorden: uit.append({"w": w["t"], "q": s.aangehaald, "stuk": s.stuk})
	return uit

func _reken() -> void:
	uitslag = Stad.lees(lees_kop(), {"zin": " ".join(PackedStringArray(tekst.map(func(s: Strook) -> String: return s.tekst()))), "foto": kader.foto if kader != null else "", "naam": naam != null, "recht": str(oude.oud["kop"]) if oude != null else ""})
	_enzo.voelt(uitslag if not kop.is_empty() else {})

func de_krant() -> Dictionary:
	return {"dag": dag, "kop": str(uitslag["kop"]), "woorden": lees_kop(), "tekst": tekst.map(func(s: Strook) -> String: return Voorpagina.netjes(s.tekst())), "foto": kader.foto if kader != null else "",
		"naam": naam.tekst() if naam != null else "", "recht": recht, "oud": str(oude.oud["kop"]) if oude != null else "", "uitslag": uitslag.duplicate(true), "hoek": hoek}

# ------------------------------------------------------------------ de pers

func _zet_hendel(w: float) -> void:
	_hendel_op = w
	_rand.queue_redraw()

## De hendel gaat omlaag, een inktrol gaat over je geplakte blad, en erachter staat de gedrukte krant.
func _druk_af() -> void:
	if _bezig: return
	if kop.is_empty() and tekst.is_empty() and kader == null and not _leeg_gevraagd:      # een lege krant mag, maar dan moet je het echt willen
		_leeg_gevraagd = true
		create_tween().tween_method(_zet_hendel, _hendel_op, 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		zeg("leeg_drukken")
		doe_voor("hendel")
		return
	if woorden_in_kop() <= 1 and not kop.is_empty() and kader == null and not _karig_gevraagd and not Hoofd.rust:
		_karig_gevraagd = true
		create_tween().tween_method(_zet_hendel, _hendel_op, 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		zeg("karig")
		doe_voor("kader" if hand.any(func(q: Strook) -> bool: return q.foto != "") else "sleep")
		return
	_verder = true
	var k := de_krant()
	gebeurd.emit("drukt", k)
	_bezig = true
	if nu != "krant": toon("krant", Hoofd.rust)
	if Hoofd.rust:
		_bezig = false
		gebeurd.emit("gedrukt", k)
		return
	Geluid.speel("hendel")
	var t := create_tween()
	t.tween_method(_zet_hendel, _hendel_op, 1.0, 0.12)
	t.tween_interval(0.25)
	await t.finished
	var klem := Control.new()
	klem.clip_contents = true
	klem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	klem.position = _blad.position - Vector2(6, 6)
	klem.size = Vector2(_blad.size.x + 12.0, 0.0)
	var v := Voorpagina.van(k)
	v.position = Vector2(6, 6)
	v.size = _blad.size
	klem.add_child(v)
	_rand.add_child(klem)
	var rol := InktRol.new()
	_rand.add_child(rol)
	rol.size = Vector2(_blad.size.x + 30.0, 44.0)
	Geluid.speel("pers", -1.0)
	var r := create_tween()
	r.tween_method(func(g: float) -> void:
		var y := lerpf(-50.0, _blad.size.y + 30.0, g)
		rol.position = _blad.position + Vector2(-15.0, y)
		rol.draai = y
		rol.queue_redraw()
		klem.size.y = clampf(y + 24.0, 0.0, _blad.size.y + 14.0), 0.0, 1.0, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.finished
	rol.queue_free()
	_plak.visible = false
	for s in hand: s.visible = false
	# de stapel groeit: nog drie vellen vallen erop
	_rand.move_child(klem, -1)
	for i in 3:
		var w := Voorpagina.van(k)
		w.size = _blad.size
		w.pivot_offset = w.size * 0.5
		w.position = _blad.position + Vector2([5, -6, 3][i], [-4, 3, -7][i])
		w.rotation = [0.03, -0.026, 0.012][i]
		w.scale = Vector2(1.5, 1.5)
		w.modulate.a = 0.0
		_rand.add_child(w)
		var q := w.create_tween().set_parallel()
		q.tween_property(w, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		q.tween_property(w, "modulate:a", 1.0, 0.06)
		await q.finished
		Geluid.speel("stapel", -2.0 - i)
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.5).timeout
	_bezig = false
	gebeurd.emit("gedrukt", k)

# ------------------------------------------------------------------ praten

func _maak_ballon() -> void:
	_ballon_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ballon_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_ballon_tekst)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.draw.connect(_teken_punt)
	_ballon.visible = false
	_hoofd.visible = false
	_hoofd.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	for c: Control in [_hoofd, _ballon]: _rand.add_child(c)

var _zin := ""
func _leg_ballon() -> void:
	var links := _vak_hand.position.x + (88.0 if _hoofd.visible else 0.0)
	_hoofd.position = Vector2(_vak_hand.position.x - 2.0, _balk.position.y - PratendPortret.HOOG - 2.0)
	var fs := 18 if size.x < 470.0 else 21
	var b := minf((_enzo.position.x - 46.0 if not _hoofd.visible else size.x - 10.0) - links, 400.0)
	_ballon_tekst.add_theme_font_size_override("font_size", fs)
	_ballon_tekst.text = "\n".join(PackedStringArray(Voorpagina.breek(_zin, Stijl.LEES, fs, b - 32.0)))      # zelf afbreken: een Label weet zijn hoogte pas een beeld later
	_ballon.reset_size()
	_ballon.position = Vector2(links if _hoofd.visible else _enzo.position.x - 44.0 - _ballon.size.x, minf(_vak_hand.position.y + 2.0, _balk.position.y - _ballon.size.y - 2.0))

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		while _t < _praat_tot and not _verder and is_inside_tree(): await get_tree().process_frame      # de vorige zin eerst uit: wie vlug de post openmaakte, hoorde "Er ligt ook nog post van" en dan meteen de volgende zin eroverheen
		if not is_inside_tree(): return
		_praat += 1
		var b := _praat
		var z := Zinnen.van(id)
		var enzo: bool = z["wie"] == "enzo"
		_hoofd.visible = not enzo and PratendPortret.portret(z["wie"]) != ""
		if _hoofd.visible: _hoofd.zet(z["wie"], str(z.get("gevoel", "neutraal")))
		_zin = z["tekst"]
		_ballon.visible = true
		_leg_ballon()
		_ballon.queue_redraw()
		_verder = false
		_enzo.praat = enzo
		_hoofd.praat = not enzo
		if z.has("kijk"): wijs(str(z["kijk"]))
		Geluid.stem("nl/" + id)
		var s := 0.0
		var lang := 0.0 if Hoofd.rust or Hoofd.vlug else 0.9 + LETTER_S * str(z["tekst"]).length()
		_praat_tot = _t + lang
		while s < lang and not _verder and b == _praat and is_inside_tree():
			await get_tree().process_frame
			s += get_process_delta_time()
			if s > lang * 0.72:
				_enzo.praat = false
				_hoofd.praat = false
		if not is_inside_tree() or b != _praat: return
		_ballon.visible = false
		_hoofd.visible = false
		_enzo.praat = false

func stil() -> void:
	_praat += 1
	_praat_tot = -9.0
	_ballon.visible = false
	_hoofd.visible = false
	_enzo.praat = false

func _teken_punt() -> void:                                  # het puntje van de ballon: naar Enzo rechts, of naar het hoofd links
	var y := minf(_ballon.size.y - 16.0, 34.0)
	var naar_rechts := not _hoofd.visible
	var x := _ballon.size.x if naar_rechts else 0.0
	var k := 1.0 if naar_rechts else -1.0
	_ballon.draw_colored_polygon(PackedVector2Array([Vector2(x - 3 * k, y - 10), Vector2(x + 13 * k, y), Vector2(x - 3 * k, y + 10)]), Stijl.RAND)
	_ballon.draw_colored_polygon(PackedVector2Array([Vector2(x - 4 * k, y - 6), Vector2(x + 8 * k, y), Vector2(x - 4 * k, y + 6)]), Stijl.PAPIER)

## Waar het over gaat: een ring, of het ding zelf beweegt.
func wijs(wat: String) -> void:
	_wijs = ""
	for v: Vel in vellen.values():
		v.gloei = ""
		v.punten = false
		v.queue_redraw()
	if wat.begins_with("woord:"):                                # dat woord, of als het hier niet staat een ander waar iets mee te beginnen is
		var v := _vel()
		if v != null:
			var er := v.woorden.map(func(w: Dictionary) -> String: return Stad.kaal(w["t"]))
			var goed := er.filter(func(w: String) -> bool: return Stad.wat_is(w)["s"] in ["wezen", "ding", "wie"])
			v.gloei = wat.trim_prefix("woord:") if wat.trim_prefix("woord:") in er else str(goed[0]) if not goed.is_empty() else ""
	elif wat == "punten": for v: Vel in vellen.values(): v.punten = true
	elif wat != "": _wijs = wat
	_plak.wijs = wat
	_plak.queue_redraw()

## Een hand doet voor wat Enzo niet afmaakt: "hoek" (omdraaien), "map:<id>", "woord" (vegen), "sleep" (van je hand naar de kop), "bakje", "kader" of "hendel".
func doe_voor(wat: String) -> void:
	var v := _vel()
	var vak := Voorpagina.vakken(_blad.size)
	var van := Vector2.INF
	var naar := Vector2.INF
	if wat.begins_with("map:"):
		if _mappen.has(wat.trim_prefix("map:")): van = (_mappen[wat.trim_prefix("map:")] as Rect2).get_center() + Vector2(0, 6)
	elif wat == "hoek" and v != null and v.aantal() > 1: van = _blad.position + v.hoek_vlak().get_center()
	elif wat == "woord" and v != null and not v.voorkant():
		for i in v.woorden.size(): if v.zichtbaar(i) and v.woorden[i]["weg"] == null and Stad.wat_is(v.woorden[i]["t"])["s"] in ["wezen", "ding", "wie"] and str(v.woorden[i]["t"]).length() > 3:
			var r: Rect2 = v.woorden[i]["r"]
			van = _blad.position + Vector2(r.position.x + 2.0, r.get_center().y + 4.0)
			naar = _blad.position + Vector2(r.end.x, r.get_center().y + 4.0)
			break
	elif wat in ["sleep", "kader"] and nu == "krant":
		for s in hand: if (s.foto != "") == (wat == "kader"):
			van = s.doel
			naar = _blad.position + (vak["kader" if wat == "kader" else "kop"] as Rect2).get_center()
			break
	elif wat == "bakje" and nu == "krant" and not kop.is_empty():
		van = (_lood["!"] as Rect2).get_center()
		naar = _blad.position + kop[-1].doel + Vector2(kop[-1].size.x * 0.5 + 12.0, 0)
	elif wat == "hendel":
		van = Vector2(_hendel.get_center().x, _hendel.position.y + 22.0)
		naar = van + Vector2(0, 42)
	if van != Vector2.INF: Voordoen.op(_rand, van, naar)

## Het blijft stil en de aanwijzingen zijn op: de hand doet voor wat er nu het eerst te doen is. Een stuk pakken, een woord knippen, naar de krant, het woord op de kop leggen, of drukken.
func doe_wat_nu() -> void:
	if _bezig: return
	var woorden := hand.any(func(q: Strook) -> bool: return q.foto == "")
	if not kop.is_empty(): doe_voor("hendel" if drukken else "bakje")
	elif woorden: doe_voor("sleep" if nu == "krant" else "map:krant")
	elif not knippen: return
	elif nu == "krant" or _vel() == null or _vel().voorkant():
		for id: String in _mappen: if not id in ["krant", "la", nu]: return doe_voor("map:" + id)
	else: doe_voor("woord")

func _process(delta: float) -> void:
	_t += delta
	var v := _vel()                                              # Enzo hangt aan de rand van wat er bovenop ligt: een foto is korter dan een vel
	var vol := {"kop": not kop.is_empty(), "kader": kader != null, "tekst": not tekst.is_empty()}      # op een leeg vak staat wat er hoort: een proefspeler snapte niet dat hij een krant moest vullen
	if vol != _plak.vol:
		_plak.vol = vol
		_plak.queue_redraw()
	var rand := (_blad.position.y + v._foto_hoog() if v != null and v.voorkant() else _blad.end.y) - 1.0
	if absf(_enzo.position.y - rand) > 0.5: _enzo.position.y = lerpf(_enzo.position.y, rand, 1.0 - exp(-delta * 12.0))
	if _boven_map != "" and _boven_map != "la" and _sleep != null and _boven_map != nu and not dicht.has(_boven_map) and _t - _boven_s > 0.35: toon(_boven_map)      # een map gaat open als je er even boven hangt
	if _knipt:
		_schaar_open = move_toward(_schaar_open, 0.0, delta * 9.0)
		_rand.queue_redraw()
	elif _wijs != "" or not kop.is_empty() and drukken or _t - _terug_t < 3.2 or _t - _kruis_t < 4.2: _rand.queue_redraw()

# ------------------------------------------------------------------ tekenen

func _teken_rand() -> void:
	var px := PixelVak.PX
	for id: String in _mappen:                                # de mappen
		var r: Rect2 = _mappen[id]
		if id == "la":                                        # een laatje met een knop; de stipjes eronder zeggen in welk deel je zit
			PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x, r.position.y + 6.0, r.size.x, 40.0), Color("2a1f2b"), 3)
			PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x, r.position.y + 6.0, r.size.x, 40.0).grow(-px), Color("8a5f3c"), 3)
			_rand.draw_rect(Rect2(r.position.x + 6.0, r.position.y + 12.0, r.size.x - 12.0, 20.0), Color("6d4527"))
			_rand.draw_circle(Vector2(r.get_center().x, r.position.y + 22.0), 5.0, Color("2a1f2b"))
			_rand.draw_circle(Vector2(r.get_center().x, r.position.y + 21.5), 3.6, Color("e7b64f"))
			if dicht.keys().any(func(q: String) -> bool: return not _mappen.has(q)):      # er zit nog post in die je niet openmaakte
				_rand.draw_circle(Vector2(r.end.x - 7.0, r.position.y + 10.0 + sin(_t * 4.0) * 1.2), 7.5, Color("2a1f2b"))
				_rand.draw_circle(Vector2(r.end.x - 7.0, r.position.y + 10.0 + sin(_t * 4.0) * 1.2), 6.0, Color("c4362f"))
			var n := ceili(volgorde.size() / float(PER))
			for i in n: _rand.draw_rect(Rect2(r.get_center().x + (i - (n - 1) * 0.5) * 7.0 - 1.5, r.position.y + 37.0, 3.5, 3.5), Color("f3e2c4") if i == _la else Color("4a3330"))
			continue
		var aan := id == nu
		var kl := Color("ece3cd") if id == "krant" else Papier.van(vellen[id].soort)["papier"] as Color
		if not aan: kl = kl.lerp(Color("5a4650"), 0.34)
		var y := r.position.y + (0.0 if aan else 6.0)
		if _wijs == "map:" + id or dicht.has(id): y += sin(_t * 6.0) * 3.4 if _wijs == "map:" + id else 0.0
		var hoog := r.end.y - y - (0.0 if aan else 3.0)
		PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x, y, r.size.x, hoog), Color("2a1f2b"), 3)
		PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x + px, y + px, r.size.x - 2 * px, hoog - (0.0 if aan else px)), kl, 3)
		if dicht.has(id):                                     # een envelop: de flap nog dicht
			var m := Vector2(r.get_center().x, y + 21.0)
			var b := Rect2(m - Vector2(16, 11), Vector2(32, 22))
			_rand.draw_rect(b.grow(1.3), Color("2a1f2b"))
			_rand.draw_rect(b, (Papier.van(vellen[id].soort)["papier"] as Color).lightened(0.2))
			_rand.draw_polyline(PackedVector2Array([b.position, m + Vector2(0, 2), Vector2(b.end.x, b.position.y)]), Color("2a1f2b", 0.7), 1.6)
			_rand.draw_circle(m + Vector2(0, 2), 3.6, Color("b3322b"))
			continue
		var t := "De Bron" if id == "krant" else str(vellen[id].stuk["tab"])
		var letter: Font = Papier.KOP if id == "krant" else Stijl.KNOP
		var fs := 17 if id == "krant" else 15
		while fs > 11 and letter.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 6.0: fs -= 1
		var inkt := Color("25222b") if Papier.van("krant" if id == "krant" else vellen[id].soort)["papier"].v > 0.5 else Color("f4efdd")
		_rand.draw_string(letter, Vector2(r.get_center().x - letter.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, y + 26.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, inkt)
	# terug
	var c := _balk.position + Vector2(22, 28)
	PixelVak._vorm(_rand.get_canvas_item(), Rect2(c - Vector2(22, 23), Vector2(44, 46)), Color("2a1f2b"), 3)
	PixelVak._vorm(_rand.get_canvas_item(), Rect2(c - Vector2(22, 23), Vector2(44, 46)).grow(-px), Color("6b5048") if _t - _terug_t > 3.0 else Color("c4362f"), 3)
	_rand.draw_polyline(PackedVector2Array([c + Vector2(9, -8), c + Vector2(9, 5), c + Vector2(-8, 5)]), Color("f3e2c4"), 3.5)
	_rand.draw_polyline(PackedVector2Array([c + Vector2(-2, -2), c + Vector2(-9, 5), c + Vector2(-2, 12)]), Color("f3e2c4"), 3.5)
	# het bakje: loodletters
	var bak: Rect2 = (_lood["?"] as Rect2).merge(_lood["„”"]).grow(4.0)
	PixelVak._vorm(_rand.get_canvas_item(), bak, Color("2a1f2b"), 3)
	PixelVak._vorm(_rand.get_canvas_item(), bak.grow(-px), Color("4b3530"), 3)
	for t: String in _lood:
		var r: Rect2 = (_lood[t] as Rect2).grow(-1.0)
		if _wijs == "bakje": r.position.y -= absf(sin(_t * 5.0 + r.position.x * 0.02)) * 5.0
		_rand.draw_rect(r, Color("23242e"))
		_rand.draw_rect(Rect2(r.position + Vector2(px, px), r.size - Vector2(2, 4) * px), Color("7d8796"))
		_rand.draw_rect(Rect2(r.position + Vector2(px, px), Vector2(r.size.x - 2 * px, px)), Color("b9c3cf"))
		_rand.draw_rect(Rect2(r.position + Vector2(4, 4) * px, r.size - Vector2(8, 10) * px), Color("98a3b1"))
		var fs := 34 if t != "„”" else 32
		var b := Papier.KOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_rand.draw_string(Papier.KOP, Vector2(r.get_center().x - b * 0.5, r.end.y - 11.0 + (0.0 if t != "„”" else 2.0)), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("1d1c26"))
	_teken_hendel(px)
	_teken_schaar(px)
	var kr := _kruis_plek()
	if kr != Vector2.INF:
		_rand.draw_circle(kr + Vector2(1.5, 2.5), 13.0, Color(0.1, 0.05, 0.1, 0.4))
		_rand.draw_circle(kr, 13.0, Color("2a1f2b"))
		_rand.draw_circle(kr, 11.0, Color("c4362f"))
		for d: Vector2 in [Vector2(4.5, 4.5), Vector2(4.5, -4.5)]: _rand.draw_line(kr - d, kr + d, Color("fff6df"), 3.0)

func _teken_hendel(px: float) -> void:
	if not drukken and not _wijs == "hendel": _rand.draw_set_transform(Vector2.ZERO)
	var r := _hendel
	var gleuf := Rect2(r.get_center().x - 9.0, r.position.y + 10.0, 18.0, 58.0)
	PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x + 8.0, r.position.y + 2.0, r.size.x - 16.0, 82.0), Color("2a1f2b"), 4)
	PixelVak._vorm(_rand.get_canvas_item(), Rect2(r.position.x + 8.0, r.position.y + 2.0, r.size.x - 16.0, 82.0).grow(-px), Color("3f5560"), 4)
	_rand.draw_rect(Rect2(r.position.x + 12.0, r.position.y + 6.0, r.size.x - 24.0, px), Color("6f8d99"))
	_rand.draw_rect(gleuf, Color("161a20"))
	var klaar := drukken and not kop.is_empty()
	var wip := absf(sin(_t * 3.2)) * 5.0 if _wijs == "hendel" or klaar and _hendel_op == 0.0 else 0.0
	var k := Vector2(r.get_center().x, gleuf.position.y + 12.0 + _hendel_op * 36.0 + wip)
	_rand.draw_line(Vector2(k.x, gleuf.end.y - 3.0), k, Color("aab4bd"), 6.0)
	_rand.draw_circle(k + Vector2(1, 2), 14.5, Color("2a1f2b"))
	_rand.draw_circle(k, 13.0, Color("c4362f") if drukken else Color("85606a"))
	_rand.draw_circle(k + Vector2(-4, -5), 3.6, Color("f0998c") if drukken else Color("a88890"))
	var t := "druk af"
	_rand.draw_string(Stijl.KNOP, Vector2(r.get_center().x - Stijl.KNOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x * 0.5, r.end.y - 5.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("f3e2c4"))

func _teken_schaar(_px: float) -> void:
	var m := 1.75
	var open := _schaar_open > 0.45 if _knipt else (_wijs == "schaar" and fmod(_t, 1.0) < 0.5)
	var draai := 0.0 if _knipt else -0.5 + (sin(_t * 9.0) * 0.06 if _wijs == "schaar" else 0.0)
	_rand.draw_set_transform(_schaar, draai, Vector2(_schaar_kant if _knipt else 1.0, 1.0))
	_rand.draw_texture_rect_region(SCHAAR, Rect2(Vector2(-33.0, -13.0) * m, Vector2(34, 26) * m), Rect2(0 if open else 34, 0, 34, 26))
	_rand.draw_set_transform(Vector2.ZERO)

## De terugknop van de telefoon: ligt er al iets op het blad, dan vraagt hij het eerst nog eens (de knop kleurt rood).
func terug() -> bool:
	if _t - _terug_t < 3.0 or kop.is_empty() and tekst.is_empty(): return false
	_terug_t = _t
	Geluid.speel("tik", -4.0)
	_rand.queue_redraw()
	return true

# ------------------------------------------------------------------ voor de proefspeler

func stand() -> Dictionary:
	return {"krant": {"nu": nu, "kop": str(uitslag.get("kop", "")), "tafereel": uitslag.get("tafereel", ""), "hand": hand.map(func(s: Strook) -> String: return s.tekst() if s.foto == "" else "[foto]"), "tekst": tekst.map(func(s: Strook) -> String: return s.tekst()), "dicht": dicht.keys(),
		"bezig": _bezig, "praat": _ballon.visible, "zin": _ballon_tekst.text if _ballon.visible else ""}}

func vlakken() -> Dictionary:
	var uit := {}
	for id: String in _mappen: uit["map:" + id] = _mappen[id]
	for t: String in _lood: uit["lood:" + t] = _lood[t]
	uit["hendel"] = _hendel
	uit["hand"] = _vak_hand
	uit["terug"] = Rect2(_balk.position - Vector2(4, 4), Vector2(50, 60))      # de pijl terug (ligt er al iets op het blad: twee keer tikken)
	if _ballon.visible: uit["ballon"] = _ballon.get_global_rect()
	for i in hand.size(): uit["strook:%d" % i] = Rect2(hand[i].midden() - Vector2(4, 4), Vector2(8, 8))
	for i in kop.size(): uit["kop:%d" % i] = Rect2(_blad.position + kop[i].midden() - Vector2(4, 4), Vector2(8, 8))
	var v := _vel()
	if v != null:
		for i in v.woorden.size(): if v.zichtbaar(i) and not v.voorkant() and v.woorden[i]["weg"] == null: uit["woord:%d:%s" % [i, Stad.kaal(v.woorden[i]["t"])]] = Rect2(_blad.position + v.woorden[i]["r"].position, v.woorden[i]["r"].size)
		if v.aantal() > 1: uit["hoek"] = Rect2(_blad.position + v.hoek_vlak().position, v.hoek_vlak().size)
		if v.voorkant(): uit["voorkant"] = Rect2(_blad.get_center() - Vector2(20, 60), Vector2(40, 40))
	else: for z: String in ["kop", "kader", "bij", "tekst"]: uit["vak:" + z] = Rect2(_blad.position + Voorpagina.vakken(_blad.size)[z].position, Voorpagina.vakken(_blad.size)[z].size)
	return uit

# ------------------------------------------------------------------ de losse stukken

## Het lege blad waar je op plakt: drie vakken, met stippellijnen zoals een drukker ze tekent.
class PlakBlad extends Control:
	var dag := ""
	var recht := false
	var wijs := ""
	var vol := {}                                             ## welke vakken al gevuld zijn: {"kop": true}
	var _rand := PackedVector2Array()
	var _t := 0.0
	func leg(m: Vector2) -> void:
		size = m
		_rand = Papier.rand(m, 41, 1, 60.0)
		queue_redraw()
	func _process(delta: float) -> void:
		_t += delta
		if wijs != "": queue_redraw()
	func _draw() -> void:
		if _rand.size() < 3: return
		Papier.leg(self, _rand, Color("f3ecd9"), 3.0)
		Voorpagina.teken_naam(self, size, dag, Color("25222b"))
		Voorpagina.teken_weer(self, size, Color("25222b", 0.55))
		var v := Voorpagina.vakken(size)
		var blauw := Color("6f9cb8", 0.75)
		if recht:
			draw_rect((v["kop"] as Rect2).grow(-1.0), Color("25222b"), false, 2.0)
			draw_string(Papier.KRANT_VET, (v["kop"] as Rect2).position + Vector2(8, 17), "Rechtgezet", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("a5322b"))
		for n: String in ["kop", "kader", "bij", "tekst"]:
			var r: Rect2 = v[n]
			var aan: bool = wijs == {"kop": "strook", "kader": "kader", "bij": "naam", "tekst": "regels"}[n] or wijs == "voorpagina" and n != "bij"
			_stippel(r.grow(-1.0), Color("c4362f") if aan else blauw, 2.2 if aan else 1.2)
			if n == "kader":                                   # een kruis: hier komt een foto
				draw_line(r.position, r.end, Color(blauw, 0.4), 1.2)
				draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), Color(blauw, 0.4), 1.2)
			if n == "tekst": for i in int(r.size.y / 19.0): draw_rect(Rect2(r.position.x + 7, r.position.y + 13 + i * 19, r.size.x - (14 if i % 4 != 3 else r.size.x * 0.45), 2.0), Color(blauw, 0.4))
			if n == "kop" and not recht: for i in 2: draw_rect(Rect2(r.position.x + 16 + i * 26, r.position.y + r.size.y * (0.3 + 0.32 * i), r.size.x - 32 - i * 52, 9.0), Color(blauw, 0.26))
			var wat: String = {"kop": "hier komt de kop", "kader": "de foto", "tekst": "het bericht"}.get(n, "")      # in potlood, zoals een drukker het op een proefvel schrijft
			if wat != "" and not vol.get(n, false) and not (recht and n == "kop"):
				var fs := 15 if n == "kop" else 13
				var m := Stijl.LEES.get_string_size(wat, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
				var c := r.get_center() + Vector2(-m.x * 0.5, m.y * 0.3)
				draw_rect(Rect2(c.x - 5.0, c.y - m.y * 0.78, m.x + 10.0, m.y + 3.0), Color("f3ecd9"))
				draw_string(Stijl.LEES, c, wat, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("4f7d9b"))
	func _stippel(r: Rect2, k: Color, dik: float) -> void:
		var om := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		for i in 4:
			var a: Vector2 = om[i]
			var b: Vector2 = om[(i + 1) % 4]
			var l := a.distance_to(b)
			var s := fmod(_t * 12.0, 10.0) - 10.0 if wijs != "" else 0.0
			while s < l:
				draw_line(a.lerp(b, clampf(s / l, 0, 1)), a.lerp(b, clampf((s + 5.5) / l, 0, 1)), k, dik)
				s += 10.0

## Enzo hangt aan de rand van het blad. Hij zegt weinig, maar aan hem kun je zien wat de stad van je kop zal vinden: zijn oren.
class Hanger extends Node2D:
	var praat := false
	var _houding := "rust"
	var _even := ""
	var _even_s := 0.0
	var _t := 0.0
	var _knip := 2.0
	var _s := Sprite2D.new()
	func _init() -> void:
		_s.centered = false
		_s.scale = Vector2(PixelVak.PX, PixelVak.PX)
		add_child(_s)
	func voelt(u: Dictionary) -> void:
		var was := _houding
		_houding = "rust"
		if not u.is_empty():
			match str(u["tafereel"]):
				"bang", "handel": _houding = "schrik"
				"half", "kijken", "luisteren": _houding = "luistert"
				"beledigd", "eenden": _houding = "kijk"
				"schouders": _houding = "hap"
		if _houding != was and _houding in ["schrik", "luistert"]: even("juich" if _houding == "schrik" else "luistert", 0.5)
	func even(naam: String, s := 0.8) -> void:
		_even = naam
		_even_s = s
	func _process(delta: float) -> void:
		_t += delta
		_knip -= delta
		if _knip < -0.13: _knip = randf_range(2.2, 4.6)
		_even_s -= delta
		rotation = sin(_t * 1.1) * 0.035 + (sin(_t * 23.0) * 0.03 if _houding == "schrik" else 0.0)
		var n := _houding
		if _even_s > 0.0: n = _even
		elif praat: n = "praat"
		elif _knip < 0.0 and n == "rust": n = "knipper"
		var beeld := n
		if Platen.heeft("dieren", "vleermuis/%sA/3" % n): beeld = n + ("A" if fmod(_t, 0.36 if praat else 0.9) < (0.18 if praat else 0.45) else "B")
		var p := Platen.dier("vleermuis", beeld, 3)
		if p == null: return
		_s.texture = p.tex
		var haak := Platen.anker("dieren", "vleermuis/" + beeld, "hang", 3)
		if haak == Vector2.INF: haak = Vector2(0, -59)
		_s.position = (p.schuif - haak) * PixelVak.PX

## Snippers die vallen waar je knipte.
class Snippers extends Node2D:
	var _p: Array = []
	var _k := Color.WHITE
	var _t := 0.0
	static func strooi(op: Control, breed: float, waar: Vector2, kleur: Color) -> void:
		var s := Snippers.new()
		s.position = waar
		s._k = kleur
		for i in clampi(int(breed / 14.0), 4, 14): s._p.append([Vector2(randf_range(-breed, breed) * 0.5, 8.0), Vector2(randf_range(-50, 50), randf_range(-120, -20)), randf_range(2.0, 4.6), randf() * TAU])
		op.add_child(s)
	func _process(delta: float) -> void:
		_t += delta
		for q: Array in _p:
			q[1] += Vector2(sin(_t * 9.0 + q[3]) * 160.0, 420.0) * delta
			q[1] *= 1.0 - 1.6 * delta
			q[0] += q[1] * delta
		queue_redraw()
		if _t > 1.3: queue_free()
	func _draw() -> void:
		for q: Array in _p: draw_rect(Rect2(q[0], Vector2(q[2], q[2] * (0.4 + 0.6 * absf(sin(_t * 8.0 + q[3]))))), Color(_k.lightened(0.2), clampf(2.6 - _t * 2.0, 0.0, 1.0)))

## De inktrol van de pers.
class InktRol extends Control:
	var draai := 0.0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var h := size.y
		draw_rect(Rect2(6, h * 0.5, size.x - 12, h * 0.9), Color(0.05, 0.03, 0.08, 0.35))
		var tinten := ["15161d", "22242e", "343946", "4d5666", "6d7a8c", "4d5666", "343946", "22242e", "15161d"]
		for i in tinten.size(): draw_rect(Rect2(8, h * i / tinten.size(), size.x - 16, h / tinten.size() + 1.0), Color(tinten[i]))
		for i in 9:                                        # de glans loopt mee als hij draait
			var g := fposmod(draai * 0.02 + i * 0.111, 1.0)
			draw_rect(Rect2(14 + fposmod(i * 97.0, size.x - 60), h * g, 26, 1.5), Color(1, 1, 1, 0.16 * sin(g * PI)))
		for x: float in [0.0, size.x - 10.0]:
			draw_rect(Rect2(x, h * 0.18, 10, h * 0.64), Color("2a1f2b"))
			draw_rect(Rect2(x + 1.5, h * 0.24, 7, h * 0.52), Color("b98a3c"))
