# SPDX-License-Identifier: GPL-3.0-or-later
class_name Vel
extends Control
## Een vel papier om te lezen: een verklaring met genummerde zinnen, een brief, of een wet op een bord. Het kind leest in zijn eigen tempo, en doet dan zelf de volgende stap.
##   var v := Vel.maak({"titel": "De verklaring van Geit", "wie": "geit", "zinnen": [{"t": "..."}], "knop": "Stap in haar verhaal"})
##   boven.add_child(v)     await v.gelezen     v.weg("links")
## Velden: titel, kop (rechts boven, zoals bij een brief), zinnen (elk {"t", "inkt"}), regels (zonder nummer), slot, knop, wie, soort ("vel", "bord", "gedicht" of "getypt": van de machine in zaak 2),
## veeg (er stond een nummer, en dat is uitgeveegd), vlek ("meel", "wol", "zaagsel", "stempel": wat de schrijver erop achterliet), leeg (zoveel eenheden wit onder de tekst).
signal gelezen()

const INKT := {"": "3d3245", "blauw": "2b62a3", "groen": "2f7a49", "rood": "a8433a", "bruin": "6b4630", "typ": "2b2733"}
const PX := PixelVak.PX
var gegevens := {}
var _papier := Control.new()
var _rol := ScrollContainer.new()
var _vouw := 0.0                          ## zo hoog ligt de vouw in het papier
var _kolom := VBoxContainer.new()
var _knop := Button.new()
var _foto := PratendPortret.new()
var _rand: PackedFloat32Array = []
var _maat := 18

static func maak(g: Dictionary) -> Vel:
	var v := Vel.new()
	v.gegevens = g
	return v

func _ready() -> void:
	name = "vel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var toeval := RandomNumberGenerator.new()
	toeval.seed = hash(str(gegevens.get("titel", "")))
	for i in 900: _rand.append(toeval.randf())
	_papier.draw.connect(_teken)
	_papier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_papier)
	_rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rol.scroll_deadzone = 6
	_papier.add_child(_rol)
	_kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kolom.add_theme_constant_override("separation", 7)
	_rol.add_child(_kolom)
	_knop.name = "verder"
	_knop.text = str(gegevens.get("knop", "In het dossier"))
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.pressed.connect(func() -> void:
		Geluid.speel("blad")
		gelezen.emit())
	_papier.add_child(_knop)
	if gegevens.has("wie"):
		_foto.zet(str(gegevens["wie"]), str(gegevens.get("gevoel", "neutraal")))
		_papier.add_child(_foto)
	_pas()
	resized.connect(_pas)
	_kom()

## De grootste letter waarbij alles op het vel past; past het ook klein niet, dan schuif je.
func _pas() -> void:
	for m in range(24 if size.x > 460.0 else 21, 15, -1):
		_maat = m
		_bouw()
		if _leg(): break

func _bord() -> bool: return gegevens.get("soort", "") == "bord"
func _getypt() -> bool: return gegevens.get("soort", "") == "getypt"
func _kaartje() -> bool: return gegevens.get("soort", "") == "kaartje"

func _bouw() -> void:
	for k in _kolom.get_children(): _kolom.remove_child(k); k.free()
	if gegevens.has("titel"): _regel(str(gegevens["titel"]), _maat + 4, true, "")
	if gegevens.has("kop"):
		var l := _regel(str(gegevens["kop"]), _maat, false, "bruin")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for r: Variant in gegevens.get("regels", []): _regel(str(r), _maat, false, "" if gegevens.get("soort", "") != "gedicht" else "blauw")
	var nr := int(gegevens.get("vanaf", 1)) - 1               # op de achterkant telt het door
	for z: Dictionary in gegevens.get("zinnen", []):
		nr += 1
		var rij := HBoxContainer.new()
		rij.add_theme_constant_override("separation", 6)
		var n := Label.new()
		n.text = (("Stap %d" if not _getypt() else "Stap %d:") if gegevens.get("stappen", false) else "%d.") % nr
		n.custom_minimum_size.x = _nummer()
		n.add_theme_font_size_override("font_size", _maat)
		n.add_theme_color_override("font_color", Color("a5845c") if not _getypt() else Color("2b2733"))
		if _getypt(): n.add_theme_font_override("font", Stijl.TYP)
		n.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		rij.add_child(n)
		var l := _label(str(z["t"]), _maat, false, str(z.get("inkt", "")))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rij.add_child(l)
		_kolom.add_child(rij)
	if gegevens.has("slot"): _regel(str(gegevens["slot"]), _maat, false, "bruin")
	if gegevens.has("krijt"): _regel(str(gegevens["krijt"]), _maat + 5, false, "").add_theme_color_override("font_color", Color("f2efe6", 0.72))      # met krijt, bijna weggeregend
	if gegevens.has("ps"): _regel(str(gegevens["ps"]), _maat, false, "blauw")

## Zo breed is de kolom met "1." of "Stap 1".
func _nummer() -> float: return _maat * ((3.1 if not _getypt() else 4.0) if gegevens.get("stappen", false) else 1.1)

func _label(t: String, maat: int, vet: bool, inkt: String) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", maat)
	if vet: l.add_theme_font_override("font", Stijl.LEES_VET)
	if _getypt():
		l.add_theme_font_override("font", Stijl.TYP)
		inkt = "typ"
	l.add_theme_color_override("font_color", Color(INKT.get(inkt, INKT[""])) if not _bord() else Color("fff4dc") if gegevens.get("kleur", "") == "blauw" else Color("4a2418"))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
func _regel(t: String, maat: int, vet: bool, inkt: String) -> Label:
	var l := _label(t, maat, vet, inkt)
	if _bord() or _kaartje(): l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kolom.add_child(l)
	return l

func _leg() -> bool:
	var r := Hoofd.randen
	var b := minf(size.x - 28.0, 460.0)
	var binnen := b - 48.0
	var hoog := 0.0                                          # een Label weet zijn hoogte pas een beeld later: dus zelf uitrekenen
	var grenzen: Array[float] = []                           # tussen twee regels in: daar mag de vouw liggen
	for k: Control in _kolom.get_children():
		var l: Label = k if k is Label else k.get_child(1)
		var br := binnen - (0.0 if k is Label else _nummer() + 6.0)
		if gegevens.has("wie") and k.get_index() == 0: br -= 66.0
		if gegevens.get("veeg", false) and k.get_index() == 0: br -= 68.0      # naast de veeg, en niet erdoorheen
		l.custom_minimum_size = Vector2(br + 3.0, 0)             # een haartje ruimer meten: een zin die precies past telde anders voor twee regels
		l.size = Vector2(br + 3.0, 0)
		var h := l.get_line_count() * (l.get_line_height() + l.get_theme_constant("line_spacing")) as float
		if gegevens.has("wie") and k.get_index() == 0: h = maxf(h, 66.0)
		l.custom_minimum_size = Vector2(br + 3.0, h)
		if gegevens.has("wie") and k.get_index() == 0:
			l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if gegevens.get("veeg", false) and k.get_index() == 0: l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		hoog += h + 7.0
		grenzen.append(22.0 + hoog - 3.5)
	hoog += float(gegevens.get("leeg", 0.0))
	var meest := size.y - r[1] - r[3] - 24.0
	var h := minf(hoog + 44.0 + 74.0, meest)
	_papier.size = Vector2(b, h)
	_vouw = h * 0.5                                           # de vouw liep dwars door een regel heen (het dienstboek): hij ligt nu tussen twee regels, zo dicht bij het midden als kan
	for g in grenzen: if g < h - 84.0 and (absf(g - h * 0.5) < absf(_vouw - h * 0.5) or _vouw == h * 0.5): _vouw = g
	_papier.position = Vector2((size.x - b) * 0.5, r[1] + 12.0 + (meest - h) * 0.42)
	_papier.pivot_offset = _papier.size * 0.5
	_rol.position = Vector2(24, 22)
	_rol.size = Vector2(binnen + 4.0, h - 22.0 - 78.0)
	for f in range(22, 15, -1):                               # een lange vraag op de knop past ook
		_knop.add_theme_font_size_override("font_size", f)
		_knop.reset_size()
		if _knop.get_combined_minimum_size().x <= b - 36.0: break
	_knop.size = Vector2(maxf(_knop.size.x, 190.0), 50)
	_knop.position = Vector2((b - _knop.size.x) * 0.5, h - 68.0)
	_foto.position = Vector2(b - 24.0 - 66.0, 14)
	_foto.scale = Vector2(0.74, 0.74)
	_foto.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	_papier.queue_redraw()
	queue_redraw()
	return hoog + 44.0 + 74.0 <= meest

func _kom() -> void:
	Geluid.speel("papier")
	if Hoofd.rust: return
	modulate.a = 0.0
	var naar := _papier.position
	_papier.position = naar + Vector2(0, size.y * 0.7)
	_papier.rotation = 0.07
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate:a", 1.0, 0.18)
	t.tween_property(_papier, "position", naar, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_papier, "rotation", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

## Weg met het vel: "links" = over de plek heen (daar schuift zo zijn versie in beeld), "map" = in het dossier, linksboven.
func weg(hoe := "map") -> void:
	_knop.disabled = true
	if not Hoofd.rust and is_inside_tree():
		var t := create_tween().set_parallel()
		if hoe == "links":
			t.tween_property(_papier, "position:x", -_papier.size.x - 40.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			t.tween_property(_papier, "rotation", -0.1, 0.42)
		else:
			t.tween_property(_papier, "position", Vector2(34, 34 + Hoofd.randen[1]) - _papier.size * 0.5, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			t.tween_property(_papier, "scale", Vector2(0.06, 0.06), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(self, "_dof", 0.0, 0.3)
		await t.finished
	queue_free()

var _dof := 0.5:
	set(w):
		_dof = w
		queue_redraw()
func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.2, _dof))

## Het papier zelf: rafels aan alle kanten, een vouw, een theekring, en een paperclip bij de foto.
func _teken() -> void:
	var m := _papier.size
	if _getypt():
		_teken_getypt(m)
		return
	if _kaartje():
		_teken_kaartje(m)
		return
	var blauw: bool = gegevens.get("kleur", "") == "blauw"
	var papier := Color("fbefd2") if not _bord() else Color("3f6490") if blauw else Color("d9965a")
	var rand := Color("8a6a48") if not _bord() else Color("22344f") if blauw else Color("7a3f26")
	_papier.draw_rect(Rect2(Vector2(6, 8), m), Color(0.1, 0.06, 0.1, 0.30))
	var n := int(m.y / PX)
	for i in n:
		var l := 0.0
		var r := 0.0
		if not _bord():
			l = floorf(lerpf(_rand[(i / 7) % 900], _rand[(i / 7 + 1) % 900], (i % 7) / 7.0) * 4.0 + _rand[i % 900]) * PX
			r = floorf(lerpf(_rand[(i / 9 + 300) % 900], _rand[(i / 9 + 301) % 900], (i % 9) / 9.0) * 4.0 + _rand[(i + 450) % 900]) * PX
		elif i < 4 or i >= n - 4: l = (4 - mini(i, n - 1 - i)) * PX; r = l
		_papier.draw_rect(Rect2(l, i * PX, m.x - l - r, PX + 0.4), rand)
		if i > 0 and i < n - 1: _papier.draw_rect(Rect2(l + PX, i * PX, m.x - l - r - 2.0 * PX, PX + 0.4), Color("fffaf0") if i == 1 else papier)
	if _bord():
		for q: Vector2 in [Vector2(12, 12), Vector2(m.x - 16, 12), Vector2(12, m.y - 16), Vector2(m.x - 16, m.y - 16)]:
			_papier.draw_rect(Rect2(q, Vector2(6, 6)), Color("7a3f26"))
			_papier.draw_rect(Rect2(q, Vector2(3, 3)), Color("ffd9a0"))
		_papier.draw_rect(Rect2(9, 9, m.x - 18, m.y - 18), Color("b87443") if not blauw else Color("cfd8e6"), false, PX)
		return
	_papier.draw_rect(Rect2(6, _vouw - PX, m.x - 12, PX), Color("e6d2a4"))
	_papier.draw_rect(Rect2(6, _vouw, m.x - 12, PX), Color("fffaee"))
	if gegevens.has("vlek"): _vlek(str(gegevens["vlek"]), m)
	else: _papier.draw_arc(Vector2(m.x * 0.80, m.y * 0.80), 30.0, 0.3, 5.6, 30, Color("d9b882", 0.45), 3.0)
	if gegevens.has("wie"):
		var f := Rect2(_foto.position - Vector2(3, 3), Vector2(PratendPortret.BREED, PratendPortret.HOOG) * 0.74 + Vector2(6, 2))
		_papier.draw_rect(Rect2(f.position + Vector2(2, 3), f.size), Color(0.2, 0.1, 0.1, 0.22))
		_papier.draw_rect(f, Color("fffdf6"))
		_papier.draw_rect(f.grow(-4.0), Color("bcd6dd"))
		_papier.draw_arc(f.position + Vector2(12, 1), 5.0, PI, TAU, 8, Color("7d8699"), 2.0)
		_papier.draw_line(f.position + Vector2(7, 1), f.position + Vector2(7, 15), Color("7d8699"), 2.0)
		_papier.draw_line(f.position + Vector2(17, 1), f.position + Vector2(17, 11), Color("7d8699"), 2.0)

## Een blad van de machine: wit, recht, met gaatjes langs de kant. Rechtsboven stond een nummer, en iemand veegde erover toen de inkt nog nat was.
func _teken_getypt(m: Vector2) -> void:
	_papier.draw_rect(Rect2(Vector2(5, 7), m), Color(0.1, 0.06, 0.1, 0.30))
	_papier.draw_rect(Rect2(Vector2.ZERO, m), Color("8d8798"))
	_papier.draw_rect(Rect2(PX, PX, m.x - 2.0 * PX, m.y - 2.0 * PX), Color("fdfcf5"))
	for i in int(m.y / 34.0): _papier.draw_circle(Vector2(9.0, 20.0 + i * 34.0), 2.6, Color("b9b3c4"))
	if gegevens.get("vlek_hoek", false):                     # een hap uit de hoek, en een vlek die eruitziet als een hoef
		_papier.draw_colored_polygon(PackedVector2Array([Vector2(m.x - 30, 0), Vector2(m.x, 0), Vector2(m.x, 26), Vector2(m.x - 8, 20), Vector2(m.x - 14, 22), Vector2(m.x - 20, 12), Vector2(m.x - 28, 10)]), Color(0.10, 0.09, 0.2, 1.0))
		for k: float in [-7.0, 7.0]: _papier.draw_arc(Vector2(m.x - 52.0 + k, 24.0), 8.0, PI * 0.95, PI * 2.05, 12, Color("3a3550", 0.5), 5.0)
	if not gegevens.get("veeg", false): return
	var c := Vector2(m.x - 74.0, 20.0)
	for i in 15:                                             # de veeg: van links donker naar rechts dun
		var g := i / 15.0
		var h := 20.0 * (1.0 - g * 0.55) + _rand[i] * 5.0
		_papier.draw_rect(Rect2(floorf((c.x + i * 3.8) / PX) * PX, floorf((c.y + _rand[i + 20] * 6.0) / PX) * PX, 4.2, h), Color("3a3550", 0.62 * (1.0 - g) + 0.06))
	_papier.draw_string(Stijl.TYP, c + Vector2(-5.0, 19.0), str(gegevens.get("nummer", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("2b2733", 0.5))

## Wat de schrijver erop achterliet: meelvingers, een draad wol, zaagsel, een stempel van de tram.
func _vlek(wat: String, m: Vector2) -> void:
	match wat:
		"meel":
			for q: Array in [[0.90, 0.30, 11.0], [0.93, 0.345, 9.0], [0.06, 0.80, 11.0], [0.10, 0.84, 10.0], [0.15, 0.825, 8.0], [0.86, 0.92, 9.0]]:
				_papier.draw_circle(Vector2(m.x * q[0], m.y * q[1]), q[2], Color(1, 1, 1, 0.85))
				for k in 3: _papier.draw_arc(Vector2(m.x * q[0], m.y * q[1]), q[2] * (0.3 + k * 0.22), 0.4, 5.2, 14, Color("e8d9b4"), 1.2)
		"wol":
			var l := PackedVector2Array()
			for i in 60: l.append(Vector2(m.x * (0.58 + i * 0.0072), m.y - 84.0 + sin(i * 0.34) * 7.0 + cos(i * 0.9) * 2.0))
			_papier.draw_polyline(l, Color("c98f2e"), 3.2)
			for i in 9: _papier.draw_line(l[i * 6 + 2], l[i * 6 + 4], Color("3f6fa8"), 3.2)
		"zaagsel": for i in 46: _papier.draw_rect(Rect2(floorf(_rand[i] * m.x / PX) * PX, floorf((0.62 + _rand[i + 50] * 0.36) * m.y / PX) * PX, PX * (1.0 + float(i % 2)), PX), Color(["d9a860", "c08a44", "e9c888"][i % 3]))
		"stempel":
			var c := Vector2(m.x * 0.80, m.y - 96.0)
			_papier.draw_set_transform(c, -0.2)
			_papier.draw_arc(Vector2.ZERO, 27.0, 0.0, TAU, 32, Color("3f6fa8", 0.55), 2.6)
			_papier.draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 32, Color("3f6fa8", 0.45), 1.4)
			_papier.draw_string(Stijl.KNOP, Vector2(-17, 5), "TRAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("3f6fa8", 0.65))
			_papier.draw_set_transform(Vector2.ZERO)

## Een tramkaartje: een vierkant stukje karton met gaatjes langs de rand, en wat de eigenaar erop achterliet.
func _teken_kaartje(m: Vector2) -> void:
	_papier.draw_rect(Rect2(Vector2(5, 7), m), Color(0.1, 0.06, 0.1, 0.30))
	_papier.draw_rect(Rect2(Vector2.ZERO, m), Color("8a5a3c"))
	_papier.draw_rect(Rect2(PX, PX, m.x - 2.0 * PX, m.y - 2.0 * PX), Color("f0d9a4"))
	_papier.draw_rect(Rect2(12, 12, m.x - 24, m.y - 24), Color("b9763f"), false, 2.0)
	for i in int(m.x / 18.0): for y: float in [0.0, m.y]: _papier.draw_circle(Vector2(9.0 + i * 18.0, y), 5.0, Color(0.14, 0.12, 0.22))
	match str(gegevens.get("spoor", "")):
		"hap": for q: Array in [[0.0, -14.0, 24.0], [-24.0, -10.0, 17.0], [4.0, 16.0, 18.0]]: _papier.draw_circle(Vector2(m.x + q[0], 30.0 + q[1]), q[2], Color(0.14, 0.12, 0.22))
		"snavel": for i in 7: _papier.draw_line(Vector2(m.x - 86.0 + i * 11.0, m.y - 92.0 + (i % 3) * 5.0), Vector2(m.x - 74.0 + i * 11.0, m.y - 76.0 + (i % 2) * 6.0), Color("8a5a3c"), 2.5)
		"meel": _vlek("meel", m)
		"wol": _vlek("wol", m)
		"stempel":
			_papier.draw_set_transform(Vector2(m.x * 0.5, m.y - 96.0), -0.12)
			_papier.draw_rect(Rect2(-84, -17, 168, 32), Color("b9382e", 0.8), false, 3.0)
			_papier.draw_string(Stijl.KNOP, Vector2(-74, 7), "NIET VAN MIJ", HORIZONTAL_ALIGNMENT_CENTER, 148, 19, Color("b9382e", 0.85))
			_papier.draw_set_transform(Vector2.ZERO)
