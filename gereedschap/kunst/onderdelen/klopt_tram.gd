# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klopt, zaak 3 (Gisteren is er niets gebeurd): de oude trambaan en alles eromheen, in beeld/klopt_tram.png + .json. `bak.sh klopt_tram`.
##   baan                 het witte stuk straat dat iedereen verzwijgt: een rechte reep met twee gerafelde einden (ook als wit gat); (0, 0) is het midden
##   rails zand lijn      de hele straat door: de rails, het zand in de groeven, en de vijf repen samen. (0, 0) komt in `praatstraat` op (134, 248)
##   nat_hoef nat_poot nat_wolf nat_vogel       een natte afdruk van een linkervoet, op de keien
##   tram#0 #1            de oude tram, opgepoetst, schuin van opzij: hij rijdt van de schuur naar het plein
##   pet                  haar pet aan het haakje in de remise (op (0, 0) hangt hij goed)          draadeind: het eind van de draad
##   draadrol draad_kaartje haak boek kaartjesrol spin bezem breinaald blikje       losse dingen; (0, 0) is het midden, of bij wat hangt het punt waaraan het hangt
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const M := preload("res://plekken/praatplein/modellen.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const LANG := 72                         ## halve lengte van de baan door de straat, in voxels
const KOPER := [Color("#FFD9A8"), Color("#F0A868"), Color("#D07F48"), Color("#A45E3E"), Color("#743F36")]
const MESSING := [Color("#FFE9A6"), Color("#F0C466"), Color("#CF9A48"), Color("#A47340"), Color("#74503A")]
const IJZER := [Color("#C9CCDC"), Color("#9EA2BC"), Color("#787C9A"), Color("#575B79"), Color("#3E4159")]

static func bak(uit: String) -> void:
	var p := {}
	p["baan"] = _baan(17, true)
	p["lijn"] = _baan(LANG, false)
	p["rails"] = _rails()
	p["zand"] = _zand()
	p.merge(_nat())
	for k in 2: p["tram#%d" % k] = M._met_schaduw(Art.bak(_tram(k)), _tram(k))
	p.merge(_los())
	var at := Teken.atlas(p)
	Teken.bewaar(at[0], uit + "/klopt_tram.png")
	load("res://kern/bak.gd")._schrijf(uit + "/klopt_tram.json", {"platen": at[1]})

## Een vel waarin je in voxels op de grond tekent: f(x, z) -> Color, voor x van -breed tot breed en z van -lang tot lang.
static func _grond(breed: float, lang: float, f: Callable) -> Art.Plaat:
	var bw := int((breed + lang) * 4.0) + 6
	var bh := int((breed + lang) * 2.0) + 6
	var img := Image.create_empty(bw, bh, false, Image.FORMAT_RGBA8)
	var o := Vector2i(bw / 2, bh / 2)
	for py in bh: for px in bw:
		var sx := (px - o.x + 0.5) / 2.0
		var sy := py - o.y + 0.5
		var x := (sy + sx) / 2.0
		var z := (sy - sx) / 2.0
		if absf(x) > breed or absf(z) > lang: continue
		var k: Color = f.call(x, z)
		if k.a > 0.0: img.set_pixel(px, py, k)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

## De reep papier: recht, overal even breed. De korte einden zijn afgescheurd.
static func _baan(lang: int, rafel: bool) -> Art.Plaat:
	return _grond(8.0, lang, func(x: float, z: float) -> Color:
		var eind := lang - (0.6 + 1.1 * Ruis.punt(floori(x * 1.2), 1 if z > 0 else 2, 5) + 0.9 * absf(fposmod(x + (3.0 if z > 0 else 0.0), 5.0) - 2.5) if rafel else 0.0)
		if absf(z) > eind: return Color(0, 0, 0, 0)
		if absf(x) > 7.3 or rafel and absf(z) > eind - 0.8: return Color("#CDBFA4")
		return WIT[0] if Ruis.punt(floori(x * 2.0), floori(z * 2.0), 3) > 0.12 else Color("#F4ECD8"))

static func _rails() -> Art.Plaat:
	return _grond(8.0, LANG, func(x: float, z: float) -> Color:
		var a := absf(x) - 5.0
		if absf(a) < 0.55: return Color("#F3F4FA") if x * signf(x) > 0.0 and a < 0.1 else Color("#B9BDD2")
		if absf(a) < 1.15: return Color("#5D5F78")
		if absf(a) < 1.7: return Color("#8C83907a")
		if absf(x) < 3.4 and (fposmod(z, 6.0) < 0.9 or Ruis.punt(floori(x), floori(z / 3.0), 4) < 0.1): return Color("#6b5d6a50")      # de keien ertussen zijn schoongewaaid
		return Color(0, 0, 0, 0))

## Elf jaar zand in de groeven.
static func _zand() -> Art.Plaat:
	return _grond(8.0, LANG, func(x: float, z: float) -> Color:
		var a := absf(absf(x) - 5.0)
		var rand := 1.9 + 0.9 * Ruis.punt(floori(z * 1.3), int(signf(x)), 8)
		if a > rand: return Color(0, 0, 0, 0)
		return [Color("#E8CFA0"), Color("#DDBF8C"), Color("#F2DEB6"), Color("#D2B07C")][Ruis.heel(floori(x * 2.4), floori(z * 2.4), 6) % 4])

# ------------------------------------------------------------------ natte afdrukken: steeds alleen een linkervoet

static func _nat() -> Dictionary:
	var K := {"n": Color("#4F6588B8"), "l": Color("#E6F0FAD0"), "d": Color("#3F5276C8")}
	return {
		"nat_hoef": Teken.vel(["...nn..nn..", "..nnnl.nnl.", ".nnnn.nnnn.", ".dnnn.dnnn.", "..dd...dd.."], K, -5, -2),
		"nat_poot": Teken.vel(["..n.n..n...", ".nn.nl.nn..", "..........n", "..nnnnn..nn", ".nnnlnnn...", ".dnnnnnn...", "..ddddd...."], K, -5, -3),
		"nat_wolf": Teken.vel(["...nn..nn....", "..nnl.nnl.nn.", "..nn..nn..nnl", ".nn.........n", ".nn.nnnnnn...", "...nnnlnnnn..", "...nnnnnnnn..", "...dnnnnnnd..", "....dddddd..."], K, -6, -4),
		"nat_vogel": Teken.vel(["n....n....n", ".nn..n..nn.", "..nn.n.nn..", "...nnnnl...", "....nnn....", ".....n.....", ".....d....."], K, -5, -3)}

# ------------------------------------------------------------------ de tram, schuin van opzij

static func _tram(k: int) -> Array:
	var v: Array = []
	var lz := 21
	var lx := 8
	var G: Array = [Color("#FFE08A"), Color("#F5C04C"), Color("#E3A844")]
	var ROOM: Array = [Color("#FFF8E4"), Color("#F6E3BE")]
	for x in range(-lx, lx + 1): for z in range(-lz, lz + 1): for y in range(3, 24):
		if absi(x) != lx and absi(z) != lz or absi(x) == lx and absi(z) == lz: continue
		var deur := absi(x) == lx and z in range(-19, -14)
		var raam := y > 11 and y < 21 and (absi(x) == lx and posmod(z + lz, 7) > 1 and absi(z) < lz - 1 or absi(z) == lz and absi(x) < lx - 1 and x != 0)
		var kl: Color = ROOM[0] if y > 10 else Palet.BLAUW[3] if y == 10 else G[1] if (z + y) % 9 else G[0]
		if y == 3: kl = Palet.STEEN[4]
		if raam: kl = Palet.BLAUW[1] if (z + y) % 5 else Palet.BLAUW[0]
		if deur and y < 20: kl = G[2] if z in [-19, -15] or y > 18 else Palet.BLAUW[0] if y > 11 else G[0]
		v.append({"x": x, "y": y, "z": z, "k": kl})
	for i in 6: Vorm.bx(v, -lx - 1 + i * 2 - (1 if i == 0 else 0), 24 + i, -lz - 1, lx * 2 + 3 - i * 4 + (2 if i == 0 else 0), 1, lz * 2 + 3, [Color("#E08878"), Color("#C76E66"), Color("#D97F72")][i % 3] if 2 * lx + 3 - i * 4 > 0 else Color("#C76E66"))
	for z: int in [-13, -7, 7, 13]:
		for a in range(-3, 4): for y in range(0, 6):
			if Vector2(a, y - 2.6).length() < 3.0: Vorm.bx(v, lx - 1, y, z + a, 2, 1, 1, OOG if Vector2(a, y - 2.6).length() > 1.4 else (Palet.STEEN[2] if (a + y + k) % 2 else Palet.STEEN[1]))
	Vorm.bx(v, 0, 30, -4, 1, 7, 1, Palet.STEEN[4])                       # de stang naar de draad
	Vorm.bx(v, 0, 37, -8, 1, 1, 9, Palet.STEEN[4])
	for x: int in [-5, 4]: Vorm.bx(v, x, 6, lz + 1, 2, 3, 1, Palet.ROOD[2])      # achterlichten
	return v

# ------------------------------------------------------------------ losse dingen

static func _plaat(t, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(t.klaar(), dx, dy)

static func _los() -> Dictionary:
	var p := {}
	var t := Penseel.new(64, 34)                                          # een rol koperdraad, plat, onder stof en een oud nestje
	for i in 5: t.ring(31, 17 + i * 2.2, 26 - i * 0.5, 7.5, 3.0, KOPER, {"toon": 1 + (i % 2)})
	t.ov(31, 14, 9, 3.0, [Color("#B98A52"), Color("#9A6E44"), Color("#7A5638")], {"toon": 1})
	for q: Array in [[22, 12, 40, 15], [24, 15, 38, 11], [21, 14, 33, 17]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Color("#D8B27A"), Color("#B98A52"), Color("#8A6340")], {"toon": 1, "lijn": false})
	p["draadrol"] = _plaat(t, -32, -20)
	t = Penseel.new(18, 24)
	t.st([[9, 1], [9, 7]], 1.4, KOPER, {"toon": 2, "lijn": false})
	t.vh([[3, 8], [9, 4], [15, 8], [15, 22], [3, 22]], [Color("#F2DDB0"), Color("#DDBF8C"), Color("#B8935E")], {"toon": 1})
	t.ov(9, 8.4, 1.3, 1.3, [Color("#6B4B38")], {"glad": true, "lijn": false})
	for y: int in [13, 16, 19]: t.st([[5.5, y], [12.5 if y < 19 else 9.5, y]], 1.0, [Color("#8A6340")], {"glad": true, "lijn": false})
	p["draad_kaartje"] = _plaat(t, -9, -1)
	t = Penseel.new(16, 20)
	t.bk(4, 0, 12, 4, IJZER, {"toon": 2})
	t.ring(8, 11, 5, 5.5, 2.4, IJZER, {"toon": 2, "van": -40, "tot": 190})
	t.st([[8, 3], [8, 7]], 2.4, IJZER, {"toon": 2})
	p["haak"] = _plaat(t, -8, 0)
	t = Penseel.new(38, 30)
	t.vh([[3, 9], [26, 3], [35, 19], [11, 26]], [Color("#C9655A"), Color("#A84A48"), Color("#87383F"), Color("#642B36")], {"toon": 1})
	t.vh([[11, 26], [35, 19], [35, 22], [11, 29]], [Color("#FFF6DF"), Color("#E6D2A8"), Color("#C2A878")], {"toon": 1})
	t.vh([[12, 11], [22, 8.4], [26, 15], [16, 18]], [Color("#FFF6DF"), Color("#F0DFB8")], {"toon": 0, "glad": true})
	t.st([[15, 12.6], [21, 11]], 1.0, [OOG], {"glad": true, "lijn": false})
	p["boek"] = _plaat(t, -19, -16)
	t = Penseel.new(20, 20)
	t.ov(9, 10, 7, 7, [Color("#F7E9B0"), Color("#E8CF86"), Color("#C9A860")], {"toon": 1})
	t.ov(9, 10, 2.2, 2.2, [OOG], {"glad": true})
	t.bk(14, 12, 19, 19, [Color("#F7E9B0"), Color("#E8CF86")], {"toon": 0})
	p["kaartjesrol"] = _plaat(t, -10, -10)
	p["spin"] = Teken.vel(["k.....k", ".k.k.k.", "..kKk..", "kkKKKkk", "..kKk..", ".k.k.k.", "k.....k"], {"k": OOG, "K": Color("#7A5A68")}, -3, -3)
	t = Penseel.new(26, 62)
	t.st([[13, 2], [13, 42]], 3.4, [Color("#F0C890"), Color("#CD9762"), Color("#8C614B")], {"toon": 1})
	t.vh([[8, 40], [18, 40], [23, 60], [3, 60]], [Color("#F2D58C"), Color("#DDB361"), Color("#B58746"), Color("#8A6340")], {"toon": 1})
	for i in 5: t.st([[9 + i * 2, 44], [5 + i * 4, 59]], 1.0, [Color("#B58746")], {"glad": true, "lijn": false})
	t.bk(7, 40, 19, 44, Palet.ROOD, {"toon": 2})
	p["bezem"] = _plaat(t, -13, -60)
	t = Penseel.new(36, 16)
	t.st([[2, 13], [33, 4]], 2.0, MESSING, {"toon": 1})
	t.ov(33, 4, 2, 2, Palet.ROOD, {"toon": 1})
	for i in 3: t.ov(11 + i * 4, 11.6 - i * 1.2, 2.4, 3.0, [Color("#E8B552"), Color("#C98F2E"), Color("#8A6030")] if i % 2 else [Color("#7FA6D6"), Color("#3F6FA8"), Color("#2C4D78")], {"toon": 1})
	p["breinaald"] = _plaat(t, -18, -10)
	t = Penseel.new(18, 18)
	t.bk(3, 5, 15, 16, IJZER, {"toon": 2, "rond": 2})
	t.ov(9, 5, 6, 2.2, IJZER, {"toon": 3, "glad": true})
	t.st([[9, 5], [12, 1]], 2.4, [Color("#FFFFFF"), Color("#E9E6DE")], {"toon": 0})
	p["blikje"] = _plaat(t, -9, -15)
	p["pet"] = _pet()
	t = Penseel.new(14, 12)                                               # het eind van de draad, in je hand
	t.ov(7, 6, 5, 4, KOPER, {"toon": 1, "bol": true})
	t.ov(7, 6, 1.6, 1.4, [Color("#743F36")], {"glad": true, "lijn": false})
	p["draadeind"] = _plaat(t, -7, -6)
	return p

## De pet van Schildpad, aan het haakje in de remise: dezelfde als die van de plek, maar in haar eigen rood. (0, 0) is linksboven in het beeld van de plek.
static func _pet() -> Art.Plaat:
	var q: Art.Plaat = load("res://plekken/remise/spul.gd").pet()
	var R := [Color("#5A2430"), Color("#7C3038"), Color("#9C3F42"), Color("#B85650"), Color("#D4786A")]
	var img := Image.create_empty(q.img.get_width(), q.img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width():
		var k := q.img.get_pixel(x, y)
		if k.a > 0.5 and k.b > k.r + 0.04: k = R[clampi(int(k.get_luminance() * 6.5), 0, 4)]
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, q.dx, q.dy)
