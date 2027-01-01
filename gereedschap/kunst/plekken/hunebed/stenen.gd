# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het hunebed: reusachtige zwerfkeien, geschilderd op een doek. Elke kei is een bol met vlakken erin, licht van rechtsboven (de lage zon), paars in de schaduw, met mos bovenop en korstmos op de zij.
## Wordt ook gebruikt voor de rots van de vuurtoren (plekken/vuurtorenrots).
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")

static var GRANIET: Array = K.rij(["#FFF2DC", "#F1DCCB", "#D9C3BE", "#B9A7B3", "#988BA6", "#7B7092", "#62597D", "#4D4768"])
static var MOS: Array = K.rij(["#E4E6A2", "#C6CE8C", "#A3B07E", "#829172", "#68786C", "#545F66"])

## Een kei. `o`: e (hoe hoekig, 2.5), zaad, mos (0..1), cel (grootte van de vlakken), dak (rij pixels onder de bovenkant die in de schaduw van een deksteen zitten), donker, rij.
static func kei(v: Vel, cx: float, cy: float, rx: float, ry: float, hoek: float, o := {}) -> void:
	var e: float = o.get("e", 2.5)
	var z: int = o.get("zaad", 1)
	var mos: float = o.get("mos", 0.5)
	var cel: float = o.get("cel", 17.0)
	var dak: float = o.get("dak", 0.0)
	var bij: float = o.get("donker", 0.0)
	var rij: Array = o.get("rij", GRANIET)
	var mosrij: Array = o.get("mosrij", MOS)
	var licht := Vector3(0.60, 0.66, 0.45).normalized()
	var a := deg_to_rad(-hoek)
	var r := maxf(rx, ry) * 1.2
	var boven := cy - ry
	var plat: float = o.get("plat", 1e9)                  # onder deze rij zit hij in de grond
	for y in range(int(cy - r) - 1, int(cy + r) + 2):
		for x in range(int(cx - r) - 1, int(cx + r) + 2):
			if x < 0 or y < 0 or x >= v.b or y >= v.h: continue
			var q := Vector2(x + 0.5 - cx, y + 0.5 - cy).rotated(a)
			if y > plat + 1.6 * sin(x * 0.4 + z): continue
			var u := Vector2(q.x / rx, q.y / ry)
			var d := pow(pow(absf(u.x), e) + pow(absf(u.y), e), 1.0 / e)
			var rand := 1.0 + (Ruis.vlek(u.angle() * 2.6 + 20.0, z * 3.0, 1.0, z) - 0.5) * 0.17
			if d > rand: continue
			# de bolling, en daarop grote vlakken zoals in gebroken steen
			var n := Vector3(u.x, -u.y, 0.0) * pow(d, 0.9) / maxf(0.01, u.length())
			n.z = sqrt(maxf(0.04, 1.0 - minf(0.96, d * d)))
			n = Vector3(Vector2(n.x, n.y).rotated(deg_to_rad(-hoek)).x, Vector2(n.x, n.y).rotated(deg_to_rad(-hoek)).y, n.z)
			var gx := x / cel + (Ruis.vlek(x, y, 9.0, z + 3) - 0.5) * 0.5
			var gy := y / cel + (Ruis.vlek(x, y, 9.0, z + 4) - 0.5) * 0.5
			var vlak := _vlak(gx, gy, z)
			n += Vector3((vlak & 255) / 255.0 - 0.5, (vlak >> 8 & 255) / 255.0 - 0.5, 0.0) * 0.62
			var l := n.normalized().dot(licht)
			var t := 5.5 - 5.6 * l + bij + (Ruis.vlek(x, y, 5.0, z + 8) - 0.5) * 1.1
			if dak > 0.0: t += 4.2 * clampf(1.0 - (y - boven) / dak, 0.0, 1.0)
			t += 1.3 * clampf((u.y - 0.55) / 0.45, 0.0, 1.0)
			var korrel := Ruis.heel(x, y, z + 11) % 61
			if korrel == 0: t += 1.6
			elif korrel == 1: t -= 1.2
			var wie := rij
			var groen := Ruis.wolk(x, y * 1.4, 13.0, z + 21)
			if n.y > 0.60 and dak <= 0.0 and groen > 0.78 - 0.40 * mos:
				wie = mosrij
				t += -0.4
			elif Ruis.vlek(x, y, 6.0, z + 31) > 0.90 and mos > 0.0:
				wie = mosrij
				t -= 0.6
			v.zet(x, y, wie, clampi(roundi(t + (0.25 if (x + y) % 2 else -0.25)), 0, 9))

## Welk vlak van de steen dit is: het nummer van de dichtstbijzijnde cel.
static func _vlak(x: float, y: float, zaad: int) -> int:
	var ix := floori(x)
	var iy := floori(y)
	var beste := 9.0
	var wie := 0
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(ix + i, iy + j, zaad + 40)
			var d := Vector2(x - ix - i - (h >> 4 & 255) / 255.0, y - iy - j - (h >> 12 & 255) / 255.0).length()
			if d < beste:
				beste = d
				wie = h
	return wie

## Waar alles staat, in pixels van het beeld. Draagstenen: [x, voet, half breed, hoog, zaad]; dekstenen: [x, y, rx, ry, hoek, zaad].
const VER := [[70, 176, 17, 50, 3], [118, 198, 18, 54, 5]]
const VOOR := [[27, 196, 17, 54, 11], [73, 221, 19, 60, 17], [124, 247, 20, 64, 23]]
const EIND := [188, 224, 18, 66, 29]
const DEK := [[48, 128, 45, 21, 14.0, 7], [98, 146, 47, 24, 20.0, 9], [151, 160, 56, 29, 9.0, 13]]
const VOET := [[2, 199, 22, 9], [18, 202, 24, 8], [38, 205, 22, 9], [52, 213, 20, 8], [64, 226, 26, 9], [84, 227, 22, 8], [99, 236, 22, 9], [113, 250, 26, 10], [133, 254, 20, 8], [190, 229, 26, 9], [206, 224, 18, 9], [177, 233, 12, 6]]
const INGANG := [[140, 250], [138, 206], [146, 184], [168, 182], [175, 200], [174, 229], [166, 238], [155, 246]]

## Het hele hunebed, met het donkere gat waar de ronde steen voor ligt. `nacht`: binnen brandt er licht, en in de voorste deksteen licht een slakkenhuis op dat iemand er heel lang geleden in heeft gekrast.
static func hunebed(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var v := Vel.new(270, 290)
	# de gang achter de stenen
	for y in range(140, 252):
		for x in range(20, 138):
			var onder := 190.0 + (x - 24.0) * 0.52
			var boven := 128.0 + (x - 24.0) * 0.42
			if y > onder or y < boven: continue
			var k := Color("#4A4463").lerp(Color("#37334F"), clampf((onder - y) / 50.0, 0.0, 1.0))
			if nacht: k = [Palet.LICHT, Palet.LICHT_D, Palet.VUUR, Color("#B8705A"), Color("#6B4A5C")][clampi(int((onder - y) / 11.0 + (0.5 if (x + y) % 2 else 0.0)), 0, 4)]
			v.kleur(x, y, k)
	for q: Array in VER: kei(v, q[0], q[1] - q[3] * 0.5, q[2], q[3] * 0.62, 0.0, {"e": 3.0, "zaad": q[4], "mos": 0.0, "dak": 30.0, "donker": 1.6, "plat": q[1]})
	# de ingang: een donker gat
	var ing := PackedVector2Array()
	for q: Array in INGANG: ing.append(Vector2(q[0], q[1]))
	for y in range(180, 256):
		for x in range(130, 180):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5 - 2.5 * (Ruis.vlek(x, y, 5.0, 3) - 0.5)), ing): continue
			var t := clampf((y - 190.0) / 60.0, 0.0, 1.0)
			var k := Color("#2B2842").lerp(Color("#3F3A58"), t * t)
			var drempel := (250.0 - (x - 140.0) * 0.62) - y                # naar buiten toe ligt er zand op de vloer
			if drempel < 9.0 and not nacht: k = k.lerp(Color("#B99C92"), clampf(0.75 - drempel / 12.0, 0.0, 0.75) * (1.0 if (x + y) % 2 or drempel < 5.0 else 0.5))
			if nacht: k = [Color("#7A4F5C"), Palet.VUUR, Palet.LICHT_D, Palet.LICHT][clampi(int(t * 3.6 + (0.5 if (x + y) % 2 else 0.0)), 0, 3)]
			v.kleur(x, y, k)
	kei(v, EIND[0], EIND[1] - EIND[3] * 0.46, EIND[2], EIND[3] * 0.62, -3.0, {"e": 3.3, "zaad": EIND[4], "mos": 0.3, "dak": 24.0, "plat": EIND[1]})
	for q: Array in VOOR: kei(v, q[0], q[1] - q[3] * 0.46, q[2], q[3] * 0.62, [3.0, -2.0, 2.0][VOOR.find(q)], {"e": 3.3, "zaad": q[4], "mos": 0.35, "dak": 28.0, "donker": 0.5, "plat": q[1]})
	for q: Array in DEK: kei(v, q[0], q[1], q[2], q[3], q[4], {"e": 2.5, "zaad": q[5], "mos": 0.75, "cel": 23.0})
	_slakkenhuis(v, Vector2(160, 168), nacht)
	v.omlijn(7)
	# hei en gras tegen de voet van de stenen
	for q: Array in VOET: pol(v, q[0], q[1], q[2], q[3], int(q[0] * 3.0))
	return v.plaat(Vector2i(0, 0), func(_x: int, _y: int) -> float: return 0.0)

## De kras in de steen: een lijn die naar binnen draait.
static func _slakkenhuis(v: Vel, m: Vector2, nacht: bool) -> void:
	for i in 150:
		var t := i / 149.0
		var h := t * TAU * 2.35
		var r := 9.5 * (1.0 - t * 0.90)
		var q := m + Vector2(cos(h) * r, sin(h) * r * 0.86)
		if nacht:
			v.kleur(int(q.x), int(q.y), Palet.LICHT)
		else:
			v.zet(int(q.x), int(q.y), GRANIET, 6)
			if v.vol(int(q.x) + 1, int(q.y) + 1) and fposmod(h, TAU) < PI: v.tint(int(q.x), int(q.y) + 1, -1)

## De ronde steen voor het gat. `stand`: ligt, wiebelt (een stukje opzij), rolt, opzij. Het voetpunt is steeds de plek waar hij ligt als hij dicht is.
static func rolsteen(p := {}) -> Art.Plaat:
	var st: String = p.get("stand", "ligt")
	var x: float = {"ligt": 0.0, "wiebelt": 5.0, "rolt": 22.0, "opzij": 46.0}[st]
	var hoek: float = {"ligt": 0.0, "wiebelt": 14.0, "rolt": 60.0, "opzij": 126.0}[st]
	var v := Vel.new(130, 70)
	kei(v, 34 + x, 40 + x * 0.10, 21, 20, 0.0, {"e": 2.2, "zaad": 41, "mos": 0.0, "cel": 13.0})
	# een ader door de steen, dan zie je hem draaien
	for i in range(-16, 17):
		var q := Vector2(i, 2.5 + 3.0 * sin(i * 0.28)).rotated(deg_to_rad(hoek + 24.0)) * Vector2(1.0, 0.95)
		for b in 2: if v.vol(int(34 + x + q.x), int(40 + x * 0.10 + q.y) + b): v.zet(int(34 + x + q.x), int(40 + x * 0.10 + q.y) + b, GRANIET, 1 if b == 0 else 2)
	v.omlijn(7)
	return v.plaat(Vector2i(34, 58), func(_x: int, _y: int) -> float: return 0.0)

static var HEI: Array = K.rij(["#FBDDF0", "#E3B4E0", "#C48FCB", "#A274B4", "#80609A", "#625083"])
static var STENGEL: Array = K.rij(["#CAD28E", "#9AAC78", "#73896A", "#566B62", "#45555A"])

## Een polletje hei met gras ertussen, `breed` bij `hoog`; (x, y) is midden onder.
static func pol(v: Vel, x: float, y: float, breed: float, hoog: float, z: int) -> void:
	for i in int(breed * 1.1):
		var u := Ruis.punt(i, 1, z) * 2.0 - 1.0
		var top := hoog * sqrt(maxf(0.08, 1.0 - u * u)) * (0.6 + 0.5 * Ruis.punt(i, 2, z))
		var a := Vector2(x + u * breed * 0.5, y + 2.0 - absf(u) * 2.0)
		var gras := Ruis.punt(i, 5, z) < 0.34
		v.st([[a.x, a.y], [a.x + u * 2.0, a.y - top]], 1.2, STENGEL, (2 if gras else 5) + i % 3, {"lijn": false, "kant": false})
		if gras: continue
		for j in 3: v.blok(a.x + u * 2.0 - 1.1, a.y - top + j * 1.8 - 1.0, a.x + u * 2.0 + 1.1, a.y - top + j * 1.8 + 0.9, HEI, clampi(1 + j * 2 + (i % 2) + int(u < -0.3), 0, 9), {"lijn": false, "kant": false})
