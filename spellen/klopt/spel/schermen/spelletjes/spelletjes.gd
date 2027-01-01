# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De spelletjes van Klopt: een prikbord met vier kaartjes, met een rode draad ertussen, zoals een onderzoeker dat heeft.
##   Hoofd.nu.ga("spelletjes")                                het prikbord
##   Hoofd.nu.vraag("spelletjes", {"spel": "machine"})        een spelletje, als blad over het prikbord heen: dan brengt de terugknop van de telefoon je weer hier
const Vel := preload("res://spelletjes/vel.gd")
const Figuur := preload("res://spelletjes/figuur/figuur.gd")
const Loper := preload("res://spelletjes/sporen/loper.gd")
const SPELLEN := [["machine", "De machine van Bever"], ["dader", "De tekening van de dader"], ["alibi", "Alibi"], ["sporen", "Valse sporen"]]
var spel: Scherm
var _terug := Button.new()
var _kaarten: Array = []
var _fig: Node2D
var _loper := Loper.new()                  ## op het kaartje van de sporen: wat een getuige daar laatst van maakte, of een eend met berenpoten
var _t := 0.0
var _open := false
var _dicht_tot := 0.0                      ## wie in een spelletje twee keer vlug op de pijl tikt, wil hierheen en niet naar het beginscherm

static func is_er(id: String) -> bool: return ResourceLoader.exists("res://spelletjes/%s/%s.gd" % [id, id])

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if g.get("spel", "") != "":
		_speel(str(g["spel"]), g)
		return
	_terug.name = "terug"
	_terug.theme_type_variation = "Rond"
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.size = Vector2(48, 46)
	_terug.pressed.connect(func() -> void: if Hoofd.nu != null and _t > _dicht_tot: Hoofd.nu.naar_titel())
	_terug.draw.connect(func() -> void:
		var c := _terug.size * 0.5
		_terug.draw_polyline(PackedVector2Array([c + Vector2(4, -9), c + Vector2(-6, 0), c + Vector2(4, 9)]), Stijl.RAND, 4.0))
	add_child(_terug)
	for q: Array in SPELLEN:
		if not is_er(q[0]): continue
		var b := Button.new()
		b.name = "spel_" + str(q[0])
		b.focus_mode = Control.FOCUS_NONE
		for w: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(w, StyleBoxEmpty.new())
		b.draw.connect(_teken_kaart.bind(b, q))
		b.button_down.connect(b.queue_redraw)
		b.button_up.connect(b.queue_redraw)
		b.pressed.connect(_kies.bind(str(q[0])))
		add_child(b)
		_kaarten.append(b)
	var rij: Variant = Staat.instelling("spelletjes", {})
	_fig = Figuur.new()
	var ooit: Array = rij.get("figuren", []) if rij is Dictionary else []
	_fig.keus = ooit[-1] if not ooit.is_empty() and ooit[-1] is Dictionary and ooit[-1].has("lijf") else {"lijf": "peer", "kleur": "groen", "oren": "geen", "neus": "kers", "hoed": "pan", "staart": "streep", "loop": "waggel"}
	_fig.loopt = true
	resized.connect(_leg)
	if Hoofd.nu != null: Hoofd.nu.randen_veranderd.connect(_leg)
	for b: Button in _kaarten: if b.name == "spel_dader": b.add_child(_fig)
	_kies_loper()
	for b: Button in _kaarten: if b.name == "spel_sporen": b.add_child(_loper)
	_leg()

func _kies_loper() -> void:
	var rij: Variant = Staat.instelling("spelletjes", {})
	var ooit: Array = rij.get("sporen", []) if rij is Dictionary else []
	var k: Array = ooit[-1] if not ooit.is_empty() and ooit[-1] is Array and ooit[-1].size() > 4 and Loper.LIJF.has(ooit[-1][0]) else ["eend", "beer", 1, "", 0]
	_loper.wie = k[0]
	_loper.poot = k[1]
	_loper.lang = int(k[2])
	_loper.hoe = k[3]
	_loper.staart = int(k[4])
	_loper.loopt = true

func _kies(id: String) -> void:
	if _open: return
	_open = true
	Geluid.speel("papier", -3.0)
	if Hoofd.nu == null:
		_speel(id, {})
		return
	hide()
	await Hoofd.nu.vraag("spelletjes", {"spel": id})
	_open = false
	if not is_inside_tree(): return
	show()
	_dicht_tot = _t + 0.5
	_kies_loper()                                                          # wie je net maakte loopt nu op het kaartje
	var rij: Variant = Staat.instelling("spelletjes", {})
	var ooit: Array = rij.get("figuren", []) if rij is Dictionary else []
	if not ooit.is_empty() and ooit[-1] is Dictionary and ooit[-1].has("lijf"): _fig.keus = ooit[-1]

func _leg() -> void:
	var v := veilig()
	_terug.position = v.position + Vector2(6, 6)
	var breed := minf(v.size.x - 28.0, 560.0)
	var b := (breed - 16.0) * 0.5
	var hoog := minf((v.size.y - 84.0) * 0.5 - 12.0, b * 1.32)
	var y0 := v.position.y + 70.0 + maxf(0.0, (v.size.y - 84.0 - 2.0 * hoog - 16.0) * 0.4)
	for i in _kaarten.size():
		var k: Button = _kaarten[i]
		k.size = Vector2(b, hoog)
		k.position = Vector2(v.position.x + (v.size.x - breed) * 0.5 + (i % 2) * (b + 16.0), y0 + (i / 2) * (hoog + 18.0) + [0.0, 9.0, 4.0, -3.0][i % 4])
		k.pivot_offset = k.size * 0.5
		k.rotation = [-0.018, 0.022, 0.016, -0.02][i % 4]
	_fig.scale = Vector2(1, 1) * maxf(1.3, b / 92.0)
	_fig.position = Vector2(b * 0.47, hoog - 62.0)
	_loper.scale = _fig.scale
	_loper.position = Vector2(b * 0.58, hoog - 74.0)
	queue_redraw()

func _process(dt: float) -> void:
	_t += dt
	_loper.gang = _t * 1.5
	if spel == null and visible: for k: Button in _kaarten: k.queue_redraw()

func _draw() -> void:
	if spel != null: return
	draw_rect(Rect2(Vector2.ZERO, size), Color("c99b6b"))
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in int(size.x * size.y / 260.0): draw_rect(Rect2(Vector2(r.randf() * size.x, r.randf() * size.y).round(), Vector2(r.randi_range(1, 3), 2)), [Color("b5834f"), Color("dcb385"), Color("a87646")][i % 3])
	for q: Array in [[Rect2(0, 0, size.x, 7), 0], [Rect2(0, size.y - 7, size.x, 7), 0], [Rect2(0, 0, 7, size.y), 0], [Rect2(size.x - 7, 0, 7, size.y), 0]]: draw_rect(q[0], Color("8a5f43"))
	var f := Stijl.KNOP
	var b := f.get_string_size("Spelletjes", HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
	var m := Vector2(size.x * 0.5 + 12.0, veilig().position.y + 33.0)
	draw_style_box(PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 3, 3), Rect2(m.x - b * 0.5 - 20.0, m.y - 22.0, b + 40.0, 44.0))
	draw_string(f, Vector2(m.x - b * 0.5, m.y + 9.0), "Spelletjes", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Stijl.INKT)

func _teken_kaart(k: Button, q: Array) -> void:
	var v := Rect2(Vector2.ZERO, k.size)
	if k.is_pressed(): v = v.grow(-3.0)
	k.draw_rect(Rect2(v.position + Vector2(3, 5), v.size), Color(0.3, 0.16, 0.1, 0.35))
	k.draw_rect(v, Color("6b5876"))
	k.draw_rect(v.grow(-2.0), Color("fffaf0"))
	var foto := Rect2(v.position + Vector2(8, 8), Vector2(v.size.x - 16.0, v.size.y - 60.0))
	k.draw_rect(foto, {"machine": Color("a9bab0"), "dader": Color("cfe3ee"), "alibi": Color("f0d3a8"), "sporen": Color("eef4fb")}[q[0]])
	var c := Vector2(foto.get_center().x, foto.end.y)
	var m := maxf(1.0, floorf(foto.size.x / 112.0 * 3.0) / 3.0)
	match str(q[0]):
		"machine":
			k.draw_rect(Rect2(foto.position.x, foto.end.y - 16.0, foto.size.x, 16.0), Color("d9a86e"))
			var g := Vector2(m, m) * minf(1.0, (foto.size.y - 20.0) / (108.0 * m))
			Vel.teken(k, "machine/beeld", "trechter/op", c + Vector2(0, -12.0 - 69.0 * g.y), g)
			Vel.teken(k, "machine/beeld", "kist", c + Vector2(0, -12), g)
			Vel.teken(k, "machine/beeld", "naalden/in", c + Vector2(-25, -50) * g + Vector2(0, -12), g)
			Vel.teken(k, "machine/beeld", "wiel#%d" % (int(_t * 9.0) % 24), c + Vector2(27, -35) * g + Vector2(0, -12), g)
		"dader": k.draw_rect(Rect2(foto.position.x, foto.end.y - 14.0, foto.size.x, 14.0), Color("bdb2c6"))
		"alibi":
			k.draw_rect(Rect2(foto.position.x, foto.end.y - 26.0, foto.size.x, 26.0), Color("dfb887"))
			for z: Array in [[-1.0, Color(0.55, 0.78, 1.0, 0.75)], [1.0, Color(1.0, 0.66, 0.72, 0.75)]]:
				var p := Platen.dier("geit", "loopA" if int(_t * 4.0) % 2 == 0 else "loopB", 0 if z[0] < 0.0 else 3, "cafe")
				var s := m * 1.35
				k.draw_texture_rect(p.tex, Rect2(c + Vector2(z[0] * (12.0 + 12.0 * sin(_t * 1.3)) * m, -16.0) + p.schuif * s, p.maat() * s), false, z[1])
		"sporen":
			k.draw_rect(Rect2(foto.position.x, foto.position.y, foto.size.x, foto.size.y * 0.42), Color("cfe0f2"))      # lucht, en daaronder sneeuw
			var stap := 21.0 * m
			for i in 7:                                          # de afdrukken blijven achter hem liggen
				var x: float = _loper.position.x - (i + fmod(_loper.gang, 1.0)) * stap
				if x > foto.position.x + 9.0 * m and x < foto.end.x - 9.0 * m: Vel.teken(k, "figuur/beeld", "spoor/%s#4" % _loper.poot, Vector2(x, _loper.position.y + (5.0 if (i + int(_loper.gang)) % 2 else -2.0) * m), Vector2(m, m))
	var f := Stijl.KNOP
	var regels: Array = [str(q[1])]
	if f.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > v.size.x - 14.0:
		var w := str(q[1]).split(" ")
		var n := w.size() - 2 if w.size() > 3 else 1
		regels = [" ".join(w.slice(0, n)), " ".join(w.slice(n))]
	for i in regels.size(): k.draw_string(f, Vector2(v.get_center().x - f.get_string_size(regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x * 0.5, v.end.y - (30.0 if regels.size() > 1 else 20.0) + i * 20.0), regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stijl.INKT)
	k.draw_circle(Vector2(v.get_center().x + 2.0, v.position.y + 6.0), 7.0, Color(0.3, 0.16, 0.1, 0.35))
	k.draw_circle(Vector2(v.get_center().x, v.position.y + 3.0), 7.0, Color("d9625c"))
	k.draw_circle(Vector2(v.get_center().x - 2.0, v.position.y + 1.0), 2.4, Color("ffd9d2"))

func _speel(id: String, g: Dictionary) -> void:
	for k: Node in get_children(): k.queue_free()
	_kaarten.clear()
	spel = (load("res://spelletjes/%s/%s.gd" % [id, id]) as GDScript).new()
	spel.name = id
	add_child(spel)
	spel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spel.klaar.connect(func(u: Dictionary) -> void: klaar.emit(u))
	spel.begin(g)
	queue_redraw()

func terug() -> bool: return spel.terug() if spel != null else false
func stand() -> Dictionary: return spel.stand() if spel != null else {"spel": ""}
func vlakken() -> Dictionary: return spel.vlakken() if spel != null else {}
