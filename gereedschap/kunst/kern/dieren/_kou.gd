# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Wat walrus, ijsbeer, rendier, zwaan en gans@voorop delen. Geen dier, alleen gereedschap:
##   stil() en doe()     de tabellen van een dier: hoe het staat, en per houding alleen wat er anders is
##   achter              van achteren wordt het dier apart gebouwd (zijn kop draait dan van ons af)
##   _scherm(m)          een stelsel dat plat naar de kijker staat: x = rechts op het beeld, y = omhoog, z = naar je toe (een waaier, een vlag, een tutu)
##   _plakje(...)        een plaatje in losse pixels op een punt, ook van achteren en ook naast het lijf (bellen, druppels)
var s := {}                        ## de stand van deze houding
var achter := false                ## zie je hem van achteren?
var _los: Array = []
var _kasten := {}

func stil() -> Dictionary: return {}
func doe() -> Dictionary: return {}

func houding(naam: String) -> Dictionary: return super(naam).merged(stil()).merged(doe().get(naam, {}), true).merged({"naam": naam}, true)

func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	var sleutel := naam + str(achter)
	_kas = ["", {}]
	if _kasten.has(sleutel):
		_kas = _kasten[sleutel][0]
		_punt = _kasten[sleutel][1]
		p = _kasten[sleutel][2]
		_los = _kasten[sleutel][3]
		s = p
	else: _los = []
	var uit := super(naam, rot)
	if _kasten.size() > 4: _kasten.clear()
	_kasten[sleutel] = [_kas, _punt, p, _los]
	return uit

## Draait mee met het beeld: naar voren gezien staat de platte kant naar (1, 1, 1), van achteren naar (-1, 1, 1).
func _scherm(m: Vector3, hoek := 0.0) -> Transform3D:
	var b := Basis(Vector3(1, 0, -1).normalized(), Vector3(-1, 2, -1).normalized(), Vector3(1, 1, 1).normalized()) if not achter else Basis(Vector3(1, 0, 1).normalized(), Vector3(1, 2, -1).normalized(), Vector3(-1, 1, 1).normalized())
	return Transform3D(b * Basis(Vector3.BACK, hoek), m)

func _plakje(m: Vector3, rijen: Array, kl: Dictionary, schuif := Vector2i.ZERO, onder := false) -> void: _los.append({"op": m, "rijen": rijen, "kl": kl, "schuif": schuif, "onder": onder})

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if _los.is_empty(): return pl
	var doos := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	var hier: Array = []
	for q: Dictionary in _los:
		var w := _naar(q["op"], zicht)
		var b := 0
		for r: String in q["rijen"]: b = maxi(b, r.length())
		var x := floori(-w.x if spiegel else w.x) + (-int(q["schuif"].x) if spiegel else int(q["schuif"].x)) - b / 2
		var y: int = floori(w.y) + int(q["schuif"].y) - (q["rijen"] as Array).size() / 2
		hier.append([x, y, q])
		doos = doos.merge(Rect2i(x, y, b, (q["rijen"] as Array).size()))
	var img := Image.create_empty(doos.size.x, doos.size.y, false, Image.FORMAT_RGBA8)
	var lijf := pl.img
	lijf.convert(Image.FORMAT_RGBA8)
	for laag in 2:
		if laag == 1: img.blend_rect(lijf, Rect2i(Vector2i.ZERO, lijf.get_size()), Vector2i(pl.dx, pl.dy) - doos.position)
		for h: Array in hier:
			if bool(h[2]["onder"]) != (laag == 0): continue
			for j in (h[2]["rijen"] as Array).size():
				var r: String = h[2]["rijen"][j]
				for i in r.length():
					if r[i] != ".": img.set_pixel(h[0] + i - doos.position.x, h[1] + j - doos.position.y, h[2]["kl"][r[i]])
	return Art.Plaat.new(img, doos.position.x, doos.position.y)

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

## Een sliert door een paar punten: [[punt, dikte], ...].
func _slang(l: Array, k: Color, g: String, stukjes := 10, vloei := 0.4) -> void:
	var n := l.size() - 1
	var was: Vector3 = l[0][0]
	var dik: float = l[0][1]
	for i in stukjes:
		var u := (i + 1.0) / stukjes * n
		var a := mini(int(u), n - 1)
		var w := (l[a][0] as Vector3).cubic_interpolate(l[a + 1][0], l[maxi(a - 1, 0)][0], l[mini(a + 2, n)][0], u - a)
		var d := lerpf(l[a][1], l[a + 1][1], u - a)
		_staf(was, w, dik, d, k, g, vloei)
		was = w
		dik = d

const BEL := {"r": Color("#7FB9D6"), "b": Color("#DDF3FA"), "w": Color("#FFFFFF"), "p": Color("#F3CFE6"), "g": Color("#BFE6EC")}
## Een zeepbel van `r` pixels groot: een blauw randje, een glimlicht rechtsboven, en linksonder een beetje roze en groen.
static func bel(r: float) -> Array:
	var n := ceili(r * 2.0)
	var uit: Array = []
	for y in n:
		var rij := ""
		for x in n:
			var ux := x + 0.5 - n * 0.5
			var uy := y + 0.5 - n * 0.5
			var d := sqrt(ux * ux + uy * uy)
			if d > r: rij += "."
			elif d > r - 1.0: rij += "r"
			elif d > r - 2.2 and ux > 0.0 and uy < 0.0 and r > 2.0: rij += "w"
			elif d > r - 2.6 and ux < 0.0 and uy > 0.0 and r > 3.0: rij += "p" if ux < -uy else "g"
			else: rij += "b"
		uit.append(rij)
	return uit

## {bek, rug, en wat merken() er nog bij noemt}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func merken() -> Array: return []
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for k: String in merken(): uit[k] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			if not _punt.has(k): continue
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	for k: String in uit.keys(): if (uit[k] as Array).size() < 4: uit.erase(k)
	return uit
