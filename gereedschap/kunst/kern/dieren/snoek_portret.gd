# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Snoek, hoort bij snoek.gd: recht van voren, met een brede platte snuit en een licht onderkaakje dat uitsteekt, een monocle aan een gouden ketting, een wit boordje en een wijnrode strik. Onderaan staat het water, met de koperen rand van zijn bak ervoor.
## Van schrik valt zijn monocle van zijn oog, en is hij sip, dan staat het water hem tot de kin.
const Snoek := preload("res://kern/dieren/snoek.gd")

var bak := true                   ## uit: hij zwemt in de haven (snoek@water_portret.gd)

func maten() -> Dictionary:
	return {"oog": [15.5, 43.0, 5.0, 6.0], "mond": [68.0, 16.0], "hoed": [26.0, 20.0], "hals": [84.0, 18.0], "wang": [24.0, 56.0], "trek": ["blos"]}

func lijf() -> void:
	# zijn staartvin achter zijn schouder, en twee vinnen
	var op: float = {"blij": -3.0, "lacht": -4.0, "schrik": -6.0, "sip": 8.0}.get(gevoel, 0.0)
	d.hoeken([[9, 76 + op], [6, 60 + op], [-3, 34 + op], [5, 38 + op], [11, 42 + op], [16, 37 + op], [23, 30 + op], [20, 58 + op], [18, 76 + op]], C["t"], {"rond": 3.0, "rand": 0.45})
	for q: Array in [[9, 64, 1, 40], [12, 64, 11, 45], [15, 64, 20, 37]]: d.lijn(q[0], q[1] + op, q[2], q[3] + op, (C["t"] as Color).darkened(0.18))
	d.hoeken([[-3, 34 + op], [5, 38 + op], [11, 42 + op], [16, 37 + op], [23, 30 + op], [22.5, 35 + op], [16, 42 + op], [11, 47 + op], [5, 43 + op], [-2, 39 + op]], (C["t"] as Color).lightened(0.28), {"op": true, "rond": 1.0})
	d.bol(15, 84 + op * 0.5, 5.5, 15, C["b"], {"rand": 0.4, "hoek": -6.0})
	d.bol(44, 108, 23, 36, C["b"], {"e": 2.5})
	d.bol(44, 108, 12, 32, C["l"], {"e": 2.4, "plat": 0.3, "op": true})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	# boordje en strik
	d.bol(44, 78, 19.5, 5.5, Snoek.BOORD, {"e": 2.6, "val": 2, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 2, 78], [44 + s * 14, 75], [44 + s * 11, 85]], Snoek.BOORD, {"rond": 1.5, "rand": 0.45})
		d.hoeken([[44, 83], [44 + s * 12, 77.5], [44 + s * 13, 89.5], [44, 86]], Snoek.STRIK, {"glad": 1, "rond": 2.5, "rand": 0.4})
	d.bol(44, 84.5, 3.4, 3.6, Snoek.STRIK, {"rand": 0.5})

func kop(m: Dictionary) -> void:
	var zak := open_ * 1.05
	if gevoel == "schrik": zak = 2.5 + mond * 3.0
	var y: float = m["mond"][0]
	# kieuwen opzij
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 23.5, 55, 7.5, 13.0, C["b"], {"rand": 0.45, "hoek": s * 10.0})
		d.boog(44 + s * 25.5, 60, 3.0, -2.0, C["d"])
	# zijn onderkaak: breder dan de bovenkant, en hij steekt uit
	d.bol(44, y + 1.5 + zak * 0.95, 20.5, 7.5 + zak * 0.25, C["l"], {"e": 2.4, "val": 3, "rand": 0.3})
	if zak > 1.0:
		d.stip(44, y - 0.5 + zak * 0.5, 16.0, 2.0 + zak * 0.62, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.0 + zak * 0.92, 9.0, 1.2 + zak * 0.16, TONG)
	# de kop: smal van boven, breed bij zijn snuit
	d.hoeken([[31, 24], [44, 21], [57, 24], [65, 38], [67, 52], [64, 64], [54, 69.5], [44, 70.5], [34, 69.5], [24, 64], [21, 52], [23, 38]], C["b"], {"glad": 2, "rond": 7.0, "val": 2})
	d.bol(44, 60.5, 19.0, 9.0, C["b"], {"e": 2.3, "plat": 0.35})
	d.hoeken([[39, 21], [49, 21], [47.5, 50], [44, 55], [40.5, 50]], C["d"], {"op": true, "glad": 1, "plat": 0.4})
	for q: Array in [[28.0, 30.0, 2.0, 1.6], [60.0, 30.0, 2.0, 1.6], [31.5, 56.0, 1.8, 1.4], [56.5, 56.0, 1.8, 1.4], [25.0, 53.0, 1.6, 1.3], [63.0, 53.0, 1.6, 1.3], [35.0, 26.0, 1.4, 1.1], [53.0, 26.0, 1.4, 1.1]]: d.stip(q[0], q[1], q[2], q[3], C["e"])
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 5.5, 59.5, 1.2, 1.6, (C["d"] as Color).darkened(0.3))
	_monocle_glas(m)
	_ogen(m)
	_monocle(m)
	_lip(y, zak)

## De lijn van zijn mond: breed, van kieuw tot kieuw, met een tandje aan elke kant.
func _lip(y: float, zak: float) -> void:
	var k := (C["d"] as Color).darkened(0.35)
	var by := y + 0.5
	if zak <= 1.0:
		match gevoel:
			"sip": d.boog(44, by + 1.0, 18.0, 3.6, k, 2)
			"boos": d.boog(44, by, 17.5, 1.4, k, 2)
			"denkt": d.lijn(28, by + 1.5, 59, by - 1.5, k, 2)
			"blij": d.boog(44, by - 4.0, 19.5, -5.5, k, 2)
			_: d.boog(44, by - 2.0, 18.5, -3.4, k, 2)
	if gevoel in ["sip", "schrik"]: return
	var ty := int(by + d.dy + {"blij": -2.0, "boos": -1.0, "denkt": -1.0}.get(gevoel, -1.0) + zak * 0.0)
	for x: int in [33, 54]:
		for iy in 3: for ix in 2: if not (iy == 0 and ix == (0 if x < 44 else 1)): d.px(x + ix, ty - 1 + iy + (1 if zak > 1.0 else 0), WIT)

func _monocle_glas(m: Dictionary) -> void:
	if gevoel == "schrik": return
	d.stip(44 + m["oog"][0], m["oog"][1], 9.2, 9.6, (C["b"] as Color).lerp(Color.WHITE, 0.38))

## De gouden ring, met een ketting naar zijn strik. Van schrik hangt hij eronder te bungelen.
func _monocle(m: Dictionary) -> void:
	var c := Vector2(44 + m["oog"][0], m["oog"][1])
	var r := 9.6
	if gevoel == "schrik":
		c = Vector2(67, 82)
		r = 6.0
		d.stip(c.x, c.y, r, r, Color("#D6ECEA"))
	for i in 64:
		var h := TAU * i / 64.0
		for dik in 2: d.px(floori(c.x + cos(h) * (r - dik * 0.8)), floori(c.y + sin(h) * (r - dik * 0.8) + d.dy), Snoek.GOUD if sin(h) < 0.35 else Snoek.GOUD.darkened(0.2), false)
	if not dicht: for q: Array in [[4, -6], [5, -5], [6, -4], [6, -3]]: d.px(floori(c.x + q[0] * r / 9.6), floori(c.y + q[1] * r / 9.6 + d.dy), GLANS)
	var a := c + Vector2(r * 0.72, r * 0.72) if gevoel != "schrik" else c + Vector2(-r * 0.7, -r * 0.7)
	var b := Vector2(50, 84)
	var n := 34
	for i in n + 1:
		var t := float(i) / n
		d.px(floori(lerpf(a.x, b.x, t) + sin(t * PI) * (5.0 if gevoel != "schrik" else 2.0)), floori(lerpf(a.y, b.y, t) + d.dy), Snoek.GOUD if i % 3 != 0 else Snoek.GOUD.darkened(0.3), false)

## Het water, en de koperen rand van zijn bak.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	var peil := {"sip": 84.0}.get(gevoel, 89.0) as float
	for x in Doek.B:
		var g := peil + sin(x * 0.28 + (1.5 if gevoel in ["blij", "lacht"] else 0.0)) * 0.9
		for y in range(floori(g), 93 if bak else Doek.H):
			var i := y * Doek.B + x
			var w := Color("#BCE7EC") if y > g + 1.5 else Snoek.SCHUIM
			if d.kl[i] >= 0: w = Color.hex((d.kl[i] << 8) | 255).lerp(w, 0.45 if y > g + 1.5 else 0.8)
			d.kl[i] = Art.rgb(w)
			d.toon[i] = Doek.VLAK
	if bak:
		d.hoeken([[-1, 92], [89, 92], [89, 99], [-1, 99]], Snoek.KOPER, {"rond": 2.0, "rand": 0.5})
		for x: int in [8, 44, 80]: d.stip(x, 95.0, 1.3, 1.3, Snoek.KOPER_D)
	for q: Array in [[13, 89.5, 1.8], [75, 89.0, 2.2], [69, 90.5, 1.4]]:                    # belletjes, alleen waar genoeg water staat
		if q[1] - q[2] < peil + 1.5: continue
		for i in 20: d.px(floori(q[0] + cos(TAU * i / 20.0) * q[2]), floori(q[1] + sin(TAU * i / 20.0) * q[2]), Snoek.SCHUIM)

func _mondkleur() -> Color: return (C["d"] as Color).darkened(0.35)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#33402F"))

## Nadenken: met een vin tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[20, 88], [26, 74], [33, 72], [34, 79], [31, 90]], C["t"], {"glad": 1, "rand": 0.6, "val": 1, "rond": 3.0})
	for i in 2: d.lijn(27 + i * 3, 76, 24 + i * 3, 85, (C["t"] as Color).darkened(0.2))
