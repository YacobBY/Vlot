# SPDX-License-Identifier: GPL-3.0-or-later
class_name Papier
extends RefCounted
## Hoe elk soort papier eruitziet: kleur, inkt en letter, en een rand die echt geknipt is. Een strookje houdt het papier en de letter van het stuk waar het uit komt: zo zie je op de
## voorpagina nog van wie elk woord was.
##   Papier.schrijf(dit, "brief", "gracht", waar, 20)     Papier.breed("brief", "gracht", 20)     Papier.rand(maat, zaadje)
const KOP := preload("res://letters/Kop-Bold.ttf")                 ## Noto Serif Display: de kop van de krant
const KRANT := preload("res://letters/Krant-Regular.ttf")          ## Noto Serif
const KRANT_VET := preload("res://letters/Krant-Bold.ttf")
const TYP := preload("res://letters/Typ-Bold.ttf")                 ## FreeMono: een typemachine

## papier, inkt, letter; fs = hoeveel groter of kleiner die letter moet om even groot te lijken; sx = smaller gedrukt (een typemachine is anders te breed voor een telefoon)
const SOORT := {
	"foto": {"papier": Color("f1e9d6"), "inkt": Color("38426b"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"brief": {"papier": Color("f9eecf"), "inkt": Color("3b2a28"), "letter": "krant", "fs": 0.95, "sx": 1.0},
	"stadhuis": {"papier": Color("e6ecf1"), "inkt": Color("20242e"), "letter": "typ", "fs": 1.04, "sx": 0.84},
	"krat": {"papier": Color("d8b584"), "inkt": Color("47403f"), "letter": "potlood", "fs": 0.96, "sx": 1.0},
	"boek": {"papier": Color("efe0b6"), "inkt": Color("27406e"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"menu": {"papier": Color("2d3a3c"), "inkt": Color("f4efdd"), "letter": "krantvet", "fs": 0.95, "sx": 1.0},
	"advertentie": {"papier": Color("f5d76e"), "inkt": Color("33261f"), "letter": "krantvet", "fs": 0.95, "sx": 1.0},
	"briefje": {"papier": Color("fbf6e6"), "inkt": Color("2f5d54"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"behang": {"papier": Color("d9e2cf"), "inkt": Color("4a3a5c"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"schrift": {"papier": Color("fbf9f0"), "inkt": Color("2d4f9a"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"plank": {"papier": Color("c99a63"), "inkt": Color("3a2318"), "letter": "krantvet", "fs": 0.95, "sx": 1.0},
	"blok": {"papier": Color("f6efd2"), "inkt": Color("3b3350"), "letter": "hand", "fs": 0.96, "sx": 1.0},
	"nat": {"papier": Color("cfdbe0"), "inkt": Color("2c3c4c"), "letter": "typ", "fs": 1.02, "sx": 0.84},
	"bon": {"papier": Color("fdfdf8"), "inkt": Color("3d5a3a"), "letter": "potlood", "fs": 0.96, "sx": 1.0},
	"oud": {"papier": Color("dccb9d"), "inkt": Color("3a322e"), "letter": "kop", "fs": 0.95, "sx": 1.0},
	"krant": {"papier": Color("ece3cd"), "inkt": Color("25222b"), "letter": "krant", "fs": 0.95, "sx": 1.0},
	# verhaal 2: Huib schrijft in blokletters op ruitjespapier, Siem lang en hellend, en hun moeder in het huishoudboek
	"huib": {"papier": Color("f7f1e1"), "inkt": Color("8c2f2a"), "letter": "potlood", "fs": 0.95, "sx": 0.97},
	"siem": {"papier": Color("eaf0f2"), "inkt": Color("2b4673"), "letter": "hand", "fs": 1.0, "sx": 0.97, "schuin": 0.2},
	"siemnat": {"papier": Color("d3dbdc"), "inkt": Color("4c5b7c"), "letter": "hand", "fs": 1.06, "sx": 1.0, "schuin": 0.2},
	"moeder": {"papier": Color("f5e4cf"), "inkt": Color("5d3a2c"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"kaartje": {"papier": Color("f3e9cd"), "inkt": Color("37333c"), "letter": "krantvet", "fs": 0.95, "sx": 1.0},
	"stempel": {"papier": Color("f3e9cd"), "inkt": Color("b23a34"), "letter": "typ", "fs": 1.1, "sx": 0.9},
	"knipsel": {"papier": Color("e2cd97"), "inkt": Color("3d332c"), "letter": "krant", "fs": 0.95, "sx": 1.0},
	"verklaring": {"papier": Color("fdfbf3"), "inkt": Color("3a4f8f"), "letter": "hand", "fs": 1.0, "sx": 1.0},
	"gevraagd": {"papier": Color("f5d76e"), "inkt": Color("33261f"), "letter": "krantvet", "fs": 0.95, "sx": 1.0},
	# verhaal 3: de krant die jij niet schreef (net niet zwart: heel donker groen), wat Aanhaal schrijft, en een kind van zes
	"vals": {"papier": Color("ece3cd"), "inkt": Color("1f3a30"), "letter": "krant", "fs": 0.95, "sx": 1.0},
	"groen": {"papier": Color("f3f0dc"), "inkt": Color("2c6b4f"), "letter": "krantvet", "fs": 0.9, "sx": 0.96},
	"meeuw": {"papier": Color("dfd6c2"), "inkt": Color("47414c"), "letter": "potlood", "fs": 0.96, "sx": 1.0},
	"krijt": {"papier": Color("f6ecd2"), "inkt": Color("3c4f86"), "letter": "potlood", "fs": 2.3, "sx": 1.0},
	"teken": {"papier": Color("fffdf4"), "inkt": Color("1c1a22"), "letter": "kop", "fs": 1.12, "sx": 1.0},
}

static func van(soort: String) -> Dictionary: return SOORT.get(soort, SOORT["krant"])
static func letter(soort: String) -> Font:
	match str(van(soort)["letter"]):
		"hand": return Stijl.LEES
		"potlood": return Stijl.LEES_VET
		"typ": return TYP
		"krantvet": return KRANT_VET
		"kop": return KOP
	return KRANT
static func maat(soort: String, fs: float) -> int: return roundi(fs * float(van(soort)["fs"]))
static func breed(soort: String, tekst: String, fs: float) -> float: return letter(soort).get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat(soort, fs)).x * float(van(soort)["sx"])
static func spatie(soort: String, fs: float) -> float: return maxf(fs * 0.24, breed(soort, " ", fs) * 0.9)

## `waar` = links op de regel waar de letters op staan.
static func schrijf(op: CanvasItem, soort: String, tekst: String, waar: Vector2, fs: float, kleur := Color.TRANSPARENT) -> void:
	var s := van(soort)
	op.draw_set_transform_matrix(Transform2D(Vector2(float(s["sx"]), 0.0), Vector2(-float(s.get("schuin", 0.0)), 1.0), waar))
	op.draw_string(letter(soort), Vector2.ZERO, tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat(soort, fs), s["inkt"] if kleur.a == 0.0 else kleur)
	op.draw_set_transform(Vector2.ZERO)

## Een blaadje met een geknipte rand: kleine trapjes, in dezelfde pixels als de wereld. `ruw` = hoeveel trapjes diep; 0 = recht. Zelfde zaadje, zelfde rand.
static func rand(m: Vector2, zaad: int, ruw := 1, stap := 20.0) -> PackedVector2Array:
	var r := RandomNumberGenerator.new()
	r.seed = zaad
	var px := PixelVak.PX
	var p := PackedVector2Array()
	if ruw <= 0: return PackedVector2Array([Vector2.ZERO, Vector2(m.x, 0), m, Vector2(0, m.y)])
	for kant in 4:                                          # boven, rechts, onder, links
		var lang := m.x if kant % 2 == 0 else m.y
		var s := 0.0
		var diep := r.randi_range(0, ruw)
		while s < lang - 1.0:
			var tot := minf(lang, s + r.randf_range(stap * 0.45, stap * 1.4))
			if lang - tot < 4.0: tot = lang
			var a := maxf(s, px * ruw if s == 0.0 else s)
			var b := minf(tot, lang - px * ruw if tot == lang else tot)
			for q: float in [a, b]:
				var v := Vector2(q, diep * px)
				if kant == 1: v = Vector2(m.x - diep * px, q)
				elif kant == 2: v = Vector2(m.x - q, m.y - diep * px)
				elif kant == 3: v = Vector2(diep * px, m.y - q)
				if p.is_empty() or p[-1].distance_to(v) > 0.3: p.append(v)
			s = tot
			var oud := diep
			diep = r.randi_range(0, ruw)
			if diep == oud: diep = (diep + 1) % (ruw + 1)
	if p.size() > 2 and p[0].distance_to(p[-1]) < 0.3: p.remove_at(p.size() - 1)
	return p

static func schuif(p: PackedVector2Array, met: Vector2, keer := 1.0) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for q in p: uit.append(q * keer + met)
	return uit

## Papier met een schaduw: `hoog` = zo ver ligt het boven de tafel.
static func leg(op: CanvasItem, p: PackedVector2Array, kleur: Color, hoog := 0.0) -> void:
	if p.size() < 3: return                                 # nog geen maat: het vel is nog niet neergelegd
	op.draw_colored_polygon(schuif(p, Vector2(1.5 + hoog * 0.35, 2.5 + hoog)), Color(0.07, 0.04, 0.1, 0.38 - minf(hoog, 20.0) * 0.008))
	op.draw_colored_polygon(p, kleur)
	var om := p.duplicate()
	om.append(p[0])
	op.draw_polyline(om, kleur.darkened(0.26), 1.0)
