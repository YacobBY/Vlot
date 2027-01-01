# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Kleurenrijen voor de plaatjes van woorden, van licht naar donker, naast die van kern/palet.gd. En een paar dingen die vaker terugkomen.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const WIT := [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F0EAEC"), Color("#DAD2DD"), Color("#BBB1C4"), Color("#988EA8")]
const GOUD := [Color("#FFF6CC"), Color("#FFE28A"), Color("#F7C650"), Color("#E0A23E"), Color("#B97B3C"), Color("#8C5B3A")]
const ORANJE := [Color("#FFE0B0"), Color("#FDC27E"), Color("#F5A052"), Color("#E07F42"), Color("#BD603C"), Color("#944A3C")]
const METAAL := [Color("#FFFDF6"), Color("#E6EAF2"), Color("#C6CDDC"), Color("#A0A8BE"), Color("#7A829C"), Color("#5E6482")]
const INKT := [Color("#9A8A98"), Color("#7E6C7C"), Color("#665664"), Color("#54454F"), Color("#45383F"), Color("#382D34")]
const BRUIN := [Color("#DDB58F"), Color("#C99A72"), Color("#B08059"), Color("#93664A"), Color("#75503F"), Color("#5C4038")]
const HUID := [Color("#FFE8D2"), Color("#FAD3B6"), Color("#EEB995"), Color("#D99B7C"), Color("#BA7D69"), Color("#96625C")]
const ROOD := [Color("#F9B9A8"), Color("#EF8D78"), Color("#DC6458"), Color("#BE4E50"), Color("#964650"), Color("#763A48")]
const TRUI := ROOD                       # van het mannetje. Niet geel: dan lijkt hij op een bekend tekenfilmjongetje
const GROEN := [Color("#D3EBAC"), Color("#B4DC92"), Color("#8FC97A"), Color("#6CAE6C"), Color("#508E64"), Color("#3E7058")]

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

## Blaadjes: groepjes van een paar pixels, een tint lichter of donkerder.
static func blaadjes(zaad := 1, maat := 2.4) -> Callable:
	return func(l: Vector3) -> int:
		var r := Ruis.punt(floori(l.x / maat), floori(l.y / (maat * 0.8)) * 131 + floori(l.z / maat), zaad)
		return -1 if r < 0.24 else (1 if r > 0.74 else 0)

## Banen dwars op een as: as 0, 1 of 2; `breed` per baan; `even` en `oneven` = [rij, toon].
static func banen(as_: int, breed: float, even: Array, oneven: Array, van := 0.0) -> Callable:
	return func(l: Vector3) -> Variant: return even if posmod(floori((l[as_] - van) / breed), 2) == 0 else oneven

## Planken: een donkere kier om de `breed`, en een beetje nerf langs `lang`.
static func planken(dwars: int, breed: float, lang: int, zaad := 1) -> Callable:
	return func(l: Vector3) -> int:
		var s := l[dwars] / breed
		if s - floorf(s) < 0.9 / breed: return 1
		return 1 if Ruis.punt(floori(l[lang] / 5.0), floori(s) * 7 + floori(l[dwars]), zaad) < 0.14 else 0

## Een plat blad, van a naar b, met een nerf.
static func blad(k: Klei, a: Vector3, b: Vector3, breed: float, rij: Array, toon := 2, op := Vector3.UP) -> void:
	var langs := (b - a).normalized()
	var dwars := langs.cross(op).normalized()
	var oud := k.T
	k.T = oud * Transform3D(Basis(langs, dwars.cross(langs).normalized(), dwars), (a + b) * 0.5)
	var v := k.bol(Vector3.ZERO, V(a.distance_to(b) * 0.5, 0.9, breed * 0.5), rij, toon)
	v.verf = func(l: Vector3) -> int: return 1 if absf(l.z) < 0.5 else 0
	k.T = oud

## Damp: een paar witte sliertjes boven iets warms.
static func damp(k: Klei, q: Vector3) -> void:
	k.pix(q, ["..w......", ".ww....w.", ".w....ww.", ".ww...w..", "..ww..ww.", "...w...w.", "..ww..ww.", "..w...w.."], {"w": Color(1.0, 0.99, 0.96, 0.85)}, true)
