# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het veld van wolk waar je op kunt lopen.
const Wolk := preload("res://plekken/wolkenveld/wolk.gd")
const SOORTEN := ["wolk"]
const O := Vector2i(135, 104)
static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color: return Wolk.veld(px.x + O.x, px.y + O.y)
