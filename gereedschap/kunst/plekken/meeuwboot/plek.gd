# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Binnen in de lekke woonboot van Meeuw, de fotograaf. In de hoek ontwikkelt hij zijn foto's: een tafel met drie bakken, een rode lamp, en een lijn met foto's eraan.
## Het dek lekt op vier plekken, en onder elk lek staat iets. Door de patrijspoorten zie je half water, half stad. Op de foto's aan de wand is steeds iets net weg: hij is altijd te laat.
##   texturen.gd  huid en vloer      modellen.gd  al het andere (bovenin de foto's zelf)
## Standen (zet_beeld): `lamp` "lamp#rood", "lamp#gewoon" of "lamp#uit" (de schijn zit in de plaat). 's Avonds (avond.png) is de hele kajuit een donkere kamer in rood licht.
## `munten` "munten#acht" of "munten#tien" en `kaars` "kaars#uit" of "kaars#aan" staan op de kist. `emmers` "emmers#laag" of "emmers#vol". `fotos` wiegt met drie foto's (leeg, vlek, heel); "fotos_1" en "fotos_2" hebben er een en twee. `afdruk` ligt in de bak: "afdruk#0" wit, #1, #2 de vlek, #3 de hele foto.
const Weer := preload("res://plekken/gracht/weer.gd")
const Mod := preload("res://plekken/meeuwboot/modellen.gd")
const G := preload("res://plekken/gracht/gevels.gd")

const O := Vector2i(135, 140)
const LIJN := Vector2i(8, 48)
const LAMP := Vector2i(206, 14)
const POORTEN := [14, 37]                 ## waar de patrijspoorten beginnen, langs de linkerwand
const POORT_Y := 25
const WATER_Y := 33.6                     ## zo hoog staat het water buiten
const TAFEL := Vector2(8, 2)

func gegevens() -> Dictionary:
	return {
		"naam": "De boot van Meeuw", "gebied": "monding", "binnen": true, "geluid": "water", "avond": true, "grond": "hout",
		"vloer": [[32, 66], [50, 42], [54, 27], [66, 27], [66, 38], [84, 38], [104, 52], [112, 84], [86, 120], [70, 124], [44, 92]],
		# het maatje is Enzo: hij hangt aan de koperen ring van de hangmat, in de hoek (zijn poten zitten 56 pixels boven zijn voetpunt); `naast` is voor iemand die loopt
		"staan": {"speler": [92, 86, 2], "maatje": [10.2, 14.8, 0], "naast": [84, 108, 0], "gast": [78, 54, 3], "meeuw": [50, 62, 0], "tafel": [51, 40, 2], "trap": [60, 32, 3], "foto": [34, 60, 1]},
		"eigen_zit": ["maatje", "naast", "tafel", "trap", "foto"],
		"uitgangen": [{"id": "gracht", "naar": "gracht", "vlak": [228, 104, 42, 70], "loop": [60, 30], "richting": "deur"}],
		"grapjes": [
			{"id": "afdruk", "ding": "afdruk", "vlak": [134, 128, 44, 40], "geluid": "plop", "doet": [{"beeld": "afdruk#1", "ms": 700}, {"deeltjes": "druppel"}, {"beeld": "afdruk#2", "ms": 1000}, {"beeld": "afdruk#3", "ms": 1600}, {"beeld": "afdruk#1", "ms": 300}, {"beeld": "afdruk#0", "ms": 100}]},
			{"id": "camera", "ding": "camera", "geluid": "klik", "doet": [{"schud": 1}, {"beeld": "camera#1", "ms": 160}, {"beeld": "camera#0", "ms": 300}, {"deeltjes": "ster"}],
				"derde": [{"beeld": "camera#1", "ms": 160}, {"beeld": "camera#0", "ms": 500}, {"geluid": "papier"}, {"beeld": "camera#2", "ms": 260}, {"beeld": "camera#3", "ms": 260}, {"beeld": "camera#4", "ms": 2200}, {"beeld": "camera#0", "ms": 100}]},
			{"id": "vis", "ding": "vis", "vlak": [74, 80, 40, 40], "geluid": "blub", "doet": [{"beeld": "vis#1", "ms": 400}, {"beeld": "vis#2", "ms": 500}, {"beeld": "vis#3", "ms": 1100}, {"beeld": "vis#2", "ms": 400}, {"beeld": "vis#1", "ms": 300}, {"beeld": "vis#0", "ms": 100}]},
			{"id": "hangmat", "ding": "hangmat", "vlak": [28, 124, 90, 42], "geluid": "piep", "doet": [{"beeld": "hangmat#1", "ms": 300}, {"beeld": "hangmat#0", "ms": 200}, {"beeld": "hangmat#2", "ms": 300}, {"beeld": "hangmat#0", "ms": 200}, {"beeld": "hangmat#1", "ms": 360}, {"beeld": "hangmat#0", "ms": 100}]},
			{"id": "eendje", "ding": "eendje", "vlak": [146, 186, 48, 36], "geluid": "kwak", "doet": [{"beeld": "eendje#2", "ms": 500}, {"hop": 4}, {"deeltjes": "druppel"}, {"beeld": "eendje#1", "ms": 300}, {"beeld": "eendje#0", "ms": 100}]},
			{"id": "fotos", "ding": "fotos", "vlak": [24, 40, 164, 36], "geluid": "papier", "doet": [{"schud": 1}, {"wacht": 300}, {"schud": 1}]}],
		"verstop": [
			{"id": "onder_hangmat", "x": 24, "z": 44, "y": 0, "achter": ""},
			{"id": "bij_tafel", "x": 52, "z": 34, "y": 0, "achter": ""},
			{"id": "bij_camera", "x": 70, "z": 104, "y": 0, "achter": ""},
			{"id": "bij_krat", "x": 90, "z": 62, "y": 0, "achter": ""},
			{"id": "voor", "x": 92, "z": 100, "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	for y in BOVEN:
		for x in b:
			# de onderkant van het dek: planken, met een balk om de zoveel
			var rij := y / 10
			var k: Color = Palet.HOUT[5].lerp(Palet.HOUT[6], 0.35 if Ruis.punt((x + rij * 37) / 90, rij, 3) < 0.5 else 0.6)
			if y % 10 == 0: k = Color("#3E3238")
			elif y % 10 == 1: k = k.lerp(Palet.HOUT[4], 0.3)
			if y % 46 < 13: k = Palet.HOUT[4] if y % 46 > 1 else Palet.HOUT[3]
			if y % 46 in [11, 12]: k = Palet.HOUT[5]
			if avond: k = Color(k.r * 0.62 + 0.04, k.g * 0.17 + 0.03, k.b * 0.20 + 0.09)
			punt(x, y, k)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	# --- wat je door de gaten ziet: links half water en half kade, rechts het dek en de huizen
	lucht(Weer.DAG, 200, {"avond": Weer.AVOND})
	_buiten()
	kamer("eigen/huid", "eigen/vloer", {"plint": Palet.HOUT[5]})
	for a: int in POORTEN: gat("x", a, POORT_Y, 13, 13, {"vorm": "rond", "lijst": Palet.GEEL[3], "dik": 2.5})
	gat("z", 52, 14, 13, 25, {"vorm": "boog", "lijst": Palet.HOUT[4], "dik": 2.0})
	vlak(vak(64, 62, 96, 86), "eigen/kleed", {"rafel": 0.15})
	for q: Array in [[24, 40, 6, 3.4], [50, 30, 5, 3], [82, 32, 5, 4], [30, 66, 6, 3.6], [102, 74, 6, 4]]: vlak(ovaal(q[0], q[1], q[2], q[3]).ruw(1.8), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.6})
	strooi(["snipper", "knijper", "spijker", "spijker"], vak(34, 34, 116, 112), 16, {"zaad": 4})
	na_grond(_aan_de_wand)
	if not n: na_grond(_daglicht)
	# --- de donkere hoek: tafel, lijn, lamp
	zet("tafel_", TAFEL.x, TAFEL.y, {"los": false})
	for k in 4: beeldje("afdruk#%d" % k, "afdruk", {"beeld": k})
	_los("afdruk", TAFEL.x + 15, TAFEL.y + 3, ["afdruk#0"], {"y": 15, "d": 20})
	var l := voxel(LIJN.x, LIJN.y)
	ding("fotos", "fotos", l.x, l.y, 4, {"ver": true, "ms": 700})
	for k: int in [1, 2]: beeldje("fotos_%d" % k, "fotos", {"stuks": k})
	# --- wat je verder ziet
	ding("hangmat", "hangmat", 2, 8, 3, {"lus": false, "blok": false})
	zet("trapje", 51, 1, {"los": false})
	zet("krat_", 96, 46, {"los": true})
	for k: Array in [["acht", 8], ["tien", 10]]: beeldje("munten#" + k[0], "munten", {"aantal": k[1]})
	_los("munten", 96, 46, ["munten#acht"], {"d": 30})
	for stand: String in ["uit", "aan"]: beeldje("kaars#" + stand, "kaars_", {"stand": stand})
	_los("kaars", 99, 56, ["kaars#uit"], {"y": 11, "d": 32})
	ding("camera", "schaduw_camera", 58, 103, 1, {"als": "camera", "lus": false})
	for k in range(1, 5): beeldje("camera#%d" % k, "camera", {"beeld": k})
	_schaduw_en_blok("poten", 58, 103, {"schaduw": false}, {})
	# --- het lekt
	for stand: String in ["laag", "vol"]: beeldje("emmers#" + stand, "emmers", {"stand": stand})
	_los("emmers", 0, 0, ["emmers#laag"], {"d": 96})
	for q: Array in Mod.LEK: blok.append([q[0] - 6, q[1] - 6, q[0] + 6, q[1] + 6])
	_schaduw_emmers()
	ding("eendje", "eendje", Mod.LEK[1][0], Mod.LEK[1][1], 2, {"y": 6, "d": 50, "ms": 800})
	beeldje("eendje#2", "eendje", {"beeld": 2})
	ding("druppels", "druppels", 0, 0, 4, {"d": 98, "ms": 300})
	# --- achter het glas
	for k in 4: platen["vis#%d" % k] = _vis(k)
	_los("vis", 0, 0, ["vis#0"], {"ver": true})
	# --- de lamp komt als laatste: zijn schijn valt over alles heen
	var h_ := voxel(LAMP.x, LAMP.y)
	for stand: String in ["rood", "gewoon", "uit"]: beeldje("lamp#" + stand, "lamp_", {"stand": stand, "gloed": not n, "nacht": n})
	_los("lamp", h_.x, h_.y, ["lamp#rood"], {"d": 900})
	# --- 's avonds: een echte donkere kamer
	tint = Vector3(0.60, 0.17, 0.20)
	lichtjes.append([Vector2i(LAMP.x - 4, 92), 124, Mod.ROOD])
	lichtjes.append([Vector2i(168, 232), 84, Mod.ROOD])

func _los(id_: String, x: float, z: float, beelden: Array, op := {}) -> void:
	dingen.append({"id": id_, "plaat": beelden[0], "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

func _schaduw_emmers() -> void:
	for q: Array in Mod.LEK:
		var r := 8 if q[2] == "teil" else 5
		for x in range(-r - 3, r + 1): for z in range(-r, r + 4): if Vector2(x + 1.5, z - 2.0).length() < r + 0.5 and _in(q[0] + x, q[1] + z): _sch[_i(q[0] + x, q[1] + z)] = 1

# ------------------------------------------------------------------ buiten

## Plek langs de linkerwand en hoogte, in voxels, van een pixel.
func _wand(px: int, py: int) -> Vector2:
	var ap := O.x - 1 - px
	return Vector2(ap / 2.0, (O.y + ap / 2 - py) / 2.0)

func _buiten() -> void:
	var diep: Array = [Color("#9CCBC4"), Color("#74AEB2"), Color("#55909C"), Color("#417685")] if not avond else [Color("#3F4F78"), Color("#33406A"), Color("#28335A"), Color("#1F284B")]
	for py in range(60, 170):
		for px in O.x:
			var w := _wand(px, py)
			var golf := WATER_Y + sin(w.x * 0.9) * 0.5
			if w.y < golf:
				var d := golf - w.y
				var k: Color = diep[clampi(int(d / 2.1 + Ruis.vlek(px, py * 2.0, 7.0, 3) * 1.4 - 0.5), 0, 3)]
				if d < 0.8: k = Color("#F0F7EC") if not avond else Color("#8E8FBE")
				elif Ruis.punt(px / 3, py, 5) < 0.07: k = diep[0]
				# wier, en een bel
				if w.y < 27.0 + 2.5 * sin(w.x * 1.7) and int(w.x * 2.0) % 3 == 0: k = (Color("#5E8F6A") if not avond else Color("#2B4757"))
				punt(px, py, k)
			elif w.y < golf + 3.2:                                              # de kademuur aan de overkant
				punt(px, py, (Color("#C2A493") if int(w.x * 2.0 + (4 if int(w.y * 2.0) % 4 < 2 else 0)) % 8 else Color("#A48C85")) if not avond else Color("#54497A"))
	# rechts, door de deur: het dek, een stuk reling en de huizen aan de gracht
	for py in range(96, 190):
		for px in range(228, 270):
			var voet := O.y + (px - O.x) / 2 - 28                               # hoogte 14: de drempel
			if py > voet - 14: punt(px, py, (Palet.HOUT[1] if (py - px / 2) % 5 else Palet.HOUT[3]) if not avond else Color("#5A4A6A"))
			elif py > voet - 30:
				var g := (px + 300) / 9
				punt(px, py, ([G.ROOD_STEEN[1], G.OKER_STEEN[1], G.BRUIN_STEEN[1]][g % 3] if (px % 9 not in [2, 3, 6] or py % 7 > 3) else Color("#A9C4D2")) if not avond else (Color("#4C3F70") if (px % 9 not in [2, 3] or py % 7 > 3) else Palet.LICHT_D))
			if py in [voet - 22, voet - 21]: punt(px, py, Palet.WITHOUT[0] if not avond else Color("#8A7FB0"))
			if px % 8 == 2 and py > voet - 22 and py < voet - 13: punt(px, py, Palet.WITHOUT[1] if not avond else Color("#7A70A4"))

## Een vis achter de eerste patrijspoort. 0 niets, 1 een snuit, 2 half, 3 hij kijkt je recht aan. Alleen wat op het glas valt blijft over. Voetpunt: voxel (0, 0, 0).
func _vis(k: int) -> Art.Plaat:
	if k == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	var g := {"m": "x", "a": POORTEN[0], "y": POORT_Y, "b": 13, "h": 13, "vorm": "rond", "dik": 2.5}
	var img := Image.create_empty(36, 36, false, Image.FORMAT_RGBA8)
	var hoek := Vector2i(78, 80)
	var m := Vector2([0, 76, 86, 90][k], [0, 104, 101, 101][k])
	for y in 36:
		for x in 36:
			var px := hoek.x + x
			var py := hoek.y + y
			var w := _wand(px, py)
			if not _in_gat(g, w.x, w.y) or not _in_gat(g, w.x - 2.5, w.y - 2.5) or w.y > WATER_Y - 0.6: continue
			var d := Vector2(px + 0.5 - m.x, py + 0.5 - m.y)
			var c := Color(0, 0, 0, 0)
			if Vector2(d.x / (11.0 if k < 3 else 8.5), d.y / (6.4 if k < 3 else 7.6)).length() < 1.0: c = Color("#5E9FA6") if d.y < 1.0 else Color("#CFE6CC")
			if k < 3 and d.x < -8.0 and absf(d.y) < (-d.x - 7.0) * 1.1 and d.x > -15.0: c = Color("#F0AA69")
			if c.a > 0.0 and k < 3 and int(d.x + 40.0) % 6 == 0 and d.x < 2.0: c = Color("#47838C")
			if k == 3 and absf(d.x) > 7.5 and absf(d.y + 1.0) < (13.0 - absf(d.x)) * 0.8 and absf(d.x) < 13.0: c = Color("#F0AA69")          # zijn vinnen
			if k == 3 and absf(d.x) < 2.2 and d.y < -6.0 and d.y > -10.0: c = Color("#F0AA69")
			for oog: float in ([5.0] if k < 3 else [-4.0, 4.0]):
				var e := Vector2(d.x - oog, d.y + 1.6).length()
				if e < 2.5: c = Color("#FFFDF6") if e > 1.3 else Color("#3E4459")
			if k == 3 and Vector2(d.x / 1.5, d.y - 3.6).length() < 1.5: c = Color("#3B6F78")
			if c.a > 0.0: img.set_pixel(x, y, c.lerp(Color("#55909C"), 0.14))
	return Art.Plaat.new(img, hoek.x - O.x, hoek.y - O.y)

# ------------------------------------------------------------------ aan de wand, en het licht

func _aan_de_wand() -> void:
	var lijst: Array = [[1, 51, 53], [0, 22, 31], [2, 33, 32], [4, 44, 33]]
	for q: Array in lijst:
		var pl := _plaat("gemist", {"nr": q[0]})
		var p := Vector2i(O.x + int(q[1]) * 2, O.y + int(q[1]) - int(q[2]) * 2)
		for y in pl.img.get_height(): for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.0: punt(p.x + x, p.y + y, Color(c, 1.0), c.a)
	var balk := _plaat("balk", {})
	for y in 18: for x in b:
		var c := balk.img.get_pixel(x, y)
		if c.a > 0.0: punt(x, y, Color(c, 1.0), c.a)
	for q: Vector2i in [LIJN, LIJN + Vector2i(Mod.LIJN - 1, 0)]:                     # de haakjes van de lijn
		for d: Vector2i in [Vector2i(0, -2), Vector2i(0, -1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, -2)]: punt(q.x + d.x, q.y + d.y, Palet.GEEL[4])

## Daglicht door de deur, schuin over de vloer, en twee bleke vlekken van de patrijspoorten met het water erin.
func _daglicht() -> void:
	var baan := PackedVector2Array([Vector2(206, 222), Vector2(262, 214), Vector2(214, 322), Vector2(118, 300)])
	for y in range(190, 340):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			if Geometry2D.is_point_in_polygon(Vector2(x, y), baan): punt(x, y, Color("#FFE6B4"), 0.30 if (x + y) % 2 or y < 284 else 0.16)
			for m: Vector2 in [Vector2(128, 226), Vector2(86, 248)]:
				var d := Vector2((x - m.x) / 19.0, (y - m.y) / 9.5).length()
				if d < 1.0: punt(x, y, Color("#D5F0E6"), 0.30 if sin(x * 0.55 + sin(y * 0.8) * 2.0) > 0.2 else 0.16)

## De lamp geeft zelf licht: haar avondplaten zijn al goed.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for stand: String in ["rood", "gewoon", "uit"]: platen["lamp#%s@avond" % stand] = avond_.platen["lamp#" + stand]
	for d in dingen: if d.id == "lamp": d["avond"] = "lamp#rood@avond"
