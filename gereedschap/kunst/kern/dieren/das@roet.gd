# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS NA DE BOEM (Los, lente): zijn gezicht is zwart, op twee ronde plekken na waar zijn bril zat. Hij blijft er rustig onder.
const ROET := Color("#4B4550")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "blijA", "blijB", "loopA", "loopM", "loopB", "wijs"]

func gegevens() -> Dictionary: return super().merged({"plek": "lentewei"}, true)
func houdingen() -> Array: return HEEFT

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	_kleur(Vector3(5.0, 3.0, 0), Vector3(7.4, 7.0, 9.0), ROET, "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(5.0, 5.0, kant * 3.3), Vector3(3.6, 3.3, 2.7), C["l"], "kop")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"n": Color("#8D838C"), "w": Color("#D9D2D8")}
	_erop(img, z, "neus", ["..w.", ".nn."], K, o, spiegel, Vector2i(0, -1))
