# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Tekent het beeld van de spelletjes:   godot --headless --path ../../gereedschap/kunst --script $PWD/gereedschap/kunst/spelletjes/tekenen.gd -- <poort|rivier|spul|...> [meer]
## Achtergronden gaan naar spel/spelletjes/beeld/, losse plaatjes naar uit/ (pak.py maakt daar een vel van).
const Teken := preload("res://kern/teken.gd")
var hier := ""
var doel := ""

func _initialize() -> void:
	hier = (get_script() as Script).resource_path.get_base_dir()
	doel = hier.path_join("../../../spel/spelletjes/beeld")
	DirAccess.make_dir_recursive_absolute(hier.path_join("uit"))
	DirAccess.make_dir_recursive_absolute(doel)
	for wat: String in OS.get_cmdline_user_args():
		var begin := Time.get_ticks_msec()
		var s: GDScript = load(hier.path_join("lijst.gd"))
		s.new().maak(wat, self)
		print("KLAAR %s in %d ms" % [wat, Time.get_ticks_msec() - begin])
	quit()

func achter(naam: String, img: Image) -> void: Teken.bewaar(img, doel.path_join(naam + ".png"))

## Een los plaatje. `voet`: welk punt op zijn plek staat (standaard midden onder).
func los(naam: String, v: RefCounted, licht := 1.0, voet := Vector2i(-1, -1)) -> void:
	var p: RefCounted = v.plaat(Vector2i(0, 0), func(_x: int, _y: int) -> float: return licht)
	var dx: int = p.dx - voet.x if voet.x >= 0 else -p.img.get_width() / 2
	var dy: int = p.dy - voet.y if voet.y >= 0 else -p.img.get_height() + 1
	Teken.bewaar(p.img, hier.path_join("uit/%s.png" % naam))
	var f := FileAccess.open(hier.path_join("uit/%s.json" % naam), FileAccess.WRITE)
	f.store_string(JSON.stringify({"dx": dx, "dy": dy}))
	f.close()
