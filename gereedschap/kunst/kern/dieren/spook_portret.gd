# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van het spook, hoort bij spook.gd: wit en rond, een pleister, zachte wenkbrauwen, en altijd een beetje verontschuldigend.
const Spook := preload("res://kern/dieren/spook.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 54.0, 5.4, 7.4], "mond": [71.0, 7.0], "hoed": [34.0, 22.0], "hals": [88.0, 20.0], "wang": [22.0, 65.0], "trek": []}

func lijf() -> void: pass

func kop(m: Dictionary) -> void:
	d.hoeken([[36, 26], [26, 12], [28, 9], [42, 15], [54, 24]], Spook.WIT, {"glad": 2, "rond": 4.0})
	for s: float in [-1.0, 1.0]:                              # twee armstompjes
		var op := -12.0 if gevoel in ["blij", "lacht", "schrik"] else 0.0
		d.bol(44 + s * 35, 84 + op, 8.0, 7.0, Spook.WIT, {"hoek": s * (20.0 if op == 0.0 else -40.0), "rand": 0.3})
	d.hoeken([[16, 99], [15, 60], [20, 38], [32, 24], [44, 20.5], [56, 24], [68, 38], [73, 60], [72, 99]], Spook.WIT, {"glad": 2, "rond": 12.0, "val": 2})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 22, 66, 6.0, 4.0, C["e"], {"op": true, "plat": 0.6})
	# de pleister, schuin
	d.hoeken([[23, 40], [39, 29], [43, 34], [27, 45]], Spook.PLEISTER, {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.hoeken([[29, 37], [35.5, 32.5], [38.5, 36], [32, 40.5]], Color("#FBE9CF"), {"op": true, "rond": 1.5})
	for q: Array in [[26, 41], [28, 42], [38, 32], [40, 33]]: d.px(q[0], q[1] + int(d.dy), Spook.PLEISTER_D)
	_ogen(m)
	_mond(m)

func _wenkbrauwen(_q: Array) -> void:
	var q: Array = {"boos": [45.0, 42.0], "schrik": [36.0, 39.0], "blij": [41.0, 42.0], "lacht": [41.0, 42.0]}.get(gevoel, [39.5, 43.5])
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 7, q[0], 44 + s * 18, q[1], Color("#6A6480"), 2)

func _poot() -> void:
	d.dy = 0.0
	d.bol(60, 86, 8.0, 6.6, Spook.WIT, {"hoek": -24.0, "rand": 0.5, "val": 1})
