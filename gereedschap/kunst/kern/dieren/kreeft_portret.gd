# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/heremiet_portret.gd"
## Het portret van Kreeft, hoort bij kreeft.gd: een blauw gezicht met twee ogen op steeltjes, zijn rode pet achterstevoren (je ziet het bandje, de klep zit in zijn nek), een achteruitkijkspiegel, lange sprieten, en twee grote scharen met oranje punten.
## Zijn ogen en zijn scharen komen van Heremiet. Zijn pet vliegt op van schrik, en zijn sprieten hangen als hij sip is.
const Kreeft := preload("res://kern/dieren/kreeft.gd")

func lijf() -> void:
	d.bol(44, 114, 27, 32, C["b"], {"e": 2.5, "rand": 0.4, "val": 2})
	d.bol(44, 110, 15, 24, C["l"], {"op": true, "e": 2.4, "plat": 0.3})
	for i in 2: d.boog(44, 91 + i * 5, 14.0, -2.0, Kreeft.NAAD, 2)

func kop(m: Dictionary) -> void:
	var st: Array = STEEL[gevoel]
	var hang: float = {"sip": 26.0, "schrik": -6.0, "blij": -2.0, "lacht": -3.0, "boos": 6.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:                                                             # lange sprieten, met een bocht
		var a := Vector2(44 + s * 7, 58)
		var k := Vector2(44 + s * 26, 22 + hang * 0.5)
		var b := Vector2(44 + s * 42, 10 + hang * 1.6)
		var vorig := a
		for i in 14:
			var t := (i + 1) / 14.0
			var q := a.lerp(k, t).lerp(k.lerp(b, t), t)
			d.lijn(vorig.x, vorig.y, q.x, q.y, Kreeft.SPRIET, 2, false)
			vorig = q
	_spiegel()
	_pet()
	for s: float in [-1.0, 1.0]:
		var q: Array = st[0] if s < 0.0 else st[1]
		var b := Vector2(44 + s * float(q[0]), float(q[1]))
		d.hoeken([[44 + s * 9 - 5.0, 62], [b.x - 3.8, b.y], [b.x + 3.8, b.y], [44 + s * 9 + 5.0, 62]], C["b"], {"rond": 3.0, "rand": 0.35})
	d.bol(44, 68, 25.0, 17.0, C["b"], {"e": 2.3, "val": 3, "rand": 0.35})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 9.0, 58.5, 5.2, 5.0, C["b"], {"plat": 0.5})
	d.bol(44, 77.5, 14.0, 6.0, C["l"], {"op": true, "houd": false, "e": 2.2, "plat": 0.2})
	d.boog(44, 57.0, 9.0, 3.0, Kreeft.NAAD, 1)
	for q: Array in [[26.5, 62.0, 1.9, 1.5], [61.5, 62.0, 1.9, 1.5], [22.5, 67.5, 1.4, 1.2], [65.5, 67.5, 1.4, 1.2]]: d.stip(q[0], q[1], q[2], q[3], C["e"])
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["wang"][0], m["wang"][1] + 3.0, 4.0, 2.3, Color("#EFA0A0"))
		var q: Array = st[0] if s < 0.0 else st[1]
		_oogbol(44 + s * float(q[0]), float(q[1]), s, m["oog"])
	_mond(m)

## Zijn pet, achterstevoren: van voren zie je een rode bol, met onderaan het bandje en het gaatje erboven.
func _pet() -> void:
	var op: float = {"schrik": -9.0, "lacht": -2.0, "blij": -1.0, "sip": 9.0, "boos": 3.0}.get(gevoel, 0.0)
	var y := 34.0 + op
	d.bol(44, y + 4.0, 22.0, 18.0, Kreeft.PET, {"e": 2.2, "rand": 0.35})
	for s: float in [-1.0, 1.0]: d.boog(44 + s * 10.5, y + 12.0, 6.5, 22.0, Kreeft.PET_D, 1)
	d.hoeken([[33, y + 13], [36, y + 6], [44, y + 3], [52, y + 6], [55, y + 13]], C["b"], {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.hoeken([[22, y + 12], [66, y + 12], [67, y + 18], [21, y + 18]], Kreeft.PET_D, {"rond": 1.5, "rand": 0.3})
	d.bol(44, y - 13.5, 3.0, 2.0, Kreeft.PET_D, {"rand": 0.4})

## De achteruitkijkspiegel op een stang: wij zien de achterkant, van chroom.
func _spiegel() -> void:
	var op: float = {"schrik": -6.0, "sip": 6.0}.get(gevoel, 0.0)
	d.hoeken([[62, 42 + op], [65, 40 + op], [75, 26 + op], [72, 24 + op]], Kreeft.LIJST, {"rond": 1.0, "rand": 0.3})
	d.bol(74, 19 + op, 11.5, 9.0, Kreeft.LIJST, {"e": 2.5, "rand": 0.4, "hoek": 12.0})
	d.bol(74, 19 + op, 9.2, 6.8, Kreeft.CHROOM, {"e": 2.5, "hoek": 12.0, "plat": 0.1})
	d.lijn(69, 20 + op, 74, 15 + op, Color.WHITE, 1)
	d.lijn(72, 21 + op, 77, 16 + op, Color.WHITE, 1)

func _mondkleur() -> Color: return Color("#27406F")

func voor(_m: Dictionary) -> void:
	var l: float = {"blij": -2.0, "lacht": -4.0, "schrik": -6.0, "sip": 8.0}.get(gevoel, 0.0)
	var wijd: float = {"schrik": 24.0, "lacht": 18.0, "boos": 2.0, "sip": 2.0}.get(gevoel, 10.0)
	d.dy = 0.0
	_met_punt(11.5, 87.0 + l, wijd, 1.10)
	if gevoel != "denkt": _met_punt(77.0, 88.0 + l, wijd, 1.0)

## De schaar van Heremiet, met oranje punten.
func _met_punt(x: float, y: float, wijd: float, maat: float) -> void:
	var was := C
	C = C.merged({"l": Kreeft.NAAD}, true)
	_schaar(x, y, wijd, maat)
	C = was

func _poot() -> void:
	d.dy = 0.0
	_met_punt(66.0, 89.0, 2.0, 0.92)
