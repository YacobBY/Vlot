# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/haan.gd"
## De haan voor het plaatje bij het woord: zonder de speld op zijn borst.

func _zet(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if naam != "speld": super(img, z, naam, rijen, kl, o, spiegel, schuif)
