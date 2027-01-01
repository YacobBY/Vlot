# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/brom.gd"
## De beer voor het plaatje bij het woord: zonder nachtmuts en knuffelvosje.

func _init() -> void: groot = 0.89          # hoogstens 64 beeldpunten hoog

func model() -> void:
	super()
	_vorm = _vorm.filter(func(q: Dictionary) -> bool: return not ((q["g"] as String).begins_with("vos") or q["g"] in ["muts", "pompon"]))
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_erop(img, z, o, spiegel)
	var K := {"N": NEUS, "n": NEUS.lightened(0.4), "m": NEUS.lerp(C["l"], 0.25)}
	_erop(img, z, "neus", [".NnnN.", "NNNNNN", "NNNNNN", ".NNNN."], K, o, spiegel)
	_erop(img, z, "bek", ["m....m", ".mmmm."], K, o, spiegel)
