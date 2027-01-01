# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De natte voetstapjes van Mier, een bocht verder: vier groepjes van zes, die je een voor een aantikt (beeld 1: het groepje glimt), en haar twee oogjes in het donker.
const Art := preload("res://kern/art.gd")
const Tex := preload("res://plekken/slakkenbocht/texturen.gd")
const Huisje := preload("res://plekken/slakkenhuis/modellen.gd")
const Hup := preload("res://onderdelen/hup/spul2.gd")

static func tabel() -> Dictionary: return {"stap_": stap_, "oogjes_": oogjes_, "glinster_": Huisje.glinster_}

## De groepjes, in beeld: waar, welke kant ze op gaan, en hoe groot. Onderin begint het, dan links omhoog, boven langs, en rechts weer omlaag: steeds dieper de krul in.
const PLEKKEN := [[Vector2(146, 252), Vector2(-1.0, 0.06), 1.0], [Vector2(26, 176), Vector2(-0.25, -1.0), 0.86], [Vector2(92, 66), Vector2(1.0, -0.20), 0.70], [Vector2(170, 124), Vector2(0.10, 1.0), 0.58]]
static func plek(nr: int) -> Vector2: return PLEKKEN[nr][0]

static func stap_(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var glimt: bool = int(p.get("beeld", 0)) == 1
	var maat: float = PLEKKEN[nr][2]
	var img := Image.create_empty(56, 44, false, Image.FORMAT_RGBA8)
	var d := (PLEKKEN[nr][1] as Vector2).normalized()
	for i in 6:
		var langs := (i / 2 - 1) * 8.5 * maat
		var kant := (1.0 if i % 2 == 0 else -1.0) * 5.4 * maat
		var q := Vector2(28, 22) + d * (langs + (1.6 if i % 2 == 0 else -1.6) * maat) + Vector2(-d.y, d.x) * kant
		var r := 2.9 * maat
		for y in range(floori(q.y - r), ceili(q.y + r) + 1): for x in range(floori(q.x - r), ceili(q.x + r) + 1):
			if x < 1 or y < 1 or x > 54 or y > 42 or Vector2((x + 0.5 - q.x), (y + 0.5 - q.y) * 1.2).length() > r: continue
			img.set_pixel(x, y, Color(Color("#62A6CB"), 0.86) if not glimt else Color("#BFE8F6"))
		img.set_pixel(int(q.x), int(q.y - r * 0.4), Color("#EAF8FC"))
		if glimt: for z: Vector2i in [Vector2i(0, -2), Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-2, 0), Vector2i(2, 0)]: img.set_pixel(int(q.x) + z.x, int(q.y - r * 0.4) + z.y, Color("#FFFFFF"))
	return Art.Plaat.new(img, -28, -22)

static func oogjes_(p := {}) -> Art.Plaat: return Hup.oogjes(int(p.get("beeld", 0)))
