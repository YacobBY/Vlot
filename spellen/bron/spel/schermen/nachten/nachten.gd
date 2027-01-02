# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De tekening van de brug, en de week erboven: vier dagen, en tussen elke twee dagen een nacht.
##   "zetten" (verhaal 2, hoofdstuk 3)   twee kartonnen poppetjes. Zet je er een in een nacht, dan wordt de tekening die nacht: regen, of sterren. Past het niet, dan valt er een knipsel van het bord.
##                                       Huib in de regen en Siem onder de sterren: dan blijft alles hangen, en schuift de tekening open tot twee.
##   "speld" (hoofdstuk 4)               een speld met "twaalf uur 's nachts". Hij wil niet in het midden van dinsdag: hij schiet naar een rand, en hij past op allebei.
##   await Hoofd.nu.vraag("nachten", {"hoe": "zetten"})
const DAG := ["zondag", "maandag", "dinsdag", "woensdag"]
const VAK := [[3, 46], [49, 24], [73, 46], [119, 24], [143, 46], [189, 24], [213, 46]]      ## beeld/bron_tekening.json, "week": dag nacht dag nacht dag nacht dag
const BRIEFJES := [["nat", "moeder", "Kletsnat."], ["ster", "siem", "Men kon de sterren tellen"], ["stempel", "stempel", "DINSDAG 23.50"], ["dinsdag", "huib", "Dinsdagnacht"]]
const ONDER := {"links": "Maandag is om, het is twaalf uur: nu is het dinsdag.", "rechts": "Dinsdag is om, het is twaalf uur: het was net nog dinsdag."}
const HOUT := preload("res://beeld/krant/bureau.png")      ## bewaren: wat je in _draw tekent en meteen vergeet wordt wit
var hoe := "zetten"
var waar := {"huib": -1, "siem": -1}     ## in welke nacht staat hij: 0 zondag op maandag, 1 maandag op dinsdag, 2 dinsdag op woensdag; -1 = ernaast
var af := false
var _toon := -1                          ## welke nacht de tekening nu laat zien
var _sleept := ""
var _vinger := Vector2.ZERO
var _begin := Vector2.ZERO
var _gekozen := ""                       ## aangetikt: nu nog een nacht
var _val := {}                           ## knipsel -> hoe ver het gevallen is, 0 tot 1
var _t := 0.0
var _stil := 0.0
var _sinds := 0.0                        ## zo lang laat de tekening deze nacht zien
var _open := 0.0                         ## hoe ver de tekening openschoof tot twee
var _hint := 0
var _gezegd := {}
var _speld := ""                         ## "links" of "rechts": hier zit hij
var _spelden := {}                       ## waar hij al eens zat
var _schiet := Vector2.ZERO
var _enzo := EnzoZegt.new()
var _weg := Button.new()
var _sluit := false
var _bezig := false

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hoe = str(g.get("hoe", "zetten"))
	_open = 1.0 if hoe == "speld" else 0.0
	for q: Array in BRIEFJES: _val[q[0]] = 0.0
	_weg.name = "weg"
	_weg.text = "verder"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_verder)
	_weg.hide()
	add_child(_weg)
	add_child(_enzo)
	resized.connect(_leg)
	_leg()

# ------------------------------------------------------------------ waar alles ligt

func _strook() -> Rect2:                                         ## de week, op het scherm. Bij de speld zie je hem van dichterbij, van maandag tot en met woensdag
	var v := veilig()
	if hoe == "speld":
		var s := minf((size.x - 16.0) / 196.0, 2.6)
		return Rect2(size.x * 0.5 - (66.0 + 98.0) * s, v.position.y + 24.0 + _maat2().y + 16.0, 262.0 * s, 30.0 * s)
	var s := minf((size.x - 16.0) / 262.0, 2.0)
	return Rect2((size.x - 262.0 * s) * 0.5, v.position.y + 8.0, 262.0 * s, 30.0 * s)
func _vak(i: int) -> Rect2:
	var r := _strook()
	var s := r.size.x / 262.0
	return Rect2(r.position + Vector2(VAK[i][0], 2) * s, Vector2(VAK[i][1], 26) * s)
func _nacht(n: int) -> Rect2: return _vak(n * 2 + 1)

func _maat1() -> Vector2:                                        ## een tekening
	var v := veilig()
	var s := minf((size.x - 24.0) / 130.0, (v.size.y - _strook().size.y - 286.0) / 168.0)
	return Vector2(130, 168) * clampf(s, 1.0, 3.2)
func _maat2() -> Vector2:                                        ## twee naast elkaar
	var s := minf((size.x - 26.0) / 260.0, (veilig().size.y - 300.0) / 168.0)
	return Vector2(130, 168) * clampf(s, 0.8, 2.6)
func _top() -> float: return _strook().end.y + 58.0 if hoe == "zetten" else veilig().position.y + 12.0
func _tekening() -> Rect2: return Rect2(Vector2((size.x - _maat1().x) * 0.5, _top()), _maat1())
func _twee(i: int) -> Rect2:
	var m := _maat2()
	return Rect2(Vector2(size.x * 0.5 + (-m.x - 4.0 if i == 0 else 4.0), _top()), m)
func _pop_schaal() -> float: return clampf((veilig().end.y - _tekening().end.y - 74.0) / 76.0, 0.9, 2.2)
func _pop_thuis(wie: String) -> Vector2: return Vector2(size.x * (0.27 if wie == "huib" else 0.73), veilig().end.y - 14.0)
func _speld_thuis() -> Vector2: return Vector2(size.x * 0.5, _strook().end.y + 150.0)

func _leg() -> void:
	var v := veilig()
	_weg.size = Vector2(150, 52)
	_weg.position = Vector2((size.x - 150.0) * 0.5, v.end.y - 62.0)
	_leg_enzo()
	queue_redraw()

## Hij hangt waar hij niets bedekt: naast de tekening, onder de week, of onder de regel uit het huishoudboek.
func _leg_enzo() -> void:
	var y := _top() - 6.0
	if hoe == "speld": y = _strook().end.y + 84.0
	elif _open > 0.5: y = _twee(0).end.y + 98.0
	_enzo.leg(Vector2(size.x - 36.0, y), Rect2(10.0, y + 10.0, size.x - 88.0, 100.0))

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _bezig: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_enzo.verder()
		_stil = 0.0
		if af: return
		if e.pressed: _neer(e.position)
		else: _los(e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept != "":
		_vinger = e.position
		_stil = 0.0

func _pop_vlak(wie: String) -> Rect2:
	var s := _pop_schaal()
	if waar[wie] < 0: return Rect2(_pop_thuis(wie) - Vector2(26, 68) * s, Vector2(52, 70) * s)
	var n := _nacht(waar[wie])
	return Rect2(Vector2(n.get_center().x + (-32.0 if wie == "huib" else -2.0), _strook().end.y - 20.0), Vector2(34, 48))

func _neer(p: Vector2) -> void:
	_vinger = p
	_begin = p
	if hoe == "speld":
		var q := _speld_plek()
		if p.distance_to(q + Vector2(6, -24)) < 52.0:
			_sleept = "speld"
			_speld = ""
			Geluid.speel("plop", -8.0)
		elif _strook().grow_individual(0, 30, 0, 30).has_point(p): _prik(p)
		return
	var best := ""
	for wie: String in waar: if _pop_vlak(wie).grow(10.0).has_point(p) and (best == "" or _pop_vlak(wie).get_center().distance_to(p) < _pop_vlak(best).get_center().distance_to(p)): best = wie      # staan ze naast elkaar, dan die het dichtst bij is
	if best != "":
		_sleept = best
		Geluid.speel("plop", -8.0)
		return
	var n := _nacht_op(p)
	if n >= 0 and _gekozen != "": _zet(_gekozen, n)

func _nacht_op(p: Vector2) -> int:
	if absf(p.y - _strook().get_center().y) > 62.0: return -1
	var best := -1
	var ver := 52.0
	for n in 3: if absf(_nacht(n).get_center().x - p.x) < ver:
		ver = absf(_nacht(n).get_center().x - p.x)
		best = n
	return best

func _los(p: Vector2) -> void:
	var wie := _sleept
	_sleept = ""
	if wie == "": return
	if hoe == "speld":
		_prik(p)
		return
	if p.distance_to(_begin) < 9.0:                               # een tik: dan wacht hij op een nacht
		_gekozen = wie if _gekozen != wie else ""
		return
	_gekozen = ""
	var n := _nacht_op(p)
	if n < 0 and _tekening().has_point(p) and _toon >= 0: n = _toon      # op de tekening zelf: in de nacht die je ziet
	_zet(wie, n)

func _zet(wie: String, n: int) -> void:
	_gekozen = ""
	waar[wie] = n
	if n >= 0:
		if _toon != n: _sinds = 0.0
		_toon = n
		Geluid.speel("plak", -4.0)
		if n == 2: Geluid.speel("belletje", -14.0)
	else:
		Geluid.speel("los", -8.0)
		var ander: int = waar["siem" if wie == "huib" else "huib"]
		_toon = ander
	_kijk(wie, n)

## Wat klopt er niet? Dat knipsel laat los.
func _mis() -> Array:
	var h: int = waar["huib"]
	var s: int = waar["siem"]
	if h >= 0 and h == s: return ["nat", "ster", "stempel", "dinsdag"]
	var uit: Array = []
	if h in [0, 2]: uit.append("nat")
	if s == 1: uit.append("ster")
	if s in [0, 1]: uit.append("stempel")
	if h == 0 or s == 0: uit.append("dinsdag")
	return uit

func _kijk(wie: String, n: int) -> void:
	if waar["huib"] == 1 and waar["siem"] == 2:
		_klopt()
		return
	if n < 0: return
	var zin := ""
	if waar["huib"] == waar["siem"]: zin = "samen_in_een_nacht"
	elif n == 0: zin = "geen_dinsdag"
	elif wie == "huib" and n == 2: zin = "droog_dus_niet"
	elif wie == "siem" and n == 1: zin = "sterren_in_regen"
	if not _mis().is_empty(): Geluid.speel("blaadjes", -6.0)
	if zin == "" or _gezegd.has(zin): return
	_gezegd[zin] = true
	await get_tree().create_timer(1.0 if not Hoofd.rust else 0.01).timeout
	if is_inside_tree() and not af: _enzo.zeg(zin)

## Alles blijft hangen. De tekening schuift open, en het zijn er twee. Er wordt niets gezegd.
func _klopt() -> void:
	af = true
	_bezig = true
	_enzo.verder()
	Geluid.speel("vondst", -6.0)
	if Hoofd.rust: _open = 1.0
	else:
		await get_tree().create_timer(0.9).timeout
		if not is_inside_tree(): return
		var t := create_tween()
		t.tween_property(self, "_open", 1.0, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await t.finished
		if is_inside_tree(): _leg_enzo()
		await get_tree().create_timer(2.6 if not Hoofd.vlug else 0.2).timeout
	if not is_inside_tree(): return
	_bezig = false
	_weg.show()

# ------------------------------------------------------------------ de speld

func _speld_plek() -> Vector2:
	if _sleept == "speld": return _vinger + Vector2(0, 10)
	if _speld == "": return _speld_thuis() + _schiet
	var d := _vak(4)
	return Vector2(d.position.x if _speld == "links" else d.end.x, d.position.y + 8.0) + _schiet

func _prik(p: Vector2) -> void:
	var d := _vak(4)
	if absf(p.y - d.get_center().y) > 70.0 or p.x < d.position.x - 34.0 or p.x > d.end.x + 34.0:      # hij past nergens anders
		var van := p - _speld_thuis()
		Geluid.speel("boing", -10.0)
		_veer(van)
		return
	var kant := "links" if p.x < d.get_center().x else "rechts"
	_speld = kant
	var doel := Vector2(d.position.x if kant == "links" else d.end.x, d.position.y + 8.0)
	_veer(p - doel)
	Geluid.speel("klik", -2.0)
	if _spelden.has(kant): return
	_spelden[kant] = true
	if _spelden.size() < 2:
		_hint = 0
		return
	af = true
	_bezig = true
	await get_tree().create_timer(1.6 if not Hoofd.rust and not Hoofd.vlug else 0.05).timeout
	if not is_inside_tree(): return
	Geluid.speel("vondst", -5.0)
	await _enzo.zeg("past_twee_keer")
	if not is_inside_tree(): return
	_bezig = false
	_weg.show()
func _veer(van: Vector2) -> void:
	_schiet = van
	if Hoofd.rust: _schiet = Vector2.ZERO
	else: create_tween().tween_property(self, "_schiet", Vector2.ZERO, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ elke tel

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	_sinds += delta
	var mis := _mis() if hoe == "zetten" else []
	for k: String in _val: _val[k] = move_toward(_val[k], 1.0 if k in mis else 0.0, delta * (1.6 if k in mis else 3.0)) if not Hoofd.rust else float(k in mis)
	if not af and not _bezig and _sleept == "" and _enzo.zegt == "" and _stil > [6.0, 12.0, 22.0][mini(_hint, 2)]:
		_hint += 1
		if _hint == 2:
			_stil = 0.0
			_enzo.zeg(("zet_ze_neer" if hoe == "zetten" else "prik_hem_in" if _spelden.is_empty() else "nog_een_rand"))
	queue_redraw()

func _plaat(n: String) -> Platen.Plaat: return Platen.plaat("bron_tekening", n)
func _teken_op(r: Rect2, n: String, kleur := Color.WHITE) -> void:
	var q := _plaat(n)
	if q == null: return
	var s := r.size.x / 130.0
	draw_texture_rect_region(q.tex.atlas, Rect2(r.position + q.schuif * s, q.tex.region.size * s), q.tex.region, kleur)

## De brug in een nacht, met wie daar staat.
func _teken_nacht(r: Rect2, n: int, wie: Array, licht := 1.0) -> void:
	var k := Color(licht, licht, licht)
	draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0.1, 0.06, 0.12, 0.4))
	if n < 0: return _teken_op(r, "leeg", k)
	_teken_op(r, "regen" if n == 1 else "helder", k)
	if n == 2 and (_sinds < 6.0 or af): _teken_op(r, "tram#%d" % mini(2, int(_sinds / 1.3)), k)      # in de verte rijdt het licht van de laatste tram weg
	for w: String in wie: _teken_op(r, w if (w == "huib") == (n == 1) else w + ("_droog" if w == "huib" else "_nat"), k)
	if n == 1: _teken_op(r, "regen_valt#%d" % (int(_t * 8.0) % 3), k)

func _draw() -> void:
	draw_texture_rect(HOUT, Rect2(Vector2(0, 0), Vector2(size.x, maxf(size.y, size.x * 2.25))), false, Color(0.82, 0.8, 0.95))
	_teken_strook()
	if hoe == "speld":
		for i in 2: _teken_nacht(_twee(i), 1 + i, ["huib" if i == 0 else "siem"], 1.0 if _speld == ["links", "rechts"][i] or af or _spelden.is_empty() else 0.7 if _speld == "" else 0.5)
		_teken_speld()
		return
	if _open < 1.0:
		var m := _tekening()
		if _open > 0.0:                                           # de ene tekening wordt smaller, en er komt een tweede achter vandaan
			for i in [1, 0]:
				var naar := _twee(i)
				_teken_nacht(Rect2(m.position.lerp(naar.position, _open), m.size.lerp(naar.size, _open)), 1 + i, ["huib" if i == 0 else "siem"])
		else: _teken_nacht(m, _toon, waar.keys().filter(func(w: String) -> bool: return waar[w] == _toon and _toon >= 0))
	else: for i in 2: _teken_nacht(_twee(i), 1 + i, ["huib" if i == 0 else "siem"])
	if _open < 0.5:
		var t := "een nacht, maar welke?" if _toon < 0 else "de nacht van %s op %s" % [DAG[_toon], DAG[_toon + 1]]
		var fs := 17                                              # Enzo hangt rechts naast deze regel: op een telefoon viel de g van woensdag achter hem weg
		while fs > 12 and Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 84.0: fs -= 1
		var tb := Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(Stijl.LEES_VET, Vector2(maxf(8.0, minf((size.x - tb) * 0.5, size.x - 74.0 - tb)), _tekening().position.y - 9.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("fbf0d4"))
		_teken_briefjes()
		for wie: String in waar: _teken_pop(wie)
	else: _teken_regel()
	_teken_hand()

func _midden(t: String, y: float, f: Font, fs: int, k: Color) -> void:
	while fs > 10 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 20.0: fs -= 1
	draw_string(f, Vector2((size.x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) * 0.5, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, k)

func _teken_strook() -> void:
	var r := _strook()
	var s := r.size.x / 262.0
	var q := _plaat("week")
	draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0.1, 0.06, 0.12, 0.4))
	draw_texture_rect_region(q.tex.atlas, r, q.tex.region)
	var fs := 14 if s < 1.6 else 19                              # alle dagen even groot: woensdag stond er eerst in piepkleine letters naast de andere drie
	for i in 4: while fs > 9 and Stijl.KNOP.get_string_size(DAG[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > _vak(i * 2).size.x + 1.0: fs -= 1
	for i in 4:
		var v := _vak(i * 2)
		draw_string(Stijl.KNOP, Vector2(v.get_center().x - Stijl.KNOP.get_string_size(DAG[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, v.get_center().y + fs * 0.36), DAG[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("3a2f3c"))
	var gloed: Array = []
	if hoe == "zetten":
		if _sleept != "" and _nacht_op(_vinger) >= 0: gloed = [_nacht_op(_vinger)]
		elif _gekozen != "": gloed = [1, 2]
		elif not af and _hint >= 1 and fmod(_stil, 2.4) < 2.0: gloed = [1 if fmod(_stil, 2.4) < 1.0 else 2]      # de twee nachten rond dinsdag, om de beurt
		elif af: gloed = [1, 2]
	var g := _plaat("week_gloed")
	for n: int in gloed:
		var v := _nacht(n)
		draw_texture_rect_region(g.tex.atlas, Rect2(v.position + Vector2(-5, -3) * s, g.tex.region.size * s), g.tex.region)
	for wie: String in waar: if waar[wie] >= 0 and _sleept != wie:      # het poppetje staat op zijn nacht
		var p := Platen.plaat("bron_broers", "poppetje_" + ("rood" if wie == "huib" else "blauw"))
		var v := _pop_vlak(wie)
		draw_texture_rect_region(p.tex.atlas, v, p.tex.region)

func _teken_pop(wie: String) -> void:
	var p := Platen.plaat("bron_broers", "poppetje_" + ("rood" if wie == "huib" else "blauw"))
	var s := _pop_schaal()
	var thuis := _pop_thuis(wie)
	var voet := thuis
	var hoek := 0.0
	if _sleept == wie:                                            # hij hangt onder je vinger: zo zie je in welke nacht hij komt
		s = minf(s, 1.1)
		voet = _vinger + Vector2(0, 62.0 * s)
		hoek = sin(_t * 9.0) * 0.05
	elif waar[wie] >= 0: return
	elif _gekozen == wie: voet.y -= 8.0 + absf(sin(_t * 5.0)) * 5.0
	elif wie == "huib" and _hint == 0 and _stil > 4.0: hoek = sin(_t * 14.0) * 0.09      # het rode poppetje wiebelt
	draw_set_transform(voet, hoek, Vector2(s, s))
	draw_texture_rect_region(p.tex.atlas, Rect2(p.schuif, p.tex.region.size), p.tex.region)
	draw_set_transform(Vector2.ZERO)

## Wat er op het prikbord hangt, en wat eraf valt.
func _teken_briefjes() -> void:
	var y := _tekening().end.y + 10.0
	var b := (size.x - 20.0) / BRIEFJES.size()
	for i in BRIEFJES.size():
		var q: Array = BRIEFJES[i]
		var m := Vector2(b - 6.0, 40.0)
		var p := Vector2(10.0 + i * b + 3.0, y)
		var v: float = _val[q[0]]
		var hoek := sin(i * 2.1) * 0.03
		if v > 0.0:
			p.y += v * v * (size.y - y + 30.0)
			p.x += sin(v * 5.0 + i) * 14.0
			hoek += v * (1.4 if i % 2 == 0 else -1.2)
		draw_set_transform(p + Vector2(m.x * 0.5, 4), hoek)
		var r := Rect2(-m.x * 0.5, 0, m.x, m.y)
		draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0.08, 0.05, 0.1, 0.35))
		draw_rect(r, Papier.van(q[1])["papier"])
		var fs := 15.0
		var regels: Array = Voorpagina.breek(q[2], Papier.letter(q[1]), Papier.maat(q[1], fs), m.x - 10.0)
		while fs > 8.0 and (regels.size() * fs * 1.15 > m.y - 8.0 or regels.any(func(t: String) -> bool: return Papier.breed(q[1], t, fs) > m.x - 6.0)):
			fs -= 0.5
			regels = Voorpagina.breek(q[2], Papier.letter(q[1]), Papier.maat(q[1], fs), m.x - 10.0)
		var ty := 7.0 + (m.y - 7.0 - regels.size() * fs * 1.15) * 0.5 + fs * 0.85
		var d := Transform2D(hoek, p + Vector2(m.x * 0.5, 4))
		for t: String in regels:
			var sch := float(Papier.van(q[1]).get("schuin", 0.0))
			draw_set_transform_matrix(d * Transform2D(Vector2(float(Papier.van(q[1])["sx"]), 0), Vector2(-sch, 1), Vector2(-Papier.breed(q[1], t, fs) * 0.5, ty)))
			draw_string(Papier.letter(q[1]), Vector2.ZERO, t, HORIZONTAL_ALIGNMENT_LEFT, -1, Papier.maat(q[1], fs), Papier.van(q[1])["inkt"])
			ty += fs * 1.15
		draw_set_transform(Vector2.ZERO)
		var pin := Vector2(10.0 + i * b + 3.0 + m.x * 0.5, y + 3.0)      # de punaise blijft zitten
		draw_circle(pin + Vector2(1, 2), 4.5, Color(0.1, 0.05, 0.1, 0.4))
		draw_circle(pin, 4.2, Color("2a1f2b"))
		draw_circle(pin, 3.2, Color("c4362f"))

## In het huishoudboek gloeit een regel op, die er al die tijd stond.
func _teken_regel() -> void:
	var y := _twee(0).end.y + 22.0
	var t := "Tweede dag: nat. Siem kwam pas bij het ontbijt binnen."
	var b := size.x - 32.0
	var fs := 18.0
	var regels: Array = Voorpagina.breek(t, Stijl.LEES, int(fs), b - 40.0)
	var h := regels.size() * 25.0 + 26.0
	var r := Rect2(16, y, b, h)
	var a := clampf((_open - 0.6) * 2.5, 0.0, 1.0)
	draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0.08, 0.05, 0.1, 0.35 * a))
	draw_rect(r, Color(Papier.van("moeder")["papier"], a))
	draw_rect(Rect2(r.position.x + 20, r.position.y + 5, 1.5, h - 10), Color("b5614a", 0.5 * a))
	for i in regels.size():
		var breed := Stijl.LEES.get_string_size(regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, int(fs)).x
		draw_rect(Rect2(r.position.x + 28, r.position.y + 13 + i * 25, breed + 8, 24), Color(1.0, 0.84, 0.25, (0.45 + 0.2 * sin(_t * 3.0)) * a))
		draw_string(Stijl.LEES, Vector2(r.position.x + 32, r.position.y + 31 + i * 25), regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, int(fs), Color(Papier.van("moeder")["inkt"], a))

func _teken_speld() -> void:
	var t: String = ONDER.get(_speld, "")
	var y := _strook().end.y + 30.0
	if af: t = "Twee keer dinsdag, twee keer twaalf uur."
	for regel: String in Voorpagina.breek(t, Stijl.LEES_VET, 18, size.x - 40.0):
		_midden(regel, y, Stijl.LEES_VET, 18, Color("fbf0d4"))
		y += 25.0
	var plekken: Array = [_speld_plek()]
	if af: plekken = [Vector2(_vak(4).position.x, _vak(4).position.y + 8.0), Vector2(_vak(4).end.x, _vak(4).position.y + 8.0)]
	for p: Vector2 in plekken:
		var q := Platen.plaat("bron_broers", "speld#%d" % (int(_t * 2.0) % 2))
		var s := 2.0
		draw_texture_rect_region(q.tex.atlas, Rect2(p + q.schuif * s, q.tex.region.size * s), q.tex.region)
		if not af:
			var l := "twaalf uur 's nachts"
			var b := Stijl.LEES_VET.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			var r := Rect2(clampf(p.x - b * 0.5 - 8.0, 4.0, size.x - b - 20.0), p.y + 8.0 if _speld == "" else p.y + 34.0, b + 16.0, 24.0)
			if _speld == "":
				draw_rect(r, Color("2a1f2b"))
				draw_rect(r.grow(-1.5), Color("fbf0d4"))
				draw_string(Stijl.LEES_VET, r.position + Vector2(8, 17), l, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("2a1f2b"))
	if not af and _sleept == "" and _speld == "" and _stil > 3.0: _hand(_speld_thuis() + Vector2(0, -10), _vak(4).get_center() + Vector2(0, 10), fmod(_stil, 2.8) / 2.0)

func _teken_hand() -> void:
	if af or _sleept != "" or _hint < 2 or _stil < 2.0 or waar["huib"] >= 0 and waar["siem"] >= 0: return
	var wie := "huib" if waar["huib"] < 0 else "siem"
	_hand(_pop_thuis(wie) + Vector2(0, -50), _nacht(1 if wie == "huib" else 2).get_center() + Vector2(0, 10), fmod(_stil, 3.0) / 2.0)
func _hand(van: Vector2, naar: Vector2, g: float) -> void:
	if g >= 1.0: return
	var p := van.lerp(naar, g * g * (3.0 - 2.0 * g))
	draw_circle(p + Vector2(0, 8), 13.0, Color("7a5a48", sin(g * PI)))
	draw_circle(p + Vector2(0, 8), 11.0, Color("f7cfae", sin(g * PI)))

# ------------------------------------------------------------------ verder

func _verder() -> void:
	if _bezig: return
	if hoe == "zetten" and af:
		_bezig = true
		_weg.hide()
		await _enzo.zeg("dinsdagnacht_twee")
		if not is_inside_tree(): return
	_leg_weg()
func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({"af": af})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"nachten": hoe, "waar": waar, "af": af, "speld": _speld, "spelden": _spelden.keys(), "bezig": _bezig}
func vlakken() -> Dictionary:
	var uit := {}
	if hoe == "zetten":
		for wie: String in waar: uit["pop:" + wie] = Rect2(_pop_vlak(wie).get_center() - Vector2(8, 8), Vector2(16, 16))
		for n in 3: uit["nacht:%d" % n] = _nacht(n)
	else:
		uit["speld"] = Rect2(_speld_plek() + Vector2(-4, -30), Vector2(20, 20))
		uit["dinsdag:links"] = Rect2(_vak(4).position + Vector2(6, 4), Vector2(12, 20))
		uit["dinsdag:rechts"] = Rect2(Vector2(_vak(4).end.x - 18.0, _vak(4).position.y + 4.0), Vector2(12, 20))
	return uit
