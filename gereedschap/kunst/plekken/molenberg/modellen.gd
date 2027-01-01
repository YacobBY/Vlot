# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen van het dorp van dichtbij: dezelfde als het molentje in de verte op de weg, in de wei en bij Kip (creme lijf, rode kap, houten omloop, groene deur).
## De onderkant wordt geverfd. Verder: de kast aan een steel die een kwast hoort te zijn, de ladder, het lege bordje en de wolk die blaast.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Lente := preload("res://plekken/kippenhof/lente.gd")

const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
static var VERF: Array = Palet.BLAUW             ## kast, kwast en pot nemen deze kleur; zie _in_kleur()
const Spoor := preload("res://plekken/spoorlijn/modellen.gd")
const OOG := Color("#4A3F47")
const LEVEND := ["wieken_", "wolk_", "raam_", "vogeltje"]

const OMLOOP := 26               ## zo hoog zit de houten omloop
const KAP := 59                  ## hier begint de kap
const TOP := 80                  ## hier zit het vosje: een plat stukje van planken
const NAAF := Vector3(17, 65, 0) ## het midden van de wieken
const WIEK := 28.0               ## zo lang is een wiek

static func tabel() -> Dictionary:
	return {"molen": func(_p := {}): return _glad(Art.bak(_molen(0))), "molenvorm": func(_p := {}): return _molen(0), "verf_": verf, "wieken_": wieken, "ladder_": ladder, "bordje": bordje, "kast_": kast, "krimpt_": krimpt, "kwast_": func(p := {}): return _in_kleur(p, func(): return kwast(p)),
		"verfpot": func(p := {}): return _in_kleur(p, func(): return verfpot(p)), "wolk_": wolk, "raam_": raam, "waait": waait, "storm_": Lente.storm, "leun": leun, "bloesem": Lente.bloesem, "vogeltje": vogeltje, "deur_": deur, "sokken_": sokken, "sjaal_": sjaal, "sjaaleind_": sjaaleind, "meel_": meel, "meelpootjes_": meelpootjes, "stootblok": stootblok, "schaduw_": silhouet, "sok_": sok, "stapjes_": stapjes,
		"wagon_": Spoor.wagon, "wagonrijdt_": Spoor.wagonrijdt, "kist_": Spoor.kist, "niets": niets, "bosje": Lente.bosje}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Lente.leeg(1, 1), 0, 0)
static func waait(p := {}) -> Art.Plaat: return Lente.waait(int(p.get("beeld", 0)), 4, p["sporen"], p.get("lang", 40), Vector2(-7.0, 1.6), p.get("zaad", 1))

# ------------------------------------------------------------------ de molen

static func _ring(v: Array, y: int, r: float, dik: float, f: Callable) -> void:
	var n := ceili(r)
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			var d := Vector2(x, z).length()
			if d > r + 0.2 or d <= r - dik: continue
			var k = f.call(x, z, rad_to_deg(atan2(z, x)))             # 0 graden = naar rechtsvoor, 90 = naar linksvoor
			if k != null: v.append({"x": x, "y": y, "z": z, "k": k})

static func _voet(y: float) -> float: return lerpf(17.4, 15.0, y / OMLOOP)

## De oude muur onderaan: kale planken van grijs hout, hier en daar met nog een veeg oude verf.
static func _kaal(x: int, z: int, g: float, y: int) -> Color:
	var plank := floori((g + 180.0) / 13.0)
	var w := Ruis.punt(plank, y / 9, 3)
	var h := [Color("#D9CDBF"), Color("#CBBDB0"), Color("#BAACA2")]
	if posmod(floori((g + 180.0) / 3.4), 4) == 0: return Color("#A3958F")
	if y % 9 == 0 and w < 0.7: return Color("#B0A299")
	if Ruis.wolk(g * 0.25 + 50.0, y * 1.0, 6.0, 8) > 0.70: return Color("#EFE6DA")
	return h[int(w * 3.0)] if Ruis.punt(x + z, y, 5) > 0.12 else h[2]

## Is de muur hier blauw? `hoe` 3 = half, met een rechte nette streep eroverheen; 1 = half: met grote rommelige halen en druipers, aan de kant waar de kast staat. 2 = helemaal.
static func _blauw(g: float, y: int, hoe: int) -> bool:
	if hoe == 2: return true
	if hoe == 0: return false
	if hoe == 3 and y >= 9 and y <= 14: return true
	var baan := clampi(y / 5, 0, 4)
	var tot: float = [74.0, 56.0, 82.0, 66.0, 50.0][baan] + 9.0 * (Ruis.punt(y, 3, 6) - 0.5)
	if g < tot and y < 24 - int(5.0 * Ruis.vlek(g + 200.0, 0.0, 9.0, 4)): return Ruis.wolk(g * 0.3 + 90.0, y * 0.7, 5.0, 2) < 0.72
	# druipers
	var k := floori(g / 3.0)
	return Ruis.punt(k, 7, 5) < 0.34 and g < 104.0 and y > 3 + int(9.0 * Ruis.punt(k, 8, 5)) and y < 14

const SLEUTEL := Color("#FF40FF")
const PLEISTER := [Color("#CFB3B6"), Color("#DFC7C0"), Color("#EED9CB"), Color("#F9E8D6"), Color("#FFF4E4")]

static func _lijf(y: float) -> float: return lerpf(13.4, 9.8, (y - OMLOOP) / (KAP - OMLOOP))

## Alles wat in de sleutelkleur gebakken is wordt pleister: donker aan de schaduwkant, licht aan de zonkant, met hier en daar een steen die erdoor komt.
static func _glad(pl: Art.Plaat) -> Art.Plaat:
	var k := Art.rgb(SLEUTEL)
	var sl := [k, Art._licht(k, Art.P_TOP), Art._donker(k, Art.P_RECHTS), Art._donker(k, Art.P_LINKS), Art._licht(Art._licht(k, Art.P_TOP), Art.P_RAND)]
	var om := sl.map(func(q: int) -> int: return Art._donker(q, Art.P_OMLIJN))
	for py in pl.img.get_height():
		for px in pl.img.get_width():
			var c := pl.img.get_pixel(px, py)
			if c.a > 0.0 and om.has(Art.rgb(c)): pl.img.set_pixel(px, py, Color("#7D696E") if px + pl.dx < 0 else Color("#A08A7E"))
			if c.a == 0.0 or not sl.has(Art.rgb(c)): continue
			var x := px + pl.dx
			var y := py + pl.dy
			# de hoogte op de muur: de voorkant ligt ongeveer een straal naar ons toe
			var hoog := (-y + 14.0) / 2.0
			var t := x / (_lijf(hoog) * 2.83)
			var licht := 0.5 + 0.62 * t - 0.42 * maxf(0.0, t - 0.55) + (Ruis.vlek(x * 0.5 + 90.0, y * 1.0, 11.0, 4) - 0.5) * 0.22
			var n := clampi(int(licht * 5.0), 0, 4)
			var rest := licht * 5.0 - floorf(licht * 5.0)
			if rest > 0.84 and (x + y) % 2 == 0: n = mini(4, n + 1)
			var kl: Color = PLEISTER[n]
			# stenen die door de pleister komen, met de kromming van de muur mee
			var rij := floori((y + 0.16 * t * t * 40.0) / 5.0)
			var steen := floori((t * 5.0) + (0.5 if rij % 2 else 0.0))
			var w := Ruis.punt(steen, rij, 12)
			if w < 0.085 and posmod(y + int(0.16 * t * t * 40.0), 5) > 0 and fposmod(t * 5.0 + (0.5 if rij % 2 else 0.0), 1.0) > 0.08: kl = PLEISTER[maxi(0, n - 1)].lerp(Palet.BAKSTEEN[1], 0.34)
			pl.img.set_pixel(px, py, kl)
	return pl

static func _molen(hoe: int) -> Array:
	var v: Array = []
	# de onderkant
	for y in OMLOOP:
		_ring(v, y, _voet(y), 1.7, func(x: int, z: int, g: float) -> Color:
			if y < 2: return Palet.STEEN[2 if posmod(floori(g / 11.0), 2) else 3]
			if _blauw(g, y, hoe):
				if hoe == 2 and y > OMLOOP - 4: return WIT[0]
				if hoe == 3 and y >= 9 and y <= 14: return VERF[1] if y == 14 else VERF[2]
				var s := Ruis.punt(floori(g / 9.0) + y * 3, y / 2, 7)
				return VERF[2] if s > 0.24 else (VERF[1] if s < 0.13 and hoe == 1 else VERF[2].lerp(VERF[3], 0.45))
			return _kaal(x, z, g, y))
	# het lijf: creme pleister. Hier alleen een sleutelkleur: _glad() schildert het na het bakken in lichtbanen, anders krijgt een ronde muur strepen
	for y in range(OMLOOP, KAP + 2):
		_ring(v, y, _lijf(y), 1.7, func(_x: int, _z: int, _g: float) -> Color: return SLEUTEL)
	# de omloop: een houten vloer op schoren, met een hekje
	for q in [-45, 0, 45, 90, 135]:
		var d := Vector2(cos(deg_to_rad(q)), sin(deg_to_rad(q)))
		Vorm.tak(v, Vector3(d.x * 15.6, 17, d.y * 15.6), Vector3(d.x * 19.4, OMLOOP - 1, d.y * 19.4), 0.6, HOUT[4])
	_ring(v, OMLOOP - 1, 20.6, 1.4, func(_x: int, _z: int, _g: float) -> Color: return HOUT[3])
	_ring(v, OMLOOP, 20.6, 8.0, func(_x: int, _z: int, g: float) -> Color: return HOUT[2] if posmod(roundi(g + 360.0), 15) else HOUT[3])
	for y in range(OMLOOP + 1, OMLOOP + 6):
		_ring(v, y, 20.0, 1.0, func(_x: int, _z: int, g: float): return HOUT[1] if posmod(roundi(g + 360.0), 18) < 4 else null)
	_ring(v, OMLOOP + 6, 20.2, 1.1, func(_x: int, _z: int, _g: float) -> Color: return HOUT[0])
	# de kap: rode pannen, met een plat stukje van planken bovenop
	var n := v.size()
	Vorm.ell(v, -0.5, KAP + 3, 0, 15.0, 20.5, 12.2, Palet.DAKPAN[1], {"e": 2.3, "ymin": KAP})
	for i in range(v.size() - 1, n - 1, -1): if v[i]["y"] > TOP: v.remove_at(i)
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var y: int = q["y"]
		var laag := posmod(y - KAP, 4)
		var a := posmod(int(q["x"]) - int(q["z"]) + (2 if posmod((y - KAP) / 4, 2) else 0), 5)
		if y <= KAP + 1: q["k"] = WIT[0] if y == KAP + 1 else WIT[1]
		elif y == TOP: q["k"] = HOUT[1] if posmod(int(q["z"]), 3) else HOUT[3]
		elif laag == 0: q["k"] = Palet.DAKPAN[3]
		elif a == 0: q["k"] = Palet.DAKPAN[2]
		elif Ruis.punt((int(q["x"]) - int(q["z"])) / 5, y / 4, 2) < 0.3: q["k"] = Palet.DAKPAN[0]
	# de as
	Vorm.bx(v, 11, int(NAAF.y) - 5, -5, 3, 10, 11, WIT[1])
	Vorm.bx(v, 14, int(NAAF.y) - 2, -2, 3, 5, 5, HOUT[4])
	# de deur, aan de zonkant
	Vorm.bx(v, 14, 0, -7, 4, 22, 15, WIT[0])
	Vorm.verf(v, 17, 17, 0, 19, -5, 5, Palet.GROT[5])
	Vorm.bx(v, 16, 0, -8, 6, 1, 17, Palet.STEEN[1])
	# het raam onder de kap, aan de zonkant (het andere raam is een los ding)
	_kozijn(v, true, 12, 42)
	return v

static func _kozijn(v: Array, rechts: bool, diep: int, y: int) -> void:
	for q in [[-4, 0, 9, 11, WIT[0], 1], [-3, 1, 7, 9, Palet.BLAUW[1], 2], [0, 1, 1, 9, WIT[0], 3], [-3, 5, 7, 1, WIT[0], 3], [-5, -1, 11, 1, HOUT[2], 3]]:
		if rechts: Vorm.bx(v, diep, y + q[1], q[0], q[5], q[3], q[2], q[4])
		else: Vorm.bx(v, q[0], y + q[1], diep, q[2], q[3], q[5], q[4])

## Alleen de verf: de beeldpunten die anders zijn dan op de kale molen. Voetpunt: dat van de molen. hoe: 1 half, 2 helemaal.
static func verf(p := {}) -> Art.Plaat:
	var kaal := _glad(Art.bak(_molen(0)))
	var nu := _glad(Art.bak(_molen(int(p.get("hoe", 1)))))
	var img: Image = nu.img.duplicate()
	var r := Rect2i()
	for y in img.get_height():
		for x in img.get_width():
			if nu.img.get_pixel(x, y) == kaal.img.get_pixel(x, y): img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif img.get_pixel(x, y).a > 0.0: r = Rect2i(x, y, 1, 1) if r.size == Vector2i.ZERO else r.merge(Rect2i(x, y, 1, 1))
	return Art.Plaat.new(img.get_region(r), nu.dx + r.position.x, nu.dy + r.position.y)

const MUIS := [
	[".rrr......rrr...", "rpppr....rpppr..", "rpPpprrrrppPpr..", "rppprwwwwrpppr..", ".rrrwwwwwwrrr...", "..rwwwwwwwwr....", "..rwwkwwkwwr....", "..rwwkwwkwwr....", "..rpwwwwwwpr....", "..rwwwnnwwwr....", "...rwwwwwwr.....", "..rwwWWWWwwr....", ".rwwwwwwwwwwr...", ".rwwwwwwwwwwr..."],
	[".rrr......rrr...", "rpppr....rpppr..", "rpPpprrrrppPpr..", "rppprwwwwrpppr..", ".rrrwwwwwwrrrrr.", "..rwwwwwwwwrrwwr", "..rwwwwwwwwr.rwr", "..rwkkwwkkwrrwwr", "..rpwwwwwwprwwr.", "..rwwwnnwwwwwr..", "...rwwmmwwrwr...", "..rwwWWWWwwr....", ".rwwwwwwwwwwr...", ".rwwwwwwwwwwr..."]]

## Het raam aan de schaduwkant, op de hoogte van de omloop. 0 dicht, 1 open, 2 een muis, helemaal wit van het meel, 3 ze zwaait.
static func raam(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	if k == 0:
		_kozijn(v, false, 0, 0)
		return Art.bak(v)
	Vorm.bx(v, -4, 0, 0, 9, 11, 1, WIT[0])
	Vorm.bx(v, -3, 1, 1, 7, 9, 1, Palet.GROT[5])
	for x in [-5, 5]: Vorm.bx(v, x, 1, 1, 1, 9, 5, Palet.BLAUW[2] if x > 0 else Palet.BLAUW[3])
	var bank: Array = []
	Vorm.bx(bank, -5, -1, 0, 11, 1, 4, HOUT[2])
	var l := [[Art.bak(v), 0, 0]]
	if k > 1: l.append([Teken.vel(MUIS[k - 2], {"r": Color("#9A8F9E"), "w": Color("#FFFFFF"), "W": Color("#E6E1EA"), "p": Color("#F6C6CF"), "P": Color("#E9A4B4"), "k": OOG, "n": Color("#D77F93"), "m": Color("#B65C6C")}, -7, -13), 0, 0])
	l.append([Art.bak(bank), 0, 0])
	return Lente.stapel(l)

## De wieken, recht op de zonkant, op de pixel precies. 0 tot 3: een kwartslag, dan is het weer hetzelfde. Voetpunt: de naaf.
static func wieken(p := {}) -> Art.Plaat:
	var hoek := deg_to_rad(float(p.get("stand", 20.0 + 22.5 * int(p.get("beeld", 0)))))
	var n := ceili(WIEK * 2.0) + 4
	var hoog := ceili(WIEK * 3.0) + 6
	var img := Lente.leeg(n * 2 + 1, hoog * 2 + 1)
	var zet := func(px: int, py: int) -> Variant:
		var z := -px / 2.0
		var y := (z - py) / 2.0
		var d := Vector2(z, y).length()
		if d < 1.9: return Palet.GEEL[2] if d < 1.2 else Palet.GEEL[4]
		if d < 3.4: return HOUT[5]
		for w in 4:
			var h := hoek + w * PI / 2.0
			var as_ := Vector2(-cos(h), sin(h))
			var u := Vector2(z, y).dot(as_)
			var o := Vector2(z, y).dot(Vector2(-as_.y, as_.x))
			if u < 0.0 or u > WIEK: continue
			if absf(o) < 0.85: return HOUT[4] if o < 0.1 else HOUT[3]
			if u < 7.0: continue
			if o < 0.0 and o > -2.6: return HOUT[1] if o > -2.0 else HOUT[3]
			if o > 0.0 and o < 7.8:
				var lat := fposmod(u - 7.0, 5.2)
				if o > 7.1 or lat < 0.55 or u > WIEK - 0.6: return HOUT[3]
				return WIT[0] if o < 5.0 or lat > 3.0 else WIT[1]
		return null
	for py in range(-hoog, hoog + 1):
		for px in range(-n, n + 1):
			var k = zet.call(px, py)
			if k != null: img.set_pixel(px + n, py + hoog, k)
	# de omlijning, zoals om alles in het spel
	var uit: Image = img.duplicate()
	for y in range(1, img.get_height() - 1):
		for x in range(1, img.get_width() - 1):
			if img.get_pixel(x, y).a > 0.0: continue
			for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var b := img.get_pixel(x + q[0], y + q[1])
				if b.a > 0.0:
					uit.set_pixel(x, y, Color(b.r * 0.58, b.g * 0.56, b.b * 0.60))
					break
	return Art.Plaat.new(uit, -n, -hoog)

# ------------------------------------------------------------------ wat erbij staat

## Een ladder tegen de omloop, aan de schaduwkant.
static func ladder(_p := {}) -> Array:
	var v: Array = []
	for y in 38:
		var z := roundi(9.0 - y * 0.25)
		for x in [-5, 5]: Vorm.bx(v, x, y, z, 1, 1, 2, HOUT[1] if y < 37 else HOUT[0])
		if y % 5 == 3: Vorm.bx(v, -4, y, z, 9, 1, 1, HOUT[2])
	return v

## Het lege bordje boven op de molen, aan een paaltje. Licht hout, groot genoeg voor een kort woord; eronder is plaats voor het vosje.
static func bordje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(66, 72)
	t.schuif = Vector2(33, 70)
	t.bk(-2, -46, 2, 1, HOUT, {"toon": 3})
	t.st([[-1, -36], [-13, -46]], 2.2, HOUT, {"toon": 4})
	t.st([[1, -36], [13, -46]], 2.2, HOUT, {"toon": 3})
	t.bk(-29, -68, 29, -42, HOUT, {"rond": 3, "toon": 3})
	t.bk(-26.5, -65.5, 26.5, -44.5, [Color("#FFF8E8"), Color("#FBEDD2"), Color("#F4E0BE"), Color("#E6CCA4")], {"rond": 2, "toon": 1, "lijn": false})
	for q in [[-15, -50, 9], [6, -48, 12], [-4, -62, 10]]: t.st([[q[0], q[1]], [q[0] + q[2], q[1]]], 1.0, [Color("#F4E0BE"), Color("#F4E0BE"), Color("#F1DAB4")], {"toon": 1, "lijn": false, "glad": true})
	for x in [-24, 23]: t.stip([[x, -64], [x, -47]], HOUT[4])
	return Art.Plaat.new(t.klaar(), -33, -70)

## Alleen voor de slagschaduw van de kast en de kwast: een schuine paal met iets diks eraan.
static func leun(p := {}) -> Array:
	var v: Array = []
	for y in int(46 * float(p.get("maat", 1.0))): Vorm.bx(v, roundi(-y * 0.13), y, roundi(y * 0.10), 2 if y < 28 else 6, 1, 2 if y < 28 else 5, WIT[0])
	return v

## Een plaat met de slagschaduw van iets dat schuin staat eronder. Zo ligt er geen schaduw meer als de kast of de kwast weg is.
static func _met_leun(pl: Art.Plaat, p: Dictionary) -> Art.Plaat: return pl if p.get("kaal", false) else Lente.stapel([[Lente.schaduw(leun(p)), 0, 0], [pl, 0, 0]])

const SCHUIN := 0.25                                  ## zo ver hangt hij naar de molen toe (naar links)
static func _as(u: float, w: float) -> Array: return [-u * sin(SCHUIN) + w * cos(SCHUIN), -u * cos(SCHUIN) - w * sin(SCHUIN)]
static func _vlakje(u0: float, u1: float, w0: float, w1: float) -> Array: return [_as(u0, w0), _as(u0, w1), _as(u1, w1), _as(u1, w0)]

static func _veeg(t: Penseel, lijst: Array, toon := 2) -> void:
	for q in lijst: t.st([_as(q[0], q[1]), _as(q[2], q[3])], q[4], VERF, {"toon": toon, "lijn": false, "glad": true, "op": true})

## Een hele kast aan een steel, als een kwast, vol blauwe vegen. 0 dicht; 1 een deurtje waait open: er hangen gewoon hemden in.
static func kast(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(104, 142)
	t.schuif = Vector2(66, 136)
	# de steel
	t.st([_as(0, 0), _as(60, 0)], 5.0, HOUT, {"toon": 2})
	t.st([_as(3, 1.4), _as(58, 1.4)], 1.2, HOUT, {"toon": 0, "lijn": false, "glad": true})
	_veeg(t, [[38, -1, 58, -1, 2.4], [26, 1, 40, 1, 1.6]])
	# de pootjes en de bak: voorkant, zijkant (in de zon) en bovenkant
	for w in [-17, 12]: t.vh(_vlakje(52, 57, w, w + 6), HOUT, {"toon": 4})
	var zij := Vector2(10, -6)
	var a := _as(56, 20)
	var c := _as(112, 20)
	var d := _as(112, -20)
	t.vh([a, c, [c[0] + zij.x, c[1] + zij.y], [a[0] + zij.x, a[1] + zij.y]], HOUT, {"toon": 2})
	t.vh([d, c, [c[0] + zij.x, c[1] + zij.y], [d[0] + zij.x, d[1] + zij.y]], HOUT, {"toon": 0})
	t.vh(_vlakje(56, 112, -20, 20), HOUT, {"toon": 2})
	# een lijst bovenaan, een plint onderaan
	var e := _as(107, 22)
	var f := _as(113, 22)
	t.vh(_vlakje(107, 113, -22, 22), HOUT, {"toon": 1})
	t.vh([e, f, [f[0] + zij.x, f[1] + zij.y], [e[0] + zij.x, e[1] + zij.y]], HOUT, {"toon": 1})
	t.vh(_vlakje(56, 61, -20, 20), HOUT, {"toon": 3})
	# de deurtjes
	if k == 0: t.vh(_vlakje(63, 105, -18, -1), HOUT, {"toon": 1})
	else:
		t.vh(_vlakje(63, 105, -18, -1), Palet.GROT, {"toon": 4})
		for q in [[-15.5, Palet.ROZE], [-11, Palet.GEEL], [-6.5, Palet.MINT]]:
			t.vh(_vlakje(74, 99, q[0], q[0] + 4.4), q[1], {"toon": 2})
		t.st([_as(101, -17), _as(101, -2)], 1.4, HOUT, {"toon": 2, "lijn": false})
		var s0 := _as(63, -18)
		var s1 := _as(105, -18)
		t.vh([s0, s1, [s1[0] - 15, s1[1] + 5], [s0[0] - 15, s0[1] + 5]], HOUT, {"toon": 2})
	t.vh(_vlakje(63, 105, 1, 18), HOUT, {"toon": 1})
	if k == 0: t.vh(_vlakje(68, 100, -15, -4), HOUT, {"toon": 2, "lijn": false})
	t.vh(_vlakje(68, 100, 4, 15), HOUT, {"toon": 2, "lijn": false})
	for w in ([-3.2, 3.2] if k == 0 else [3.2]): t.ov(_as(84, w)[0], _as(84, w)[1], 1.8, 1.8, Palet.GEEL, {"toon": 2})
	# de verf: brede vegen over de onderste helft, en druipers
	_veeg(t, [[58, -19, 58, 19, 8.0], [63, -19, 65, 19, 7.0], [69, -19, 71, 2, 5.0], [69, 10, 70, 19, 6.0], [75, -18, 76, -10, 3.4], [75, 6, 77, 18, 4.0], [82, 13, 83, 19, 3.0], [90, -19, 91, -13, 2.6], [60, 22, 62, 29, 7.0], [68, 22, 69, 28, 5.0], [77, 23, 78, 28, 3.0]])
	_veeg(t, [[69, -14, 79, -14, 1.8], [72, -6, 82, -6, 1.6], [70, 15, 90, 15, 1.8], [76, 9, 84, 9, 1.4]])
	_veeg(t, [[60, -12, 60, 2, 1.4], [66, -14, 67, -4, 1.2], [58, 6, 58, 15, 1.4]], 1)
	_veeg(t, [[54, -19, 54, 19, 1.6], [63, 8, 68, 8, 1.2]], 3)
	return _met_leun(Art.Plaat.new(t.klaar(), -66, -136), p)

## De kast krimpt tot een kwast die in een poot past: 0 en 1 de kast, 2 een kleine kwast. Voetpunt: dat van de kast.
static func krimpt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var maat: float = [0.74, 0.5, 0.34][k]
	var van := kast({"kaal": true}) if k < 2 else kwast({"kaal": true})
	var img: Image = van.img.duplicate()
	img.resize(roundi(img.get_width() * maat), roundi(img.get_height() * maat), Image.INTERPOLATE_NEAREST)
	var uit: Image = img.duplicate()
	# bij het verkleinen valt de omlijning in stukjes: hier komt hij weer heel omheen
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a == 0.0: continue
		for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var a := Vector2i(x, y) + q
			if a.x < 0 or a.y < 0 or a.x >= img.get_width() or a.y >= img.get_height() or img.get_pixelv(a).a == 0.0:
				uit.set_pixel(x, y, c.darkened(0.42) if c.get_luminance() > 0.4 else c)
				break
	return _met_leun(Art.Plaat.new(uit, roundi(van.dx * maat), roundi(van.dy * maat)), {"maat": maat})

## Een gewone grote verfkwast, met blauwe haren.
static func kwast(p := {}) -> Art.Plaat:
	var t := Penseel.new(104, 142)
	t.schuif = Vector2(66, 136)
	var geel := [Color("#FFE9B8"), Color("#F8D592"), Color("#EDBE72"), Color("#D9A25C"), Color("#B98049"), Color("#96663F")]
	# de steel: dun onderaan, dik waar je hem vasthoudt, met een gaatje
	t.vh([_as(0, -3), _as(-2, 0), _as(0, 3), _as(20, 4.4), _as(44, 3.4), _as(62, 5.4), _as(70, 12), _as(70, -12), _as(62, -5.4), _as(44, -3.4), _as(20, -4.4)], geel, {"toon": 2})
	t.st([_as(4, 1.8), _as(40, 1.8), _as(60, 3.0)], 1.6, geel, {"toon": 0, "lijn": false, "glad": true, "op": true})
	t.ov(_as(7, 0)[0], _as(7, 0)[1], 1.4, 1.4, [HOUT[6], HOUT[6]], {"toon": 0, "lijn": false, "glad": true})
	# het blik
	t.vh(_vlakje(69, 82, -14, 14), Palet.STEEN, {"toon": 2})
	t.st([_as(70, 8), _as(81, 8)], 3.0, Palet.STEEN, {"toon": 0, "lijn": false, "glad": true, "op": true})
	t.st([_as(72.5, -13.6), _as(72.5, 13.6)], 1.2, Palet.STEEN, {"toon": 4, "lijn": false, "glad": true, "op": true})
	t.st([_as(79, -13.6), _as(79, 13.6)], 1.2, Palet.STEEN, {"toon": 4, "lijn": false, "glad": true, "op": true})
	for w in [-9, 0, 9]: t.stip([[roundi(_as(76, w)[0]), roundi(_as(76, w)[1])]], Palet.STEEN[5])
	# de haren
	var haar := [Color("#FFF6DF"), Color("#F6E4C0"), Color("#E6CCA0"), Color("#CDAE84"), Color("#AD8F6C")]
	t.vh([_as(82, -13.6), _as(82, 13.6), _as(98, 17), _as(112, 16), _as(117, 11), _as(115, 5), _as(119, 0), _as(115, -6), _as(118, -11), _as(112, -16), _as(98, -17)], haar, {"toon": 1})
	for w in range(-12, 14, 4): t.st([_as(83, w), _as(100, w * 1.14)], 1.0, haar, {"toon": 3, "lijn": false, "glad": true, "op": true})
	# de verf eraan
	_veeg(t, [[104, -17, 104, 17, 11.0], [112, -14, 112, 14, 11.0], [97, -14, 97, -8, 5.0], [96, -2, 96, 3, 6.0], [98, 10, 98, 16, 5.0]])
	for w in range(-13, 15, 4): _veeg(t, [[97, w, 114, w * 0.96, 1.1]], 3)
	_veeg(t, [[103, 6, 112, 7, 1.8], [104, 11, 110, 11, 1.4]], 1)
	_veeg(t, [[88, -10, 97, -10, 2.0], [84, 12, 97, 12, 1.8], [76, 12, 84, 12, 1.4]])
	return _met_leun(Art.Plaat.new(t.klaar(), -66, -136), p)

## Een pot blauwe verf. 0 stil, 1 en 2 er komt een bel op, 3 plop.
static func verfpot(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for y in 9: Vorm.cil(v, 0, y, 0, 5.0, 1, Palet.STEEN[0] if y in [0, 8] else (WIT[0] if y in [1, 7] else Palet.STEEN[1]))
	for q in v:
		if q["y"] in [3, 4, 5] and q["y"] < 8: q["k"] = VERF[2]
		if q["y"] == 8 and Vector2(q["x"], q["z"]).length() < 4.2: q["k"] = VERF[2]
	for q in [[4, 2, 3, 6], [3, 5, 4, 4], [5, 4, 1, 5]]: Vorm.bx(v, q[0], 8 - q[3], q[2], 1, q[3], 1, VERF[2])
	for i in 9:
		var h := PI * i / 8.0
		Vorm.bx(v, roundi(-4.0 * sin(h)), 7 - roundi(1.0 * sin(h)), roundi(cos(h) * 6.0), 1, 1, 1, Palet.STEEN[4])
	if k in [1, 2]: Vorm.ell(v, 0, 8, 0, 1.6 + k * 1.1, 1.0 + k * 1.3, 1.6 + k * 1.1, VERF[1], {"e": 2.0, "ymin": 8})
	if k == 2: Vorm.bx(v, 2, 11, -1, 1, 1, 1, WIT[0])
	if k == 3: for q in [[3, 12, 0], [-3, 13, 2], [0, 15, -2], [5, 10, 3], [-4, 10, -3], [1, 12, 4]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, VERF[2])
	return v

## Hetzelfde ding met andere verf: "geel" of "groen".
const KLEUREN := {"geel": [Color("#FFF3C4"), Color("#FFE38C"), Color("#FBD064"), Color("#EDB952"), Color("#D0964A")], "groen": [Color("#D3EBAC"), Color("#AFDB8C"), Color("#8CC878"), Color("#6DAF6C"), Color("#549264")]}
static func _in_kleur(p: Dictionary, maak: Callable) -> Variant:
	VERF = KLEUREN.get(p.get("kleur", ""), Palet.BLAUW)
	var uit = maak.call()
	VERF = Palet.BLAUW
	return uit

## De deur van de molen: kaal hout, geel of groen. Voetpunt: dat van de molen. `haal` 1 of 2: nog maar een of twee grote halen verf, van boven af. `veeg`: een vlaag heeft de natte verf opzij geblazen, in strepen over het kozijn en de muur.
static func deur(p := {}) -> Art.Plaat:
	var hout: Array = [HOUT[0], HOUT[1], HOUT[2], HOUT[3], HOUT[4]]
	var verf_: Array = KLEUREN.get(p.get("kleur", ""), hout)
	var v: Array = []
	for y in range(1, 20):
		var weg: int = [0, 3, 4, 0, 1, 6, 5, 0, 0, 7, 6, 2, 0, 4, 3, 0, 6, 7, 2][y - 1] if p.get("veeg", false) else 0
		for z in range(-5, 6):
			var tot: int = [0, 14, 8][int(p.get("haal", 0))] + [0, 1, 0, -3, -1, 1, 0, 1, -2, 0, 1][z + 5] * mini(1, int(p.get("haal", 0)))
			var k: Array = hout if z < -5 + mini(weg, 4) or y < tot else verf_
			v.append({"x": 18, "y": y, "z": z, "k": k[3] if z in [-2, 2] else (k[1] if y in [5, 15] else k[2])})
		for i in weg:
			var q: Vector2i = [Vector2i(18, 6), Vector2i(18, 7), Vector2i(17, 8), Vector2i(16, 8), Vector2i(15, 9), Vector2i(15, 10), Vector2i(14, 11)][i]      # om de hoek van het kozijn, de muur op
			v.append({"x": q.x, "y": y, "z": q.y, "k": verf_[1] if i == weg - 1 else verf_[2]})
	Vorm.bx(v, 19, 9, -4, 1, 2, 1, Palet.STEEN[4])
	return Art.bak(v, false)

static func _sok(t: Penseel, x: float, y: float, hoek: float, rij: Array, streep: Array, m := 1.25) -> void:
	var d := func(u: float, w: float) -> Array:
		var q := Vector2(u, w).rotated(deg_to_rad(hoek)) * m
		return [x + q.x, y + q.y]
	t.vh([d.call(-3, -9), d.call(3, -9), d.call(3, -1), d.call(8, 1), d.call(9.5, 4), d.call(7, 6), d.call(-1, 5.6), d.call(-3.4, 2)], rij, {"toon": 2})
	t.st([d.call(-3, -8), d.call(3, -8)], 2.2 * m, streep, {"toon": 1, "lijn": false, "glad": true, "op": true})
	for u in [-4.6, -1.6]: t.st([d.call(-3, u), d.call(3, u)], 1.3 * m, streep, {"toon": 1, "lijn": false, "glad": true, "op": true})
	t.ov(d.call(7.4, 3.6)[0], d.call(7.4, 3.6)[1], 2.2 * m, 2.4 * m, streep, {"toon": 2, "lijn": false, "glad": true, "op": true})

## Een losse sok die uit de verfpot komt: helemaal geel of groen, met een druppel eraan.
static func sok(p := {}) -> Art.Plaat:
	var k: Array = KLEUREN.get(p.get("kleur", "geel"), KLEUREN["geel"])
	var t := Penseel.new(36, 40)
	t.schuif = Vector2(15, 30)
	_sok(t, 0, -12, 8, k, [k[1], k[1], k[3]], 1.4)
	for q in [[2, 1, 1.7], [11, 0, 1.3]]: t.ov(q[0], q[1], q[2], q[2] * 1.4, k, {"toon": 2})
	return Art.Plaat.new(t.klaar(), -15, -30)

## Drie kleine afdrukjes van Punt, die in de verf gestapt is.
static func stapjes(p := {}) -> Art.Plaat:
	var k: Array = KLEUREN.get(p.get("kleur", "geel"), KLEUREN["geel"])
	var img := Lente.leeg(54, 32)
	var poot := ["a.a.a.a", "a.a.a.a", ".......", ".bbbbb.", "bbbbbbb", ".bbbbb.", "..bbb.."]
	for q in [[40, 2], [22, 9], [4, 17]]:
		for y in poot.size(): for x in 7: if poot[y][x] != ".": Lente.stip(img, q[0] + x, q[1] + y, k[4] if poot[y][x] == "a" else k[3])
	return Art.Plaat.new(img, -43, -6)

## Iemand heel kleins boven op de molen, tegen de zon in: alleen zijn schaduw, met een randje licht. 0 zit, 1 blaast met bolle wangen.
## Het is het vosje zelf, uit kast/beeld/dieren/vosje.*: verandert dat, bak deze plek dan opnieuw.
static func silhouet(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var pad := ProjectSettings.globalize_path("res://").path_join("../../kast/beeld/dieren/vosje")
	if not FileAccess.file_exists(pad + ".json"): return niets()
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen[["vosje/zit/0", "vosje/zitblaastB/0"][k]]
	var vel := Image.new()
	vel.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	vel.convert(Image.FORMAT_RGBA8)
	var bron := vel.get_region(Rect2i(q.x, q.y, q.b, q.h))
	var uit := Lente.leeg(bron.get_width(), bron.get_height())
	var d := [Color("#FFE9A8"), Color("#6A689C"), Color("#565488"), Color("#494778")]
	for y in bron.get_height():
		for x in bron.get_width():
			var c := bron.get_pixel(x, y)
			if c.a < 0.5: continue
			if k == 1 and x + int(q.dx) > 14:                          # wat hij uitblaast blijft wit
				uit.set_pixel(x, y, c)
				continue
			var buiten := func(a: int, e: int) -> bool: return a < 0 or e < 0 or a >= bron.get_width() or e >= bron.get_height() or bron.get_pixel(a, e).a < 0.5
			var l := c.get_luminance()
			# wat licht is (wangen, strepen van de sjaal, ogen) blijft een tikje lichter, dan zie je nog net wie het is
			uit.set_pixel(x, y, d[0] if buiten.call(x + 1, y) or buiten.call(x, y - 1) else (d[1] if l > 0.72 else (d[2] if l > 0.34 else d[3])))
	return Art.Plaat.new(uit, int(q.dx), int(q.dy))

## Een hoopje sokken uit de kast. 0 ligt, 1 er springt er een uit.
static func sokken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(76, 66)
	t.schuif = Vector2(36, 58)
	_sok(t, -17, -4, -80, Palet.GEEL, Palet.ROOD)
	_sok(t, 9, -8, 66, Palet.LILA, WIT)
	_sok(t, -6, -9, 14, Palet.ROOD, WIT)
	_sok(t, 17, -3, -12, Palet.MINT, Palet.GEEL)
	_sok(t, -2, -1, 98, WIT, Palet.BLAUW)
	if k == 1: _sok(t, 4, -38, 28, Palet.ROZE, WIT)
	var sch := Lente.leeg(64, 15)
	for y in 15: for x in 64: if Vector2((x - 32.0) / 31.0, (y - 7.0) / 6.6).length() < 1.0: sch.set_pixel(x, y, Lente.SCHADUW)
	return Lente.stapel([[Art.Plaat.new(sch, -33, -6), 0, 0], [Art.Plaat.new(t.klaar(), -36, -58), 0, 0]])

## Het eind van een heel lange sjaal, dat van de bovenkant van de molen naar beneden hangt. 0 tot 3: het wappert.
static func sjaal(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var op := int(p.get("op", 0))                                  # zoveel is hij al opgetrokken
	var kl := {"b": [Color("#8CC6E4"), Color("#6CAFD5"), Color("#5B90C2")], "w": [Color("#FFFFFF"), Color("#F1F9FD"), Color("#D0D5E8")]}
	var img := Lente.leeg(34, 72)
	var rand := Color("#3F657C")
	var half := 3.4
	var mid := func(y: float) -> float: return 20.0 - y * 0.16 + sin(y * 0.13 - k * TAU / 4.0) * y * 0.085
	for y in range(0, 68 - op):
		var m: float = mid.call(float(y))
		var franje := y + op > 62
		for x in range(floori(m - half) - 1, ceili(m + half) + 2):
			var d := absf(x - m)
			if d > half + 0.9: continue
			if franje and posmod(x - int(m), 2) == 1: continue
			var s: Array = kl["b" if posmod((y + op) / 7, 2) == 0 else "w"]
			Lente.stip(img, x, y, rand if d > half else (s[0] if x - m > 1.4 else (s[2] if x - m < -1.8 else s[1])))
	return Art.Plaat.new(img, -20, 0)

## Het eind van de lange sjaal, in het gras om de hoek van de molen. 0 ligt, 1 en 2: iemand trekt eraan, of hij wordt zelf opgetrokken. Voetpunt: waar hij achter de molen verdwijnt.
static func sjaaleind(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(66, 30)
	t.schuif = Vector2(60, 14)
	var blauw := [Color("#A9D6EC"), Color("#8CC6E4"), Color("#6CAFD5"), Color("#5B90C2"), Color("#3F657C")]
	var wit := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#F1F9FD"), Color("#D0D5E8"), Color("#A9B4D0")]
	var bocht: float = [1.0, 0.45, -0.5][k]
	var n := 48
	var lijn := func(i: float) -> Vector2: return Vector2(4.0 - i * (1.08 if k == 0 else 1.1), 2.0 + i * 0.13 + sin(i * 0.17 + 0.4) * 3.6 * bocht)
	for i in range(n, -1, -1):
		var q: Vector2 = lijn.call(float(i))
		t.st([[q.x, q.y - 2.6], [q.x - 0.4, q.y + 2.6]], 1.9, wit if posmod(i / 7, 2) == 1 else blauw, {"toon": 2, "lijn": false, "glad": true})
		t.st([[q.x, q.y - 2.8], [q.x, q.y - 2.0]], 1.3, wit if posmod(i / 7, 2) == 1 else blauw, {"toon": 0, "lijn": false, "glad": true})
		t.st([[q.x, q.y + 2.0], [q.x, q.y + 2.8]], 1.3, wit if posmod(i / 7, 2) == 1 else blauw, {"toon": 3, "lijn": false, "glad": true})
	var e: Vector2 = lijn.call(float(n))
	for j in 4: t.st([[e.x - 0.5, e.y - 2.4 + j * 1.7], [e.x - 4.6, e.y - 2.8 + j * 2.2]], 1.0, wit, {"toon": 2, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -60, -14)

## Wit meel op de grond, voor de deur.
static func meel(_p := {}) -> Art.Plaat:
	var img := Lente.leeg(74, 38)
	for y in 38:
		for x in 74:
			var q := Vector2((x - 37.0) / 33.0, (y - 19.0) / 15.0)
			var d := q.length() + (Ruis.wolk(x * 1.0, y * 2.0, 9.0, 4) - 0.5) * 0.55
			if d > 1.0 and not (d < 1.22 and Ruis.punt(x, y, 7) < 0.25): continue
			var w := Ruis.wolk(x * 1.0, y * 1.9, 8.0, 9)
			img.set_pixel(x, y, Color("#FFFFFF") if w > 0.46 else (Color("#F6F2F4") if d < 0.86 else Color("#E8E1E8")))
	return Art.Plaat.new(img, -37, -19)

## De pootafdrukjes van het vosje in het meel: een rijtje dat midden in het wit zomaar ophoudt, net als op de zandhoop naast het nest van Kip.
static func meelpootjes(_p := {}) -> Art.Plaat:
	var img := Lente.leeg(52, 30)
	var punten := [[44, 2], [36, 6], [28, 8], [20, 13], [12, 15]]
	for i in punten.size():
		for s in 2:
			var poot: Array = Lente.POOT[s]
			for y in 5: for x in 5: if poot[y][x] == "a": Lente.stip(img, punten[i][0] + x - s * 3, punten[i][1] + y + s * 6, Color("#A99BAE") if y > 1 else Color("#BDB1C2"))
	return Art.Plaat.new(img, -26, -15)

## Het stootblok aan het eind van de rails: twee palen met een rood-witte balk.
static func stootblok(_p := {}) -> Array:
	var v: Array = []
	for x in [-6, 5]:
		Vorm.bx(v, x, 0, 0, 2, 9, 2, HOUT[4])
		Vorm.tak(v, Vector3(x, 1, 6), Vector3(x, 7, 1), 0.4, HOUT[5])
	for x in range(-8, 9): Vorm.bx(v, x, 5, -1, 1, 4, 1, Palet.ROOD[2] if posmod(x + 8, 6) < 3 else WIT[0])
	return v

# ------------------------------------------------------------------ in de lucht

## Een dikke wolk. 0 haalt adem, 1 blaast met bolle wangen, naar links. Voetpunt: het midden.
static func wolk(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(132, 70)
	t.schuif = Vector2(84, 38)
	var w := [Color("#FFFFFF"), Color("#F6FAFE"), Color("#E3EDF8"), Color("#C9DAEE"), Color("#ABC2E0")]
	for q in [[22, 6, 17, 13], [34, 9, 11, 9], [-2, 12, 24, 11], [18, 13, 22, 9], [10, -12, 17, 15], [26, -6, 13, 12], [-14, -4, 16 + k, 15 + k], [0, 2, 20, 16]]: t.ov(q[0], q[1], q[2], q[3], w, {"toon": 0, "lijn": false, "glad": true})
	# de schaduw onderin, in bolletjes
	for q in [[-14, 17, 14, 6], [4, 20, 16, 5], [24, 18, 14, 5], [38, 13, 7, 5]]: t.ov(q[0], q[1], q[2], q[3], w, {"toon": 2, "lijn": false, "glad": true, "op": true})
	for q in [[16, 2, 12, 9], [30, 3, 7, 7]]: t.ov(q[0], q[1], q[2], q[3], w, {"toon": 1, "lijn": false, "glad": true, "op": true})
	# het gezicht, naar links
	var roze := [Color("#FFD3DC"), Color("#FBBFCC"), Color("#F0A3B6")]
	var lijn := [Color("#6C7FA6"), Color("#5B6D96")]
	if k == 0:
		for x in [-22.0, -7.0]:
			t.ov(x, -6, 2.2, 3.2, lijn, {"toon": 1, "lijn": false, "glad": true})
			t.stip([[roundi(x), -8]], Color("#FFFFFF"))
		t.ov(-24, 3, 4.0, 2.8, roze, {"toon": 0, "lijn": false, "glad": true, "op": true})
		t.ov(-4, 4, 4.4, 3.0, roze, {"toon": 0, "lijn": false, "glad": true, "op": true})
		t.ov(-17, 4, 2.6, 3.2, lijn, {"toon": 0, "lijn": false, "glad": true})
	else:
		for x in [-22.0, -7.0]: t.slinger([[x - 4, -6], [x, -9], [x + 4, -6]], 1.6, lijn, {"toon": 1, "lijn": false, "glad": true})
		t.ov(-26, 4, 7.0, 6.2, roze, {"toon": 0, "lijn": false, "glad": true})
		t.ov(-4, 5, 7.6, 6.6, roze, {"toon": 0, "lijn": false, "glad": true})
		t.ov(-24, 2, 2.2, 1.6, w, {"toon": 0, "lijn": false, "glad": true})
		t.ov(-2, 3, 2.4, 1.8, w, {"toon": 0, "lijn": false, "glad": true})
		t.ov(-18, 6, 2.4, 2.4, lijn, {"toon": 0, "lijn": false, "glad": true})
	var img := t.klaar()
	# een zachte rand in plaats van een donkere
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0 and c.r < 0.64 and not _mix(c, lijn): img.set_pixel(x, y, Color("#B9CDE6"))
	if k == 1:                                                         # de wind uit zijn mond
		for q in [[[-36, 4], [-50, 2], [-62, 5], [-72, 3]], [[-38, 9], [-52, 10], [-60, 15], [-54, 19], [-49, 15]], [[-37, 0], [-46, -5], [-58, -6], [-64, -10], [-58, -14], [-53, -10]]]:
			var c := Curve2D.new()
			c.bake_interval = 0.8
			for i in q.size():
				var voor := Vector2(q[maxi(0, i - 1)][0], q[maxi(0, i - 1)][1])
				var na := Vector2(q[mini(q.size() - 1, i + 1)][0], q[mini(q.size() - 1, i + 1)][1])
				c.add_point(Vector2(q[i][0], q[i][1]), (voor - na) / 6.0, (na - voor) / 6.0)
			for w_ in c.get_baked_points().size():
				var z := c.get_baked_points()[w_]
				for dy in 2: Lente.stip(img, roundi(z.x) + 84, roundi(z.y) + 38 + dy, Color("#FFFFFF") if dy == 0 else Color("#CFE0F2"))
	return Art.Plaat.new(img, -84, -38)

static func _mix(c: Color, rij: Array) -> bool: return rij.any(func(k: Color) -> bool: return Art.rgb(k) == Art.rgb(c))

## Een pimpelmeesje op het hekje van de omloop. Naar plekken/lentewei.
static func vogeltje(p := {}) -> Art.Plaat: return load("res://plekken/lentewei/modellen.gd").vogeltje(p)
