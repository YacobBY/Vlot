# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het menuutje van de spelletjes: grote plaatjes die zelf bewegen, zonder woorden. Een spelletje gaat hier bovenop open; het huisje erin brengt je terug.
##   Hoofd.nu.ga("spelletjes")                          het menuutje
##   Hoofd.nu.ga("spelletjes", {"spel": "waslijn"})     meteen dat spelletje
## Een nieuw spelletje: een map in res://spelletjes/ met <naam>.gd erin, de naam in SPELLEN, en een plaatje in _teken_tegel().
const Beeld := preload("res://spelletjes/gemeen/beeld.gd")
const SPELLEN := ["stapstenen", "waslijn", "plakspoor", "put", "aftellen"]
const KNOP := 54.0

var spel: Control
var _naam := ""
var _t := 0.0
var _in := ""                              ## de tegel die nu ingedrukt is
var _rand := PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(6, 6), 3)
var _tuin: Texture2D
var _er: Array = []                        ## de spelletjes die er echt zijn

func begin(g: Dictionary) -> void:
	mouse_filter = MOUSE_FILTER_STOP
	_er = SPELLEN.filter(func(n: String) -> bool: return ResourceLoader.exists("res://spelletjes/%s/%s.gd" % [n, n]))
	if ResourceLoader.exists("res://spelletjes/beeld/tuin.png"): _tuin = load("res://spelletjes/beeld/tuin.png")
	Geluid.sfeer("water")
	if g.get("spel", "") in _er: open(g["spel"])

func open(naam: String) -> void:
	if spel != null: return
	_naam = naam
	spel = (load("res://spelletjes/%s/%s.gd" % [naam, naam]) as GDScript).new()
	spel.connect("klaar", dicht)
	add_child(spel)

func dicht() -> void:
	if spel == null: return
	spel.queue_free()
	spel = null
	_naam = ""
	Geluid.zwijg()
	Geluid.sfeer("water")

func terug() -> bool:
	if spel == null: return false
	dicht()
	return true

func _huisje() -> Rect2:
	var v := veilig()
	return Rect2(v.position + Vector2(6, 6), Vector2(KNOP, KNOP))

## De tegels: twee naast elkaar, zo groot als het scherm toelaat.
func tegels() -> Dictionary:
	var v := veilig()
	var uit := {}
	var boven := KNOP + 18.0
	var rijen := ceili(_er.size() / 2.0)
	var m := minf((v.size.x - 36.0) / 2.0, (v.size.y - boven - 12.0) / maxf(1.0, rijen) - 12.0)
	var hoog := minf(m * 1.42, (v.size.y - boven - 12.0) / maxf(1.0, rijen) - 12.0)
	var b := m * 2.0 + 12.0
	var y0 := v.position.y + boven + maxf(0.0, (v.size.y - boven - rijen * (hoog + 12.0)) * 0.4)
	for i in _er.size():
		var los := i == _er.size() - 1 and i % 2 == 0          # een losse laatste staat in het midden
		uit[_er[i]] = Rect2(v.position.x + (v.size.x - b) * 0.5 + ((m + 12.0) * 0.5 if los else (i % 2) * (m + 12.0)), y0 + (i / 2) * (hoog + 12.0), m, hoog)
	return uit

func _gui_input(e: InputEvent) -> void:
	if spel != null or e.device == InputEvent.DEVICE_ID_EMULATION: return
	var raak: bool = e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
	if not raak: return
	if e.pressed:
		_in = ""
		if _huisje().grow(4.0).has_point(e.position): _in = "huis"
		for n: String in tegels(): if tegels()[n].has_point(e.position): _in = n
		if _in != "": Geluid.speel("klik", -4.0)
		return
	var was := _in
	_in = ""
	if was == "huis" and _huisje().grow(12.0).has_point(e.position): Hoofd.nu.naar_titel()
	elif was != "" and was != "huis" and tegels()[was].grow(8.0).has_point(e.position):
		Geluid.speel("kies")
		open(was)

func _process(dt: float) -> void:
	_t += dt
	if spel == null: queue_redraw()

func _heel(f: float, rond := 0) -> float:
	var s := maxf(0.01, get_viewport().get_screen_transform().get_scale().x)
	return maxf(1.0, ceilf(f * s - 0.02) if rond > 0 else roundf(f * s)) / s

func _draw() -> void:
	if spel != null: return
	if _tuin != null:
		var f := _heel(maxf(size.x / 450.0, size.y / 600.0), 1)
		draw_texture_rect(_tuin, Rect2((size.x - 450.0 * f) * 0.5, 0, 450.0 * f, 600.0 * f), false)
	else: draw_rect(Rect2(Vector2.ZERO, size), Color("abd48c"))
	var h := _huisje()
	if _in == "huis": h.position.y += 3.0
	_rand.draw(get_canvas_item(), h)
	_zet(Beeld.ding("knop/huis"), h.get_center() + Vector2(0, -2), _heel(4.0 / 3.0))
	var vakken := tegels()
	for n: String in vakken:
		var v: Rect2 = vakken[n]
		if _in == n: v.position.y += 4.0
		_rand.draw(get_canvas_item(), v)
		_teken_tegel(n, v.grow(-7.0).grow_side(SIDE_BOTTOM, -4.0))

func _zet(p: Beeld.Plaat, waar: Vector2, f: float, vak := Rect2()) -> void:
	if p == null: return
	var r := Rect2(waar + p.schuif * f, p.vak.size * f)
	var bron := p.vak
	if vak.size != Vector2.ZERO:                       # alleen wat binnen de tegel valt
		var snij := r.intersection(vak)
		if snij.size.x <= 0.0 or snij.size.y <= 0.0: return
		bron = Rect2(p.vak.position + (snij.position - r.position) / f, snij.size / f)
		r = snij
	draw_texture_rect_region(p.tex, r, bron)

## Een uitsnede van een plek als achtergrond van een tegel. `mid` = het midden ervan, in kunstpixels van het beeld. Geeft waar (0, 0) van dat beeld ligt.
func _achter(beeld: Texture2D, v: Rect2, mid: Vector2, f: float) -> Vector2:
	if beeld == null: return v.position
	var m := v.size / f
	var hoek := (mid - m * 0.5).clamp(Vector2.ZERO, (beeld.get_size() - m).max(Vector2.ZERO)).round()
	draw_texture_rect_region(beeld, v, Rect2(hoek, m))
	return v.position - hoek * f

func _teken_tegel(n: String, v: Rect2) -> void:
	var f := _heel(4.0 / 3.0 * maxf(1.0, v.size.x / 170.0))
	var om := fmod(_t, 0.4) < 0.2
	match n:
		"stapstenen":
			var o := _achter(Beeld.achter("beekweg"), v, Vector2(150, 226), f)
			_zet(Beeld.plek("beekweg", "water_beweegt#%d" % (int(_t * 2.4) % 4)), o + Vector2(135, 96) * f, f, v)
			for i in 3: _zet(Beeld.plek("beekweg", "steen%d#0" % (i + 2)), o + Vector2(128 + i * 23, 240 - i * 13) * f, f, v)
			var g := fmod(_t * 0.9, 4.0)
			var i := mini(int(g), 2)
			var s := clampf(fmod(g, 1.0) * 1.6, 0.0, 1.0) if g < 3.0 else 1.0
			var van := Vector2(104 + i * 23, 246 - i * 13)
			_zet(Beeld.dier("krul", "juichA" if s < 1.0 else "blijA", 0), o + (van.lerp(van + Vector2(23, -13), s) - Vector2(0, sin(s * PI) * 15.0)) * f, f, v)
		"waslijn":
			var o := _achter(Beeld.achter("geitwei"), v, Vector2(104, 132), f)
			var laag := v.size.y < 190.0                       # een lage tegel: Geit een maatje kleiner, anders staat ze voor de was
			for i in 12: draw_line(Vector2(v.position.x, v.position.y + v.size.y * (0.12 if laag else 0.2)) + Vector2(v.size.x * i / 12.0, sin(i / 12.0 * PI) * 9.0), Vector2(v.position.x, v.position.y + v.size.y * (0.12 if laag else 0.2)) + Vector2(v.size.x * (i + 1) / 12.0, sin((i + 1) / 12.0 * PI) * 9.0), Color("7a5b45"), 2.0 * f)
			for i in 2:
				var q := Vector2(v.position.x + v.size.x * (0.27 + 0.46 * i), v.position.y + v.size.y * (0.12 if laag else 0.2) + 8.0)
				var d := sin(_t * 3.0 + i) * 0.13
				draw_set_transform(q, d)
				var p := Beeld.ding(["sok", "rok"][i])
				draw_texture_rect_region(p.tex, Rect2(Vector2(-16, -2) * f * 1.4, p.vak.size * f * 1.4), p.vak)
				for k: float in [-1.0, 1.0]:
					var oog := Beeld.ding("oog")
					draw_texture_rect_region(oog.tex, Rect2((Vector2(k * 4.4 - (2.0 if i == 0 else 0.0), 12 - i * -3) + oog.schuif * 0.7) * f * 1.4, oog.vak.size * f), oog.vak)
					draw_rect(Rect2((Vector2(k * 4.4 - (2.0 if i == 0 else 0.0) - 0.8, 11.5 - i * -3)) * f * 1.4, Vector2.ONE * 3.0 * f), Color("4b3f52"))
				draw_set_transform(Vector2.ZERO)
			_zet(Beeld.dier("geit", "kauwtA" if fmod(_t, 0.8) < 0.4 else "kauwtB", 3), Vector2(v.get_center().x + 6.0 * f, v.end.y - (1.0 if laag else 8.0) * f), _heel(f * 0.75) if laag else f, v)
			if o == Vector2.INF: return
		"plakspoor":
			_achter(_tuin, v, Vector2(150, 250), f)
			var g := fmod(_t * 0.16, 1.0)
			var plek := func(u: float) -> Vector2: return v.position + Vector2(v.size.x * (0.5 + 0.3 * sin(u * TAU)), v.size.y * (0.5 + 0.28 * sin(u * TAU * 2.0)))
			for i in 60: draw_rect(Rect2(plek.call(g - i * 0.0085) + Vector2(-5, -3) * f, Vector2(10, 6) * f), Color(0.9, 0.97, 1.0, 0.5 - i * 0.008))
			var wie: Array = [["maan", 0.36], ["muts", 0.24], ["muis", 0.12]]
			for w: Array in wie:
				if w[0] == "muis": _zet(Beeld.dier("muis", "juichA" if om else "juichB", 0), plek.call(g - w[1]) + Vector2(0, 14) * f, f, v)
				else: _zet(Beeld.ding(w[0]), plek.call(g - w[1]), f, v)
			var r: Vector2 = plek.call(g + 0.01) - plek.call(g)
			_zet(Beeld.dier("krul", ["loopA", "loopM", "loopB", "loopM"][int(_t * 7.0) % 4], 0 if r.x >= 0.0 and r.y >= 0.0 else 1 if r.x >= 0.0 else 2 if r.y < 0.0 else 3), plek.call(g) + Vector2(0, 12) * f, f, v)
		"aftellen":
			var o := _achter(Beeld.achter("beekweg"), v, Vector2(140, 246), f)
			var g := fmod(_t * 0.45, 1.0)
			var wie: String = ["eend", "kat", "haas"][int(_t * 0.45) % 3]
			for i in 3: if i != int(_t * 0.45) % 3: _zet(Beeld.dier(["eend", "kat", "haas"][i], "blijA" if om else "blijB", 0), Vector2(v.position.x + v.size.x * (0.2 + 0.3 * i), v.end.y - 6.0 * f), f, v)
			var q := o + Vector2(150, 232) * f
			if g < 0.45: _zet(Beeld.dier(wie, "juichA" if om else "juichB", 0), Vector2(v.get_center().x, v.end.y - 20.0 * f).lerp(q, g / 0.45) - Vector2(0, sin(g / 0.45 * PI) * 34.0 * f), f, v)
			else:
				var u := (g - 0.45) / 0.55
				for i in 11:
					var h := PI + PI * i / 10.0
					var d := q + Vector2(cos(h) * 30.0 * u, sin(h) * 40.0 * u + 46.0 * u * u) * f
					if v.has_point(d) and u < 0.8: draw_rect(Rect2(d, Vector2.ONE * f * 3.0), Color("e2f6f4"))
				var p := Beeld.dier(wie, "juichA" if om else "juichB", 0)
				var hoog := floorf(p.vak.size.y * 0.62)
				draw_texture_rect_region(p.tex, Rect2(q + Vector2(p.schuif.x, -hoog) * f, Vector2(p.vak.size.x, hoog) * f), Rect2(p.vak.position, Vector2(p.vak.size.x, hoog)))
		"put":
			_achter(Beeld.achter("beekweg"), v, Vector2(190, 300), f)
			var k := fmod(_t, 5.0)
			_zet(Beeld.plek("beekweg", "put#%d" % (0 if k < 2.6 else 1 if k < 2.9 or k > 4.6 else 2)), Vector2(v.get_center().x + 2.0 * f, v.end.y - 20.0 * f), _heel(f * 1.25), v)

func vlakken() -> Dictionary:
	if spel != null: return spel.vlakken()
	var u := {"terug": _huisje()}
	u.merge(tegels())
	return u
func stand() -> Dictionary: return {"spel": _naam}.merged(spel.stand() if spel != null else {})
