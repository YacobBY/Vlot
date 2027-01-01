# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er verder beweegt of opengaat in het atelier: de verf, de lijm, het hobbelschaap van houtkrullen, en de kist vol neuzen.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

## Een pot verf met een kwast erin. kleur: "rood", "geel" of "blauw".
static func verf(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.VERF)
	var rij: Array = {"rood": R.ROOD, "geel": R.GEELV, "blauw": R.BLAUW}[p.get("kleur", "rood")]
	v.st([[m.x + 1, m.y - 14], [m.x + 9, m.y - 31]], 2.6, R.HOUT, 2)
	v.blok(m.x - 10, m.y - 17, m.x + 10, m.y, R.LOOD, func(x: int, _y: int) -> int: return 2 + int(x < m.x - 5) - int(x > m.x + 3 and x < m.x + 7))
	v.ov(m.x, m.y - 17, 10, 3.0, R.LOOD, 1)
	v.ov(m.x, m.y - 16.6, 8.2, 2.1, rij, 2, {"kant": false, "lijn": false})
	v.st([[m.x + 1, m.y - 16], [m.x + 3.4, m.y - 21]], 3.6, rij, 3, {"lijn": false})
	for q: Array in [[-7, 7], [-3, 11], [2, 5]]: v.blok(m.x + q[0] - 1.5, m.y - 16, m.x + q[0] + 1.5, m.y - 16 + q[1], rij, 3, {"rond": 1.5, "lijn": false})
	v.omlijn()
	return v.plaat(M.VERF, Kamer.licht)

## De lijmpot: hij lekt. beeld 0 tot 2: er zakt een druppel langs de rand van de bank.
static func lijm(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LIJM)
	var n: int = p.get("beeld", 0)
	v.st([[m.x, m.y - 14], [m.x - 6, m.y - 29]], 2.4, R.ROOD, 3)
	v.blok(m.x - 7, m.y - 15, m.x + 7, m.y, R.KOPER, 3, {"rond": 2.0})
	v.blok(m.x - 8, m.y - 17, m.x + 8, m.y - 13, R.KOPER, 2, {"rond": 1.0})
	v.blok(m.x - 5, m.y - 17, m.x - 2, m.y - 9, R.ROOM, 1, {"rond": 1.4, "lijn": false})
	v.blok(m.x + 2, m.y - 17, m.x + 5, m.y + 3 + n * 3, R.ROOM, 1, {"rond": 1.4, "lijn": false})
	v.ov(m.x + 3.5, m.y + 4 + n * 4, 2.4, 2.8, R.ROOM, 0, {"lijn": false})
	v.omlijn()
	return v.plaat(M.LIJM, Kamer.licht)

## Zet een doek schuin: `graden` om punt `m`.
static func _schuin(bron: Vel, m: Vector2, graden: float) -> Vel:
	if graden == 0.0: return bron
	var v := Vel.new(bron.b, bron.h)
	var a := deg_to_rad(graden)
	for y in range(maxi(0, bron._y0 - 12), mini(bron.h, bron._y1 + 13)):
		for x in range(maxi(0, bron._x0 - 12), mini(bron.b, bron._x1 + 13)):
			var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-a) + m
			var i := int(q.y) * bron.b + int(q.x)
			if q.x < 0 or q.y < 0 or q.x >= bron.b or q.y >= bron.h or not bron.vol(int(q.x), int(q.y)): continue
			if bron._vast[i] != Vel.LEEG: v.kleur(x, y, Color.hex(bron._vast[i]))
			else: v.zet(x, y, bron._rijen[bron._rij[i]], bron._toon[i])
	return v

## Het hobbelschaap. Zijn wol is van houtkrullen. kant: -1 achterover, 0 recht, 1 voorover.
static func hobbeldier(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.HOBBEL)
	for d: float in [5.0, 0.0]:                                              # twee gebogen latten
		v.slinger([[m.x - 31, m.y - 13 - d], [m.x - 18, m.y - 5 - d], [m.x, m.y - 2 - d], [m.x + 18, m.y - 5 - d], [m.x + 31, m.y - 13 - d]], 4.4, R.ROOD, 3 + int(d > 0))
		for q: Array in [[-16.0, -12.0], [14.0, 12.0]]:
			v.st([[m.x + q[1], m.y - 24], [m.x + q[0], m.y - 7 - d]], 5.0, R.HOUT, 4 if d > 0 else 3)
	# de wol: krul naast krul
	for q: Array in [[-17, -34, 8], [-10, -43, 8], [1, -46, 8], [11, -42, 8], [16, -33, 8], [-12, -27, 8], [0, -25, 8], [11, -26, 8], [-3, -35, 9], [6, -35, 8]]:
		v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.94, R.HOUT, 1, {"bol": true})
		var s := []
		for i in 11: s.append([m.x + q[0] + cos(i * 0.9 + q[0]) * (q[2] - 2.0) * (1.0 - i * 0.085), m.y + q[1] + sin(i * 0.9 + q[0]) * (q[2] - 2.4) * (1.0 - i * 0.085)])
		v.st(s, 1.0, R.HOUT, 4, {"kant": false, "lijn": false})
	# een zadel
	v.vh([[m.x - 11, m.y - 49], [m.x - 6, m.y - 54], [m.x + 1, m.y - 55.4], [m.x + 7, m.y - 52], [m.x + 9, m.y - 40], [m.x + 2, m.y - 37.6], [m.x - 6, m.y - 37.6], [m.x - 13, m.y - 40]], R.PETROL, 3)
	v.slinger([[m.x - 12, m.y - 41], [m.x - 6, m.y - 38.6], [m.x + 2, m.y - 38.6], [m.x + 8, m.y - 41]], 2.0, R.GOUD, 2, {"lijn": false})
	for i in 3: v.ov(m.x - 7 + i * 5, m.y - 46, 1.4, 1.4, R.GOUD, 2, {"lijn": false, "kant": false})
	# de kop, met een stok erdoor om je aan vast te houden
	v.ovs(m.x + 15, m.y - 52, 6.0, 2.8, 24, R.NOOT, 4)
	v.ov(m.x + 22, m.y - 48, 8.4, 9.4, R.NOOT, 4, {"bol": true})
	v.ov(m.x + 22.6, m.y - 42.6, 6.4, 5.0, R.NOOT, 3, {"bol": true})
	for q: Array in [[17, -56, 4.6], [23, -58, 4.8], [28, -55, 4.0]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.9, R.HOUT, 1, {"bol": true})
	v.ovs(m.x + 30, m.y - 51, 5.6, 2.6, -24, R.NOOT, 4)
	for k: float in [19.0, 26.0]:
		v.ov(m.x + k, m.y - 49, 2.9, 3.2, R.PAPIER, 0, {"kant": false, "lijn": false})
		v.ov(m.x + k + 0.5, m.y - 48.6, 1.7, 2.1, R.NOOT, 9, {"kant": false, "lijn": false})
		v.kleur(int(m.x + k + 1), int(m.y - 50), Color("#FFFDF2"))
	v.slinger([[m.x + 20, m.y - 41], [m.x + 22.6, m.y - 39.6], [m.x + 25.4, m.y - 41]], 1.0, R.NOOT, 1, {"kant": false, "lijn": false})
	v.zet(int(m.x) + 21, int(m.y) - 44, R.NOOT, 7); v.zet(int(m.x) + 24, int(m.y) - 44, R.NOOT, 7)
	v.st([[m.x + 9, m.y - 44], [m.x + 16, m.y - 45]], 3.0, R.GEELV, 2); v.st([[m.x + 29, m.y - 46], [m.x + 34, m.y - 47]], 3.0, R.GEELV, 2)
	v = _schuin(v, m + Vector2(0, -60), float(p.get("kant", 0)) * 6.0)
	v.omlijn()
	return v.plaat(M.HOBBEL, Kamer.licht)

## De kist. Dicht, of open: hij zit vol neuzen, snavels en ogen die nog niemand heeft.
static func kist(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KIST)
	var open: bool = p.get("stand", "dicht") == "open"
	var x0 := m.x - 31
	var x1 := m.x + 31
	if open:
		v.vh([[x0 + 2, m.y - 74], [x1 - 2, m.y - 74], [x1, m.y - 44], [x0, m.y - 44]], R.PETROL, 4)      # de binnenkant van het deksel
		v.blok(x0 + 6, m.y - 70, x1 - 6, m.y - 48, R.PETROL, 5, {"lijn": false})
		v.ov(m.x, m.y - 59, 7, 7, R.GOUD, 3, {"lijn": false})
		v.blok(x0 + 1, m.y - 46, x1 - 1, m.y - 34, R.NOOT, 8, {"kant": false})
		var z := 0
		for q: Array in [[-24, -44], [-13, -48], [-2, -45], [9, -49], [20, -45], [-19, -39], [-8, -41], [3, -39], [14, -41], [25, -38], [-26, -36], [-2, -35], [9, -36], [-14, -35], [19, -35]]:
			_neus(v, m.x + q[0], m.y + q[1], z)
			z += 1
	else:
		v.vh([[x0 + 4, m.y - 50], [x1 - 4, m.y - 50], [x1 + 1, m.y - 38], [x0 - 1, m.y - 38]], R.PETROL, func(_x: int, y: int) -> int: return 2 + int(y > m.y - 42))
		v.blok(x0 - 1, m.y - 39, x1 + 1, m.y - 32, R.PETROL, 3)
	v.blok(x0, m.y - 33, x1, m.y, R.PETROL, func(x: int, y: int) -> int: return 4 + int(Ruis.punt(floori((x + y * 7) / 9.0), y, 7) < 0.12))
	v.blok(x0 + 7, m.y - 28, x1 - 7, m.y - 5, R.PETROL, 3, {"lijn": false})
	for i in 7:                                                              # een geschilderde rand van bergjes en een zon
		var x := x0 + 11 + i * 6.6
		v.vh([[x - 3.3, m.y - 8], [x, m.y - 13], [x + 3.3, m.y - 8]], R.ROOD if i % 2 else R.GEELV, 3, {"lijn": false, "kant": false})
	v.ov(m.x, m.y - 19, 5.4, 5.4, R.GEELV, 2, {"lijn": false})
	for i in 8:
		var d := Vector2.from_angle(i * TAU / 8.0)
		v.st([[m.x + d.x * 7, m.y - 19 + d.y * 7], [m.x + d.x * 9, m.y - 19 + d.y * 9]], 1.2, R.GEELV, 2, {"lijn": false, "kant": false})
	for k: Array in [[x0, m.y - 33], [x1 - 6, m.y - 33], [x0, m.y - 6], [x1 - 6, m.y - 6]]: v.blok(k[0], k[1], k[0] + 6, k[1] + 6, R.GOUD, 3, {"rond": 1.0})
	if not open: v.blok(m.x - 4, m.y - 36, m.x + 4, m.y - 27, R.GOUD, 2, {"rond": 1.5}); v.blok(m.x - 1, m.y - 33, m.x + 1, m.y - 30, R.NOOT, 8, {"kant": false, "lijn": false})
	v.omlijn()
	return v.plaat(M.KIST, Kamer.licht)

static func _neus(v: Vel, x: float, y: float, z: int) -> void:
	match z % 6:
		0: v.ov(x, y, 5.4, 5.2, R.ROOD, 2, {"bol": true})
		1:
			v.vh([[x - 7, y - 3], [x + 7, y], [x - 6, y + 4]], R.GOUD, 2)
			v.st([[x - 6, y + 0.4], [x + 5, y + 0.2]], 0.9, R.GOUD, 5, {"kant": false, "lijn": false})
		2:
			v.ov(x, y, 4.8, 4.8, R.PAPIER, 0, {"bol": true})
			v.ov(x + 1, y - 0.6, 2.2, 2.6, R.NOOT, 9, {"kant": false, "lijn": false})
			v.kleur(int(x) + 1, int(y) - 2, Color("#FFFDF2"))
		3:
			v.ov(x, y, 5.4, 4.0, R.NOOT, 5, {"bol": true})
			v.zet(int(x) - 2, int(y), R.NOOT, 9); v.zet(int(x) + 2, int(y), R.NOOT, 9)
		4: v.vh([[x - 4, y + 4], [x + 4, y + 4], [x + 1, y - 8]], R.KOPER, func(_x: int, py: int) -> int: return 2 + int(posmod(py, 3) == 0))
		5: v.ov(x, y, 5.0, 4.6, R.GROEN, 2, {"bol": true})

## Zaagsel dat door de zon zweeft. beeld 0 tot 7.
static func stof(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var k: int = p.get("beeld", 0)
	for i in 34:
		var t := fposmod(Ruis.punt(i, 2, 9) + k / 8.0 * (0.12 if i % 2 else 0.2), 1.0)
		var x := 196.0 - t * 130.0 + Ruis.punt(i, 1, 9) * 60.0 - 20.0 + sin((k + i * 3) * TAU / 8.0) * 1.6
		var y := 130.0 + t * 190.0
		if Ruis.punt(i, k / 2, 4) < 0.35: continue
		img.set_pixel(clampi(int(x), 0, 269), int(y), Color("#FFFBE2", 0.85 if i % 3 else 0.55))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 146, r.position.y - 300)
