# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Foto's van een spelletje, zonder browser:  foto.sh <scene> <breed>x<hoog> <uitmap> [stappen ...]
## Een stap is "wacht:0.5", "foto:naam", "tik:x,y", "veeg:x1,y1,x2,y2", "knop:naam", "doe:functie" of "doe:functie:getal" (een functie van het spel zelf).
var spel: Control
var map := ""

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var m := a[1].split("x")
	map = a[2]
	root.size = Vector2i(int(m[0]), int(m[1]))
	var b := 360 if int(m[0]) < 900 else int(m[0]) / 2
	root.content_scale_size = Vector2i(b, 640)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	_speel.call_deferred(a)

func _speel(a: PackedStringArray) -> void:
	for i in 3: await process_frame
	root.theme = load("res://ui/stijl.gd").thema()
	var s: Resource = load(a[0])
	spel = s.instantiate() if s is PackedScene else s.new()
	root.add_child(spel)
	spel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if spel.has_method("begin") and a[0].contains("schermen"): spel.begin({})
	for i in 4: await process_frame
	for stap in a.slice(3):
		var d := stap.split(":")
		match d[0]:
			"wacht": await create_timer(float(d[1])).timeout
			"foto":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s.png" % [map, d[1]])
			"tik":
				var p := d[1].split(",")
				await _raak(Vector2(float(p[0]), float(p[1])), Vector2(float(p[0]), float(p[1])))
			"veeg":
				var p := d[1].split(",")
				await _raak(Vector2(float(p[0]), float(p[1])), Vector2(float(p[2]), float(p[3])))
			"knop":
				var k := spel.find_child(d[1], true, false)
				if k == null: print("GEEN KNOP ", d[1])
				else: (k as Button).pressed.emit()
			"doe":
				if not spel.has_method(d[1]): print("GEEN FUNCTIE ", d[1])
				elif d.size() > 2: spel.call(d[1], int(d[2]))
				else: spel.call(d[1])
			"stand": print(spel.stand())
		await process_frame
	quit()

func _raak(van: Vector2, naar: Vector2) -> void:
	var f := root.get_screen_transform()
	var e := InputEventScreenTouch.new()
	e.position = f * van
	e.pressed = true
	root.push_input(e)
	await process_frame
	var n := 14 if van != naar else 0
	for i in n:
		var g := InputEventScreenDrag.new()
		g.position = f * van.lerp(naar, (i + 1.0) / n)
		root.push_input(g)
		await process_frame
	e = InputEventScreenTouch.new()
	e.position = f * naar
	e.pressed = false
	root.push_input(e)
	await process_frame
