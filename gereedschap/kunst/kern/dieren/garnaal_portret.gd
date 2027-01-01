# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Garnaal, hoort bij garnaal.gd: een rond zalmroze kopje met grote vragende ogen, zijn bril op zijn voorhoofd (daar zoekt hij hem nooit), voelsprieten met zeegroene lintjes, en een leeg geel briefje op zijn borst.
## Denkt hij na, dan gaat er iets mis: er komen wolkjes uit zijn hoofd. Van schrik valt zijn bril bijna op zijn neus.
const Garnaal := preload("res://kern/dieren/garnaal.gd")

var gevonden := false             ## zijn bril staat op zijn neus (garnaal@bril_portret.gd)

func maten() -> Dictionary:
	return {"oog": [13.0, 58.0, 5.6, 7.0], "mond": [73.0, 6.5], "hoed": [40.0, 20.0], "hals": [84.0, 16.0], "wang": [17.5, 69.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 116, 25, 34, C["b"], {"e": 2.4, "rand": 0.3})
	d.bol(44, 116, 14, 30, C["l"], {"op": true, "e": 2.4, "plat": 0.3})
	for i in 2: d.boog(44, 90 + i * 5, 13.0, -1.8, Garnaal.STREEP, 2)
	# een briefje op zijn borst: met streepjes, want hij is vergeten wat erop moest
	d.hoeken([[52, 85], [68, 82], [71, 98], [54, 99]], Garnaal.BRIEF, {"rond": 1.5, "rand": 0.45, "val": 1})
	for i in 3: d.lijn(56, 89 + i * 3, 66 - i * 2, 87 + i * 3, Garnaal.BRIEF_D)
	d.stip(60.5, 84.5, 1.6, 1.6, Color("#C9605A"))
	for s: float in [-1.0, 1.0]:                                                             # twee kleine knijpertjes
		if s > 0.0 and gevoel == "denkt": continue
		var op: float = {"blij": -4.0, "lacht": -5.0, "schrik": -7.0, "sip": 5.0}.get(gevoel, 0.0)
		var x := 44 + s * 33.0
		var y := 90.0 + op
		d.hoeken([[44 + s * 22, 96], [x - s * 3, y + 4], [x + s * 2, y + 7], [44 + s * 26, 99]], C["t"], {"rond": 2.0, "rand": 0.5})
		for t: float in [-1.0, 1.0]: d.bol(x + t * 2.8, y - 2.0, 2.3, 5.4, C["t"], {"rand": 0.5, "hoek": t * 12.0})

## Een spriet in een boog, met twee lintjes.
func _spriet(s: float) -> void:
	var q: Array = {"perk": [28.0, 3.0], "hang": [40.0, 50.0], "plat": [38.0, 26.0], "scheef": [33.0, 12.0] if s < 0.0 else [22.0, 2.0]}.get(oor, [33.0, 9.0])
	var a := Vector2(44 + s * 8, 40)
	var k := Vector2(44 + s * 15, minf(float(q[1]) + 2.0, 16.0))
	var b := Vector2(44 + s * float(q[0]), q[1])
	var vorig := a
	for i in 16:
		var t := (i + 1) / 16.0
		var w := a.lerp(k, t).lerp(k.lerp(b, t), t)
		d.lijn(vorig.x, vorig.y, w.x, w.y, Garnaal.SPRIET, 2, false)
		vorig = w
	for t: float in [0.52, 0.86]:
		var w := a.lerp(k, t).lerp(k.lerp(b, t), t)
		for z: float in [-1.0, 1.0]: d.hoeken([[w.x, w.y], [w.x + z * 5.5, w.y - 3.4], [w.x + z * 5.5, w.y + 3.8]], Garnaal.LINT, {"rond": 1.2, "rand": 0.45})
		d.bol(w.x, w.y + 0.3, 1.8, 1.8, Garnaal.LINT.darkened(0.2), {"rand": 0.3})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _spriet(s)
	d.hoeken([[39, 38], [44, 26], [49, 38]], Garnaal.STREEP, {"rond": 2.0, "rand": 0.4})            # het puntje op zijn kop
	d.bol(44, 58, 27.0, 23.0, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 67, 26.5, 14.0, C["b"], {"e": 2.2, "plat": 0.45, "val": 2})
	for s: float in [-1.0, 1.0]:                                                             # witte strepen opzij van zijn kop, net als op zijn staart. Geen licht snuitje: dat leek op een varken
		for i in 2: d.hoeken([[44 + s * 28, 53 + i * 9], [44 + s * 19.5, 51.5 + i * 9.5], [44 + s * 19.0, 54.0 + i * 9.5], [44 + s * 28, 57 + i * 9]], C["l"], {"op": true, "rond": 1.5})
	_ogen(m)
	_mond(m)

## Zijn bril, op zijn voorhoofd. Of eindelijk op zijn neus.
func voor(_m: Dictionary) -> void:
	if gevonden: return _neusbril()
	var y := 43.0 + ({"schrik": 4.0, "sip": 2.0, "lacht": -2.0, "denkt": -1.0}.get(gevoel, 0.0) as float)
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 10.5, y, 9.0, 6.0, Garnaal.BRIL, {"e": 2.6, "rand": 0.4, "val": 1})
		d.bol(44 + s * 10.5, y, 6.8, 4.0, Garnaal.GLAS, {"e": 2.5, "toon": Doek.VLAK})
		d.lijn(44 + s * 10.5 - 3, y + 1, 44 + s * 10.5 + 1, y - 3, Color.WHITE)
		d.lijn(44 + s * 19.0, y - 1, 44 + s * 24.0, y + 3, Garnaal.BRIL, 2)
	d.hoeken([[42, y - 1.5], [46, y - 1.5], [46, y + 1], [42, y + 1]], Garnaal.BRIL, {"rond": 0.5})
	if gevoel == "denkt":                                                                        # daar gaat het
		d.dy = 0.0
		for q: Array in [[61, 21, 4.4, 3.2], [68, 12, 5.8, 4.2], [60, 4, 4.2, 3.0]]: d.bol(q[0], q[1], q[2], q[3], Garnaal.WOLK, {"e": 2.0, "rand": 0.25})

## Twee ronde glazen om zijn ogen heen, met een glimp licht.
func _neusbril() -> void:
	for s: float in [-1.0, 1.0]:
		var c := Vector2(44 + s * 13.0, 58.0)
		for i in 80:
			var h := TAU * i / 80.0
			for dik in 2: d.px(floori(c.x + cos(h) * (10.8 - dik * 0.9)), floori(c.y + sin(h) * (11.0 - dik * 0.9) + d.dy), Garnaal.BRIL if sin(h) > -0.35 else Garnaal.BRIL.lightened(0.18), false)
		for q: Array in [[5, -7], [6, -6], [7, -5], [7, -4]]: d.px(floori(c.x + q[0]), floori(c.y + q[1] + d.dy), GLANS)
		d.lijn(44 + s * 23.5, 56, 44 + s * 27.0, 54, Garnaal.BRIL, 2)
	d.lijn(42, 56, 46, 56, Garnaal.BRIL, 2)

func _mondkleur() -> Color: return Color("#9C5250")

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#4A2F42"))

## Nadenken: een knijpertje tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[66, 99], [64, 90], [60, 85], [56, 88], [58, 99]], C["t"], {"rond": 2.0, "rand": 0.5})
	for t: float in [-1.0, 1.0]: d.bol(58 + t * 2.6, 81.5, 2.2, 5.0, C["t"], {"rand": 0.5, "hoek": t * 10.0})
