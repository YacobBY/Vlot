# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de broers van de brug, hoort bij schildpad@rood.gd; schildpad@blauw_portret.gd erft alles. Een breed kaal hoofd met drie haren, witte wenkbrauwen waar een vogel in kan wonen, en de neus die ze allebei
## hebben. Hun wenkbrauwen doen het werk. Uit de borstzak van de rode steekt een briefje, uit die van de blauwe een tramkaartje.
const R := preload("res://kern/dieren/schildpad@rood.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 50.5, 4.7, 5.4], "mond": [75.0, 8.0], "hoed": [34.0, 20.0], "hals": [85.0, 15.0], "wang": [21.5, 64.0], "trek": ["blos"]}

func _blauw() -> bool: return kind.ends_with("blauw")

func lijf() -> void:
	d.bol(44, 110, 43, 33, C["j"], {"e": 2.3})                                          # de bult
	d.bol(44, 94, 27, 12, C["jd"], {"e": 2.2, "rand": 0.4})                             # zijn capuchon
	d.bol(44, 122, 36, 33, C["j"], {"e": 2.5, "rand": 0.5})
	d.hoeken([[34, 62], [54, 62], [55, 80], [58, 97], [30, 97], [33, 80]], C["b"], {"glad": 2, "rond": 6.0, "rand": 0.4})
	for i in 3: d.boog(44, 82.5 + i * 3.8, 9.6 + i * 0.6, -2.2, C["d"])

func kop(m: Dictionary) -> void:
	if gevoel == "schrik": d.dy += 6.0
	# drie haren, naar een kant gekamd
	var k := -1.0 if _blauw() else 1.0
	var op: float = {"schrik": 5.0, "sip": -2.0}.get(gevoel, 0.0)
	for h: Array in [[[-5.0, 31.5], [-6.0, 27.5], [-4.5, 24.5], [-0.5, 24.0]], [[0.0, 30.5], [-1.0, 25.0], [1.0, 20.5], [6.5, 19.5]], [[5.0, 31.0], [5.0, 28.0], [7.5, 25.5], [11.5, 26.5]]]:
		for j in 3:
			var q0: Array = h[j]
			var q1: Array = h[j + 1]
			var stijf: float = clampf(op / 5.0, 0.0, 1.0)                                       # schrikt hij, dan staan ze recht overeind
			var a := Vector2(44 + k * lerpf(q0[0], float(h[0][0]) * 1.2, stijf), float(q0[1]) - op * j * 0.5)
			var b := Vector2(44 + k * lerpf(q1[0], float(h[0][0]) * 1.2, stijf), float(q1[1]) - op * (j + 1) * 0.5)
			d.lijn(a.x, a.y, b.x, b.y, R.WENK, 1, false)
	d.bol(44, 62.0, 26.0, 15.0, C["b"], {"e": 2.1, "val": 4})
	d.bol(44, 50, 23.0, 21, C["b"], {"e": 2.15})
	d.bol(44, 62.5, 25.0, 13.5, C["b"], {"e": 2.05, "op": true, "plat": 0.6})
	for q: Array in [[32, 36.0, 2.6, 1.9], [57, 35.0, 2.8, 2.0], [47, 33.5, 2.0, 1.4]]: d.bol(q[0], q[1], q[2], q[3], C["d"], {"op": true, "plat": 0.6})      # ouderdomsvlekjes
	for s: float in [-1.0, 1.0]:
		d.boog(44 + s * 12.5, 59.5, 4.6, -1.6, C["d"])                                     # wallen
		d.lijn(43.5 + s * 19.5, 70, 43.5 + s * 17.0, 73.5, C["d"])
		d.lijn(43.5 + s * 23.0, 55, 43.5 + s * 20.5, 56.5, C["d"])
	_ogen(m)
	if open_ > 2.0: d.bol(44, 75.0 + open_ * 0.45, 10.0, 5.8, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 72.0, 15.5, 8.2, C["l"], {"e": 2.0, "plat": 0.05})
	_mond(m)
	# de neus
	d.bol(44, 64.0, 8.8, 7.2, R.NEUS_, {"e": 2.1, "rand": 0.5, "val": 1})
	d.bol(46.5, 61.2, 3.4, 2.2, R.NEUS_L, {"op": true, "plat": 0.6})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 3.0, 68.6, 1.2, 0.9, R.NEUS_.darkened(0.35))

func _mondkleur() -> Color: return Color("#5F6B50")

## Oude ogen: een zwaar ooglid, behalve als hij schrikt of blij is.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or gevoel in ["schrik", "lacht", "blij", "sip", "boos"]: return
	_ooglid(x, y, rx, ry, s, -ry * 0.50, -0.6, (C["d"] as Color).lerp(C["b"], 0.45))

## Zijn wenkbrauwen: dik, wit en vol gevoel.
func voor(m: Dictionary) -> void:
	var st: Array = {"sip": [-1.0, 22.0], "schrik": [-5.0, 8.0], "boos": [2.6, -20.0], "denkt": [0.0, 0.0], "lacht": [-2.6, 10.0], "blij": [-2.4, 10.0]}.get(gevoel, [0.6, -5.0])
	for s: float in [-1.0, 1.0]:
		var y: float = float(m["oog"][1]) - 8.6 + float(st[0])
		if gevoel == "denkt": y += -3.5 if s > 0 else 2.0
		var h: float = s * float(st[1])
		d.bol(44 + s * 12.0, y, 8.4, 3.3, R.WENK, {"hoek": h, "rand": 0.45, "e": 2.0})
		var uit := Vector2(s * 7.6, 0.6).rotated(deg_to_rad(h))
		d.bol(44 + s * 12.0 + uit.x, y + uit.y, 3.6, 2.9, R.WENK, {"hoek": h + s * 24.0, "rand": 0.35, "e": 2.0})
		for i in 3: d.lijn(44 + s * (6.5 + i * 4.5), y + 0.6, 44 + s * (7.5 + i * 4.5), y + 2.0, Color("#D9DCE4"))
	var dy := d.dy
	d.dy = 0.0
	# zijn kraag staat op
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 2, 97], [44 + s * 11, 84], [44 + s * 20, 83], [44 + s * 25, 91], [44 + s * 20, 99], [44 + s * 4, 101]], C["jl"], {"rand": 0.5, "rond": 3.0, "val": 1, "glad": 1})
	# wat er uit zijn borstzak steekt
	if _blauw():
		d.hoeken([[16, 86], [29, 84.5], [30, 97], [17, 97]], Color("#F3D678"), {"rand": 0.5, "rond": 1.5})
		d.hoeken([[18.5, 88], [26.5, 87], [27, 93], [19, 94]], Color("#F9E8A8"), {"op": true, "rond": 1.0})
		for i in 2: d.lijn(20, 89.5 + i * 2.4, 25.5, 89.0 + i * 2.4, Color("#C79A45"))
	else:
		d.hoeken([[16, 86], [29, 85], [30, 97], [17, 97]], Color("#F7F8FB"), {"rand": 0.4, "rond": 1.5})
		d.lijn(17, 86.5, 23, 91, Color("#CBD3DF"))
		d.lijn(23, 91, 29, 85.5, Color("#CBD3DF"))
	d.hoeken([[12, 93.5], [33, 92], [33, 99], [12, 99]], C["jd"], {"rand": 0.4, "rond": 1.5})
	d.dy = dy

func _wenkbrauwen(_q: Array) -> void: pass

## Nadenken: een hand met drie nagels tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 84], [66, 81], [77, 98], [59, 98]], C["j"], {"rand": 0.6, "rond": 3.0, "glad": 1})
	d.hoeken([[53, 84], [64, 79.5], [66, 83], [55.5, 88]], C["jd"], {"rand": 0.4, "rond": 1.0})
	d.bol(57.0, 78.5, 6.8, 5.8, C["b"], {"e": 2.0, "rand": 0.6, "val": 1})
	for i in 3: d.bol(53.2 + i * 3.5, 74.8 - (0.8 if i == 1 else 0.0), 1.5, 1.7, R.WIT, {"rand": 0.3})
