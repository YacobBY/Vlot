# SPDX-License-Identifier: GPL-3.0-or-later
class_name Plaatje
extends RefCounted
## Een klein plaatje bij een woord, want een kind in groep 2 leest niet: voor in een ballon, en voor het ding dat uit de bollen komt.   Plaatje.tex("soep")
## Het komt uit het vel van de tekenaar (beeld/woorden1), anders uit een dier, en anders tekent dit bestand het zelf: simpele vormen met een randje, in dezelfde kunstpixels.
const VELLEN: Array[String] = ["hup_woord", "hup_woord2", "hup_woord3", "woorden1", "woorden1b"]
const DIER := {"krul": "krul", "eend": "eend", "haas": "haas", "das": "das", "poes": "hup_poes", "mier": "mier", "muis": "hup_muis", "pissebed": "pissebed", "rups": "rups", "haan": "haan", "koe": "koe", "schaap": "schaap", "geit": "geit"}
const RAND := Color("4f3a4c")
static var _kas := {}

static func is_er(naam: String) -> bool: return _uit_vel(naam) != null
static func tex(naam: String) -> Texture2D:
	if not _kas.has(naam):
		var t: Texture2D = null
		if DIER.has(naam) and Platen.heeft("dieren", DIER[naam] + "/rust/0"): t = Platen.plaat("dieren", DIER[naam] + "/rust/0").tex
		if t == null: t = _uit_vel(naam)
		if t == null and naam.begins_with("geen:"): t = tex(naam.trim_prefix("geen:"))      # wat er niet is tekent de ballon als een schim (Ballonnetje)
		if t == null and naam.begins_with("bol:"): t = _bol(naam.trim_prefix("bol:"))
		if naam.begins_with("brok:"): t = Platen.plaat("hup_spul3", "brok_%s#1" % naam.trim_prefix("brok:")).tex      # een stuk van het lied van Haan
		if naam == "staldeur": t = Platen.ding("erf", "staldeur#0").tex
		if naam == "tikhand": t = Harmonica.hand()
		if naam == "zwaai": t = _uit_vel("hand")
		if t == null: t = _zelf(naam)
		_kas[naam] = t
	return _kas[naam]

static func _uit_vel(naam: String) -> Texture2D:
	for v in VELLEN: if Platen.heeft(v, naam): return Platen.plaat(v, naam).tex
	return null

## De bol van een klank, klein.
static func _bol(k: String) -> Texture2D:
	var d := Doek.new(36, 44)
	d.rond(18, 23, 15, 15, Mondje.kleur(k))
	d.rond(11, 15, 3.4, 2.2, Color.WHITE)
	d.rand()
	var m := Mondje.beeld(k, 1)                              # niet teruglezen van de grafische kaart: daar staat een browser op te wachten
	m.resize(m.get_width() * 7 / 10, m.get_height() * 7 / 10, Image.INTERPOLATE_NEAREST)
	d.img.blend_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i(18, 26) - m.get_size() / 2)
	return d.klaar()

# ------------------------------------------------------------------ zelf getekend

class Doek:
	var img: Image
	func _init(b: int, h: int) -> void: img = Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	func rond(x: float, y: float, rx: float, ry: float, k: Color, van := -INF, tot := INF) -> void:
		for j in range(maxi(0, int(y - ry - 1)), mini(img.get_height(), int(y + ry + 2))): for i in range(maxi(0, int(x - rx - 1)), mini(img.get_width(), int(x + rx + 2))):
			if ((i + .5 - x) / rx) ** 2 + ((j + .5 - y) / ry) ** 2 <= 1.0 and j + .5 >= van and j + .5 <= tot: img.set_pixel(i, j, k)
	func vak(x: int, y: int, b: int, h: int, k: Color) -> void: img.fill_rect(Rect2i(x, y, b, h), k)
	func lijn(a: Vector2, b: Vector2, dik: float, k: Color) -> void:
		var w := Rect2(a, Vector2.ZERO).expand(b).grow(dik + 1.0)
		for j in range(maxi(0, int(w.position.y)), mini(img.get_height(), int(w.end.y) + 1)): for i in range(maxi(0, int(w.position.x)), mini(img.get_width(), int(w.end.x) + 1)):
			var p := Vector2(i + .5, j + .5)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= dik * .5: img.set_pixel(i, j, k)
	func vlak(punten: PackedVector2Array, k: Color) -> void:
		var w := Rect2(punten[0], Vector2.ZERO)
		for q in punten: w = w.expand(q)
		for j in range(maxi(0, int(w.position.y)), mini(img.get_height(), int(w.end.y) + 1)): for i in range(maxi(0, int(w.position.x)), mini(img.get_width(), int(w.end.x) + 1)): if Geometry2D.is_point_in_polygon(Vector2(i + .5, j + .5), punten): img.set_pixel(i, j, k)
	func rand(k := RAND) -> Doek:
		var uit := img.duplicate() as Image
		for j in img.get_height(): for i in img.get_width():
			if img.get_pixel(i, j).a > .5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(i, j) + q
				if Rect2i(Vector2i.ZERO, img.get_size()).has_point(p) and img.get_pixelv(p).a > .5:
					uit.set_pixel(i, j, k)
					break
		img = uit
		return self
	func klaar() -> Texture2D: return ImageTexture.create_from_image(img)

static func _zelf(naam: String) -> Texture2D:
	var d := Doek.new(44, 44)
	var wit := Color("fffaf0")
	match naam:
		"soep":
			d.rond(22, 25, 17, 14, Color("6ea8d8"), 25)
			d.rond(22, 25, 17, 14, Color("8cc0ea"), 25, 30)
			d.vak(15, 38, 14, 2, Color("4f86b8"))
			d.rond(22, 25, 17, 5, Color("f4f0e6"))
			d.rond(22, 25, 14.5, 3.6, Color("f2a13c"))
			for p: Vector2 in [Vector2(16, 24), Vector2(23, 26), Vector2(28, 24)]: d.rond(p.x, p.y, 2, 1.2, Color("7fbf5a") if p.x != 23 else Color("e8642c"))
			d.rand()
			for q: Array in [[15, 0], [22, 2], [29, 0]]: for j in 12: d.img.set_pixel(int(q[0] + sin(j * .9 + q[1]) * 1.6), 5 + j, Color(1, 1, 1, .9))
			for q: Array in [[16, 0], [23, 2], [30, 0]]: for j in 12: d.img.set_pixel(int(q[0] + sin(j * .9 + q[1]) * 1.6), 5 + j, Color(1, 1, 1, .6))
			return d.klaar()
		"stoel":
			d.vak(11, 5, 4, 34, Color("b0743f"))
			d.vak(26, 5, 4, 18, Color("b0743f"))
			for j in 3: d.vak(14, 7 + j * 6, 13, 3, Color("d69a5c"))
			d.vlak([Vector2(10, 23), Vector2(27, 23), Vector2(35, 28), Vector2(18, 28)], Color("e8b273"))
			d.vak(11, 28, 24, 2, Color("b0743f"))
			d.vak(18, 30, 3, 11, Color("9a6234"))
			d.vak(32, 30, 3, 11, Color("9a6234"))
			d.vak(26, 30, 3, 7, Color("85522b"))
		"pan", "pan_om":
			d.vlak([Vector2(6, 16), Vector2(32, 16), Vector2(30, 35), Vector2(8, 35)], Color("d9564f"))
			d.vak(9, 18, 4, 15, Color("ef8b7d"))
			d.rond(19, 16, 13, 4, Color("7e3036"))
			d.rond(19, 15, 13, 3.4, Color("f0c9bf"), -INF, 15)
			d.lijn(Vector2(32, 21), Vector2(41, 18), 3.6, Color("4d4250"))
			if naam == "pan_om": d.img.flip_y()
		"pan_hoed", "pan_hoed4":                              # de pan op zijn kop over Krul heen: eronderuit kijken twee ogen, of vier als de poes erbij zit
			d = Doek.new(66, 54)
			d.rond(31, 46, 23, 5, Color("e8dcc0"))                # het randje van zijn lijf
			d.vak(6, 43, 6, 4, Color("e8dcc0"))
			d.vlak(PackedVector2Array([Vector2(9, 8), Vector2(49, 8), Vector2(56, 39), Vector2(4, 39)]), Color("d9564f"))
			d.rond(29, 8, 20, 4, Color("e8786a"))
			d.vlak(PackedVector2Array([Vector2(12, 11), Vector2(18, 11), Vector2(15, 36), Vector2(8, 36)]), Color("ef8b7d"))
			d.rond(30, 39, 27, 4, Color("a93c40"))
			d.lijn(Vector2(53, 31), Vector2(64, 27), 4.4, Color("4d4250"))
			for x: int in ([38, 48] if naam == "pan_hoed" else [14, 23, 38, 48]):
				d.rond(x, 42, 5, 5, Color("fffdf6") if x > 30 else Color("cfe3a0"))
				d.rond(x + 1, 43, 2.4, 3, RAND)
				d.vak(x + 1, 41, 1, 1, Color.WHITE)
		"pen":
			d.vlak([Vector2(18, 4), Vector2(27, 4), Vector2(27, 28), Vector2(18, 28)], Color("4f86d8"))
			d.vak(20, 5, 3, 22, Color("86b4f2"))
			d.vak(17, 26, 11, 4, Color("f2c14e"))
			d.vlak([Vector2(18, 30), Vector2(27, 30), Vector2(23, 41), Vector2(22, 41)], Color("d8dbe6"))
			d.vak(22, 33, 1, 7, Color("4d4250"))
			d.vak(28, 6, 2, 13, Color("f2c14e"))
		"pet":
			d.rond(20, 24, 14, 14, Color("4f86d8"), -INF, 25)
			d.rond(16, 20, 4, 7, Color("86b4f2"), -INF, 25)
			d.vak(6, 25, 29, 3, Color("35609f"))
			d.rond(31, 27, 11, 3.4, Color("f2c14e"))
			d.rond(20, 10, 2, 1.6, Color("f2c14e"))
		"nap":
			d.rond(22, 24, 16, 13, Color("b47a4a"), 24)
			d.vak(9, 29, 26, 3, Color("f2c14e"))
			d.rond(22, 24, 16, 5, Color("d9a06c"))
			d.rond(22, 24, 13, 3.4, Color("8cd0f0"))
		"paraplu":
			d.rond(22, 21, 18, 16, Color("e0605c"), -INF, 21)
			d.rond(22, 21, 9, 16, Color("f5c65a"), -INF, 21)
			d.vak(21, 20, 2, 16, Color("8a5a36"))
			d.lijn(Vector2(22, 36), Vector2(26, 39), 2.4, Color("8a5a36"))
			d.vak(21, 3, 2, 3, Color("8a5a36"))
		"boot_achter":                                         # de grote boot van papier: de achterkant met het zeil ...
			d = Doek.new(124, 74)
			d.vlak(PackedVector2Array([Vector2(8, 42), Vector2(116, 42), Vector2(106, 34), Vector2(18, 34)]), Color("b9c6dc"))
			d.vlak(PackedVector2Array([Vector2(36, 36), Vector2(62, 2), Vector2(88, 36)]), Color("eef3fa"))
			d.vlak(PackedVector2Array([Vector2(62, 2), Vector2(88, 36), Vector2(62, 36)]), Color("cdd9ea"))
		"boot_voor":                                           # ... en de voorkant, waar iedereen achter zit
			d = Doek.new(124, 74)
			d.vlak(PackedVector2Array([Vector2(3, 38), Vector2(121, 38), Vector2(98, 68), Vector2(26, 68)]), Color("fffdf8"))
			d.vlak(PackedVector2Array([Vector2(62, 38), Vector2(121, 38), Vector2(98, 68), Vector2(62, 68)]), Color("dfe7f2"))
			d.lijn(Vector2(6, 40), Vector2(62, 66), 1.0, Color("c3cfe2"))
			d.lijn(Vector2(118, 40), Vector2(62, 66), 1.0, Color("b4c2d8"))
			d.vak(5, 39, 114, 2, Color("ffffff"))
		"boot", "papierboot":
			d.vlak([Vector2(3, 24), Vector2(41, 24), Vector2(33, 37), Vector2(11, 37)], wit)
			d.vlak([Vector2(13, 24), Vector2(22, 6), Vector2(31, 24)], Color("e6ecf5"))
			d.vlak([Vector2(22, 6), Vector2(31, 24), Vector2(22, 24)], Color("c9d5e8"))
			d.vlak([Vector2(22, 24), Vector2(41, 24), Vector2(33, 37), Vector2(22, 37)], Color("dbe4f0"))
		"huis":                                                # het huis van Das, zoals het ver weg op het weggetje staat
			var a := Platen.beeld("beekweg")
			if a != null:
				var t := AtlasTexture.new()
				t.atlas = a
				t.region = Rect2(183, 72, 48, 45)
				return t
		"zwaai":
			d.rond(22, 28, 10, 11, Color("ffd9b8"))
			for q: Array in [[14, 9], [19, 5], [24, 5], [29, 9]]: d.lijn(Vector2(q[0], q[1] + 3), Vector2(22 + (q[0] - 22) * .7, 26), 4.4, Color("ffd9b8"))
			d.lijn(Vector2(9, 24), Vector2(16, 30), 4.6, Color("ffd9b8"))
		"stipjes":
			d = Doek.new(34, 44)
			for i in 3: d.rond(7 + i * 10, 24, 3.4, 3.4, Color("7a6a88"))
			return d.klaar()
		"oor":
			d.rond(22, 19, 12, 14, Color("ffd9b8"))
			d.rond(20, 31, 7, 8, Color("ffd9b8"))
			d.rond(22, 19, 7, 9, Color("eab792"))
			d.rond(20, 22, 5, 8, Color("ffd9b8"))
		"duw":                                                 # twee bollen naar elkaar toe
			d = Doek.new(64, 44)
			d.rond(13, 24, 10, 10, Mondje.kleur("s"))
			d.rond(51, 24, 10, 10, Mondje.kleur("oe"))
			d.rand()
			for s: int in [-1, 1]: for j in 9: for i in absi(j - 4) + 1: pass
			for s: int in [-1, 1]:
				d.vak(32 - (8 if s < 0 else -2), 23, 7, 3, Color("f2a13c"))
				for i in 5: d.vak(32 + s * (1 + i), 24 - i, 1, 1 + i * 2, Color("f2a13c"))
			return d.klaar()
		"hup":                                                 # een hupje: een boogje met een pijl
			d = Doek.new(40, 44)
			for i in 40:
				var g := i / 39.0
				var p := Vector2(5 + g * 27, 32 - sin(g * PI) * 17)
				if i % 7 < 5: d.rond(p.x, p.y, 1.9, 1.9, Color("f2a13c"))
			d.vlak([Vector2(26, 27), Vector2(38, 27), Vector2(32, 36)], Color("f2a13c"))
		"trek":                                                # naar twee kanten uit elkaar
			d = Doek.new(64, 44)
			for s: int in [-1, 1]:
				d.vak(32 + (4 if s > 0 else -18), 23, 14, 3, Color("f2a13c"))
				for i in 6: d.vak(32 + s * (23 - i), 24 - i, 1, 1 + i * 2, Color("f2a13c"))
			d.rond(32, 24, 3, 7, Color("c8b4f5"))
		"naar_voren":                                          # een boog van achteren naar voren
			d = Doek.new(40, 44)
			for i in 40:
				var g := i / 39.0
				var p := Vector2(35 - g * 27, 31 - sin(g * PI) * 17)
				d.rond(p.x, p.y, 1.9, 1.9, Color("f2a13c"))
			d.vlak([Vector2(2, 27), Vector2(14, 27), Vector2(8, 36)], Color("f2a13c"))
		"muziek":
			d.rond(15, 32, 6, 4.6, Color("7a5ab8"))
			d.vak(19, 9, 3, 23, Color("7a5ab8"))
			d.vlak([Vector2(20, 9), Vector2(33, 15), Vector2(33, 21), Vector2(20, 15)], Color("7a5ab8"))
		"hard":                                                # strepen van de vaart
			d = Doek.new(28, 44)
			for q: Array in [[14, 4, 20], [22, 0, 25], [30, 7, 18]]: d.vak(q[1], q[0], q[2], 3, Color("9ab8d8"))
			return d.klaar()
		"stapjes":
			d = Doek.new(56, 44)
			for i in 4: d.rond(8 + i * 13, 29 - (i % 2) * 9, 4.6, 3.2, Color("c79a63"))
		"weg":                                                 # het weggetje, slingerend naar het huisje
			d = Doek.new(44, 44)
			for i in 60:
				var g := i / 59.0
				d.rond(10 + g * 22 + sin(g * 7.0) * 7.0, 38 - g * 28, 4.6 - g * 2.4, 2.6 - g, Color("eccb94"))
		"drup":
			d.vlak([Vector2(22, 7), Vector2(30, 24), Vector2(14, 24)], Color("7cc4ee"))
			d.rond(22, 27, 9, 9, Color("7cc4ee"))
			d.rond(19, 27, 2, 4, Color("d8f0fc"))
		"rups":
			for i in 5: d.rond(7 + i * 7.5, 27 - absf(sin(i * 1.2)) * 7, 5, 5, Color("8fd06a") if i % 2 else Color("b5e388"))
			d.vak(36, 17, 2, 2, RAND)
		"regen", "nat":
			for q: Array in [[10, 10], [24, 6], [34, 16], [16, 26], [29, 30]]: d.lijn(Vector2(q[0], q[1]), Vector2(q[0] - 2, q[1] + 7), 3, Color("7cc4ee"))
		"water":
			for j in 3: for i in 40: d.rond(2 + i, 16 + j * 9 + sin(i * .5 + j) * 2, 1.4, 1.6, Color("5aa9dc") if j % 2 else Color("8ccbf0"))
			return d.klaar()
		"slaap":                                               # oogjes dicht
			d.rond(22, 24, 15, 13, Color("f3e6c8"))
			for s: int in [-1, 1]: for i in 7: d.img.set_pixel(22 + s * 7 - 3 + i, 23 + int(2.2 - absf(i - 3) * .7), RAND)
		"oog":
			d.rond(22, 24, 16, 9, wit)
			d.rond(22, 24, 6, 6, Color("5b8fd0"))
			d.rond(22, 24, 3, 3, RAND)
		"lip":                                                 # een lachende mond
			d.vlak(PackedVector2Array([Vector2(5, 21), Vector2(14, 15), Vector2(22, 18), Vector2(30, 15), Vector2(39, 21), Vector2(30, 24), Vector2(14, 24)]), Color("e0607c"))
			d.rond(22, 21, 17, 13, Color("e0607c"), 22)
			d.rond(22, 21.5, 13, 5.5, Color("fffaf2"), 20)
			d.rond(22, 29, 7, 2, Color("f6a3b4"))
		"pil":                                                 # half rood, half wit
			d.lijn(Vector2(14, 30), Vector2(30, 14), 14, Color("fffaf2"))
			d.lijn(Vector2(14, 30), Vector2(21, 23), 14, Color("e8605c"))
			d.lijn(Vector2(24, 15), Vector2(28, 11), 2.6, Color("ffffff"))
			d.lijn(Vector2(10, 27), Vector2(14, 23), 2.6, Color("f59a90"))
		"top":                                                 # de top van een berg, met een vlaggetje
			d.vlak(PackedVector2Array([Vector2(3, 40), Vector2(20, 12), Vector2(28, 20), Vector2(41, 40)]), Color("8f93ad"))
			d.vlak(PackedVector2Array([Vector2(20, 12), Vector2(28, 20), Vector2(41, 40), Vector2(24, 40)]), Color("757a96"))
			d.vlak(PackedVector2Array([Vector2(13, 23), Vector2(20, 12), Vector2(28, 21), Vector2(23, 20), Vector2(20, 25), Vector2(17, 21)]), Color("fffdf8"))
			d.vak(20, 2, 2, 11, Color("8a5a36"))
			d.vlak(PackedVector2Array([Vector2(22, 2), Vector2(32, 5), Vector2(22, 9)]), Color("f2a13c"))
		"naam":                                                # een naamplaatje, met een gezichtje in plaats van letters
			d.vak(4, 14, 36, 22, Color("4f86d8"))
			d.vak(6, 20, 32, 14, Color("fffaf2"))
			d.rond(22, 27, 6, 6, Color("ffd9a0"))
			for x: int in [19, 24]: d.vak(x, 25, 2, 2, Color("4f3a4c"))
			for i in 5: d.vak(20 + i, 30 if i in [1, 2, 3] else 29, 1, 1, Color("d9607b"))
			d.rond(22, 11, 3, 3, Color("d8dbe6"))
		"pannenkoek":
			d.rond(22, 26, 18, 9, Color("d99a4e"))
			d.rond(22, 24, 18, 9, Color("f6cf7c"))
			for q: Array in [[14, 22], [24, 27], [30, 21], [20, 25]]: d.rond(q[0], q[1], 2.4, 1.2, Color("e0a95a"))
			d.vak(19, 20, 7, 4, Color("fff3b0"))
		"maan", "volle_maan":
			d.rond(22, 22, 14, 14, Color("ffe9a0"))
			d.rond(17, 18, 3, 3, Color("f2d27a"))
			d.rond(27, 26, 2, 2, Color("f2d27a"))
		"ster":
			var q := PackedVector2Array()
			for i in 10: q.append(Vector2(22, 25) + Vector2.from_angle(i * TAU / 10 - PI / 2) * (16.0 if i % 2 == 0 else 7.5))
			d.vlak(q, Color("ffd84d"))
			d.rond(18, 20, 2.4, 1.8, Color("fff6c8"))
		_: d.rond(22, 24, 10, 10, Color("d8c8e8"))
	return d.rand().klaar()
