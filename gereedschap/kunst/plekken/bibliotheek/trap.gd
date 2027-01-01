# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wenteltrap om een levende stam. Hij is uitgerekend (maten.gd), en kan draaien: stand "links" komt uit op het linker stuk van de gaanderij, met het blauwe deurtje, en "rechts" op het andere.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

static func _p(a: float, r: float, y: float) -> Array:
	var q := M.wereld(M.TRAP.x + r * sin(deg_to_rad(a)), M.TRAP.y + r * cos(deg_to_rad(a)), y)
	return [q.x, q.y]

static func _nerf(t: int, z: int) -> Callable: return func(x: int, y: int) -> int: return t + int(Ruis.punt(floori((x + y * 3) / 6.0), y, z) < 0.16)

static func _tree(v: Vel, a: float, half: float, y: float, r: float, dik: float) -> void:
	var boog := []
	for i in 5: boog.append(a - half + 2.0 * half * i / 4.0)
	var vlak := func(hoog: float) -> Array: return [_p(a - half, 4.0, hoog)] + boog.map(func(b: float) -> Array: return _p(b, r, hoog)) + [_p(a + half, 4.0, hoog)]
	var boven: bool = y < M.H
	if not boven: v.vh(vlak.call(y - dik), R.SCHORS, _nerf(6, 4), {"kant": false})
	# de twee platte kanten, alleen waar je ertegenaan kijkt
	for kant: float in [-1.0, 1.0]:
		var b := a + half * kant
		if cos(deg_to_rad(b + 90.0 * kant)) < 0.2: v.vh([_p(b, 4.0, y), _p(b, r, y), _p(b, r, y - dik), _p(b, 4.0, y - dik)], R.SCHORS, _nerf(4, 5), {"kant": false})
	if boven: v.vh(vlak.call(y), R.SCHORS, _nerf(1, 6), {"kant": false})
	# de voorrand
	for i in 4:
		if cos(deg_to_rad((boog[i] + boog[i + 1]) / 2.0)) < 0.25: v.vh([_p(boog[i], r, y), _p(boog[i + 1], r, y), _p(boog[i + 1], r, y - dik), _p(boog[i], r, y - dik)], R.SCHORS, 2 if sin(deg_to_rad(boog[i])) > -0.3 else 3, {"kant": false, "lijn": false})
	for i in 4:
		if cos(deg_to_rad((boog[i] + boog[i + 1]) / 2.0)) < 0.25: v.st([_p(boog[i], r, y), _p(boog[i + 1], r, y)], 1.0, R.SCHORS, 0, {"kant": false, "lijn": false})

static func trap(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var top: float = p.get("top", -90.0)
	var da := 525.0 / (M.TREDEN - 1)
	var dy := M.GAANDERIJ / M.TREDEN
	var alles := []                                                # [diepte, wat, ...]: van ver naar dichtbij
	for i in M.TREDEN:
		var a := top - (M.TREDEN - 1 - i) * da
		var y := dy * (i + 1)
		var laatste := i == M.TREDEN - 1
		alles.append([20.0 * cos(deg_to_rad(a)) - y * 0.0001, func() -> void: _tree(v, a, da * (0.56 if not laatste else 0.62), y, M.TRAPR if not laatste else M.TRAPR + 2.0, 5.0)])
		if laatste:                                                # het bruggetje naar de gaanderij
			var d := Vector2(cos(deg_to_rad(a)), -sin(deg_to_rad(a))) * 11.0
			var punt := func(r: float, s: float, h: float) -> Array:
				var q := M.wereld(M.TRAP.x + r * sin(deg_to_rad(a)) + d.x * s, M.TRAP.y + r * cos(deg_to_rad(a)) + d.y * s, h)
				return [q.x, q.y]
			alles.append([48.0 * cos(deg_to_rad(a)), func() -> void:
				v.vh([punt.call(28, -1, y - 5), punt.call(64, -1, y - 5), punt.call(64, 1, y - 5), punt.call(28, 1, y - 5)], R.SCHORS, _nerf(6, 9), {"kant": false})
				for s: float in [1.0, -1.0]: v.vh([punt.call(28, s, y), punt.call(64, s, y), punt.call(64, s, y - 5), punt.call(28, s, y - 5)], R.SCHORS, _nerf(2, 9), {})])
			continue
		var onder := _p(a, M.TRAPR - 2.0, y)
		var boven := _p(a, M.TRAPR - 2.0, y + 27.0)
		alles.append([33.0 * cos(deg_to_rad(a)) - 0.5, func() -> void: v.st([onder, boven], 1.6, R.SCHORS, 3, {"kant": false})])
	# de leuning
	var n := (M.TREDEN - 2) * 5
	for i in n:
		var f0 := float(i) / 5.0
		var f1 := float(i + 1) / 5.0
		var a0 := top - (M.TREDEN - 1 - f0) * da
		var a1 := top - (M.TREDEN - 1 - f1) * da
		alles.append([33.0 * cos(deg_to_rad(a0)) - 0.6, func() -> void: v.st([_p(a0, M.TRAPR - 2.0, dy * (f0 + 1.0) + 27.0), _p(a1, M.TRAPR - 2.0, dy * (f1 + 1.0) + 27.0)], 2.8, R.SCHORS, 2 if sin(deg_to_rad(a0)) > -0.2 else 3, {"lijn": i % 5 == 0})])
	alles.append([0.0, func() -> void: _stam(v)])
	alles.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for q: Array in alles: (q[1] as Callable).call()
	v.omlijn(7)
	return v.plaat(Vector2i(60, 262), Zaal.licht)

## De stam in het midden: krom, met bast, en bovenin een pluk blad.
static func _stam(v: Vel) -> void:
	var punten := []
	for i in 13:
		var q := M.wereld(M.TRAP.x + 1.6 * sin(i * 0.9), M.TRAP.y, 262.0 * i / 12.0)
		punten.append([q.x, q.y])
	v.st(punten, 6.4, R.SCHORS, func(x: int, y: int) -> int:
		var w := 60.0 + x * 0.0
		return (4 if x < w - 1 else 2 if x > w + 1 else 3) + int(Ruis.vlek(x * 1.5, y * 0.35, 2.4, 11) > 0.66), {"kant": false})
	var voet := M.wereld(M.TRAP.x, M.TRAP.y, 0.0)
	v.vh([[voet.x - 8, voet.y + 2], [voet.x - 3, voet.y - 12], [voet.x + 3, voet.y - 12], [voet.x + 9, voet.y + 2], [voet.x + 2, voet.y + 3]], R.SCHORS, 3)
	var k := M.wereld(M.TRAP.x, M.TRAP.y, 262.0)
	for q: Array in [[-13, -8], [-9, -15], [0, -18], [9, -14], [14, -6], [-6, -7], [6, -8], [12, 2], [-12, 1]]: v.blad(k.x, k.y + 1, k.x + q[0], k.y + q[1], 3.0, 1.0, R.BLAD, 3)
