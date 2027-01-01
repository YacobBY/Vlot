# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## WAT DE KLEINE BEESTJES DELEN (spin, lieveheersbeest, rups, vlinder, kever en worm). Hoe een beestje eruitziet en wat het in een houding doet staat in zijn eigen bestand.
##   _draad([punten], kleur, knop)      een lijntje van een beeldpunt: een voelspriet, een breinaald, een draad van een web. Als vorm wordt zoiets op deze maat een worstje. Het lijntje weet hoe diep
##                                      het zit: wat ervoor staat bedekt het, van voren en van achteren.  knop = de kleur van een bolletje aan het eind (of null)
##   _plakker(naam, rijen, kleuren)     een plaatje in losse pixels op een punt uit _wijs(), ook van achteren, met dezelfde regel
##   _patroon(groep, wat)               een tekening over een vorm heen: wat(plek op de vorm, kleur die er staat) geeft de kleur. De plek is in het stelsel dat op dat moment in _T staat.
##                                      Gebruik in zo'n functie niets van het dier zelf (C, doet): dan houden ze elkaar vast, klaagt Godot bij het afsluiten, en mislukt het bakken
##   _rij(...)                          een stukje gezicht; gespiegeld blijft de glans in de ogen rechtsboven
##   _om(t)                             het hele beestje verschuiven, draaien of vergroten (zie _zet.gd), met zijn lijntjes
## Maten zoals bij de andere ronde dieren: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const Zet := preload("res://kern/dieren/_zet.gd")
const RUIM := 26                               ## zoveel beeldpunten is er rondom plaats voor lijntjes
## Wie zit kan ook knipperen en praten zonder op te staan. Het spel vraagt dan naar zitpraatA en zitpraatB.
const ZITTEND := {"zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {}}
const ZIT_OOK := {"zitknipperA": "zit_knipper", "zitknipperB": "zit", "zitpraatA": "zit_praatA", "zitpraatB": "zit_praatB"}

var _draden: Array = []                        ## [[punten], kleur, knop]
var _plakkers: Array = []                      ## [punt, rijen, kleuren, schuif, overal]
var _patronen: Array = []                      ## [groep, stelsel, Callable]

## De stand van een houding: wat er in `stil` staat, met wat `doe` daaraan verandert. De zittende houdingen zijn `zit` met een kop die meepraat.
func _stand_van(naam: String, stil: Dictionary, doe: Dictionary) -> Dictionary:
	var s := stil.merged(doe.get("zit" if naam.begins_with("zit_") else naam, {}), true)
	if naam in ["zit_praatA", "zit_praatB"]:
		var k: Array = (s["kop"] as Array).duplicate()
		k[1] += 0.8 if naam == "zit_praatA" else -0.2
		s["kop"] = k
		s["knik"] = float(s["knik"]) + (-0.08 if naam == "zit_praatA" else 0.04)
	return s

func _draad(punten: Array, k: Color, knop: Variant = null) -> void:
	var l: Array = []
	for q: Vector3 in punten: l.append(_T * q)
	_draden.append([l, k, knop])

func _plakker(q: Vector3, rijen: Array, kl: Dictionary, schuif := Vector2i.ZERO, overal := false) -> void: _plakkers.append([_T * q, rijen, kl, schuif, overal])

func _patroon(groep: String, wat: Callable) -> void: _patronen.append([groep, _T, wat])

func _om(t: Transform3D, maat := 1.0) -> void:
	Zet.om(self, t, maat)
	for w: Array in _patronen: w[1] = t * (w[1] as Transform3D).scaled(Vector3.ONE * maat)
	for w: Array in _draden: w[0] = (w[0] as Array).map(func(q: Vector3) -> Vector3: return t * (q * maat))
	for w: Array in _plakkers: w[0] = t * ((w[0] as Vector3) * maat)

func _bouw(naam: String) -> Dictionary:
	var nieuw: bool = _kas[0] != naam
	if nieuw: _draden = []; _plakkers = []; _patronen = []
	var m := super(naam)
	if nieuw: m["draden"] = [_draden, _plakkers]
	else: _draden = m["draden"][0]; _plakkers = m["draden"][1]
	return m

func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	if _patronen.is_empty(): return z
	var delen: Array = []
	for w: Dictionary in _vorm: if not w["g"] in delen: delen.append(w["g"])
	for w: Array in _patronen:
		var gn := delen.find(w[0])
		var terug := (w[1] as Transform3D).affine_inverse()
		for y: int in z["h"]:
			for x: int in z["b"]:
				var j: int = y * z["b"] + x
				if z["gr"][j] != gn: continue
				var u: float = (x + z["x0"] + 0.5) / SX
				var som: float = z["t"][j] * 3.0
				var qy: float = (som - (y + z["y0"] + 0.5) / SY) / 3.0
				var q := Vector3((som - qy + u) * 0.5, qy, (som - qy - u) * 0.5)
				if zicht == 1: q = Vector3(-q.z, q.y, q.x)
				z["kl"][j] = (w[2] as Callable).call(terug * q, z["kl"][j])
	return z

## Hoe dichtbij is wat er op dit beeldpunt staat? Het randje om een vorm telt mee met die vorm.
func _diepte(z: Dictionary, q: Vector2i, spiegel: bool) -> float:
	var b: int = z["b"]
	var x: int = (q.x if not spiegel else -1 - q.x) - int(z["x0"])
	var y: int = q.y - int(z["y0"])
	var beste := -999.0
	if x < 1 or y < 1 or x >= b - 1 or y >= int(z["h"]) - 1: return beste
	var i := y * b + x
	if z["gr"][i] >= 0: return z["t"][i]
	for o: int in [1, -1, b, -b]: if z["gr"][i + o] >= 0: beste = maxf(beste, z["t"][i + o])
	return beste

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if _draden.is_empty() and _plakkers.is_empty(): return pl
	var img := Image.create_empty(pl.img.get_width() + RUIM * 2, pl.img.get_height() + RUIM * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(RUIM, RUIM))
	var o := Vector2i(pl.dx - RUIM, pl.dy - RUIM)
	var zien := func(q: Vector2i, diep: float) -> bool: return Rect2i(Vector2i.ZERO, img.get_size()).has_point(q - o) and _diepte(z, q, spiegel) <= diep + 0.35
	for w: Array in _draden:
		var punten: Array = (w[0] as Array).map(func(q: Vector3) -> Vector3: var n := _naar(q, zicht); return Vector3(-n.x if spiegel else n.x, n.y, n.z))
		for i in range(1, punten.size()):
			var a: Vector3 = punten[i - 1]
			var b: Vector3 = punten[i]
			var n := maxi(ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
			for j in n + 1:
				var q := a.lerp(b, float(j) / n)
				var v := Vector2i(floori(q.x), floori(q.y))
				if zien.call(v, q.z): img.set_pixelv(v - o, w[1])
		if w[2] != null:
			var q: Vector3 = punten[-1]
			var v := Vector2i(floori(q.x), floori(q.y))
			for u: Vector2i in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
				if zien.call(v + u, q.z + 0.6): img.set_pixelv(v + u - o, w[2] if u != Vector2i(-1, 0) else (w[2] as Color).darkened(0.22))
	for w: Array in _plakkers:
		var n := _naar(w[0], zicht)
		var v := Vector2i(floori(-n.x if spiegel else n.x), floori(n.y))
		var rijen: Array = w[1]
		for j in rijen.size():
			var breed := (rijen[j] as String).length()
			for i in breed:
				var l: String = rijen[j][i]
				if l == ".": continue
				var u := i - breed / 2 + (w[3] as Vector2i).x
				var q := v + Vector2i(-u if spiegel else u, j - rijen.size() / 2 + (w[3] as Vector2i).y)
				if w[4] or zien.call(q, n.z + 0.5): if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q - o): img.set_pixelv(q - o, w[2][l])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), o.x + uit.position.x, o.y + uit.position.y)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

static func _v(l: Array, van := 0, kant := 1.0) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

## {bek, rug, en wat er in gegevens() bij `ankers` staat}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {}
	for k: String in ["bek", "rug"] + geg.get("ankers", []): uit[k] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
