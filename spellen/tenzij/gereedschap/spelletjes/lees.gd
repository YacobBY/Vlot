# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Leest elk script van de spelletjes een keer in, zodat een fout meteen te zien is (zie lees.sh).
func _initialize() -> void:
	await process_frame
	for map: String in ["res://spelletjes", "res://schermen/spelletjes"]: lees(map)
	print("GELEZEN")
	quit()
func lees(map: String) -> void:
	for m in DirAccess.get_directories_at(map): lees(map.path_join(m))
	for f in DirAccess.get_files_at(map): if f.ends_with(".gd"): load(map.path_join(f))
