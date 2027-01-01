# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Paling, hoort bij paling.gd: een glad pruimblauw gezicht met halfdichte ogen, een wenkbrauw omhoog, een vetkuif met een glans, een gouden tand, en een geruite strik op een lichte hals.
## Zijn kuif doet mee: die staat overeind van schrik, en hangt over zijn voorhoofd als hij sip is.
const Paling := preload("res://kern/dieren/paling.gd")

func maten() -> Dictionary:
	return {"oog": [13.5, 48.0, 5.0, 5.6], "mond": [66.0, 15.0], "hoed": [32.0, 20.0], "hals": [86.0, 14.0], "wang": [20.5, 58.5], "trek": ["blos", "slaperig"]}

func lijf() -> void:
	# zijn vinnen, en zijn hals met een lichte buik
	var op: float = {"blij": -3.0, "lacht": -5.0, "schrik": -8.0, "sip": 6.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 16, 88], [44 + s * 24, 78 + op], [44 + s * 35, 72 + op], [44 + s * 38, 80 + op], [44 + s * 36, 88 + op * 0.6], [44 + s * 24, 97]], C["e"], {"glad": 1, "rond": 3.0, "rand": 0.5})
		for q: Array in [[22, 88, 35, 77], [22, 91, 36, 83]]: d.lijn(44 + s * q[0], q[1], 44 + s * q[2], q[3] + op, C["d"])
	d.hoeken([[27, 60], [61, 60], [62, 80], [66, 99], [22, 99], [26, 80]], C["b"], {"glad": 1, "rond": 6.0, "rand": 0.3})
	d.bol(44, 98, 13.5, 22, C["l"], {"op": true, "e": 2.6, "plat": 0.3})
	d.lijn(28, 80, 26, 96, Paling.GLANS, 2)
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_strik()

func _strik() -> void:
	d.bol(44, 81.5, 16.5, 4.6, Paling.WIT_, {"e": 2.6, "rand": 0.35, "val": 1})
	for s: float in [-1.0, 1.0]:
		var p := [[44 + s * 1, 85], [44 + s * 15, 78.5], [44 + s * 17, 86], [44 + s * 15, 93.5], [44 + s * 1, 88]]
		d.hoeken(p, Paling.STRIK, {"glad": 0, "rond": 2.5, "rand": 0.45, "val": 1})
		for i in 3: d.hoeken([[44 + s * (4 + i * 4.5), 78], [44 + s * (5.6 + i * 4.5), 78], [44 + s * (5.6 + i * 4.5), 95], [44 + s * (4 + i * 4.5), 95]], Paling.STRIK_D.lerp(Paling.STRIK, 0.35), {"op": false, "rond": 0.5, "yvan": 81.0 - i * 1.0, "ytot": 91.0 + i * 1.0})
		d.hoeken([[44 + s * 3, 85.5], [44 + s * 16, 85.0], [44 + s * 16, 87.0], [44 + s * 3, 87.0]], Paling.STRIK_D, {"rond": 0.5})
	d.bol(44, 86.5, 3.6, 4.0, Paling.STRIK_D, {"rand": 0.5})

func kop(m: Dictionary) -> void:
	d.bol(44, 48, 24.5, 21.0, C["b"], {"e": 2.3, "val": 3})
	# een brede, platte snuit
	d.bol(44, 62.0, 25.0, 13.0, C["b"], {"e": 2.35, "plat": 0.45, "val": 3})
	d.bol(44, 72.0 + open_ * 0.45, 19.0, 6.5 + open_ * 0.25, C["l"], {"e": 2.3, "val": 2, "rand": 0.3})
	d.bol(44, 62.0, 24.5, 9.4, C["b"], {"e": 2.4, "plat": 0.45})
	d.bol(33.0, 41.0, 4.6, 2.2, Paling.GLANS, {"op": true, "hoek": -18.0, "e": 2.0, "toon": Doek.VLAK})
	d.bol(27.5, 47.0, 1.6, 2.6, Paling.GLANS, {"op": true, "e": 2.0, "toon": Doek.VLAK})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 4.0, 60.5, 1.2, 1.0, C["d"])
	_ogen(m)
	_mond(m)
	_kuif_()

## Zijn vetkuif: een golf die naar voren slaat.
func _kuif_() -> void:
	var op: float = {"schrik": -9.0, "lacht": -2.0, "blij": -1.0, "sip": 7.0, "boos": 2.0}.get(gevoel, 0.0)
	var scheef: float = {"sip": 3.0, "denkt": -2.0}.get(gevoel, 0.0)
	d.hoeken([[22, 37], [21, 27], [27, 15 + op * 0.7], [38, 7 + op], [53 + scheef, 5 + op], [65 + scheef, 11 + op], [69, 21 + op * 0.8], [63, 29 + op * 0.4], [55, 25 + op * 0.3], [47, 29], [36, 33]], Paling.KUIF, {"glad": 1, "rond": 5.0, "rand": 0.35, "val": 2})
	d.hoeken([[60, 18 + op * 0.8], [68, 20 + op * 0.8], [68, 30 + op * 0.4], [60, 33 + op * 0.3], [54, 28 + op * 0.3]], Paling.KUIF, {"glad": 1, "rond": 3.0, "rand": 0.5})
	for q: Array in [[29, 21, 40, 12], [33, 25, 46, 14], [39, 27, 52, 17]]: d.lijn(q[0], q[1] + op * 0.6, q[2] + scheef, q[3] + op * 0.9, Paling.KUIF_L)

func _wenkbrauwen(q: Array) -> void:
	var k := Paling.KUIF
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - 8.0
		var st: Array = {"neutraal": [-3.5, -1.5] if s > 0.0 else [0.0, 0.5], "blij": [-3.0, 1.0], "lacht": [-1.0, 1.0], "sip": [-1.0, 4.0], "schrik": [-5.0, 1.5], "denkt": [-4.5, 0.5] if s > 0.0 else [0.0, 0.0], "boos": [1.5, -4.0]}[gevoel]
		d.lijn(x - s * 5.5, y + st[0] - st[1] * 0.5, x + s * 5.5, y + st[0] + st[1] * 0.5, k, 2)

func _mondkleur() -> Color: return Color("#3C3A60")

## Een brede, gladde lach die aan een kant omhoog trekt, met een gouden tand.
func _mond_zelf(m: Dictionary, _laag: float) -> void:
	var y: float = m["mond"][0]
	var k := _mondkleur()
	if mond == 0 and gevoel != "lacht":
		match gevoel:
			"sip": d.boog(44, y + 4.0, 15.0, 3.6, k, 2)
			"boos": d.boog(44, y + 3.0, 15.0, 1.8, k, 2)
			"schrik": d.stip(44, y + 3.0, 4.0, 3.0, MOND_D)
			"denkt": d.lijn(31, y + 3.5, 58, y + 0.0, k, 2)
			_:
				var diep := 5.0 if gevoel == "blij" else 3.4
				for x in range(25, 64):
					var t := (x - 25) / 38.0
					for dik in 2: d.px(x, roundi(y + 1.0 - t * 3.0 + sin(t * PI) * diep) + dik + int(d.dy), k)
		return
	var hoog := 2.5 + open_ * 0.75
	if gevoel in ["schrik", "sip", "boos"]:
		d.stip(44, y + 3.0 + open_ * 0.4, 9.0 if gevoel != "schrik" else 6.5, hoog * 0.8, MOND_D)
		d.stip(44, y + 3.5 + open_ * 0.75, 5.5, hoog * 0.3, TONG)
	else:
		for x in range(28, 62):
			var t := (x - 28) / 33.0
			var boven := y + 1.0 - t * 2.5
			var h := sin(pow(t, 0.9) * PI) * hoog * 1.1
			for iy in range(floori(boven), ceili(boven + h)): d.px(x, iy + int(d.dy), MOND_D if iy < boven + h * 0.6 else TONG)
		for ix in 3: for iy in 3: if not (ix == 2 and iy == 2): d.px(50 + ix, int(y) + iy + int(d.dy), Paling.GOUD)
		d.px(50, int(y) + int(d.dy), GLANS)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#25233B"))

## Zijn oogleden hangen halverwege: hij heeft alles al gezien.
func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, kleur: Color) -> void:
	if gevoel == "neutraal": super(x, y, rx, ry, s, -ry * 0.28, 0.0, kleur)
	else: super(x, y, rx, ry, s, af, scheef, kleur)

## Nadenken: met een vin tegen zijn kin, als iemand die een prijs bedenkt.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[62, 99], [58, 88], [55, 78], [60, 74], [67, 79], [74, 88], [76, 99]], C["e"], {"glad": 1, "rand": 0.55, "rond": 3.0, "val": 1})
	for q: Array in [[63, 94, 59, 79], [68, 95, 64, 81]]: d.lijn(q[0], q[1], q[2], q[3], C["d"])
