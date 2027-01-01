# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Zwaan, hoort bij zwaan.gd: een witte kop op een lange hals, een knotje van veren met een roze lint, lange wimpers, een oranje snavel met een zwarte knobbel, en de rand van haar tutu onder in beeld.
## Haar snavel gaat verder open dan die van wie ook: dat is haar grote mond.
const Z := preload("res://kern/dieren/zwaan.gd")

func maten() -> Dictionary:
	return {"oog": [13.5, 45.0, 4.9, 6.0], "mond": [60.0, 13.0], "hoed": [30.0, 17.0], "hals": [84.0, 13.0], "wang": [19.0, 56.5], "trek": ["blos", "wimper"]}

func lijf() -> void:
	# haar vleugels en haar borst, en de tutu eronder
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 27, 88, 12.5, 15, C["d"], {"rand": 0.4, "hoek": s * 24.0, "e": 2.3})
		d.bol(44 + s * 22, 86, 11.5, 15, C["b"], {"rand": 0.35, "hoek": s * 18.0, "e": 2.3})
	d.bol(44, 90, 22, 22, C["b"], {"e": 2.4})
	d.hoeken([[2, 91], [14, 86.5], [44, 85], [74, 86.5], [86, 91], [88, 99], [0, 99]], Z.ROZE_D, {"rond": 3.0, "val": 2})      # tule met plooien
	for i in 15:
		var u := (i - 7) / 7.0
		var x := 44 + u * 41.0
		var y := 84.5 + u * u * 5.0 + (1.4 if i % 2 == 0 else 0.0)
		d.hoeken([[x - 3.2 - u, 99], [x - 4.0, y + 2.4], [x, y], [x + 4.0, y + 2.4], [x + 3.2 - u, 99]], [Z.ROZE_L, Z.ROZE][i % 2], {"glad": 1, "rond": 2.0, "rand": 0.2})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	d.hoeken([[32, 50], [56, 50], [55, 62], [56, 71], [61, 79], [60, 87], [28, 87], [27, 79], [32, 71], [33, 62]], C["b"], {"glad": 2, "rond": 5.0})

func kop(m: Dictionary) -> void:
	_knotje()
	d.bol(44, 44, 23.0, 20.5, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 53, 22.5, 13.5, C["b"], {"e": 2.2, "plat": 0.6, "val": 2})
	_ogen(m)
	_mond(m)

## Het knotje: een bol van veren met een krul erin en een roze lint erom, en een veertje dat eruit piept. Van schrik staan er drie overeind.
func _knotje() -> void:
	var op: float = {"schrik": -2.0, "sip": 2.0, "lacht": -1.0}.get(gevoel, 0.0)
	for q: Array in ([[-8, -7, -38.0], [8, -7, 38.0], [0, -9.5, 0.0]] if gevoel == "schrik" else [[10.5, -5.0, 58.0]]):
		d.bol(44 + q[0], 16 + op + q[1], 2.2, 5.6, C["d"], {"hoek": q[2], "rand": 0.3, "e": 1.8})
	d.bol(44, 15.5 + op, 12.5, 10.0, C["b"], {"e": 2.2, "rand": 0.3, "val": 2})
	d.boog(43, 13.0 + op, 7.5, 3.4, C["d"])
	d.boog(45, 14.5 + op, 4.5, 2.0, C["d"])
	d.boog(45.5, 17.0 + op, 5.5, -2.4, C["d"])
	d.hoeken([[31.5, 21.5 + op], [44, 24.4 + op], [56.5, 21.5 + op], [56.5, 25.8 + op], [44, 28.8 + op], [31.5, 25.8 + op]], Z.ROZE, {"rond": 2.0, "rand": 0.4, "val": 1})
	for s: float in [-1.0, 1.0]: d.hoeken([[58, 25 + op], [67 + s, 19.5 + op + (s + 1) * 4.5], [69 + s * 0.5, 25.5 + op + (s + 1) * 5.0]], Z.ROZE, {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.bol(58, 25.5 + op, 2.8, 2.8, Z.ROZE_D, {"rand": 0.4})

func _wenkbrauwen(q: Array) -> void:
	super(q)
	if gevoel in ["neutraal", "denkt"] and not dicht:              # een opgetrokken wenkbrauw: vertel mij wat
		for s: float in ([1.0] if gevoel == "neutraal" else []): d.boog(44 + s * q[0], q[1] - q[3] - 3.0, 4.6, 2.0, Color("#9C98AC"), 1)

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var b: float = m["mond"][1]
	var e: Color = C["e"]
	var zak := open_ * 2.1
	if gevoel == "schrik": zak = 5.0 + mond * 5.0
	if slaapt: zak = open_
	d.hoeken([[44 - b * 0.72, y - 5.6], [44 - b * 0.34, y - 10.0], [44 + b * 0.34, y - 10.0], [44 + b * 0.72, y - 5.6], [44 + b * 1.06, y + 1.0], [44 - b * 1.06, y + 1.0]], Z.ZWART, {"glad": 1, "rond": 2.0, "val": 1})      # het zwart om de voet van haar snavel
	if zak > 1.0:
		d.bol(44, y + zak * 0.62, b * 0.84, 4.0 + zak * 0.62, e.darkened(0.14), {"e": 2.4, "val": 2})
		d.stip(44, y + zak * 0.52, b * 0.70, 2.2 + zak * 0.52, MOND_D)
		if zak > 4.0: d.stip(44, y + zak * 0.86, b * 0.42, 1.2 + zak * 0.20, TONG)
	else: d.bol(44, y + 3.0, b * 0.74, 4.0, e.darkened(0.14), {"e": 2.4, "val": 2})
	d.bol(44, y - 1.0, b, 5.6, e, {"e": 2.3, "val": 1})
	d.bol(44, y - 4.6, b * 0.46, 5.0, e, {"e": 2.0, "plat": 0.2})
	d.bol(44, y + 2.2, 3.4, 2.2, Z.ZWART, {"op": true, "plat": 0.5})
	d.bol(44, y - 9.6, 4.2, 3.4, Z.ZWART, {"rand": 0.2})                                     # de knobbel
	d.lijn(43, y - 11.6, 45, y - 11.6, Z.ZWART.lightened(0.3))
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 3.8, y - 3.4, 1.0, 1.4, e.darkened(0.4))
	var k := e.darkened(0.40)
	if zak <= 1.0:
		match gevoel:
			"sip": d.boog(44, y + 3.2, b * 0.8, 3.0, k)
			"boos": d.boog(44, y + 2.6, b * 0.7, 1.5, k, 2)
			"denkt": d.lijn(38, y + 2.6, 51, y + 0.6, k)
			"blij": d.boog(44, y + 0.2, b * 0.92, -3.4, k)
			_: d.boog(44, y + 1.0, b * 0.85, -2.0, k)

## Nadenken: de punt van haar vleugel tegen haar snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 72], [60, 64], [64, 67], [75, 88], [70, 97], [57, 92]], C["b"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(59 + i * 4, 76 + i * 3, 62 + i * 4, 84 + i * 3, C["d"])
