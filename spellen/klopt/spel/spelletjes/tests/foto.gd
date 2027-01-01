# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Zet een spelletje klaar en maakt een foto, zonder browser:  xvfb-run godot --path spel --rendering-driver opengl3 --script res://spelletjes/tests/foto.gd -- <draaiboek> <b>x<h> <uit.png>
## Een draaiboek is een rij opdrachten, met komma's:  spel:machine  nr:0  wacht:0.5  tik:naam  sleep:a>b  doe:functie  foto:naam
var sch: Control
var uit := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var m := a[1].split("x")
	root.size = Vector2i(int(m[0]), int(m[1]))
	root.content_scale_size = Vector2i(int(a[3]) if a.size() > 3 else 360, 640)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	uit = a[2]
	await process_frame
	root.get_node("Staat").pad = "user://foto.json"
	seed(7)
	var h: Node = load("res://hoofd.tscn").instantiate()
	h.set_script(null)
	h.theme = load("res://ui/stijl.gd").thema()
	root.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await process_frame
	var g := {}
	var spel := ""
	for o in a[0].split(","):
		var w := o.get_slice(":", 0)
		var v := o.trim_prefix(w + ":")
		match w:
			"spel": spel = v
			"nr": g["nr"] = int(v)
			"zet": g[v.get_slice("=", 0)] = v.get_slice("=", 1)
			"begin":
				sch = (load("res://schermen/spelletjes/spelletjes.gd") as GDScript).new()
				h.add_child(sch)
				sch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				if spel != "": g["spel"] = spel
				sch.begin(g)
				await process_frame
			"wacht": await create_timer(float(v)).timeout
			"snel": Engine.time_scale = float(v)
			"tik": await _tik(_waar(v))
			"sleep": await _sleep(_waar(v.get_slice(">", 0)), _waar(v.get_slice(">", 1)))
			"houd": await _sleep(_waar(v.get_slice(">", 0)), _waar(v.get_slice(">", 1)), false)
			"draai": await _draai(_waar(v.get_slice("=", 0)), float(v.get_slice("=", 1)))
			"doe": await sch.spel.call(v)
			"stand": print(sch.stand())
			"foto": await _foto(v)
	quit()
func _waar(naam: String) -> Vector2:
	if naam.contains("/"): return Vector2(float(naam.get_slice("/", 0)), float(naam.get_slice("/", 1)))
	var v: Dictionary = sch.vlakken()
	for k: String in v: if k == naam or k.begins_with(naam + "_") or k.ends_with("_" + naam): return v[k].get_center()
	for b: Node in sch.find_children("*", "Control", true, false): if b.name == naam and b.is_visible_in_tree(): return b.get_global_rect().get_center()
	print("KAN NIET VINDEN: ", naam, " in ", v.keys())
	return Vector2.ZERO
func _muis(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = root.get_screen_transform() * p
	e.global_position = e.position
	root.push_input(e)
func _beweeg(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = root.get_screen_transform() * p
	e.global_position = e.position
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(e)
func _tik(p: Vector2) -> void:
	_muis(p, true)
	await process_frame
	_muis(p, false)
	await process_frame
func _sleep(a: Vector2, b: Vector2, los := true) -> void:
	_muis(a, true)
	await process_frame
	for i in 6:
		_beweeg(a.lerp(b, (i + 1) / 6.0))
		await process_frame
	if los: _muis(b, false)
	await process_frame
func _draai(c: Vector2, graden: float) -> void:
	var s := 22.0
	_muis(c + Vector2(0, -s), true)
	await process_frame
	var n := int(absf(graden) / 20.0) + 1
	for i in n:
		_beweeg(c + Vector2(0, -s).rotated(deg_to_rad(graden * (i + 1) / n)))
		await process_frame
	_muis(c + Vector2(0, -s).rotated(deg_to_rad(graden)), false)
	await process_frame
func _foto(naam: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s%s.png" % [uit, naam])
