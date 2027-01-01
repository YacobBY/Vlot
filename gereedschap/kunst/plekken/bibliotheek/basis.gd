# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Wat de bibliotheek, het klaslokaal en het theater delen (overgenomen uit plekken/loketten/basis.gd): alles staat in pixels van het beeld opgeschreven, want ze zijn recht van voren gezien. Naar plekken/leeszaal/plek.gd van Baab (zelfde eigenaar).
## Een plek zegt met _nul() waar voxel (0, 0, 0) ligt.
const Vel := preload("vel.gd")

func _nul() -> Vector2i: return Vector2i(135, 224)

## Een plek op de vloer in voxels, van een pixel.
func _v(px: float, py: float) -> Array:
	var s := py - _nul().y
	var q := (px - _nul().x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Wie ergens op of achter staat: hij hangt in beeld op rij `py`, en telt mee alsof hij op rij `rij` staat.
func _op(px: float, py: float, rij: float, kijkt := 0) -> Array: return _v(px, rij) + [kijkt, (rij - py) / 2.0]
func _verstop(id_: String, px: float, py: float, achter := "") -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": achter}

static func _reeks(n: int) -> Dictionary:
	var uit := {}
	for i in n: uit[str(i)] = {"beeld": i}
	return uit

## Een los ding op pixel `px`. `f`(instellingen) tekent een beeldje; `beelden` = {naam: instellingen}, het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `op`: rij = sorteer hem alsof hij op die rij staat; ver = tegen de achterwand, onder alles.
func _los(id_: String, px: Vector2i, f: Callable, beelden := {"": {}}, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size(): platen[namen[i]] = f.call(beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["rij"] - px.y if op.has("rij") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>#...") verschijnt het.
func _straks(id_: String, px: Vector2i, f: Callable, beelden := {"": {}}, op := {}) -> void:
	if not platen.has("niets"): platen["niets"] = niets()
	_los(id_, px, f, beelden, op)
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Tussen deze kolommen kun je niet lopen, op rij `py`.
func _bezet(px: float, py: float, breed: float) -> void:
	var x := px
	while true:
		var w := voxel(x, py)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])
		if x >= px + breed: break
		x = minf(x + 11.0, px + breed)
