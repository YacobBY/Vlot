# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## DE VENT (Los, winter, hoofdstukje 9): een vest met een snor, en hij is het er niet mee eens. Alleen zijn portret staat hier (vent_portret.gd): zelf hangt hij aan de waslijn, in plekken/waslijntuin (ding `vent`).
func gegevens() -> Dictionary: return {"kleuren": {"b": Color("#FBE8CB"), "d": Color("#E8C6A4"), "e": Color("#E9958B"), "l": Color("#FFF6E4")}, "loop": [1.0, 0.4, 1.4], "staat": "twee", "plek": "waslijntuin"}
func houdingen() -> Array: return []
