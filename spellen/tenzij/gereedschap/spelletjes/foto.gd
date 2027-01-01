# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een spelletje volgens een lijstje en maakt foto's (zie foto.sh).      -- <naam> <map voor foto's> <stap> <stap> ...
##   1.5            wacht zoveel tellen          tik:woord_tenzij   tikt op de knop, tegel of plek met die naam (zie vlakken())
##   sleep:a:b      sleept van a naar b           punt:180:300      tikt daar
##   foto:naam      maakt een foto               zeg               toont de stand
##   tot:fase:wacht    wacht tot dat in stand() staat (hoogstens 25 tellen)
##   doe:functie:x  roept een functie van het scherm aan, voor proeven
var s: Node
var map := ""

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var naam := a[0]
	map = a[1]
	await process_frame
	root.get_node("Staat").pad = "user://proef_foto.json"
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 6: await process_frame
	await h.ga("spelletjes", {"spel": naam} if naam != "menu" else {})
	s = h
	for i in 6: await process_frame
	for stap: String in a.slice(2):
		var d := stap.split(":")
		match d[0]:
			"tik": await tik(d[1])
			"punt": await tik_op(Vector2(float(d[1]), float(d[2])))
			"sleep": await sleep(d[1], d[2])
			"foto": await foto(d[1])
			"tot":
				var einde := Time.get_ticks_msec() + 25000
				while str(h.stand().get(d[1])) != d[2] and Time.get_ticks_msec() < einde: await process_frame
			"zeg": print(JSON.stringify(h.stand()).substr(0, 1500))
			"doe":
				h.scherm.spel.call_deferred.callv([d[1]] + Array(d.slice(2)).map(func(q: String) -> Variant: return int(q) if q.is_valid_int() else q))
				await process_frame
			_: await wacht(float(stap))
	quit()

func wacht(t: float) -> void:
	var tot := Time.get_ticks_msec() + int(t * 1000.0)
	while Time.get_ticks_msec() < tot: await process_frame

func vlak(naam: String) -> Rect2:
	var k: Dictionary = s.stand()["knoppen"]
	if not k.has(naam):
		print("GEEN '%s' in %s" % [naam, k.keys()])
		return Rect2()
	return Rect2(k[naam][0], k[naam][1], k[naam][2], k[naam][3])

func tik(naam: String) -> void:
	var v := vlak(naam)
	if v.size.x > 0.0: await tik_op(v.get_center())

func muis(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	e.global_position = p
	root.push_input(e, false)

func tik_op(p: Vector2) -> void:
	beweeg(p)
	muis(p, true)
	for i in 3: await process_frame
	muis(p, false)
	for i in 3: await process_frame

func beweeg(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(e, false)

func sleep(van: String, naar: String) -> void:
	var a := vlak(van).get_center() if not van.contains(",") else Vector2(float(van.get_slice(",", 0)), float(van.get_slice(",", 1)))
	var b := vlak(naar).get_center() if not naar.contains(",") else Vector2(float(naar.get_slice(",", 0)), float(naar.get_slice(",", 1)))
	beweeg(a)
	muis(a, true)
	for i in 12:
		beweeg(a.lerp(b, (i + 1) / 12.0))
		await process_frame
	muis(b, false)
	for i in 3: await process_frame

func foto(naam: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(map.path_join(naam + ".png"))
