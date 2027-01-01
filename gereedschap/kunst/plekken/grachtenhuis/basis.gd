# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Voor een plek die recht van voren is getekend: alles staat in pixels van het beeld opgeschreven. Naar plekken/loketten/basis.gd (dat weer uit Baab komt, zelfde eigenaar).
## Een plek zegt met _nul() waar voxel (0, 0, 0) ligt.
func _nul() -> Vector2i: return Vector2i(135, 291)

static var _al := {}              ## wat al getekend is: bij het bakken wordt bouw() twee keer gedraaid (dag en avond), en de platen zijn dan gelijk

## Een plek op de vloer in voxels, van een pixel.
func _v(px: float, py: float) -> Array:
	var s := py - _nul().y
	var q := (px - _nul().x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
func _verstop(id_: String, px: float, py: float, achter := "") -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": achter}
static func _beeldjes(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})

## Een los ding op pixel `px`. `f`(instellingen) tekent een beeldje; `beelden` = {naam: instellingen}, het eerste staat er. De platen heten "<id>#<naam>", of "<id>" zonder naam.
## `op`: rij = sorteer hem alsof hij op die rij staat; ver = tegen de achterwand, onder alles; licht = true: staat binnen in het licht, dus 's avonds niet donker.
func _los(id_: String, px: Vector2i, f: Callable, beelden := {"": {}}, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ if n == "" else id_ + "#" + n)
	for i in namen.size():
		var sl := "%s/%s" % [id, namen[i]]
		if not _al.has(sl): _al[sl] = f.call(beelden.values()[i])
		platen[namen[i]] = _al[sl]
		if op.get("licht", false): verschoven(namen[i] + "@avond", namen[i], Vector2i.ZERO)
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["rij"] - px.y if op.has("rij") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})
	if op.get("licht", false): dingen[-1]["avond"] = namen[0] + "@avond"

## Laat een ding uit zichzelf bewegen: de beeldjes `rij` om de beurt.
func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Tussen deze kolommen kun je niet lopen, op rij `py`.
func _bezet(px: float, py: float, breed: float) -> void:
	var x := px
	while true:
		var w := voxel(x, py)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])
		if x >= px + breed: break
		x = minf(x + 11.0, px + breed)
