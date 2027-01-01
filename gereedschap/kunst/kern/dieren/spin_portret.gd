# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Spin, hoort bij spin.gd: een donker rond hoofd met een licht gezicht achter een grote leesbril, een knot wol met twee breinaalden erin, en links en rechts haar kousen in acht kleuren.
## Haar knieen en haar breinaalden doen mee met het gevoel: omhoog van schrik en plezier, slap als ze sip is.
const Spin := preload("res://kern/dieren/spin.gd")

func maten() -> Dictionary:
	return {"oog": [12.6, 56.5, 5.2, 6.2], "mond": [75.0, 7.0], "hoed": [36.0, 18.0], "hals": [86.0, 16.0], "wang": [21.5, 70.0], "trek": ["blos"]}

func lijf() -> void:
	var op: float = {"blij": -5.0, "lacht": -8.0, "schrik": -11.0, "sip": 9.0, "boos": -2.0}.get(gevoel, 0.0)
	for i in 4:                                                                             # van achteren naar voren: de buitenste kousen eerst
		for s: float in [-1.0, 1.0]:
			if gevoel == "denkt" and s > 0.0 and i == 3: continue
			var x := 44 + s * (37.5 - i * 5.6)
			var y := 60.0 + i * 5.0 + op * (1.0 - i * 0.12)
			var k: Color = Spin.KOUS[i if s < 0.0 else 7 - i]
			d.hoeken([[44 + s * 16, 84], [x - s * 2, y - 5], [x + s * 2.6, y - 1], [44 + s * 20, 92]], C["b"], {"glad": 1, "rond": 3.0, "rand": 0.5})
			d.hoeken([[x - 4.2, y - 2], [x + 4.2, y - 2], [x + 4.6 + s * 1.5, 99], [x - 4.6 + s * 1.5, 99]], k, {"rond": 3.0, "rand": 0.5})
			d.hoeken([[x - 4.8, y - 4], [x + 4.8, y - 4], [x + 4.8, y + 2], [x - 4.8, y + 2]], k.lerp(Color.WHITE, 0.45), {"glad": 1, "rond": 2.0, "rand": 0.5})
			for j in 4: d.lijn(x - 3 + s * 0.5, y + 8 + j * 8, x + 2 + s * 0.5, y + 8 + j * 8, k.darkened(0.14))
	d.bol(44, 104, 17, 20, C["b"], {"e": 2.4})
	d.bol(44, 90, 13, 4.5, Spin.WOL, {"e": 2.6, "rand": 0.4})                                  # het boord van haar truitje

func kop(m: Dictionary) -> void:
	_knot()
	d.bol(44, 58, 27.5, 25.0, C["b"], {"e": 2.25, "val": 4})
	# haar lichte gezicht: twee bolle wangen en een punt haar ertussen
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11.0, 57, 13.0, 14.5, C["l"], {"op": true, "houd": false, "plat": 0.35, "e": 2.2})
	d.bol(44, 69, 21.0, 12.5, C["l"], {"op": true, "houd": false, "plat": 0.45, "e": 2.3})
	_ogen(m)
	_mond(m)

## Een knot wol met twee breinaalden erdoor: je ziet hun punt er aan de andere kant weer uit komen.
func _knot() -> void:
	var op: float = -5.5 if gevoel == "schrik" else (-1.5 if gevoel in ["blij", "lacht"] else 0.0)
	var hang := 4.0 if gevoel == "sip" else 0.0
	for s: float in [-1.0, 1.0]:
		var a := Vector2(44 - s * 23, 33.5 + op * 0.7 - hang * 0.3)
		var b := Vector2(44 + s * 25, 13 + op + hang)
		var n := (b - a).normalized().orthogonal() * 1.6
		var c := a.lerp(b, 0.16)
		d.hoeken([[a.x, a.y], [c.x + n.x, c.y + n.y], [b.x + n.x, b.y + n.y], [b.x - n.x, b.y - n.y], [c.x - n.x, c.y - n.y]], Spin.NAALD, {"rond": 1.0, "rand": 0.5})
		d.bol(b.x, b.y, 3.8, 3.8, Spin.KNOPJE[0 if s > 0.0 else 1], {"rand": 0.4, "e": 2.0})
	d.bol(44, 23.5, 13.5, 13.0, Spin.WOL, {"e": 2.0, "rand": 0.4, "plat": 0.1})
	_winding(44, 23.5, 13.0, 12.5)

## De draad om een bol wol: een bundel de ene kant op, en daaronder een bundel de andere kant op.
func _winding(cx: float, cy: float, rx: float, ry: float) -> void:
	var donker := Art.rgb(Spin.WOL_D)
	var een := Vector3(0.62, 0.70, 0.35).normalized()
	var twee := Vector3(-0.80, 0.50, 0.33).normalized()
	for y in range(maxi(0, floori(cy + d.dy - ry)), ceili(cy + d.dy + ry)):
		for x in range(floori(cx - rx), ceili(cx + rx)):
			var u := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy - d.dy) / ry)
			if u.length() > 0.96: continue
			var n := Vector3(u.x, u.y, sqrt(1.0 - u.length_squared()))
			var l := n.dot(een)
			if absf(l) > 0.52: l = n.dot(twee) + 0.07
			if fposmod(l * 3.9, 1.0) < 0.27: d.kl[y * Doek.B + x] = donker

## Een oog achter een glas: eerst het montuur, dan het glas, dan het oog zelf.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var toe := dicht or gevoel == "lacht"
	var glas := Color("#FBF8FF") if not toe else (C["l"] as Color).lerp(Color.WHITE, 0.35)
	d.stip(x, y, 11.0, 11.0, Spin.BRIL.darkened(0.28))
	d.stip(x, y - 0.4, 10.6, 10.6, Spin.BRIL)
	d.stip(x, y, 8.8, 8.8, glas)
	if s > 0.0: d.lijn(41.5, y - 2.5, 45.5, y - 2.5, Spin.BRIL, 2)
	super(x, y, rx, ry, s)
	if not toe: d.lijn(x + 3.5, y - 7.0, x + 6.0, y - 4.5, Color("#FFFFFF"))                   # het glas glimt

func _wenkbrauwen(q: Array) -> void:
	if not gevoel in ["sip", "schrik", "boos", "denkt"]: return
	super([q[0], float(q[1]) - 5.5, q[2], q[3]])

func _mondkleur() -> Color: return Color("#5B3A5E")

## Nadenken: met de teen van een kous aan haar kin.
func _poot() -> void:
	d.dy = 0.0
	var k: Color = Spin.KOUS[4]
	d.hoeken([[62, 99], [73, 99], [69, 88], [61, 84], [57, 89]], k, {"glad": 1, "rond": 3.0, "rand": 0.5})
	d.bol(58.5, 86.0, 6.6, 5.0, k, {"e": 2.3, "hoek": 24.0, "rand": 0.5, "val": 1})
	d.lijn(63, 93, 69, 93, k.darkened(0.14))
