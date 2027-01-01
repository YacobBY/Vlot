# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@bril.gd"
## DAS MET GEEL STOF OP ZIJN BRIL (Los, lente): hij heeft aan de bloem geroken. Heerlijk, en alles is geel.
const STOF := Color("#F7D052")
const STOF_L := Color("#FCE795")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB"]

func gegevens() -> Dictionary: return super().merged({"plek": "lentewei", "eigen": {}, "ook": {}}, true)
func houdingen() -> Array: return HEEFT

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"s": STOF, "l": STOF_L}
	var dicht := int(p["oog"]) in [1, 3]
	_erop(img, z, "oog", ["..ssss..", ".sslsss.", "sslsssss", "ssssslss", "slssssss", ".ssslss.", "..ssss.."], K, o, spiegel, Vector2i(0, 1 if dicht else 0), true)
	_erop(img, z, "oog_ver", [".ssss..", "sslsss.", "sssssls", "sslssss", "ssssss.", ".ssss.."], K, o, spiegel, Vector2i(0, 1 if dicht else 0), true)
	_erop(img, z, "neus", ["s..s", ".s..", "...s"], K, o, spiegel, Vector2i(0, -1))
