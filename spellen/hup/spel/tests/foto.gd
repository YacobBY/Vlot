# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Foto van het beginscherm of een ander scherm, zonder browser:   xvfb-run -a godot --rendering-driver opengl3 --resolution 360x640 --path spel --script res://tests/foto.gd -- <uit.png> [scherm] [uit=1,2] [wacht=1.5]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var o := {"uit": "", "wacht": "1.5", "roep": ""}
	for s in a.slice(1): if "=" in s: o[s.get_slice("=", 0)] = s.get_slice("=", 1)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://foto.json"
	staat.begin_opnieuw()
	for n: String in str(o["uit"]).split(",", false): staat.uit(int(n))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 4: await process_frame
	if a.size() > 1 and not "=" in a[1]: h.ga(a[1])
	await create_timer(0.4).timeout
	if o["roep"] != "": h.scherm.callv(str(o["roep"]).get_slice(":", 0), [str_to_var(str(o["roep"]).get_slice(":", 1))])
	await create_timer(float(o["wacht"])).timeout
	root.get_texture().get_image().save_png(a[0])
	quit()
