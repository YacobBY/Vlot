# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/raaf_portret.gd"
## Raaf zonder zijn brilletje, hoort bij raaf@zonderbril.gd.
func maten() -> Dictionary: return super().merged({"oog": [12.0, 48.5, 6.4, 6.6]}, true)
func _bril(_m: Dictionary) -> void: pass
