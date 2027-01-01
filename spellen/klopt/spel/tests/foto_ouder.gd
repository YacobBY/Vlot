# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Een foto van "Voor grote mensen":   xvfb-run -a godot --path spel --rendering-driver opengl3 --script res://tests/foto_ouder.gd -- <bestand.png>
func _initialize() -> void:
	await process_frame
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 30: await process_frame
	h.vraag("ouder")
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
