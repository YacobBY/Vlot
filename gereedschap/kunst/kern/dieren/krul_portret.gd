# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Krul de slak, hoort bij krul.gd: een rond roomkleurig gezicht, twee ogen op steeltjes, en achter zijn schouder zijn oranje huisje met de spiraal.
## Zijn steeltjes vertellen hoe het met hem gaat: omhoog als hij blij is, slap opzij als hij sip is, en als hij denkt kijkt elk oog een andere kant op.
const Krul := preload("res://kern/dieren/krul.gd")

## Waar zijn ogen zijn, per gevoel: [afstand tot het midden, rij] voor links en rechts, en hoe ver een steeltje doorbuigt.
const STEEL := {
	"neutraal": [[13.0, 30.0], [13.0, 30.0], 2.0], "blij": [[15.5, 27.0], [15.5, 27.0], 4.0], "lacht": [[17.0, 27.0], [17.0, 27.0], 5.0], "sip": [[28.5, 54.0], [28.5, 54.0], 0.0],
	"schrik": [[13.5, 23.0], [13.5, 23.0], 0.0], "denkt": [[19.0, 35.0], [12.0, 24.0], 3.0], "boos": [[11.5, 35.0], [11.5, 35.0], 3.0],
}

func maten() -> Dictionary:
	return {"oog": [13.0, 30.0, 5.2, 6.2], "mond": [73.0, 7.5], "hoed": [50.0, 18.0], "hals": [86.0, 18.0], "wang": [14.5, 69.0], "trek": ["blos"]}

func lijf() -> void:
	_huisje(59.0, 60.0, 27.5, 28.5)
	var romp := [[27, 64], [61, 64], [63, 82], [71, 100], [17, 100], [25, 82]]
	d.hoeken(romp, _huid(), {"glad": 2, "rond": 5.0, "rand": 0.5, "val": 1})
	d.hoeken(romp, _huid(), {"glad": 2, "rond": 5.0, "yvan": 95.0})                                # onderaan geen randje
	d.bol(44, 108, 14, 26, C["l"], {"op": true, "e": 2.4, "plat": 0.3})                          # zijn voet, met rimpeltjes
	for i in 2: d.boog(44, 91 + i * 4, 8.0 + i * 1.5, -1.6, _huid().darkened(0.13))

func _huid() -> Color: return (C["b"] as Color).lerp(C["l"], 0.35)

func kop(m: Dictionary) -> void:
	var st: Array = _stelen()
	for s: float in [-1.0, 1.0]:
		var q: Array = st[0] if s < 0.0 else st[1]
		_steel(_voet(s), Vector2(44 + s * float(q[0]), float(q[1])), s * float(st[2]))
	d.bol(44, 66, 21.5, 17.0, _huid(), {"e": 2.3, "val": 3, "rand": 0.45})
	for s: float in [-1.0, 1.0]: d.bol(_voet(s).x, _voet(s).y - 1.5, 4.6, 5.0, _huid(), {"plat": 0.5})      # de steeltjes lopen over in zijn kop
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["wang"][0], m["wang"][1], 4.2, 2.5, BLOS.lerp(_huid(), 0.12))
		var q: Array = st[0] if s < 0.0 else st[1]
		_oogbol(44 + s * float(q[0]), float(q[1]), s, m["oog"])
	_mond(m)

## Waar zijn steeltjes heen gaan, en waar ze uit zijn kop komen (met een pan op is dat anders: krul@pan_portret.gd).
func _stelen() -> Array: return STEEL[gevoel]
func _voet(s: float) -> Vector2: return Vector2(44 + s * 8.0, 58)

func _steel(a: Vector2, b: Vector2, bocht: float) -> void:
	var een: Array = []
	var twee: Array = []
	var k := a.lerp(b, 0.5) + Vector2(-bocht, 0) if gevoel != "sip" else Vector2(b.x - signf(b.x - a.x) * 2.0, a.y - 34.0)      # sip: een boogje, en dan omlaag
	for i in 9:
		var t := i / 8.0
		var q := a.lerp(k, t).lerp(k.lerp(b, t), t)
		var r := (a.lerp(k, minf(t + 0.05, 1.0)).lerp(k.lerp(b, minf(t + 0.05, 1.0)), minf(t + 0.05, 1.0)) - q)
		if i == 8: r = b - k
		var n := r.normalized().orthogonal() * lerpf(4.4, 3.4, t)
		een.append([q.x + n.x, q.y + n.y])
		twee.push_front([q.x - n.x, q.y - n.y])
	d.hoeken(een + twee, _huid(), {"rond": 3.0, "rand": 0.45})

## Een oogbol op een steeltje. Is het oog dicht, dan is het een bolletje in de kleur van zijn lijf, met een boogje.
func _oogbol(x: float, y: float, s: float, q: Array) -> void:
	var r := 9.6 if gevoel != "schrik" else 11.0
	var toe := dicht and gevoel != "lacht" or gevoel == "lacht"
	d.bol(x, y, r, r, _huid() if toe else Krul.OOGWIT, {"e": 2.0, "rand": 0.5, "plat": 0.25})
	if toe:
		if gevoel == "lacht": d.boog(x, y + 2.0, 6.0, 5.0, OOG, 2)
		else: d.boog(x, y + 1.5, 5.6, -2.6, OOG, 2)
		return
	match gevoel:
		"schrik":
			d.stip(x, y, 3.4, 3.8, OOG)
			d.stip(x + 1.2, y - 1.4, 1.1, 1.1, GLANS)
		"denkt":
			d.stip(x + 1.8, y - 2.0, 4.8, 5.4, OOG)
			d.stip(x + 3.2, y - 4.0, 1.7, 1.7, GLANS)
		_:
			var laag := 1.4 if gevoel in ["sip", "boos"] else 0.4
			d.stip(x, y + laag, q[2], q[3], OOG)
			if gevoel == "blij":
				d.stip(x + 1.8, y - 1.8, 2.1, 2.1, GLANS)
				d.stip(x - 1.7, y + 3.0, 1.2, 1.2, GLANS)
			else:
				d.stip(x + 1.7, y - 1.6 + laag, 1.8, 1.8, GLANS)
				d.px(int(x - 2.0), int(y + 3.2 + d.dy), OOG.lightened(0.35))
			if gevoel == "sip": _lid(x, y, r - 1.0, s, -1.6, 2.6)
			elif gevoel == "boos": _lid(x, y, r - 1.0, s, -2.2, -3.2)

## Een zwaar ooglid over de hele bol: `scheef` > 0 hangt aan de buitenkant.
func _lid(x: float, y: float, r: float, s: float, af: float, scheef: float) -> void:
	var kleur: Color = _huid().darkened(0.09)
	for ix in range(floori(x - r), ceili(x + r)):
		var t := (ix + 0.5 - x) / r * s
		var grens := y + af + scheef * t
		for iy in range(floori(y - r), ceili(y + r)):
			if pow((ix + 0.5 - x) / r, 2) + pow((iy + 0.5 - y) / r, 2) > 1.0: continue
			if iy + 0.5 < grens - 1.0: d.px(ix, iy + int(d.dy), kleur)
			elif iy + 0.5 < grens: d.px(ix, iy + int(d.dy), kleur.darkened(0.42))

## Zijn huisje van opzij: dezelfde spiraal als op zijn lijf, elke winding met een eigen licht- en schaduwkant.
func _huisje(cx: float, cy: float, rx: float, ry: float) -> void:
	var naad := Art.rgb(Krul.NAAD)
	var oranje := Art.rgb(Krul.ORANJE)
	var licht := Art.rgb(Krul.ORANJE_L)
	for y in range(maxi(0, floori(cy - ry)), mini(Doek.H, ceili(cy + ry))):
		for x in range(maxi(0, floori(cx - rx)), mini(Doek.B, ceili(cx + rx))):
			var r := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
			var straal := r.length()
			if straal > 1.0: continue
			var f := fposmod(pow(straal, 0.82) / Krul.WINDING + Vector2(r.x, -r.y).angle() / TAU + 0.62, 1.0)
			var i := y * Doek.B + x
			var n := r * 0.55 * straal
			if straal > 0.10: n += r / straal * (f * 2.0 - 1.0) * 0.75
			d.kl[i] = naad if f < 0.12 or straal <= 0.10 else (licht if f > 0.42 and f < 0.72 else oranje)
			d.toon[i] = Doek.tint(n.x, n.y)

func _wenkbrauwen(_q: Array) -> void: pass
func _poot() -> void: pass                        # hij heeft er geen: hij denkt met zijn steeltjes
