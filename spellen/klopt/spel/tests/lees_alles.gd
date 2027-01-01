# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Leest elk script een keer in: een fout staat dan in het log.   godot --headless --path spel --script res://tests/lees_alles.gd
func _initialize() -> void:
	await process_frame
	lees("res://")
	print("GELEZEN")
	quit()
func lees(map: String) -> void:
	for m in DirAccess.get_directories_at(map): if m != ".godot": lees(map.path_join(m))
	for f in DirAccess.get_files_at(map): if f.ends_with(".gd"): load(map.path_join(f))
