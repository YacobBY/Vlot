# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Heremiet, hoort bij heremiet.gd: een rond abrikooskleurig gezicht met twee grote ogen op steeltjes, een stropdas, een grote schaar en een kleine met zijn sleutels, en achter hem zijn huis van vandaag.
## Het deksel van de theepot doet mee: het wipt op als hij lacht, en vliegt eraf van schrik. In heremiet@laars_portret.gd en heremiet@huisje_portret.gd is alleen `_huis()` anders.
const Heremiet := preload("res://kern/dieren/heremiet.gd")

## Waar zijn ogen zijn, per gevoel: [afstand tot het midden, rij] voor links en rechts.
const STEEL := {
	"neutraal": [[12.5, 40.0], [12.5, 40.0]], "blij": [[13.5, 38.0], [13.5, 38.0]], "lacht": [[14.0, 38.5], [14.0, 38.5]], "sip": [[21.0, 50.0], [21.0, 50.0]],
	"schrik": [[13.0, 31.0], [13.0, 31.0]], "denkt": [[15.0, 43.0], [11.5, 36.0]], "boos": [[11.5, 42.0], [11.5, 42.0]],
}

func maten() -> Dictionary:
	return {"oog": [12.5, 40.0, 5.0, 6.0], "mond": [73.0, 8.0], "hoed": [48.0, 20.0], "hals": [86.0, 18.0], "wang": [18.5, 69.0], "trek": ["blos"]}

func lijf() -> void:
	_huis()
	d.bol(44, 112, 25, 30, C["b"], {"e": 2.5, "rand": 0.4, "val": 2})
	d.bol(44, 108, 14, 22, C["l"], {"op": true, "e": 2.4, "plat": 0.3})
	# zijn stropdas
	d.hoeken([[41, 84], [47, 84], [46, 88.5], [42, 88.5]], Heremiet.DAS, {"rond": 1.5, "rand": 0.4})
	d.hoeken([[42, 88.5], [46, 88.5], [49, 98], [39, 98]], Heremiet.DAS, {"rond": 1.5, "rand": 0.4})
	d.lijn(41, 94, 47, 91, Heremiet.DAS_L, 2)

## Zijn huis van vandaag, achter hem. De rij waar het ophoudt is ongeveer 86.
func _huis() -> void:
	var op: float = {"schrik": -7.0, "lacht": -3.0, "blij": -1.5}.get(gevoel, 0.0)
	d.bol(85, 52, 6.5, 14, Heremiet.BLAUW_D, {"rand": 0.4})                                       # het oor
	d.bol(84.5, 52, 2.8, 9.0, Heremiet.DIEP, {"rand": 0.0})
	d.hoeken([[8, 62], [-2, 46], [-2, 34], [4, 34], [7, 44], [16, 50]], Heremiet.BLAUW, {"glad": 1, "rond": 3.0, "rand": 0.4})      # de tuit
	d.bol(44, 53, 39, 34, Heremiet.BLAUW, {"e": 2.15, "rand": 0.3})
	for q: Array in [[16, 42], [30, 30], [58, 30], [72, 42], [11, 57], [77, 57], [22, 56], [66, 56], [18, 71], [70, 71], [44, 27], [8, 70]]: d.bol(q[0], q[1], 2.5, 2.5, Heremiet.WIT, {"op": true, "e": 2.0})
	if op < -5.0: d.bol(44, 21.5, 16, 3.4, Heremiet.DIEP, {"e": 2.0, "rand": 0.3})
	d.bol(44, 15.5 + op, 18.0, 6.4, Heremiet.BLAUW, {"e": 2.2, "rand": 0.3, "ytot": 19.5 + op})
	d.bol(44, 19.5 + op, 18.5, 1.8, Heremiet.BLAUW_D, {"e": 2.8, "rand": 0.3})
	d.bol(44, 7.0 + op, 4.0, 3.6, Heremiet.KNOP, {"e": 2.0, "rand": 0.4})

func kop(m: Dictionary) -> void:
	var st: Array = STEEL[gevoel]
	for s: float in [-1.0, 1.0]:
		var q: Array = st[0] if s < 0.0 else st[1]
		var b := Vector2(44 + s * float(q[0]), float(q[1]))
		d.hoeken([[44 + s * 9 - 5.0, 62], [b.x - 3.8, b.y], [b.x + 3.8, b.y], [44 + s * 9 + 5.0, 62]], C["b"], {"rond": 3.0, "rand": 0.35})
	d.bol(44, 69, 25.0, 16.5, C["b"], {"e": 2.25, "val": 3, "rand": 0.35})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 9.0, 60.0, 5.2, 5.0, C["b"], {"plat": 0.5})
	d.bol(44, 78.5, 13.0, 5.5, C["l"], {"op": true, "houd": false, "e": 2.2, "plat": 0.2})
	for q: Array in [[44.0, 56.5, 2.0, 1.4], [27.0, 61.5, 1.8, 1.4], [61.0, 61.5, 1.8, 1.4]]: d.stip(q[0], q[1], q[2], q[3], C["e"])
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["wang"][0], m["wang"][1], 4.2, 2.4, Color("#F58F7C"))
		# een voelspriet naar elke kant
		var hang: float = {"sip": 12.0, "schrik": -8.0, "blij": -3.0, "lacht": -3.0}.get(gevoel, 0.0)
		d.lijn(44 + s * 15, 58, 44 + s * 27, 50 + hang, C["d"], 1, false)
		d.lijn(44 + s * 27, 50 + hang, 44 + s * 37, 52 + hang * 1.4, C["d"], 1, false)
		var q: Array = st[0] if s < 0.0 else st[1]
		_oogbol(44 + s * float(q[0]), float(q[1]), s, m["oog"])
	_mond(m)

func _oogbol(x: float, y: float, s: float, q: Array) -> void:
	var r := 9.6 if gevoel != "schrik" else 10.8
	var toe := dicht and gevoel != "lacht" or gevoel == "lacht"
	var donker := Color("#3A2D3E")
	d.bol(x, y, r, r, C["b"] if toe else Heremiet.OOGWIT, {"e": 2.0, "rand": 0.5, "plat": 0.25})
	if toe:
		if gevoel == "lacht": d.boog(x, y + 2.0, 6.0, 5.0, donker, 2)
		else: d.boog(x, y + 1.5, 5.6, -2.6, donker, 2)
		return
	match gevoel:
		"schrik":
			d.stip(x, y, 3.4, 3.8, donker)
			d.stip(x + 1.2, y - 1.4, 1.1, 1.1, GLANS)
		"denkt":
			d.stip(x + 1.8, y - 2.0, 4.8, 5.4, donker)
			d.stip(x + 3.2, y - 4.0, 1.7, 1.7, GLANS)
		_:
			var laag := 1.4 if gevoel in ["sip", "boos"] else 0.4
			d.stip(x, y + laag, q[2], q[3], donker)
			d.stip(x + 1.7, y - 1.8 + laag, 2.0, 2.0, GLANS)
			if gevoel == "blij": d.stip(x - 1.7, y + 3.0, 1.2, 1.2, GLANS)
			if gevoel in ["sip", "boos"]:
				var kleur: Color = C["d"]
				for ix in range(floori(x - r + 1), ceili(x + r - 1)):
					var t := (ix + 0.5 - x) / (r - 1.0) * s
					var grens := y + (-1.6 + 2.6 * t if gevoel == "sip" else -2.2 - 3.2 * t)
					for iy in range(floori(y - r + 1), ceili(y + r - 1)):
						if pow((ix + 0.5 - x) / (r - 1.0), 2) + pow((iy + 0.5 - y) / (r - 1.0), 2) > 1.0: continue
						if iy + 0.5 < grens - 1.0: d.px(ix, iy + int(d.dy), kleur)
						elif iy + 0.5 < grens: d.px(ix, iy + int(d.dy), kleur.darkened(0.42))

func _wenkbrauwen(_q: Array) -> void: pass
func _mondkleur() -> Color: return Color("#8F4A3C")

## Zijn scharen: links de grote, rechts de kleine, met de sleutelbos.
func voor(_m: Dictionary) -> void:
	var l: float = {"blij": -2.0, "lacht": -4.0, "schrik": -6.0, "sip": 7.0}.get(gevoel, 0.0)
	var wijd: float = {"schrik": 24.0, "lacht": 18.0, "boos": 2.0, "sip": 2.0}.get(gevoel, 10.0)
	d.dy = 0.0
	_schaar(12.0, 88.0 + l, wijd, 1.06)
	if gevoel != "denkt": _schaar(77.0, 82.0 + l, wijd, 0.76)
	_sleutels(77.0 if gevoel != "denkt" else 64.0, (88.0 + l) if gevoel != "denkt" else 91.0)

## Een ring met drie sleutels: eerst donker, en dan goud eroverheen, zodat je ze ook op zijn schaar ziet.
func _sleutels(x: float, y: float) -> void:
	for laag in 2:
		var k: Color = Color("#7A4A2A") if laag == 0 else Heremiet.GOUD
		for i in 28:
			var q := Vector2(x + cos(TAU * i / 28.0) * 3.6, y + sin(TAU * i / 28.0) * 3.6)
			if laag == 0: d.stip(q.x + 0.5, q.y + 0.5, 1.7, 1.7, k)
			else: d.px(floori(q.x), floori(q.y), k, false)
		for h: float in [-5.0, 0.0, 5.0]:
			var a := Vector2(x + h * 0.4, y + 3.6)
			var b := Vector2(x + h, y + 10.0)
			if laag == 0:
				for t in 8: d.stip(lerpf(a.x, b.x, t / 7.0) + 0.5, lerpf(a.y, b.y, t / 7.0) + 0.5, 1.6, 1.6, k)
			else:
				d.lijn(a.x, a.y, b.x, b.y, k, 1, false)
				d.px(floori(b.x) + 1, floori(b.y) - 1, k, false)

func _schaar(x: float, y: float, wijd: float, maat: float) -> void:
	for t: float in [-1.0, 1.0]:
		var h := deg_to_rad(t * (wijd - 8.0))
		var om := func(l: Array) -> Array:
			var uit: Array = []
			for q: Array in l:
				var v := Vector2((float(q[0]) - 4.0) * t, q[1]).rotated(h) * maat + Vector2(x + 4.0 * t * maat, y)
				uit.append([v.x, v.y])
			return uit
		d.hoeken(om.call([[1.5, 1.0], [9.0, 0.0], [11.2, -8.0], [9.4, -16.0], [2.4, -22.0], [4.4, -15.0], [4.6, -9.5], [2.4, -5.0]]), C["b"], {"glad": 1, "rond": 3.2, "rand": 0.45})
		d.hoeken(om.call([[10.0, -15.0], [8.4, -18.0], [2.4, -22.0], [4.2, -16.0]]), C["l"], {"glad": 1, "rond": 2.4, "rand": 0.3})
	d.bol(x, y + 3.5 * maat, 10.5 * maat, 9.0 * maat, C["b"], {"e": 2.3, "rand": 0.3})
	d.bol(x + 2.5 * maat, y + 1.0, 3.0 * maat, 2.4 * maat, C["e"], {"op": true, "plat": 0.5})
	d.bol(x, y + 16.0 * maat, 5.0 * maat, 7.0 * maat, C["t"], {"e": 2.6, "rand": 0.4})

## Nadenken: met zijn kleine schaar tegen zijn kin, en de sleutels eraan.
func _poot() -> void:
	d.dy = 0.0
	_schaar(63.0, 90.0, 2.0, 0.76)
