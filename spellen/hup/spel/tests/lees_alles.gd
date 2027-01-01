# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Laadt elk script een keer: dan komt elke fout erin boven.
func _initialize() -> void:
	await process_frame
	lees("res://")
	quit()
func lees(map: String) -> void:
	for m in DirAccess.get_directories_at(map): if m != ".godot": lees(map.path_join(m))
	for f in DirAccess.get_files_at(map): if f.ends_with(".gd"): load(map.path_join(f))
