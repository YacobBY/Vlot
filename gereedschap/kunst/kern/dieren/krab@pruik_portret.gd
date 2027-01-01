# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krab_portret.gd"
## Het portret van Krab met zijn pruik, hoort bij krab@pruik.gd: een roze toren van krullen achter zijn ogen, met het zeilbootje erbovenop.
const Pruik := preload("res://kern/dieren/krab@pruik.gd")

func kop(m: Dictionary) -> void:
	var scheef: float = {"sip": 5.0, "denkt": -4.0, "lacht": 2.5, "blij": -2.0}.get(gevoel, 0.0)
	var op: float = {"schrik": -3.0, "sip": 2.0}.get(gevoel, 0.0)
	_boot(44.0 + scheef * 2.2, 10.0 + op)
	for laag in 4:
		var y := 17.0 + laag * 8.0 + op
		var n := 3 + laag
		var breed := 9.0 + laag * 5.4
		var x0 := 44.0 + scheef * (3 - laag) * 0.6
		d.bol(x0, y, breed, 6.0, Pruik.KRUL_D, {"e": 2.4})
		for i in n:
			var u := (i - (n - 1) / 2.0) / ((n - 1) / 2.0)
			var x := x0 + u * breed
			d.bol(x, y + absf(u) * 1.4, 5.6, 5.2, Pruik.KRUL, {"rand": 0.55, "e": 2.0})
			for k in 12:                                                                       # de krul erin
				var h := 0.4 + k * 0.5
				var r := 3.3 - k * 0.24
				d.px(floori(x + cos(h) * r), floori(y + absf(u) * 1.4 + sin(h) * r + d.dy), Pruik.KRUL_D)
	super(m)

func _boot(x: float, y: float) -> void:
	var K := {"m": Pruik.MAST, "w": Pruik.ZEIL, "v": Color("#D6E2EE"), "s": Color("#F2E3D4"), "b": Pruik.ROMP, "B": Pruik.ROMP.darkened(0.20)}
	for j in Pruik.BOOT.size():
		for i in (Pruik.BOOT[j] as String).length():
			if Pruik.BOOT[j][i] != ".": d.px(int(x) - 6 + i, int(y + d.dy) - 7 + j, K[Pruik.BOOT[j][i]], false)
