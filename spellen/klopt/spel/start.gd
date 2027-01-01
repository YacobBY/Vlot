# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het eerste wat er loopt. In de browser haalt het de zware stukken een voor een binnen, met steeds een beeld ertussen: anders staat de pagina op een trage telefoon tellen lang stil.  (Naar Baab.)
const STUKKEN: Array[String] = ["res://ui/stijl.gd", "res://hoofd.gd", "res://kern/toneel.gd", "res://ui/doek.gd", "res://kern/regie.gd",
	"res://plekken/praatplein/achter.png", "res://plekken/praatplein/dingen.png", "res://plekken/praatplein/avond.png", "res://beeld/dieren/ekster.png", "res://beeld/dieren/geit@cafe.png", "res://beeld/dieren/bever.png",
	"res://beeld/dieren/meeuw.png", "res://beeld/dieren/reiger@kettingsok.png", "res://schermen/zaak/zaak.gd", "res://verhaal/hoofdstuk1.gd"]
var _vast: Array = []

func _ready() -> void:
	if OS.has_feature("web"):
		for pad in STUKKEN:
			_vast.append(load(pad))
			await get_tree().process_frame
	var h: Node = load("res://hoofd.tscn").instantiate()
	get_tree().root.add_child.call_deferred(h)
	get_tree().set_deferred("current_scene", h)
