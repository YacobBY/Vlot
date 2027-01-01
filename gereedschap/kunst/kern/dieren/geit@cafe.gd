# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/geit.gd"
## Geit van het cafe in Praatum (Klopt): dezelfde geit, met een gestreept schort voor en de strik op haar rug. Alle houdingen zijn die van geit.gd.
const ROOD := Color("#D2675C")
const WIT := Color("#FFF6E8")

func gegevens() -> Dictionary: return super().merged({"plek": "geitcafe"}, true)

func _kleed() -> void:
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var langs := (b - h).normalized()
	var op := Vector3(-langs.y, langs.x, 0)              # van haar rug af
	var voor := -op                                       # en dit is de kant van haar buik
	match str(S["soort"]):
		"vier": _doek(b + Vector3(2.6, 1.6, 0), b + Vector3(4.6, -8.2, 0), 2.6, 4.9)
		"zit": _doek(b + voor * 2.6 + langs * 0.6, Vector3(7.6, 4.4, 0), 2.6, 5.0)
		"op": _doek(b + voor * 2.6 + langs * 0.4, h + voor * 4.6 + Vector3(0.6, -2.6, 0), 2.6, 4.9)
		"lig": _doek(b + Vector3(2.6, 0.6, 0), b + Vector3(5.0, -3.4, 0), 2.8, 5.0)
	# de banden: een om haar nek, een om haar middel
	var n: Vector3 = (S["kop"] as Vector3) + Vector3(-1.6, -2.4, 0)
	var nek := (n - b).normalized()
	_vlek.append([Transform3D(_vlak(nek, Vector3(0, 0, 1)), b.lerp(n, 0.52)).affine_inverse(), Vector3(0.62, 7, 7), ROOD, "lijf"])
	var mid := h.lerp(b, 0.62 if S["soort"] != "zit" else 0.5)
	_vlek.append([Transform3D(_vlak(langs, Vector3(0, 0, 1)), mid).affine_inverse(), Vector3(0.7, 8, 8), ROOD, "lijf"])
	_strik(mid + op * 3.9, op)

## Het schort: staande banen naast elkaar, om en om rood en wit, die om haar borst heen liggen en naar onder wijder worden.
func _doek(boven: Vector3, onder: Vector3, rb: float, ro: float) -> void:
	_T = Transform3D.IDENTITY
	for i in range(-3, 4):
		var a := i * 0.44
		var kleur := ROOD if i % 2 == 0 else WIT
		var q := boven + Vector3((cos(a) - 1.0) * rb, 0, sin(a) * rb * 1.15)
		var w := onder + Vector3((cos(a) - 1.0) * ro * 0.8, absf(i) * 0.25, sin(a) * ro * 1.05)
		_staf(q, w, 0.85, 1.15, kleur, "schort", 0.35)

func _strik(m: Vector3, op: Vector3) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		for d: float in [-0.9, 0.9]: _staf(m + Vector3(0, 0, kant * 0.5), m + op * 1.2 + Vector3(d, 0, kant * 2.9), 0.6, 1.0, ROOD, "strik", 0.5)
		_staf(m, m - op * 0.4 + Vector3(-2.6, -1.0, kant * 1.5), 0.6, 0.7, ROOD, "slip%d" % kant)
	_bol(m + op * 0.3, Vector3(1.0, 1.0, 1.0), ROOD.darkened(0.14), "knoop")
