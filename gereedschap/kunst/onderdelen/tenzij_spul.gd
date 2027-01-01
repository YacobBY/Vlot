# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de drie verhalen van Tenzij nog misten: papieren, borden en planken om te lezen en aan te raken, in beeld/tenzij_spul.png + .json. `bak.sh tenzij_spul`. Vlug kijken: TENZIJ=kaart,voering BAK_UIT=<map> ./bak.sh tenzij_spul
## Alles is leeg: het spel zet er de letters op, in het vlak dat bij `anker` staat ([x, y, breed, hoog] of [x, y], in kunstpixels vanaf (0, 0)).
## Groot, over het hele beeld, met (0, 0) in het midden:
##   kaart (2.2) de Sluiskade van boven, de sluisdeur rechts. anker.kaart.punaise = de vier palen, in een boog met het midden op `deur`; `straal` = hoe groot die kring is. Zet er punaise#rood #geel #blauw #groen in ((0, 0) = de punt)
##   voering#leeg #vol (2.5 en 3.5) het jasje van Puntkomma, open. anker.voering.strook = waar de strookjes hangen; strook#kort #middel #lang hangt er met (0, 0) = zijn speld. Op #vol hangen al strookjes met streepjes
##   steenplaat#mos #half #schoon (2.1 en 2.3) artikel 9 staat in `tekst`, artikel 10 in `tekst2`, en daar zit mos op     koperbord (1.1) bij de zijdeur, groen uitgeslagen     plaatje (1.4, 3.1) koper, met vier schroeven     tegeltje#groot (1.2)
##   roestgat (2.2 en 2.4) wat je ziet met de emmer over je ogen: in het midden een gat, daaromheen roest. Vul de rest van het scherm met `kleur.roestgat`, dan zie je geen naad; schuif het plaatje, dan kijk je ergens anders. anker.roestgat.straal = hoe groot het gat is
##   putjes (2.2) twee tanden in het oude hout, van heel dichtbij     biljet#groot (2.5) het aanplakbiljet van de Grote Race; het hangt ondersteboven, dus draai het om (180 graden)
## Klein, in de plek, met (0, 0) = midden onder (of midden boven als het hangt):
##   tegeltje#klein koperbord#klein plaatje#klein     regellijst en kaartrek#5 #4 (1.3, hangen)     naambordje#staat #valt #ligt (1.1, van Puntkomma)     briefje_veer#voor #wieg #draai #achter (2.5: geprikt met een veer van Reiger; (0, 0) = waar de veer erdoor gaat)
##   biljet#klein (2.5)     deurplanken#1 tot en met #5 (2.5: zo timmert Bever de scheur dicht, bij #5 is de deur klaar, en mag eronder weer deur#heel; anker.deurplanken.op_deur = waar, vanaf het punt van de deur)
##   klapbord1 (rood) klapbord2 (blauw) klapbord3 (geel), elk met #voor #half #achter #scheef (3.3 en 3.5: regel 2 tot en met 300, en tak-tak-tak zijn ze leeg); klapbord1_midden en klapbord1_ver zijn kleiner, voor verderop in de rij
##   planken#3 #2 #1 (2.5, van Bever)     plank_scheur#0 #lekt0 #lekt1 (2.5: zet hem op de sluisdeur van sluiskade, over de scheur; anker.plank_scheur.op_deur = waar, vanaf het punt van de deur)     startvlag#0 #1 (3.3, van Reiger)     waterkring#0 #1 en waterkring_breed#0 #1 (3.5: wie in het water staat. Knip het dier af op de waterlijn en leg dit er met (0, 0) op die lijn overheen; om en om, een halve tel per beeldje)     startnummer (3.1 en 3.3, leeg; (0, 0) = midden boven, waar het lintje vastzit)
const D := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const RECHTS := D.RECHTS
const VOOR := D.VOOR

# van licht naar donker
const PAPIER := [Color("#FFF8E6"), Color("#F8ECCF"), Color("#EEDDB8"), Color("#DFC99E"), Color("#C8AE82"), Color("#A98D66")]
const INKT := [Color("#B08E6C"), Color("#8C6A52"), Color("#6B4C3E"), Color("#4A3336")]
const WATER := [Color("#CFE3DA"), Color("#A9CFCB"), Color("#7FB3B8"), Color("#5A92A2"), Color("#416F86")]
const STEEN := [Color("#E4DDE4"), Color("#D0C8D2"), Color("#B9B1BE"), Color("#9E96A7"), Color("#81798E"), Color("#645C74")]
const MOS := [Color("#B4CC72"), Color("#8FB257"), Color("#6C9449"), Color("#4E7643"), Color("#375A3D")]
const KOPER := [Color("#F4BC94"), Color("#DF9468"), Color("#C1714D"), Color("#99543B"), Color("#703C32")]
const GROENSPAAN := [Color("#B4DEC7"), Color("#8CC7AE"), Color("#67AB96"), Color("#4A8A80")]
const MESSING := [Color("#FFEFB4"), Color("#F7D478"), Color("#DFAE4C"), Color("#BB8636"), Color("#8E6030")]
const JAS := [Color("#72A19F"), Color("#619693"), Color("#4D8683"), Color("#416E77"), Color("#375B64")]
const ZIJDE := [Color("#C0667A"), Color("#A94E66"), Color("#8F3D56"), Color("#743048"), Color("#59253B")]
const BLAUW := [Color("#A9C4E8"), Color("#7099D2"), Color("#426EB3"), Color("#2C4D8A")]
const GLAZUUR := [Color("#FFFFFC"), Color("#F4F6FA"), Color("#E3E9F3"), Color("#CBD5E6")]
const HOUT := [Color("#F0D2A2"), Color("#DEB57C"), Color("#C4945D"), Color("#9E7045"), Color("#75503A")]
const VEER := [Color("#E6EBF2"), Color("#BBC8DA"), Color("#8FA0B9"), Color("#67799E"), Color("#42476B"), Color("#2E3049")]

static func t(rij: Array, i: float) -> Color: return rij[clampi(roundi(i), 0, rij.size() - 1)]

## Een vel papier om op te tekenen: pixels, en aan het eind de omlijning van alles in het spel.
class Vel extends RefCounted:
	var b := 0
	var h := 0
	var p: Array = []
	func _init(breed: int, hoog: int) -> void:
		b = breed
		h = hoog
		p.resize(b * h)
	func geef(x: int, y: int) -> Variant: return p[y * b + x] if x >= 0 and y >= 0 and x < b and y < h else null
	func zet(x: int, y: int, k: Variant) -> void:
		if x >= 0 and y >= 0 and x < b and y < h: p[y * b + x] = k
	## f(x, y, wat er al staat) geeft een kleur, of null: dan blijft het zoals het is.
	func vul(f: Callable, vak := Rect2i()) -> void:
		var v := Rect2i(0, 0, b, h) if vak.size == Vector2i.ZERO else vak.intersection(Rect2i(0, 0, b, h))
		for y in range(v.position.y, v.end.y):
			for x in range(v.position.x, v.end.x):
				var k: Variant = f.call(x, y, p[y * b + x])
				if k != null: p[y * b + x] = k
	## Een lijn met de hand: `beef` = hoe ver hij uitschiet.
	func lijn(q: Array, k: Color, dik := 1.0, beef := 0.0, zaad := 1) -> void:
		for i in q.size() - 1:
			var a := Vector2(q[i][0], q[i][1])
			var c := Vector2(q[i + 1][0], q[i + 1][1])
			var n := maxi(1, ceili(a.distance_to(c) * 1.5))
			for j in n + 1:
				var m := a.lerp(c, float(j) / n)
				if beef > 0.0: m += Vector2(Ruis.vlek(m.x + 31.0, m.y, 9.0, zaad) - 0.5, Ruis.vlek(m.x, m.y + 57.0, 9.0, zaad + 3) - 0.5) * 2.0 * beef
				if dik <= 1.0: zet(floori(m.x), floori(m.y), k)
				else: rond(m.x, m.y, dik * 0.5, k)
	func rond(cx: float, cy: float, r: float, k: Color) -> void:
		for y in range(floori(cy - r), ceili(cy + r) + 1):
			for x in range(floori(cx - r), ceili(cx + r) + 1):
				if Vector2(x + 0.5 - cx, y + 0.5 - cy).length() <= r: zet(x, y, k)
	func vlak(q: Array, k: Color) -> void:
		var pp := PackedVector2Array()
		var kader := Rect2(q[0][0], q[0][1], 0, 0)
		for m: Array in q:
			pp.append(Vector2(m[0], m[1]))
			kader = kader.expand(Vector2(m[0], m[1]))
		vul(func(x: int, y: int, _w: Variant) -> Variant: return k if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pp) else null, Rect2i(kader.grow(1.0)))
	func plaat(dx: int, dy: int, rand := true) -> Art.Plaat:
		var img := Image.create_empty(b + 2, h + 2, false, Image.FORMAT_RGBA8)
		for y in range(-1, h + 1):
			for x in range(-1, b + 1):
				var k: Variant = geef(x, y)
				if k == null and rand:
					for q: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
						var w: Variant = geef(x + q.x, y + q.y)
						if w == null: continue
						k = Color(w.r * Art.P_OMLIJN, w.g * Art.P_OMLIJN, w.b * Art.P_OMLIJN)
						break
				if k != null: img.set_pixel(x + 1, y + 1, k)
		return Art.Plaat.new(img, dx - 1, dy - 1)
	func midden() -> Art.Plaat: return plaat(-b / 2, -h / 2)
	func onder() -> Art.Plaat: return plaat(-b / 2, -h)
	func boven() -> Art.Plaat: return plaat(-b / 2, 0)

static func platen() -> Dictionary:
	var uit := {"kaart": _kaart, "koperbord": _koperbord, "koperbord#klein": _koperbord_klein, "plaatje": _plaatje, "plaatje#klein": _plaatje_klein, "tegeltje#groot": _tegel_groot, "tegeltje#klein": _tegel_klein,
		"roestgat": _roestgat, "putjes": _putjes, "startnummer": _startnummer, "biljet#groot": _biljet, "biljet#klein": _biljet_klein, "regellijst": _regellijst, "kaartrek#5": _kaartrek.bind(5), "kaartrek#4": _kaartrek.bind(4), "voering#leeg": _voering.bind(false), "voering#vol": _voering.bind(true)}
	for k: String in PUNAISE: uit["punaise#" + k] = _punaise.bind(k)
	for q: Array in [["kort", 50], ["middel", 76], ["lang", 108]]: uit["strook#" + q[0]] = _strook.bind(q[1], false)
	for i in 3: uit["steenplaat#" + ["mos", "half", "schoon"][i]] = _steenplaat.bind(i)
	for i in 4: uit["briefje_veer#" + ["voor", "wieg", "draai", "achter"][i]] = _briefje_veer.bind(i)
	for k in 3: for q: Array in [["", 1.0], ["_midden", 0.62], ["_ver", 0.36]]: for i in 4:
		uit["klapbord%d%s#%s" % [k + 1, q[0], ["voor", "half", "achter", "scheef"][i]]] = _klapbord.bind([BORDROOD, BORDBLAUW, MESSING][k], q[1], i, k)
	for i in 2:
		uit["waterkring#%d" % i] = _waterkring.bind(13.0, i)
		uit["waterkring_breed#%d" % i] = _waterkring.bind(23.0, i)
	for i in 5: uit["deurplanken#%d" % (i + 1)] = _deurplanken.bind(i + 1)
	for i in 3: uit["plank_scheur#" + ["0", "lekt0", "lekt1"][i]] = _plank_scheur.bind(i)
	return uit

static func vaten() -> Dictionary:
	return {"planken#3": _planken.bind(3), "planken#2": _planken.bind(2), "planken#1": _planken.bind(1), "startvlag#0": _startvlag.bind(0.0), "startvlag#1": _startvlag.bind(2.4),
		"naambordje#staat": _naambordje.bind(0), "naambordje#valt": _naambordje.bind(1), "naambordje#ligt": _naambordje.bind(2)}

static func bak(uit: String) -> void:
	var kies := OS.get_environment("TENZIJ")
	var wil := func(n: String) -> bool: return kies == "" or n.get_slice("#", 0) in kies.split(",")
	var d := platen()
	var w := vaten()
	var namen: Array = d.keys().filter(wil) + w.keys().filter(wil)
	for n: String in D.STOF: D.Stof.haal(n)
	var klaar := []
	klaar.resize(namen.size())
	var een := func(i: int) -> void:
		if d.has(namen[i]):
			klaar[i] = (d[namen[i]] as Callable).call()
			return
		var v := D.Vat.new()
		v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Vector3.ZERO)
		(w[namen[i]] as Callable).call(v)
		klaar[i] = v.klaar()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, namen.size(), 6))
	var p := {}
	for i in namen.size(): p[namen[i]] = klaar[i]
	D.Stof.alle.clear()
	var at := Teken.atlas(p)
	Teken.bewaar(at[0], uit + "/tenzij_spul.png")
	load("res://kern/bak.gd")._schrijf(uit + "/tenzij_spul.json", {"platen": at[1], "anker": _ankers(), "kleur": {"roestgat": "#" + DONKER.to_html(false)}})

static func _ankers() -> Dictionary:
	var palen: Array = PALEN.map(func(q: Vector2) -> Array: return [roundi(q.x) - KAART.x / 2, roundi(q.y) - KAART.y / 2])
	return {
		"kaart": {"punaise": palen, "deur": [DEUR.x - KAART.x / 2, DEUR.y - KAART.y / 2], "straal": STRAAL, "titel": [-87, 47, 66, 15]},
		"voering": {"strook": STROKEN.map(func(r: Rect2i) -> Array: return [r.position.x - JASJE.x / 2, r.position.y - JASJE.y / 2, r.size.x, r.size.y])},
		"strook": {"kort": [-23, 3, 46, 11], "middel": [-36, 3, 72, 11], "lang": [-52, 3, 104, 11]},
		"steenplaat": {"tekst": [-94, -56, 188, 48], "tekst2": [-94, 4, 188, 48]},
		"koperbord": {"tekst": [-80, -22, 160, 44]}, "plaatje": {"tekst": [-62, -18, 124, 36]}, "tegeltje": {"tekst": [-38, -26, 76, 52]},
		"regellijst": {"tekst": [-22, 9, 44, 24]}, "kaartrek": {"kaartje": [[-28, 18], [-14, 18], [0, 18], [14, 18], [28, 18]]},
		"briefje_veer": {"tekst": [-20, 8, 40, 30]}, "plank_scheur": {"op_deur": [-55, -91]}, "deurplanken": {"op_deur": [-55, -91]}, "biljet": {"tekst": [-64, 2, 128, 84]}, "klapbord": {"tekst": [-14, -41, 28, 18]}, "startvlag": {"hand": [0, -12]}, "roestgat": {"straal": 35}, "startnummer": {"tekst": [-10, 14, 20, 17]},
	}

# --- de kaart
const KAART := Vector2i(236, 166)
const DEUR := Vector2i(203, 84)
const STRAAL := 92
const PALEN := [Vector2(132.5, 24.9), Vector2(113.4, 63.3), Vector2(113.4, 104.7), Vector2(132.5, 143.1)]

static func _kaart() -> Art.Plaat:
	var b := KAART.x
	var h := KAART.y
	var v := Vel.new(b, h)
	# het papier: aan twee kanten krult het nog om, want het zat opgerold onder zijn arm
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var krul := x < 11 or x >= b - 11
		var rafel := (0.0 if krul else 3.0) + Ruis.vlek(x, 3.0 if y < 80 else 70.0, 6.0, 4) * 2.0
		if y < rafel or y >= h - rafel: return null
		if x < 11: return t(PAPIER, [4, 3, 2, 1, 0, 0, 1, 2, 3, 4, 5][x])
		if x >= b - 11: return t(PAPIER, [5, 3, 2, 1, 0, 0, 1, 2, 3, 4, 5][x - b + 11])
		var toon := 1.0 + (1.0 if Ruis.wolk(x, y, 30.0, 3) > 0.66 else 0.0) + (1.0 if y < rafel + 2.0 or y > h - rafel - 3.0 or x > b - 16 else 0.0)
		if x in [82, 153]: toon -= 1.0                     # twee vouwen
		if x in [81, 152]: toon += 1.0
		return t(PAPIER, toon))
	var x0 := 18
	var x1 := b - 19
	var y0 := 11
	var y1 := h - 12
	# de tegels van de kade, hier en daar een lijntje vergeten
	for r in 12:
		var y := y0 + r * 13
		if y > y0 and y < y1: for s in 10: if Ruis.punt(s, r, 5) > 0.14: v.lijn([[x0 + s * 18, y], [minf(x0 + s * 18 + 18, 197), y]], PAPIER[3], 1.0, 0.7, 2)
		for s in 11:
			var x := x0 + s * 18 + (9 if r % 2 == 1 else 0)
			if x > x0 and x < 196 and Ruis.punt(s, r, 6) > 0.20: v.lijn([[x, y], [x, minf(y + 13, y1)]], PAPIER[3], 1.0, 0.7, 2)
	# het hoge water achter de deur, met een kwast, en golfjes met de pen
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var deur := 202.0 + 6.5 * (1.0 - absf(y - 84.0) / 37.0) if absf(y - 84.0) < 37.0 else 207.0
		if x < deur: return null
		return t(WATER, 2.0 + (1.0 if Ruis.wolk(x, y, 12.0, 9) > 0.55 else 0.0) - (1.0 if Ruis.vlek(x, y, 7.0, 2) > 0.74 else 0.0)), Rect2i(200, y0, x1 - 200, y1 - y0))
	# het water waar het bad ligt
	v.vul(func(x: int, y: int, _w: Variant) -> Variant: return t(WATER, 1.0 + (1.0 if Ruis.wolk(x, y, 11.0, 4) > 0.55 else 0.0)) if y > 127.0 + sin(x * 0.4) * 0.6 and x > 163.0 else null, Rect2i(160, 124, 40, y1 - 124))
	v.lijn([[163, y1], [163, 127], [197, 127]], INKT[2], 2.0, 0.5)
	for q: Array in [[211, 24], [210, 46], [212, 66], [211, 104], [210, 128], [211, 146], [170, 148], [184, 133]]:
		v.lijn(D.lijn([[q[0], q[1]], [q[0] + 1.5, q[1] - 1.5], [q[0] + 3, q[1]], [q[0] + 4.5, q[1] - 1.5], [q[0] + 6, q[1]]], 3), WATER[4])
	# de muren van de sluis, en de deur: twee vleugels die tegen het water in staan
	for q: Array in [[y0, 46], [122, y1]]:
		v.vul(func(x: int, y: int, _w: Variant) -> Variant: return STEEN[2] if Ruis.vlek(x, y, 5.0, 3) > 0.5 else STEEN[1], Rect2i(197, q[0], 10, q[1] - q[0]))
		for y in range(q[0], q[1], 9): v.lijn([[197, y], [206, y]], STEEN[4])
		for y in range(q[0] + 4, q[1], 18): v.lijn([[202, y - 4], [202, y + 4]], STEEN[4])
		v.lijn([[197, q[0]], [197, q[1] - 1]], INKT[3], 1.0)
		v.lijn([[207, q[0]], [207, q[1] - 1]], INKT[3], 1.0)
		v.lijn([[197, q[1]], [207, q[1]]] if q[0] == y0 else [[197, q[0]], [207, q[0]]], INKT[3], 1.0)
	v.lijn([[201, 47], [208, 84]], INKT[3], 8.0)
	v.lijn([[201, 121], [208, 84]], INKT[3], 8.0)
	v.lijn([[201, 47], [208, 84]], Color("#6A5A70"), 5.6)
	v.lijn([[201, 121], [208, 84]], Color("#564860"), 5.6)
	for i in 4:
		v.rond(202.0 + i * 1.6, 53.0 + i * 8.4, 1.0, Color("#A99BB0"))
		v.rond(202.0 + i * 1.6, 115.0 - i * 8.4, 1.0, Color("#A99BB0"))
	v.lijn([[203, 84], [212, 84]], INKT[3], 1.0)
	# op tien stappen: de rij lichte stenen
	for i in 12:
		var y := y0 + 2 + i * 11
		if y + 9 > y1: break
		v.vul(func(x: int, yy: int, _w: Variant) -> Variant: return PAPIER[0] if x > 149 and x < 157 and yy > y and yy < y + 9 else INKT[1], Rect2i(149, y, 9, 10))
	# het bad aan de kade: wit, met een kraan
	v.rond(180, 141, 6.2, INKT[3])
	v.rond(188, 141, 6.2, INKT[3])
	v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return INKT[3], Rect2i(180, 135, 8, 13))
	v.rond(180, 141, 5.0, PAPIER[0])
	v.rond(188, 141, 5.0, PAPIER[0])
	v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return PAPIER[0], Rect2i(180, 136, 8, 10))
	v.rond(180.5, 141, 3.2, WATER[1])
	v.rond(187.5, 141, 3.2, WATER[1])
	v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return WATER[1], Rect2i(180, 138, 8, 6))
	v.rond(191.5, 141, 1.3, MESSING[3])
	# de palen: hier komen de punaises
	for q: Vector2 in PALEN:
		v.rond(q.x - 1.0, q.y + 1.2, 4.0, PAPIER[4])
		v.rond(q.x, q.y, 3.9, INKT[3])
		v.rond(q.x, q.y, 2.7, HOUT[1])
		v.rond(q.x, q.y, 1.0, HOUT[3])
	# links: twee daken, een berg emmers, en voetstappen die de verkeerde kant op wijzen
	for q: Array in [[27, 20, 62, 42, 0], [27, 50, 49, 68, 1]]:
		v.vul(func(x: int, y: int, _w: Variant) -> Variant:
			var m: float = (q[1] + q[3]) * 0.5
			if x == q[0] or x == q[2] - 1 or y == q[1] or y == q[3] - 1 or absf(y + 0.5 - m) < 0.6: return INKT[3]
			if (x - q[0]) % 4 == 2 and (y + x / 4) % 3 != 0: return KOPER[3] if y > m else KOPER[2]
			return KOPER[1] if y > m else KOPER[0], Rect2i(q[0], q[1], q[2] - q[0], q[3] - q[1]))
		v.vul(func(x: int, y: int, w: Variant) -> Variant: return PAPIER[4] if w in [PAPIER[1], PAPIER[2], PAPIER[0], PAPIER[3]] and y > q[1] + 2 else null, Rect2i(q[0] - 3, q[1], 3, q[3] - q[1] + 2))
	v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return STEEN[3], Rect2i(52, 23, 5, 5))
	for q: Array in [[78, 104], [87, 106], [81, 112]]:
		v.rond(q[0], q[1], 4.2, INKT[3])
		v.rond(q[0], q[1], 3.1, STEEN[1])
		v.rond(q[0] - 0.4, q[1] + 0.4, 1.9, STEEN[4])
	for i in 9:
		var x := 40 + i * 7
		var y := 84 + roundi(sin(i * 0.7) * 2.0) + (4 if i % 2 == 0 else 0)
		for s: Array in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [4, 0], [4, 1]]: v.zet(x + s[0], y + s[1], INKT[1])
	# een windroos zonder letters, en een leeg lint voor de naam
	for i in 8:
		var a := TAU * i / 8.0
		var r := 13.0 if i % 2 == 0 else 7.5
		var m := Vector2(43, 108)
		for s: float in [-1.0, 1.0]:
			var q := m + Vector2(cos(a + s * 0.6), sin(a + s * 0.6)) * (4.4 if i % 2 == 0 else 3.4)
			v.vlak([[m.x, m.y], [q.x, q.y], [m.x + cos(a) * r, m.y + sin(a) * r]], INKT[2] if s > 0.0 else PAPIER[0])
		if i % 2 == 0: v.lijn([[m.x + cos(a) * 3.0, m.y + sin(a) * 3.0], [m.x + cos(a) * r, m.y + sin(a) * r]], INKT[3])
	v.vlak([[22, 134], [34, 134], [34, 148], [22, 148], [26, 141]], PAPIER[3])
	v.vlak([[108, 134], [96, 134], [96, 148], [108, 148], [104, 141]], PAPIER[3])
	v.lijn([[22, 134], [34, 134], [34, 148], [22, 148], [26, 141], [22, 134]], INKT[2])
	v.lijn([[108, 134], [96, 134], [96, 148], [108, 148], [104, 141], [108, 134]], INKT[2])
	v.vul(func(x: int, y: int, _w: Variant) -> Variant: return INKT[2] if x == 29 or x == 99 or y == 129 or y == 145 else PAPIER[0], Rect2i(29, 129, 71, 17))
	# het kader, met de pen: een dikke en een dunne
	v.lijn([[x0, y0], [x1, y0], [x1, y1], [x0, y1], [x0, y0]], INKT[2], 1.6, 0.5)
	v.lijn([[x0 + 3, y0 + 3], [x1 - 3, y0 + 3], [x1 - 3, y1 - 3], [x0 + 3, y1 - 3], [x0 + 3, y0 + 3]], INKT[0], 1.0, 0.4)
	return v.midden()

const PUNAISE := {"rood": [Color("#F2897F"), Color("#D65C58"), Color("#A83F48")], "geel": [Color("#FFE9A0"), Color("#F4C350"), Color("#C98E36")], "blauw": [Color("#A5C6EC"), Color("#5F8FCB"), Color("#3F639C")], "groen": [Color("#B5D89E"), Color("#73AC68"), Color("#4B7E50")]}

static func _punaise(k: String) -> Art.Plaat:
	var v := Vel.new(12, 15)
	v.lijn([[1, 14], [4.5, 9.5]], STEEN[4], 1.0)
	v.lijn([[2, 13], [5, 9]], STEEN[1], 1.0)
	v.rond(6.6, 5.4, 4.3, PUNAISE[k][2])
	v.rond(7.2, 4.8, 3.9, PUNAISE[k][1])
	v.rond(8.2, 3.4, 2.0, PUNAISE[k][0])
	v.zet(8, 2, Color("#FFFDF6"))
	return v.plaat(-1, -15)

# --- het jasje
const JASJE := Vector2i(234, 178)
## Waar de strookjes hangen: links vier, in het midden vijf, rechts drie (daaronder zit de binnenzak met de pen).
const STROKEN := [Rect2i(16, 50, 50, 15), Rect2i(15, 75, 50, 15), Rect2i(14, 100, 50, 15), Rect2i(14, 125, 50, 15),
	Rect2i(79, 46, 76, 15), Rect2i(79, 70, 76, 15), Rect2i(79, 94, 76, 15), Rect2i(79, 118, 76, 15), Rect2i(79, 142, 76, 15),
	Rect2i(168, 50, 50, 15), Rect2i(169, 75, 50, 15), Rect2i(170, 100, 50, 15)]

static func _voering(vol: bool) -> Art.Plaat:
	var b := JASJE.x
	var h := JASJE.y
	var v := Vel.new(b, h)
	var om := PackedVector2Array()
	for q: Array in D.rondom([[84, 9], [60, 18], [32, 26], [12, 44], [6, 92], [3, 150], [7, 168], [58, 173], [117, 170], [176, 173], [227, 168], [231, 150], [228, 92], [222, 44], [202, 26], [174, 18], [150, 9], [134, 13], [117, 15], [100, 13]], 4): om.append(Vector2(q[0], q[1]))
	var erin := func(x: float, y: float, keer: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(117.0 + (x - 117.0) * keer, 92.0 + (y - 92.0) * (1.0 + (keer - 1.0) * 1.35)), om)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var px := x + 0.5
		var py := y + 0.5
		if not erin.call(px, py, 1.0): return null
		var links := 71.0 + sin(py * 0.045) * 3.0          # de twee voorpanden, opengeslagen; daartussen zie je de rug, en die ligt dieper
		var rechts := 163.0 - sin(py * 0.045) * 3.0
		var voor := px < links or px > rechts
		if not erin.call(px, py, 1.062):                   # de stof van buiten, met een stiksel
			if erin.call(px, py, 1.036) and not erin.call(px, py, 1.045) and (x + y) % 4 < 2: return JAS[0]
			return t(JAS, 2.0 + (1.0 if Ruis.punt(x, y, 4) < 0.10 else 0.0) - (1.0 if px > 117.0 and not erin.call(px + 2.5, py - 1.5, 1.0) else 0.0) + (1.0 if px < 117.0 and not erin.call(px - 2.5, py + 1.5, 1.0) else 0.0))
		if not erin.call(px, py, 1.074): return MESSING[2] if px < 117.0 else MESSING[1]      # een gouden biesje
		var toon := 1.0 if voor else 2.0
		if absf(px - links) < 1.0 or absf(px - rechts) < 1.0: return ZIJDE[4]
		if voor and (absf(px - links) < 2.2 or absf(px - rechts) < 2.2): toon -= 1.0
		if not voor and (px - links < 5.0 or rechts - px < 8.0): toon += 1.0      # de schaduw van de panden
		var ruit := absi(posmod(x + y, 18) - 9) + absi(posmod(x - y, 18) - 9)      # doorgestikt in ruiten
		if posmod(x + y, 18) == 0 or posmod(x - y, 18) == 0: toon += 1.0
		elif posmod(x + y, 18) == 1 and posmod(x - y, 18) == 1: toon -= 1.0
		elif ruit < 3: toon -= 0.0
		return t(ZIJDE, toon))
	# de kraag van binnen, het lusje, en een leeg merkje
	v.vul(func(x: int, y: int, w: Variant) -> Variant:
		if w == null: return null
		var r := Vector2((x + 0.5 - 117.0) / 35.0, (y + 0.5 - 6.0) / 24.0).length()
		if r > 1.0: return null
		if r > 0.93: return JAS[4]
		return t(JAS, 3.0 - (1.0 if y > 20 else 0.0)), Rect2i(80, 0, 75, 32))
	v.lijn(D.lijn([[109, 27], [112, 32], [117, 33.5], [122, 32], [125, 27]], 4), MESSING[1], 2.0)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant: return PAPIER[3] if x in [106, 127] or y in [14, 23] else PAPIER[1], Rect2i(106, 14, 22, 10))
	# de binnenzak, met zijn pen en een puntje zakdoek
	v.vlak([[176, 128], [184, 117], [190, 128]], Color("#FFFDF6"))
	v.vlak([[184, 128], [193, 120], [197, 128]], Color("#BFD5EE"))
	v.lijn([[203, 132], [203, 116]], Color("#35574A"), 5.0)
	v.lijn([[204, 132], [204, 116]], Color("#4F9070"), 3.0)
	v.lijn([[203, 125], [206, 125]], MESSING[1], 1.6)
	v.lijn([[206, 118], [206, 128]], MESSING[2], 1.0)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		if x in [170, 217] or y == 155: return ZIJDE[4]
		if y < 132: return ZIJDE[4] if y == 131 else (MESSING[2] if y == 127 else JAS[2])
		return t(ZIJDE, 1.0 if posmod(x + y, 9) != 0 else 2.0), Rect2i(170, 127, 48, 29))
	for i in STROKEN.size():
		var r: Rect2i = STROKEN[i]
		var m := Vector2i(r.position.x + r.size.x / 2, r.position.y)
		if vol:
			var s := _strook(r.size.x, true, i)
			for y in s.img.get_height(): for x in s.img.get_width(): if s.img.get_pixel(x, y).a > 0.0: v.zet(m.x + s.dx + x, m.y + s.dy + y, s.img.get_pixel(x, y))
		else: _speld(v, m.x, m.y)
	return v.midden()

static func _speld(v: Vel, x: int, y: int) -> void:        # een veiligheidsspeldje
	for q: Array in [[-3, 0, 3], [-2, -1, 1], [-1, -1, 1], [0, -1, 1], [1, -1, 1], [2, 0, 2], [3, 0, 3], [-2, 1, 2], [-1, 1, 3], [0, 1, 2], [1, 1, 3]]: v.zet(x + q[0], y + q[1], MESSING[q[2]])

static func _strook(b: int, streepjes: bool, zaad := 1) -> Art.Plaat:
	var v := Vel.new(b, 16)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var boven := 2 + (1 if x < 2 or x > b - 3 else 0)
		if y < boven or y > 14: return null
		if x < 1 + roundi(Ruis.punt(1, y, zaad) * 1.4) or x > b - 2 - roundi(Ruis.punt(2, y, zaad) * 1.4): return null
		return t(PAPIER, 1.0 + (1.0 if y == 14 or x < 3 else 0.0) - (1.0 if y == boven or x > b - 5 else 0.0)))
	if streepjes:                                          # woordjes die je van hier niet kunt lezen
		var x := 6
		var n := 0
		while x < b - 9:
			var l := 5 + int(Ruis.punt(n, zaad, 3) * 9.0)
			v.lijn([[x, 9], [minf(x + l, b - 7), 9]], INKT[2])
			for i in l: if Ruis.punt(x + i, zaad, 5) < 0.34 and x + i < b - 7: v.zet(x + i, 8 if Ruis.punt(x + i, zaad, 6) < 0.6 else 10, INKT[2])
			x += l + 3
			n += 1
	_speld(v, b / 2, 2)
	return v.boven()

# --- steen, koper en een tegeltje
static func _steenplaat(stand: int) -> Art.Plaat:
	var b := 222
	var h := 134
	var v := Vel.new(b, h)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var d := minf(minf(x, b - 1 - x), minf(y, h - 1 - y)) as float
		var hoek := Vector2(minf(x, b - 1 - x), minf(y, h - 1 - y))
		if hoek.x + hoek.y < 5.0 or Vector2(x - 3.0, y - 92.0).length() < 5.0 + Ruis.vlek(x, y, 3.0, 2) * 2.0 or Vector2(x - b + 30.0, y - h + 1.0).length() < 6.5: return null      # er is een stukje af
		var toon := 2.0 - (1.0 if Ruis.wolk(x, y, 26.0, 6) > 0.64 else 0.0)
		if Ruis.punt(x, y, 3) < 0.035: toon += 1.0
		if Ruis.punt((x + y) / 2, (x - y) / 7, 12) < 0.05: toon += 1.0      # waar de beitel ging
		if d < 3.0: toon += 1.0 if x < 3 or y > h - 4 else -1.0
		elif d >= 8.0 and d < 10.0: toon += -1.5 if (x < 10 or y > h - 11) else 1.5      # een gleuf rondom
		return t(STEEN, toon))
	for q: Array in [[[150, 10], [156, 24], [151, 37], [160, 52], [157, 61]], [[151, 37], [143, 45]], [[11, 110], [26, 104], [34, 110]]]: v.lijn(q, STEEN[5], 1.0, 1.0)
	for q: Array in [[16, 16], [b - 16, 16], [16, h - 16], [b - 16, h - 16]]:
		v.rond(q[0] - 0.8, q[1] + 1.0, 4.4, STEEN[5])
		v.rond(q[0], q[1], 3.9, KOPER[3])
		v.rond(q[0] + 0.5, q[1] - 0.6, 2.8, KOPER[2])
		v.rond(q[0] + 1.2, q[1] - 1.3, 1.1, KOPER[0])
	v.lijn([[30, 66], [b - 31, 66]], STEEN[4], 1.0, 0.3)
	v.lijn([[30, 67], [b - 31, 67]], STEEN[1], 1.0, 0.3)
	# mos: dikke kussentjes, het meest waar het nat blijft. Half = er is al aan gekrabd
	var hoog := func(x: float, y: float) -> float:
		var dik := (y - 78.0) / 22.0 + Ruis.wolk(x, y, 17.0, 21) * 2.1 - 0.9 if stand < 2 else -1.0
		if stand == 1 and y > 70.0 and x > 24.0 and x < b - 24.0: dik -= 2.4 if Ruis.vlek(x + y * 0.8, y * 0.22, 9.0, 31) > 0.40 else 0.3
		var rand := minf(x, b - x)
		return maxf(dik, (y - h + 14.0) / 9.0 + Ruis.wolk(x, y, 9.0, 23) * 1.8 - 0.9 - clampf((absf(x - b * 0.3) - 60.0) / 40.0, 0.0, 1.0) + clampf(1.0 - rand / 9.0, 0.0, 1.0) * 0.8 * float(y > 60.0))
	v.vul(func(x: int, y: int, w: Variant) -> Variant:
		if w == null: return null
		var m: float = hoog.call(x, y)
		if m < 0.0: return STEEN[4] if hoog.call(x + 1, y - 2) > 0.10 else null      # een schaduwtje onder het mos
		var best := 99.0                                   # ronde kussentjes: welk ligt het dichtst bij
		var bol := Vector2.ZERO
		for cy in range(-1, 2):
			for cx in range(-1, 2):
				var c := Vector2i(floori(x / 8.0) + cx, floori(y / 7.0) + cy)
				var d := Vector2(x - (c.x + 0.15 + 0.7 * Ruis.punt(c.x, c.y, 41)) * 8.0, (y - (c.y + 0.15 + 0.7 * Ruis.punt(c.x, c.y, 42)) * 7.0) * 1.15)
				if d.length() < best:
					best = d.length()
					bol = d
		var toon := 1.9 + (bol.y - bol.x) * 0.24 + (1.0 if best > 4.6 else 0.0)
		if Ruis.punt(x, y, 8) < 0.16: toon += 1.0 if Ruis.punt(x, y, 9) < 0.5 else -1.0
		return t(MOS, toon + (1.0 if hoog.call(x - 1, y + 2) < 0.0 else 0.0)))
	if stand < 2: for i in 9 - stand * 5:
		var q := Vector2(30.0 + i * 21.0 + Ruis.punt(i, 2, 3) * 9.0, 100.0 + Ruis.punt(i, 5, 3) * 22.0)      # sporen op steeltjes
		if hoog.call(q.x, q.y) < 0.2: continue
		v.lijn([[q.x, q.y], [q.x + 1, q.y - 5]], MOS[0])
		v.zet(int(q.x) + 1, int(q.y) - 6, KOPER[1])
		v.zet(int(q.x) + 2, int(q.y) - 6, KOPER[2])
	return v.midden()

static func _metaal(b: int, h: int, rij: Array, groen: bool, zaad: int) -> Vel:
	var v := Vel.new(b, h)
	var schroef := 10.0
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var hx := minf(x, b - 1 - x)
		var hy := minf(y, h - 1 - y)
		if hx + hy < 4.0: return null
		var d := minf(hx, hy)
		var toon := 1.6 + absf(fposmod((x + y * 0.7) / 74.0, 1.0) - 0.5) * 1.3      # een glans die schuin loopt
		if d < 2.0: toon = 1.0 if y < 2 or x > b - 3 else 3.0
		elif d >= 5.0 and d < 6.0: toon = 3.0 if y < h / 2 and hy < 6.0 or x > b / 2 and hx < 6.0 else 0.0
		elif Ruis.punt(x / 4, y, zaad) < 0.025: toon += 0.7                            # gepoetst
		if groen:
			var g := 1.25 - d / 11.0 + (Ruis.wolk(x, y, 15.0, zaad) - 0.5) * 2.2
			for q: Array in [[schroef, 12.0], [b - schroef, 12.0]]:                   # van de schroeven druipt het omlaag
				if absf(x - q[0] + sin(y * 0.2)) < 2.6 - (y - q[1]) * 0.03 and y > q[1] and y < 42 + int(q[0]) % 9: g = 1.0
			if g > 0.72: return t(GROENSPAAN, 1.0 + (1.0 if d < 2.0 and y > 2 else 0.0) + (Ruis.vlek(x, y, 4.0, zaad + 5) - 0.5) * 3.0)
			if g > 0.55: toon += 1.0
		return t(rij, toon))
	return v

static func _schroef(v: Vel, x: float, y: float, rij: Array, r := 3.4) -> void:
	v.rond(x - 0.6, y + 0.8, r + 0.6, rij[4])
	v.rond(x, y, r, rij[2])
	v.rond(x + 0.5, y - 0.6, r - 1.1, rij[1])
	v.lijn([[x - r * 0.55, y + r * 0.45], [x + r * 0.55, y - r * 0.45]], rij[4])

static func _koperbord() -> Art.Plaat:
	var v := _metaal(184, 68, KOPER, true, 5)
	for q: Array in [[10, 10], [174, 10], [10, 58], [174, 58]]: _schroef(v, q[0], q[1], KOPER)
	return v.midden()

static func _plaatje() -> Art.Plaat:
	var v := _metaal(146, 52, MESSING, false, 7)
	for q: Array in [[10, 10], [136, 10], [10, 42], [136, 42]]: _schroef(v, q[0], q[1], MESSING)
	return v.midden()

static func _klein(b: int, h: int, rij: Array, groen: bool) -> Art.Plaat:
	var v := Vel.new(b, h)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		if (x == 0 or x == b - 1) and (y == 0 or y == h - 1): return null
		var toon := 0.0 if y == 0 else (3.0 if y == h - 1 else (2.0 if x == 0 else 1.0))
		if groen and (Ruis.vlek(x, y, 3.0, 4) > 0.60 and (y > h - 4 or x < 4 or x > b - 5)): return GROENSPAAN[2 if y == h - 1 else 1]
		if y > 2 and y < h - 2 and y % 3 == 0 and x > 4 and x < b - 5 and Ruis.punt(x / 4, y, 2) > 0.25: return rij[3]      # letters van ver
		return rij[toon])
	for x: int in [1, b - 2]: v.zet(x, h / 2, rij[4])
	return v.midden()

static func _koperbord_klein() -> Art.Plaat: return _klein(36, 14, KOPER, true)
static func _plaatje_klein() -> Art.Plaat: return _klein(26, 9, MESSING, false)

static func _tegel_groot() -> Art.Plaat:
	var s := 112
	var v := Vel.new(s, s)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var hx := minf(x, s - 1 - x)
		var hy := minf(y, s - 1 - y)
		var d := minf(hx, hy)
		if hx + hy < 2.0: return null
		if d < 2.0: return GLAZUUR[0] if y < 2 or x > s - 3 else GLAZUUR[3]
		var toon := 1.0 + (1.0 if Ruis.wolk(x, y, 26.0, 3) > 0.60 else 0.0)
		if d >= 6.0 and d < 7.0 or d >= 9.0 and d < 10.0: return t(BLAUW, 1.0 + (Ruis.vlek(x, y, 5.0, 2) - 0.4) * 2.4)
		# in elke hoek een waaier, zoals op een oude tegel
		var q := Vector2(hx - 10.0, hy - 10.0)
		if q.x >= 0.0 and q.y >= 0.0:
			var r := q.length()
			var a := q.angle()
			var blad := 15.0 + 6.5 * absf(cos(a * 4.0))
			if r < blad and r > blad - 1.6: return t(BLAUW, 2.6)
			if r < 5.0: return t(BLAUW, 2.0 - (1.0 if r < 2.4 else 0.0))
			if r < blad - 3.0 and r > 7.0 and absf(fposmod(a * 4.0 / PI + 0.5, 1.0) - 0.5) < 0.16: return t(BLAUW, 1.4)
			if r < blad: return t(BLAUW, 0.0) if Ruis.vlek(x, y, 3.0, 4) > 0.42 else GLAZUUR[1]
			if absf(r - 26.0) < 1.5 and absf(a - PI * 0.25) < 0.09: return BLAUW[2]
		# langs de rand drie stipjes en een krul
		var lang := absf((x if hy < hx else y) - s * 0.5 + 0.5)
		if d >= 12.0 and d < 15.0 and lang < 2.0 or d >= 13.0 and d < 14.0 and (absf(lang - 7.0) < 1.0 or absf(lang - 12.0) < 0.6): return t(BLAUW, 2.0)
		if Ruis.vlek(x * 1.0, y * 1.0, 13.0, 8) > 0.497 and Ruis.vlek(x * 1.0, y * 1.0, 13.0, 8) < 0.512: return GLAZUUR[3]      # haarscheurtjes
		return t(GLAZUUR, toon))
	return v.midden()

static func _tegel_klein() -> Art.Plaat:
	var s := 22
	var v := Vel.new(s, s)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var hx := mini(x, s - 1 - x)
		var hy := mini(y, s - 1 - y)
		if mini(hx, hy) == 0: return GLAZUUR[0] if y == 0 or x == s - 1 else GLAZUUR[3]
		if mini(hx, hy) == 2: return BLAUW[1]
		if hx + hy < 9 and hx > 2 and hy > 2: return BLAUW[2] if hx + hy == 8 or hx + hy < 7 else BLAUW[0]
		if y in [9, 12] and x > 5 and x < s - 6 and Ruis.punt(x, y, 2) > 0.2: return BLAUW[3]
		return GLAZUUR[1])
	return v.midden()

static func _regellijst() -> Art.Plaat:                    # hangt aan een spijker: in goud, want het is een oude regel
	var v := Vel.new(62, 50)
	v.lijn([[18, 8], [31, 1], [44, 8]], INKT[2])
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var d := mini(mini(x, 61 - x), mini(y - 7, 49 - y))
		if d < 0: return null
		if d < 4: return t(MESSING, [1.0, 2.0, 1.0, 3.0][d] + (1.0 if x < 4 or y > 45 else 0.0) - (0.0 if x < 58 and y > 10 else 0.6))
		if d == 4: return PAPIER[3]
		return PAPIER[2] if Ruis.wolk(x, y, 12.0, 2) > 0.66 else PAPIER[1], Rect2i(0, 7, 62, 43))
	for q: Array in [[2, 9], [59, 9], [2, 47], [59, 47]]: v.rond(q[0], q[1], 1.9, MESSING[1])
	v.rond(31, 2, 1.6, STEEN[4])
	return v.boven()

static func _kaartrek(n: int) -> Art.Plaat:                # vijf haakjes, met kaartjes aan een touwtje
	var v := Vel.new(74, 36)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant: return t(HOUT, 2.0 + (1.0 if y > 4 or x == 0 else 0.0) - (1.0 if y == 0 or x == 73 else 0.0) + (1.0 if Ruis.punt(x / 7, y, 3) < 0.16 else 0.0)), Rect2i(0, 0, 74, 7))
	for i in 5:
		var x := 9 + i * 14
		if i < n:
			var scheef := [0.0, -1.0, 0.0, 1.0, 0.0][i] as float
			v.lijn([[x, 5], [x - 1 + scheef, 12]], PAPIER[4])
			v.lijn([[x + 1, 5], [x + 1 + scheef, 12]], PAPIER[3])
			v.vul(func(a: int, y: int, _w: Variant) -> Variant:
				var dx := a - x - int(scheef)
				if absi(dx) > 5 or (absi(dx) == 5 and y < 14): return null
				if dx == 0 and y == 14: return INKT[1]
				if y in [20, 24, 28] and absi(dx) < 4 and Ruis.punt(a, y, i) > 0.22: return INKT[0]
				return PAPIER[2] if y > 32 or dx == -5 else (PAPIER[0] if y == 12 or dx == 5 else PAPIER[1]), Rect2i(x - 8, 12, 17, 23))
		v.zet(x, 4, MESSING[1])
		v.zet(x + 1, 4, MESSING[2])
		v.zet(x + 1, 5, MESSING[2])
		v.zet(x, 6, MESSING[3])
	return v.boven()

# --- een briefje aan een veer
static func _briefje_veer(stand: int) -> Art.Plaat:
	var v := Vel.new(84, 88)
	var m := Vector2(30, 40)                               # hier gaat de veer door het papier
	var hoek := [-0.07, 0.09, 0.02, 0.05][stand] as float
	var smal := [1.0, 1.0, 0.30, 1.0][stand] as float
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-hoek)
		q.x /= smal
		var rafel := Ruis.vlek(q.x + 50.0, 2.0, 4.0, 3) * 1.6
		if absf(q.x) > 24.5 - Ruis.vlek(q.y + 40.0, 9.0 if q.x > 0 else 4.0, 4.0, 5) * 1.4 or q.y < -5.0 or q.y > 42.0 - rafel: return null
		var toon := (2.0 if stand == 3 else 1.0) + (1.0 if q.x < -22.0 or q.y > 39.0 else 0.0) - (1.0 if q.x > 21.0 or q.y < -3.5 else 0.0) + (1.0 if stand == 2 else 0.0)
		if Ruis.wolk(q.x + 60.0, q.y + 60.0, 14.0, 7) > 0.68: toon += 1.0
		if (q + Vector2(3, -3)).length() < 4.0: toon += 1.0      # de schaduw van de veer
		return t(PAPIER, toon))
	# de veer: grijsblauw met een donkere punt, zoals die van Reiger
	var as_: Array = D.lijn([[m.x - 7, m.y + 9], [m.x + 1, m.y - 2], [m.x + 14, m.y - 17], [m.x + 30, m.y - 29], [m.x + 50, m.y - 37]], 8)
	var n := as_.size()
	v.vul(func(x: int, y: int, w: Variant) -> Variant:
		var best := 99.0
		var k := 0
		var kant := 1.0
		for i in n:
			var p := Vector2(as_[i][0], as_[i][1])
			var d := p.distance_to(Vector2(x + 0.5, y + 0.5))
			if d < best:
				best = d
				k = i
				var r := (Vector2(as_[mini(i + 1, n - 1)][0], as_[mini(i + 1, n - 1)][1]) - Vector2(as_[maxi(i - 1, 0)][0], as_[maxi(i - 1, 0)][1])).normalized()
				kant = signf(r.cross(Vector2(x + 0.5, y + 0.5) - p))
		var u := float(k) / (n - 1)
		var breed := (7.6 if kant > 0.0 else 4.4) * clampf((u - 0.30) / 0.16, 0.0, 1.0) * clampf((1.03 - u) / 0.20, 0.0, 1.0) + 0.75
		if u < 0.16 and w != null and best < 1.0: return PAPIER[4]      # de punt zit achter het papier
		if best > breed: return null
		if best < 0.75: return VEER[0] if u < 0.7 else VEER[2]
		if absf(sin(u * 31.0)) < 0.13 and best > breed * 0.45 and u > 0.45: return null      # een kiertje in de baarden
		var toon := 1.6 + (1.2 if kant > 0.0 else 0.0) + (2.0 if u > 0.80 else (1.0 if u > 0.72 else 0.0)) + (0.9 if fposmod(u * 46.0 + best * 0.55 * kant, 3.0) < 1.0 else 0.0)
		return t(VEER, toon))
	return v.plaat(-30, -40)

# --- onder de emmer, en in het hout
const DONKER := Color("#1E1B29")
const BLIK := [Color("#5E5B74"), Color("#4B485F"), Color("#3A374B"), Color("#2B2839"), DONKER]
const ROEST := [Color("#F0A868"), Color("#D07D45"), Color("#A65A35"), Color("#7C4130"), Color("#522D2A")]

static func _roestgat() -> Art.Plaat:
	var s := 164
	var v := Vel.new(s, s)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - s * 0.5, y + 0.5 - s * 0.5)
		var r := q.length()
		var a := q.angle()
		var gat := 35.0 + sin(a * 3.0 + 0.7) * 1.6 + sin(a * 7.0 + 2.0) * 1.0 + (Ruis.vlek(q.x + 90.0, q.y + 90.0, 5.0, 3) - 0.5) * 3.4
		if r < gat: return null
		var d := r - gat
		var korrel := Ruis.vlek(x, y, 3.4, 11)
		if d < 1.4: return ROEST[0] if q.y > 4.0 or q.x < -12.0 else ROEST[1]      # het licht valt op de onderkant van de rand
		if d < 4.0 + korrel * 3.0: return t(ROEST, 1.6 + korrel * 1.8)
		if d < 9.0 + korrel * 8.0: return t(ROEST, 2.8 + korrel * 1.6)
		# het blik van binnen: hoe verder van het gat, hoe donkerder
		var licht := (d - 10.0) / 9.5 + (Ruis.punt(x, y, 7) - 0.5) * 0.9
		if absf(q.y - 52.0 - q.x * q.x * 0.0016) < 1.0: licht -= 1.0      # een ribbel in de emmer
		if absf(q.y - 54.0 - q.x * q.x * 0.0016) < 1.0: licht += 1.0
		if Ruis.wolk(x, y, 9.0, 15) > 0.72 and licht < 3.0: return t(ROEST, 3.4 + licht * 0.3)
		if r > s * 0.5 - 3.0: return DONKER
		return t(BLIK, licht))
	return v.plaat(-s / 2, -s / 2, false)

static func _putjes() -> Art.Plaat:                        # de afdruk van twee voortanden, zo breed als een duim
	var b := 152
	var h := 96
	var v := Vel.new(b, h)
	var oud := [Color("#B7B0BC"), Color("#9F98A8"), Color("#878093"), Color("#6D677C"), Color("#534D63"), Color("#3C374B")]
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - b * 0.5, y + 0.5 - h * 0.5)
		if absf(q.x) > b * 0.5 - 1.0 - Ruis.vlek(3.0, y, 5.0, 2) * 3.0 or absf(q.y) > h * 0.5 - 1.0 - Ruis.vlek(x, 3.0, 11.0, 4) * 3.0: return null
		for k: float in [-1.0, 1.0]:                       # een tand: breed, onder bijna recht, met ronde hoeken, en vlak naast de andere
			var m := (q - Vector2(k * 16.0, 1.0)).rotated(k * 0.05)
			var half_ := 14.2 - maxf(0.0, -m.y - 4.0) * 0.14
			var boven := -19.0 + pow(absf(m.x) / 14.0, 4.0) * 9.0
			var onder := 20.0 - pow(absf(m.x) / 14.2, 6.0) * 5.0
			var d := minf(minf(half_ - absf(m.x), m.y - boven), onder - m.y)
			if d > 0.0:
				var toon := 1.2 + (1.8 if m.y - boven < 5.0 else 0.0) + (1.2 if half_ - m.x < 3.5 else 0.0) - (0.9 if onder - m.y < 3.0 or m.x + half_ < 3.0 else 0.0)
				if absf(fposmod(m.x + Ruis.vlek(m.x, m.y * 0.3, 4.0, 5) * 2.0, 5.0) - 2.5) < 0.5: toon += 0.9      # de groefjes van zijn gebit
				return t(HOUT, toon)
			if d > -2.2: return oud[0] if m.y > 6.0 or m.x < 0.0 and m.y > -14.0 else oud[5]      # een opgeduwd randje
		var nerf := Ruis.vlek(q.x * 0.10 + 40.0, q.y * 1.0 + sin(q.x * 0.05) * 2.0 + 40.0, 2.0, 7)
		var toon := 2.0 + (1.0 if nerf > 0.66 else 0.0) - (1.0 if nerf < 0.24 else 0.0) + (1.0 if Ruis.wolk(x, y, 24.0, 9) > 0.64 else 0.0)
		var knoest := Vector2((q.x + 58.0) / 7.0, (q.y + 22.0) / 4.0).length()
		if knoest < 2.2: toon = 4.0 if fposmod(knoest * 2.0, 1.0) < 0.4 or knoest < 0.4 else 3.0
		return t(oud, toon))
	v.lijn([[20, 78], [44, 76], [60, 79]], oud[5], 1.0, 0.8)
	v.lijn([[110, 14], [128, 16], [146, 13]], oud[5], 1.0, 0.8)
	return v.midden()

static func _startnummer() -> Art.Plaat:
	var v := Vel.new(30, 38)
	v.lijn([[14, 0], [7, 12]], BLAUW[2], 2.0)
	v.lijn([[16, 0], [23, 12]], BLAUW[1], 2.0)
	v.rond(15, 23, 14.2, BLAUW[2])
	v.rond(15, 23, 12.0, PAPIER[2])
	v.rond(15.6, 22.4, 11.2, PAPIER[0])
	v.zet(15, 11, STEEN[4])
	v.zet(14, 11, STEEN[2])
	return v.boven()

# --- de sluis
static func _plank_scheur(stand: int) -> Art.Plaat:        # van Raaf: hij zet hem ervoor, en dan zie je de scheur niet meer
	var v := Vel.new(36, 118)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x - 18.0, y - 50.0).rotated(-0.045)
		if absf(q.x) > 13.0 or q.y < -48.0 - Ruis.vlek(x, 2.0, 3.0, 4) or q.y > 48.5: return null
		var nerf := Ruis.vlek(q.x * 2.4 + 40.0, q.y * 0.16 + 30.0, 2.2, 7)
		var toon := 1.0 + (1.0 if nerf > 0.62 else 0.0) + (1.0 if q.x < -11.5 or q.y > 46.5 else 0.0) - (1.0 if q.x > 11.0 or q.y < -46.5 else 0.0)
		var knoest := Vector2((q.x - 4.0) / 2.6, (q.y + 16.0) / 4.4).length()
		if knoest < 1.0: toon = 3.0 if knoest < 0.55 else 2.0
		elif knoest < 1.6 and knoest > 1.35: toon += 1.0
		if q.y > 30.0 and stand > 0: toon += 1.0           # nat
		return t(HOUT, toon), Rect2i(0, 0, 36, 104))
	if stand > 0:                                          # hij gorgelt: het komt er van onderen uit
		v.vul(func(x: int, y: int, _w: Variant) -> Variant:
			var a := absf(x - 15.0 - sin(y * 0.24 + stand * 2.2) * 1.6)
			if a < 2.6 and y > 97: return WATER[0] if a < 0.9 and (y + stand * 3) % 6 < 4 else WATER[2]
			var c := absf(x - 26.0 - sin(y * 0.3 + stand) * 0.8)
			return WATER[1] if c < 1.1 and y > 99 and (y + stand * 4) % 9 < 6 else null, Rect2i(0, 97, 36, 21))
		for q: Array in [[8, 103], [21, 108], [30, 105]]: v.rond(q[0] + stand, q[1] + stand * 3 - 3, 1.2, WATER[1])
	return v.plaat(-18, -50)

static func _deurplanken(n: int) -> Art.Plaat:             # om en om, van boven naar beneden, elk met vier spijkers
	var v := Vel.new(56, 108)
	var volg := [2, 0, 4, 1, 3]                            # waar hij het eerst lekte komt het eerst een plank
	for i in n:
		var r: int = volg[i]
		var m := Vector2(28.0 + [0.0, 1.5, -1.0, 1.0, -0.5][r], 13.0 + r * 20.0)
		var hoek := [-0.05, 0.04, -0.02, 0.06, -0.04][r] as float
		var half_ := [23.0, 25.0, 24.0, 22.5, 24.5][r] as float
		v.vul(func(x: int, y: int, w: Variant) -> Variant:
			var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-hoek)
			if absf(q.x) > half_ - Ruis.vlek(r * 9.0, y, 3.0, 4) * 1.4 or absf(q.y) > 8.6: return Color("#26222F") if w != null and absf(q.x) < half_ + 0.5 and absf(q.y) < 9.8 else null
			var nerf := Ruis.vlek(q.x * 0.14 + r * 30.0, q.y * 2.0 + 40.0, 2.2, 7)
			var toon := 1.0 + (1.0 if nerf > 0.64 else 0.0) + (1.0 if q.y > 7.2 or q.x < -half_ + 2.0 else 0.0) - (1.0 if q.y < -7.2 or q.x > half_ - 2.0 else 0.0)
			var knoest := Vector2((q.x - [8.0, -10.0, 13.0, -4.0, 5.0][r]) / 4.2, (q.y + 1.0) / 2.3).length()
			if knoest < 1.0: toon = 3.0 if knoest < 0.5 else 2.0
			return t(HOUT, toon))
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var q := m + Vector2(k.x * (half_ - 5.0), k.y * 4.2).rotated(hoek)
			v.rond(q.x - 0.5, q.y + 0.7, 1.5, HOUT[4])
			v.rond(q.x, q.y, 1.3, STEEN[3])
			v.zet(floori(q.x + 0.3), floori(q.y - 0.5), STEEN[0])
	return v.midden()

static func _biljet() -> Art.Plaat:                        # twee dorpen, een rivier: een bad en een band, neus aan neus
	var b := 156
	var h := 194
	var v := Vel.new(b, h)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var hx := minf(x, b - 1 - x)
		var hy := minf(y, h - 1 - y)
		if hx < Ruis.vlek(x, y, 6.0, 3) * 2.2 - 0.6 or hy < Ruis.vlek(x + 40.0, y, 6.0, 3) * 2.2 - 0.6 or (x > b - 15 and y > h - 15 and x + y > b + h - 15): return null
		if hx < 5.0 or hy < 5.0: return PAPIER[1]
		if hx < 8.0 or hy < 8.0: return KOPER[2] if (x + y) % 12 < 6 else PAPIER[0]      # een touwtjesrand
		if hx < 9.0 or hy < 9.0: return PAPIER[3]
		if y < 92:                                         # de lucht, met een ondergaande zon
			if y > 90: return INKT[2]
			var z := Vector2((x - 78.0), (y - 62.0)).length()
			if z < 21.0: return MESSING[0]
			if fposmod(Vector2(x - 78.0, y - 62.0).angle() * 10.0 / PI, 2.0) < 1.0: return Color("#F9D9A6")
			return Color("#F4C795")
		return PAPIER[2] if Ruis.wolk(x, y, 22.0, 6) > 0.66 else PAPIER[1])
	for q: Array in [[10, 18, 50, 0], [26, 14, 46, 1], [39, 11, 52, 0], [b - 27, 17, 48, 1], [b - 41, 14, 53, 0], [b - 52, 11, 50, 1]]:      # links en rechts een dorp
		v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return KOPER[3 if q[3] == 1 else 4], Rect2i(q[0], q[2], q[1], 26))
		v.vlak([[q[0] - 1, q[2]], [q[0] + q[1] * 0.5, q[2] - 10], [q[0] + q[1] + 1, q[2]]], GROENSPAAN[3] if q[3] == 1 else BLAUW[3])
		v.vul(func(_x: int, _y: int, _w: Variant) -> Variant: return MESSING[1], Rect2i(q[0] + 4, q[2] + 5, 3, 4))
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:    # het water
		if y < 69.0 + sin(x * 0.28) * 1.4: return null
		return WATER[3] if y < 71.0 + sin(x * 0.28) * 1.4 else (WATER[1] if y % 4 == 1 and Ruis.punt((x + y * 3) / 8, y, 5) < 0.30 else WATER[2]), Rect2i(9, 64, b - 18, 27))
	# het bad
	v.lijn([[30, 60], [30, 42]], HOUT[4], 2.0)
	v.vlak([[31, 42], [46, 45], [31, 50]], GROENSPAAN[2])
	v.vlak([[20, 57], [70, 57], [66, 72], [60, 77], [30, 77], [24, 72]], INKT[3])
	v.vlak([[22, 59], [68, 59], [64, 71], [59, 75], [31, 75], [26, 71]], PAPIER[0])
	v.vlak([[22, 59], [34, 59], [34, 75], [31, 75], [26, 71]], GLAZUUR[3])
	v.lijn([[19, 58], [71, 58]], INKT[3], 3.6)
	v.lijn([[20, 58], [70, 58]], PAPIER[0], 1.8)
	v.lijn([[64, 56], [64, 49], [70, 49], [70, 52]], MESSING[3], 2.4)
	for x: int in [32, 58]: v.rond(x, 77, 2.4, MESSING[2])
	# de band
	v.lijn([[119, 58], [119, 42]], HOUT[4], 2.0)
	v.vlak([[118, 42], [103, 45], [118, 50]], ZIJDE[2])
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2((x + 0.5 - 108.0) / 25.0, (y + 0.5 - 66.0) / 10.5).length()
		var g := Vector2((x + 0.5 - 108.0) / 12.0, (y + 0.5 - 64.0) / 3.6).length()
		if q > 1.0 or g < 1.0: return null
		if q > 0.92 or g < 1.16: return Color("#211E2C")
		return Color("#6A6580") if y < 62 and x > 104 else (Color("#3A3649") if y > 70 else Color("#4D485F")), Rect2i(80, 52, 56, 28))
	for q: Array in [[14, 82], [44, 86], [76, 83], [104, 87], [132, 83]]: v.lijn(D.lijn([[q[0], q[1]], [q[0] + 3, q[1] - 2], [q[0] + 6, q[1]], [q[0] + 9, q[1] - 2], [q[0] + 12, q[1]]], 3), WATER[0], 1.0)
	v.vlak([[b - 15, h - 1], [b - 1, h - 15], [b - 15, h - 15]], PAPIER[4])      # een omgekruld hoekje
	for q: Array in [[14, 14], [b - 15, 14], [14, h - 15]]:
		v.rond(q[0] - 0.5, q[1] + 1.0, 2.6, PAPIER[4])
		v.rond(q[0], q[1], 2.3, STEEN[3])
		v.zet(q[0], q[1] - 1, STEEN[0])
	return v.midden()

static func _biljet_klein() -> Art.Plaat:
	var v := Vel.new(28, 35)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		if x + y > 56: return null
		if x in [0, 27] or y in [0, 34]: return PAPIER[0] if y == 0 or x == 27 else PAPIER[2]
		if x in [1, 26] or y in [1, 33]: return KOPER[2] if (x + y) % 4 < 2 else PAPIER[1]
		if y < 11: return MESSING[1] if Vector2(x - 13.5, y - 8.0).length() < 3.4 else (KOPER[3] if (x < 7 or x > 20) and y > 6 else Color("#F4C795"))
		if y < 17:
			if y in [12, 13] and x > 5 and x < 12: return PAPIER[0]
			if y in [12, 13] and x > 15 and x < 22: return Color("#3A3649")
			return WATER[2] if (x + y) % 5 > 0 else WATER[1]
		if y in [20, 23, 26, 29] and x > 4 and x < 23 - (y % 4) * 2 and Ruis.punt(x / 3, y, 3) > 0.16: return INKT[2]
		return PAPIER[1])
	return v.midden()

const BORDROOD := [Color("#F08C7C"), Color("#DB5F5C"), Color("#B8474E"), Color("#8E3644")]
const BORDBLAUW := [Color("#8FB6E6"), Color("#5B8BCB"), Color("#41699F"), Color("#33507C")]

## Een bordje aan een stang op een paal. 0 = van voren, 1 = hij klapt om (half open: met alleen zijn rand leek de paal op een kruis), 2 = de lege achterkant, 3 = halverwege blijven hangen.
static func _klapbord(rij: Array, m: float, stand: int, zaad: int) -> Art.Plaat:
	var b := roundi(38.0 * m)
	var h := roundi(52.0 * m)
	var v := Vel.new(b, h)
	var half_ := maxf(1.0, 2.0 * m)
	var mid := b * 0.5
	var lijst := maxf(1.0, 3.0 * m)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - mid, y + 0.5)
		var d := q - Vector2(0, 20.0 * m)                  # het bord hangt met zijn bovenkant aan de stang
		var hoog := 12.0 * m
		if stand == 1:
			d = q - Vector2(0, 13.2 * m)
			hoog = maxf(2.0, 5.4 * m)
		elif stand == 3:
			d = (q - Vector2(0, 15.0 * m)).rotated(0.20 if zaad != 1 else -0.20)
			hoog = 7.4 * m
		var rand := minf(17.0 * m - absf(d.x), hoog - absf(d.y))
		if rand > 0.0:
			if stand == 1:                                 # je kijkt er schuin onderlangs: de onderkant komt naar je toe
				if d.y > hoog - maxf(1.0, 2.0 * m): return t(HOUT, 1.0 if d.y < hoog - 1.0 else 3.0)
				return t(rij, 2.0) if rand < lijst * 0.6 or absf(d.x) > 17.0 * m - lijst else PAPIER[2]
			if stand == 2 or stand == 3:                   # kaal hout
				if rand < 1.0: return t(HOUT, 1.0 if d.y < -hoog + 1.0 or d.x > 17.0 * m - 1.0 else 3.0)
				return t(HOUT, 1.6 + (1.0 if Ruis.vlek(d.x * 0.25 + 30.0, d.y * 1.5 + 30.0 + zaad * 9.0, 2.0, 5) > 0.62 else 0.0) + (0.6 if stand == 3 else 0.0))
			if rand < lijst: return t(rij, 0.0 if (d.y < -hoog + 1.0 or d.x > 17.0 * m - 1.0) and m > 0.5 else (2.0 if (d.y > hoog - 1.0 or d.x < -17.0 * m + 1.0) and m > 0.5 else 1.0))
			if rand < lijst + 1.0 and m > 0.9: return PAPIER[3] if d.y < 0.0 and d.y < -hoog + lijst + 1.0 else PAPIER[1]
			if m < 0.9:                                    # letters van ver
				var regel := roundi((d.y + hoog) / (4.6 * m + 0.8))
				if absf((d.y + hoog) - regel * (4.6 * m + 0.8)) < 0.5 and rand > lijst + 1.0 and Ruis.punt(x / 2, regel, zaad) > 0.25: return INKT[1]
			return PAPIER[0]
		if absf(q.y - 7.4 * m) < maxf(0.6, 1.0 * m) and absf(q.x) < 18.0 * m: return STEEN[2] if q.y < 7.4 * m else STEEN[4]
		if absf(q.x) < half_: return t(HOUT, 2.0 + (1.0 if q.x < 0.0 else 0.0) - (1.0 if y < 1 else 0.0) + (1.0 if Ruis.vlek(x * 2.0, y * 0.3, 2.0, 4) > 0.7 else 0.0))
		return null)
	return v.onder()

## Schuim op de waterlijn, en kringen die eromheen groter worden. Van achteren zie je ze niet: daar staat het dier.
static func _waterkring(half_: float, i: int) -> Art.Plaat:
	var b := roundi(half_ * 2.0) + 30
	var v := Vel.new(b, 24)
	var m := Vector2(b * 0.5, 6.0)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5, y + 0.5) - m
		var bol := 1.0 - pow(absf(q.x) / (half_ + 1.0), 4.0)
		var schuim := (1.0 + Ruis.vlek(x + i * 23.0, 4.0, 3.4, 7) * 2.6) * bol
		if absf(q.x) < half_ + 1.0 and q.y > -(0.8 + Ruis.vlek(x + i * 17.0, 9.0, 2.6, 5) * 2.0) * bol and q.y < schuim: return GLAZUUR[0] if q.y < schuim - 1.1 else WATER[0]
		for k in 2:
			var straal := half_ + 3.5 + k * 6.0 + i * 2.6
			var r := Vector2(q.x / straal, q.y / (straal * 0.40)).length()
			if absf(r - 1.0) * straal * 0.40 > 0.62 or q.y < -2.0 or Ruis.vlek(q.angle() * 7.0 + 20.0, k * 9.0 + i * 5.0, 1.0, 3) < 0.30 + k * 0.16: continue
			return WATER[0] if k == 0 else WATER[1]
		return null)
	return v.plaat(-b / 2, -6, false)

static func _planken(v: D.Vat, n: int) -> void:            # nieuw hout, van Bever
	for i in n:
		var s: float = [0.10, -0.07, 0.03][i]
		v.doos(Vector3([0.0, 0.7, -0.6][i], 0.7 + i * 1.4, [0.0, -0.2, 0.3][i]), Vector3(12.0 - i * 0.6, 0.66, 3.3), "deeg", "plank%d" % i, {"rond": 0.1, "hoek": Vector3(0, s, 0), "toon": 1, "kl": func(q: Vector3, nn: Vector3) -> Variant:
			if absf(nn.x) > 0.6: return 2 if Vector2(q.z * 0.5, q.y).length() < 0.42 or fposmod(q.z, 1.3) < 0.3 else 0
			return 1 if Ruis.vlek(q.x * 0.3 + 30.0, q.z * 2.6 + i * 9.0 + q.y, 1.0, 4) > 0.70 else 0})

static func _startvlag(v: D.Vat, fase: float) -> void:     # blokjes, van Reiger
	v.maat = 1.05
	v.staf(Vector3(0, -1.0, 0), Vector3(1.2, 21.5, 0), 0.52, 0.48, "hout", "stok")
	v.bol(Vector3(1.25, 22.2, 0), Vector3(0.95, 1.05, 0.95), "goud", "knop")
	var f := func(q: Vector3) -> float:
		var golf := sin(q.x * 0.55 + fase) * 0.95 * clampf(q.x / 5.0, 0.0, 1.0)
		var d := Vector3(maxf(maxf(-q.x, q.x - 11.4), 0.0), maxf(absf(q.y + golf * 0.5) - 4.3, 0.0), maxf(absf(q.z - golf) - 0.14, 0.0))
		return d.length() * 0.62 - 0.06
	v.eigen(Vector3(1.3, 16.4, 0), f, 13.0, "room", "doek", {"kl": func(q: Vector3, n: Vector3) -> Variant:
		var golf := sin(q.x * 0.55 + fase) * 0.95 * clampf(q.x / 5.0, 0.0, 1.0)
		var licht := 1 if n.x < -0.25 else 0
		return ["nacht", 4 + licht] if posmod(floori(q.x / 2.9) + floori((q.y + golf * 0.5 + 4.3) / 2.9), 2) == 0 else licht})

static func _naambordje(v: D.Vat, stand: int) -> void:     # van zijn bureau, toen hij er nog een had
	if stand == 1: v.T = v.T * Transform3D(Basis(Vector3.BACK, 0.62), Vector3(-0.4, 3.0, 0))
	if stand == 2: v.T = v.T * Transform3D(Basis(Vector3.UP, 0.30) * Basis(Vector3.RIGHT, -0.95), Vector3(0, 1.1, 1.0))
	v.plaat(Vector3(0, 0.1, 0), [[-2.3, 0], [2.3, 0], [0.5, 4.5], [-0.5, 4.5]], 6.2, "hout_d", "blok", {"as": Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), "rond": 0.12})
	v.doos(Vector3(0, 2.25, 1.52), Vector3(5.5, 1.75, 0.14), "goud", "plaat", {"rond": 0.06, "hoek": Vector3(-0.38, 0, 0), "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if absf(q.x) > 5.1 or absf(q.y) > 1.35 else 0})
