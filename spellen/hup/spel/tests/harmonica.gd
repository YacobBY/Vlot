# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De harmonica los van het verhaal, met een nagedaan vingertje, en foto's ervan:
##   xvfb-run -a godot --path spel --rendering-driver opengl3 --resolution 360x640 --script res://tests/harmonica.gd -- <map voor foto's>
var map := ""
var nr := 0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	map = a[0] if not a.is_empty() else ""
	await process_frame
	var fond := ColorRect.new()
	fond.color = Color("bcd9f2")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(fond)
	if ResourceLoader.exists("res://plekken/beekweg/achter.png"):
		var t := TextureRect.new()
		t.texture = load("res://plekken/beekweg/achter.png")
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size = Vector2(360, 480)
		root.add_child(t)
	var h: Control = load("res://ui/harmonica.gd").new()
	h.size = Vector2(360, 480)
	root.add_child(h)
	h.leg(Rect2(0, 70, 270, 130))
	h.geplakt.connect(func(l: Array) -> void: print("GEPLAKT ", l))
	h.open.connect(func() -> void: print("OPEN"))
	h.komt_uit(["s", "oe", "p"], Vector2(60, 270))
	await wacht(0.5)
	await foto("komt1")
	await wacht(1.0)
	await foto("komt2")
	while h.bezig: await process_frame
	await foto("hangt")
	# het vingertje schuift s naar oe
	h.pak(h.bollen[0].p)
	await sleep(h, h.bollen[0].p, h.bollen[1].p - Vector2(66, 0), 0.7)
	await foto("bijna")
	await sleep(h, h.bollen[0].p, h.bollen[1].p - Vector2(30, 0), 0.5)
	await wacht(0.12)
	await foto("plop")
	h.laat()
	await wacht(0.5)
	await foto("twee")
	h.pak(h.bollen[2].p)
	await sleep(h, h.bollen[2].p, h.bollen[1].p + Vector2(38, 0), 0.8)
	h.laat()
	await wacht(0.3)
	await foto("heel")
	while h.bezig or h.verteld == "": await process_frame
	print("woord ", h.verteld)
	# omdraaien aan een eind: in een boog over de top
	var g = h._groepen[0]
	h.pak(h.bollen[0].p)
	var m: Vector2 = g.m
	for i in 24:
		h.sleep(m + Vector2.from_angle(PI + i / 23.0 * PI) * 44.0)
		await wacht(0.03)
		if i == 10: await foto("draait")
	h.laat()
	await wacht(0.9)
	print("omgedraaid ", h.klanken())
	await foto("poes")
	while h.bezig: await process_frame
	h.pak(h.bollen[2].p)
	await sleep(h, h.bollen[2].p, h.bollen[2].p - Vector2(60, 20), 0.3)
	await foto("rekt_los")
	h.laat()
	await wacht(0.3)
	h.wijs()
	await wacht(1.2)
	await foto("hand")
	while h.bezig: await process_frame
	h.zet_dicht(["s", "o", "k"], Vector2(200, 260))
	h.hoogte = 1.3
	await wacht(0.8)
	await foto("dicht")
	h.pak(h.bollen[2].p)
	await sleep(h, h.bollen[2].p, h.bollen[2].p + Vector2(40, 0), 0.5)
	await foto("trekt")
	await sleep(h, h.bollen[2].p, h.bollen[2].p + Vector2(60, 0), 0.5)
	await wacht(0.9)
	await foto("open")
	quit()

func wacht(s: float) -> void: await create_timer(s).timeout
func sleep(h: Control, van: Vector2, naar: Vector2, s: float) -> void:
	var n := maxi(2, int(s * 60))
	for i in n:
		h.sleep(van.lerp(naar, (i + 1.0) / n))
		await process_frame
func foto(naam: String) -> void:
	if map == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%02d-%s.png" % [map, nr, naam])
	nr += 1
