# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt het beeld van de vier spelletjes van Bron, met het tekengereedschap van Vlot (gereedschap/kunst, daar alleen lezen).
##   bak.sh spul            de losse spullen -> tmp/kunst/spul.png + .json
##   bak.sh breed <naam>    een extra brede plek (plekken.gd) -> tmp/kunst/<naam>.png
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var hier: String = (get_script() as GDScript).resource_path.get_base_dir()
	if a[0] == "spul":
		var platen: Dictionary = load(hier + "/spul.gd").platen()
		var at := Teken.atlas(platen, 900)
		Teken.bewaar(at[0], a[1] + "/spul.png")
		var f := FileAccess.open(a[1] + "/spul.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"platen": at[1]}))
		f.close()
	else:
		var p = load(hier + "/%s.gd" % a[2]).new()
		p.id = a[2]
		p.map = p.MAP
		p.bouw()
		Teken.bewaar(p.maak_af(), a[1] + "/%s.png" % a[2])
	Bouw.sluit()
	print("KLAAR")
	quit(0)

func _process(_d: float) -> bool: return true
